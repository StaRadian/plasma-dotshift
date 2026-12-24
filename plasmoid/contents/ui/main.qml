pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.status: PlasmaCore.Types.ActiveStatus
    Layout.minimumWidth: widthHint
    Layout.preferredWidth: widthHint
    Layout.maximumWidth: widthHint
    readonly property int widthHint: fullRepresentationItem?.implicitWidth ?? 56
    readonly property var taskManager: {
        let panel = root.parent
        while (panel && !(panel instanceof ContainmentItem)) panel = panel.parent
        if (!panel) return null
        for (const app of Plasmoid.containment?.applets ?? []) {
            if (app.pluginName === "org.kde.plasma.icontasks" || app.pluginName === "org.kde.plasma.taskmanager")
                return panel.itemFor(app)
        }
        return null
    }
    fullRepresentation: Switcher { taskRoot: root.taskManager; dragDot: Plasmoid.configuration.dragDot }
}
