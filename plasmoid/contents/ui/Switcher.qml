pragma ComponentBehavior: Bound
import QtQuick
import org.kde.taskmanager as Tasks
import org.kde.kirigami as Kirigami
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: bar
    required property var taskRoot
    required property int dragDot
    Tasks.VirtualDesktopInfo { id: desktops }
    readonly property var ids: desktops.desktopIds
    readonly property int selected: ids.indexOf(desktops.currentDesktop)
    readonly property int count: desktops.numberOfDesktops
    implicitWidth: count * 24 + 8
    implicitHeight: 32
    function activate(i) {
        if (i < 0 || i >= ids.length || i === selected) return
        DBus.SessionBus.asyncCall({
            service: "org.kde.KWin", path: "/VirtualDesktopManager",
            iface: "org.freedesktop.DBus.Properties", member: "Set",
            arguments: ["org.kde.KWin.VirtualDesktopManager", "current", new DBus.variant(ids[i])]
        }, () => {}, error => console.warn("DotShift:", error.message))
    }
    Repeater {
        model: bar.count
        delegate: MouseArea {
            id: hit
            required property int index
            readonly property bool marked: dropTarget.highlighted || (bar.dragDot === index && bar.selected !== index)
            width: 24
            height: bar.height
            x: 4 + 24 * index
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton
            onClicked: bar.activate(index)
            Accessible.role: Accessible.Button
            Accessible.name: desktops.desktopNames[index] || ("바탕 화면 " + (index + 1))
            Accessible.onPressAction: bar.activate(index)
            WindowDrop {
                id: dropTarget
                anchors.fill: parent
                taskRoot: bar.taskRoot
                currentDesktop: String(desktops.currentDesktop)
                targetDesktop: String(bar.ids[hit.index] ?? "")
            }
            Rectangle {
                anchors.centerIn: parent
                width: 23; height: 23; radius: 9
                border.width: 2
                border.color: Kirigami.Theme.highlightColor
                color: Kirigami.Theme.highlightColor
                opacity: hit.marked ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 85 } }
            }
            Rectangle {
                anchors.centerIn: parent
                width: 7; height: 7; radius: 3.5
                color: hit.marked ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                opacity: hit.index === bar.selected ? 0 : hit.marked ? 1 : hit.containsMouse ? 0.95 : 0.48
                scale: hit.marked ? 1.65 : hit.containsMouse ? 1.24 : 1
                Behavior on scale { NumberAnimation { duration: 110 } }
            }
        }
    }
    Rectangle {
        visible: bar.selected >= 0
        anchors.verticalCenter: parent.verticalCenter
        x: 6 + bar.selected * 24
        width: 20; height: 8; radius: 4
        color: Kirigami.Theme.highlightColor
        Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    }
    WheelHandler {
        onWheel: event => {
            const delta = event.angleDelta.y || event.angleDelta.x
            if (delta && bar.count > 1 && !cooldown.running) {
                bar.activate((bar.selected + (delta < 0 ? 1 : -1) + bar.count) % bar.count)
                cooldown.start()
            }
        }
    }
    Timer { id: cooldown; interval: 170 }
}
