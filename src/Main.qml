import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Window


ApplicationWindow {
    id: window
    width: 900
    height: 550
    visible: true
    title: qsTr("Library")

    property int selectedRow: -1

    property var columnWidths: []

    function getColumnWidth(col) {
        if (columnWidths.length > col && columnWidths[col] > 0) {
            return columnWidths[col]
        }
        return Math.max(120, tableView.width / Math.max(1, tableView.columns))
    }

    function setColumnWidth(col, newWidth) {
        const clamped = Math.max(60, Math.round(newWidth))
        const copy = columnWidths.slice()
        while (copy.length <= col) {
            copy.push(getColumnWidth(copy.length))
        }
        copy[col] = clamped
        columnWidths = copy
        tableView.forceLayout()
    }

    menuBar: MenuBar {
        Menu {
            title: qsTr("File")
            Action {
                text: qsTr("Config")
                onTriggered: configDialog.openWithCurrentConfig()
            }
            Action {
                text: qsTr("Quit")
                onTriggered: Qt.quit()
            }
        }
        Menu {
            title: qsTr("Help")
            Action {
                text: qsTr("About")
                onTriggered: aboutDialog.open()
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        HorizontalHeaderView {
            id: headerView
            syncView: tableView
            Layout.fillWidth: true

            delegate: Rectangle {
                id: headerCell
                required property int index
                required property var display

                implicitWidth: window.getColumnWidth(index)
                implicitHeight: 34
                color: palette.window
                border.color: palette.mid
                border.width: 1

                Label {
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 10
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: display !== undefined ? String(display) : ""
                }

                Rectangle {
                    id: resizeHandle
                    width: 6
                    height: parent.height
                    anchors.right: parent.right
                    color: resizeArea.containsMouse || resizeArea.drag.active ? palette.highlight: "transparent"

                    MouseArea {
                        id: resizeArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.SplitHCursor
                        drag.target: dragProxy
                        drag.axis: Drag.XAxis

                        property real startWidth: 0
                        property real startX: 0

                        Item {
                            id: dragProxy
                        }

                        onPressed: (mouse) => {
                                       startWidth = headerCell.width
                                       startX = mapToGlobal(mouse.x, mouse.y).x
                                   }

                        onPositionChanged: (mouse) => {
                                               if (!drag.active) {
                                                   return
                                               }
                                               const currentX = mapToGlobal(mouse.x, mouse.y).x
                                               window.setColumnWidth(headerCell.index, startWidth + (currentX - startX))
                                           }
                    }
                }
            }
        }
        TableView {
            id: tableView
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: appDb.tableModel

            ScrollBar.horizontal: ScrollBar {
                policy: ScrollBar.AsNeeded
            }

            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
            }

            columnWidthProvider: function(column) {
                return window.getColumnWidth(column)
            }

            delegate: Rectangle {
                id: cell
                required property var model
                required property int row
                required property int column
                required property var display

                readonly property bool isSelected: cell.row === window.selectedRow

                implicitWidth: 140
                implicitHeight: 36
                color: isSelected
                       ? "#1d4ed8"
                       : (cell.row % 2 === 0 ? palette.base : palette.alternateBase)
                border.color: palette.mid
                border.width: 0.5

                Label {
                    id: cellLabel
                    anchors.fill: parent
                    anchors.margins: 6
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: cell.display !== undefined ? String(cell.display) : ""
                    color: cell.isSelected ? "#ffffff" : palette.text
                }

                Loader {
                    id: editorLoader
                    anchors.fill: parent
                    active: false
                    sourceComponent: TextField {
                        text: cell.display !== undefined ? String(cell.display) : ""
                        onAccepted: {
                            if (appDb.tableModel) {
                                const idx = appDb.tableModel.index(cell.row, cell.column)
                                const ok = appDb.tableModel.setData(idx, text, Qt.EditRole)
                                if (!ok) {
                                    infoDialog.title = qsTr("Error")
                                    infoDialog.text = qsTr("Could not update cell.")
                                    infoDialog.open()
                                    appDb.refreshTable()
                                }
                            }
                            editorLoader.active = false
                        }
                        Keys.onEscapePressed: editorLoader.active = false
                    }
                    onLoaded: {
                        item.forceActiveFocus()
                        item.selectAll()
                    }

                    TapHandler {
                        onTapped: {
                            window.selectedRow = cell.row
                        }
                        onDoubleTapped: {
                            window.selectedRow = cell.row
                            editorLoader.active = true
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Item {
                Layout.fillWidth: true
            }

            Button {
                text: qsTr("Delete book")
                onClicked: {
                    if (window.selectedRow < 0) {
                        infoDialog.text = qsTr("Please select a line to delete.")
                        infoDialog.open()
                        return
                    }
                    confirmDeleteDialog.open()
                }
            }

            Button {
                text: qsTr("Add book")
                onClicked: addBookDialog.open()
            }
        }

        AddBookWindow {
            id: addBookDialog
            onBookAdded: {
                appDb.refreshTable()
            }
        }

        ConfigWindow {
            id: configDialog
            onConfigSaved: {
                appDb.connectToDatabase(
                            appConfig.hostname,
                            appConfig.database,
                            appConfig.username,
                            appConfig.password)
            }
        }

        Dialog {
            id: confirmDeleteDialog
            title: qsTr("Remove book(s)")
            modal: true
            anchors.centerIn: Overlay.overlay
            standardButtons: Dialog.Yes | Dialog.No

            Label {
                text: qsTr("Are you sure you want to remove the selected book?")
            }

            onAccepted: {
                if (appDb.removeRow(window.selectedRow)) {
                    window.selectedRow = -1
                }
            }
        }

        Dialog {
            id: infoDialog
            property string text: ""
            title: qsTr("Library")
            modal: true
            anchors.centerIn: Overlay.overlay
            standardButtons: Dialog.Ok

            Label {
                text: infoDialog.text
            }
        }

        Dialog {
            id: aboutDialog
            title: qsTr("About Library")
            modal: true
            anchors.centerIn: Overlay.overlay
            standardButtons: Dialog.Ok

            ColumnLayout {
                Label {
                    text: "<b>Library</b>"
                    textFormat: Text.RichText
                }
                Label {
                    text: "<a href='https://github.com/edbbarbosa'>@edbbarbosa</a>"
                    textFormat: Text.RichText
                    onLinkActivated: (link) => Qt.openUrlExternally(link)
                }
                Label {
                    text: qsTr("This program is licensed under the GNU GPL v3.0.")
                }
            }
        }

        Connections {
            target: appDb
            function onErrorOccurred(message) {
                infoDialog.title = qsTr("Error")
                infoDialog.text = message
                infoDialog.open()
            }
        }

        Component.onCompleted: {
            if (appConfig.readJson()) {
                appDb.connectToDatabase(
                            appConfig.hostname,
                            appConfig.database,
                            appConfig.username,
                            appConfig.password)
            } else {
                configDialog.openWithCurrentConfig()
            }
        }
    }
}
