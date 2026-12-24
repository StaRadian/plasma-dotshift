pragma ComponentBehavior: Bound
import QtQuick
import org.kde.taskmanager as Tasks
import org.kde.draganddrop as DnD

DnD.DropArea {
    id: area
    required property var taskRoot
    required property string targetDesktop
    required property string currentDesktop
    property bool highlighted: false
    property string captured: ""
    preventStealing: true

    // Freeze the specific window at drag enter. Never guess from the focused app.
    function choose(source) {
        if (!source || !source.model || !targetDesktop || targetDesktop === currentDesktop) return ""
        const m = source.model
        if (!m.IsWindow && !m.IsGroupParent) return ""
        const wins = Array.from(m.WinIdList ?? []).map(v => String(v))
        if (wins.length === 1) return wins[0]
        if (!wins.length || !m.IsGroupParent) return ""
        let best = "", latest = -1
        for (let row = 0; row < windows.count; ++row) {
            const idx = windows.makeModelIndex(row)
            const id = String(windows.data(idx, Tasks.AbstractTasksModel.WinIdList)?.[0] ?? "")
            if (!wins.includes(id)) continue
            const active = windows.data(idx, Tasks.AbstractTasksModel.IsActive)
            const last = windows.data(idx, Tasks.AbstractTasksModel.LastActivated)
            const time = active ? Infinity : (Number(last) || 0)
            if (time > latest) { latest = time; best = id }
        }
        return best
    }
    Tasks.TasksModel {
        id: windows
        groupMode: Tasks.TasksModel.GroupDisabled
        filterByCurrentVirtualDesktop: false
        filterByActivity: false
        filterByScreen: false
    }
    function sendWindow(id) {
        if (!id || !targetDesktop || targetDesktop === currentDesktop) return false
        for (let row = 0; row < windows.count; ++row) {
            const idx = windows.makeModelIndex(row)
            if (String(windows.data(idx, Tasks.AbstractTasksModel.WinIdList)?.[0] ?? "") !== id) continue
            if (!windows.data(idx, Tasks.AbstractTasksModel.IsWindow)) return false
            windows.requestVirtualDesktops(idx, [targetDesktop])
            return true
        }
        return false
    }
    onDragEnter: event => {
        captured = choose(taskRoot?.dragSource)
        highlighted = !!captured
        if (highlighted) event.accept(Qt.MoveAction)
        else event.ignore()
    }
    onDragMove: event => {
        if (highlighted) event.accept(Qt.MoveAction)
        else event.ignore()
    }
    onDragLeave: { captured = ""; highlighted = false }
    onDrop: event => {
        if (sendWindow(captured)) event.accept(Qt.MoveAction)
        else event.ignore()
        captured = ""
        highlighted = false
    }
}
