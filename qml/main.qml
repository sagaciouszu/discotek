import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami

Kirigami.ApplicationWindow {
    id: root
    title: "Discotek"
    width: 1040
    height: 680
    minimumWidth: 720
    minimumHeight: 480

    property int renameTrackNumber: 0
    property int deleteTrackNumber: 0
    property int groupRenameIndex: 0

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // Sidebar navigation
        Rectangle {
            color: Kirigami.Theme.backgroundColor
            Layout.preferredWidth: 220
            Layout.fillHeight: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Kirigami.Units.largeSpacing
                spacing: Kirigami.Units.smallSpacing

                Controls.Button {
                    text: "Overview"
                    icon.name: "document-properties-symbolic"
                    checkable: true
                    checked: pageStack.currentIndex === 0
                    Layout.fillWidth: true
                    onClicked: pageStack.currentIndex = 0
                }
                Controls.Button {
                    text: "Tracks"
                    icon.name: "view-media-playlist-symbolic"
                    checkable: true
                    checked: pageStack.currentIndex === 1
                    Layout.fillWidth: true
                    onClicked: pageStack.currentIndex = 1
                }
                Controls.Button {
                    text: "Record"
                    icon.name: "media-record-symbolic"
                    checkable: true
                    checked: pageStack.currentIndex === 2
                    Layout.fillWidth: true
                    onClicked: pageStack.currentIndex = 2
                }
                Controls.Button {
                    text: "Disc"
                    icon.name: "media-optical-symbolic"
                    checkable: true
                    checked: pageStack.currentIndex === 3
                    Layout.fillWidth: true
                    onClicked: pageStack.currentIndex = 3
                }

                Item { Layout.fillHeight: true }

                Kirigami.Separator { Layout.fillWidth: true }

                Controls.Label {
                    text: backend.deviceName
                    font.bold: true
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
                Controls.Label {
                    text: backend.hasDevice ? backend.statusText + " · Track " + backend.currentTrack : "Connect the MZ-NF610 over USB"
                    color: Kirigami.Theme.disabledTextColor
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
                Controls.Button {
                    text: "Refresh"
                    icon.name: "view-refresh-symbolic"
                    enabled: backend.hasDevice && !backend.busy
                    Layout.fillWidth: true
                    onClicked: backend.refreshAll()
                }
            }
        }

        Kirigami.Separator {
            Layout.fillHeight: true
        }

        StackLayout {
            id: pageStack
            Layout.fillWidth: true
            Layout.fillHeight: true

            // Overview page
            Item {

                Kirigami.PlaceholderMessage {
                    visible: !backend.hasDevice
                    width: parent.width
                    text: "No device attached"
                    explanation: "Connect the MZ-NF610 over USB, then refresh."
                }

                ColumnLayout {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Kirigami.Units.largeSpacing
                    visible: backend.hasDevice
                    width: parent.width
                    spacing: Kirigami.Units.largeSpacing

                    Kirigami.Heading {
                        level: 1
                        text: backend.discTitle !== "" ? backend.discTitle : "Untitled disc"
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                    }
                    ColumnLayout {
                        spacing: Kirigami.Units.smallSpacing
                        component StatusRow: RowLayout {
                            spacing: Kirigami.Units.largeSpacing
                            required property string label
                            required property string value
                            Controls.Label {
                                text: label
                                color: Kirigami.Theme.disabledTextColor
                                Layout.preferredWidth: Kirigami.Units.gridUnit * 3.4
                            }
                            Controls.Label { text: value }
                        }
                        StatusRow { label: "Status"; value: backend.statusText }
                        StatusRow { label: "Position"; value: backend.positionText }
                        StatusRow { label: "Capacity"; value: backend.capacityText }
                    }

                    Kirigami.Separator { Layout.fillWidth: true }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        component TransportButton: Controls.Button {
                            display: Controls.AbstractButton.IconOnly
                            Layout.fillWidth: true
                            Layout.preferredHeight: Kirigami.Units.gridUnit * 1.4
                            icon.width: Kirigami.Units.iconSizes.medium
                            icon.height: Kirigami.Units.iconSizes.medium
                            enabled: backend.hasDevice && !backend.busy
                        }
                        TransportButton {
                            text: "Previous track"
                            icon.name: "media-skip-backward"
                            onClicked: backend.prevTrack()
                        }
                        TransportButton {
                            text: "Play"
                            icon.name: "media-playback-start"
                            onClicked: backend.play()
                        }
                        TransportButton {
                            text: "Pause"
                            icon.name: "media-playback-pause"
                            onClicked: backend.pause()
                        }
                        TransportButton {
                            text: "Stop"
                            icon.name: "media-playback-stop"
                            onClicked: backend.stop()
                        }
                        TransportButton {
                            text: "Next track"
                            icon.name: "media-skip-forward"
                            onClicked: backend.nextTrack()
                        }
                        TransportButton {
                            text: "Rewind"
                            icon.name: "media-seek-backward"
                            onClicked: backend.rewind()
                        }
                        TransportButton {
                            text: "Fast forward"
                            icon.name: "media-seek-forward"
                            onClicked: backend.fastForward()
                        }
                        TransportButton {
                            text: "Restart track"
                            icon.name: "view-refresh-symbolic"
                            onClicked: backend.restartTrack()
                        }
                    }
                }
            }

            // Tracks page
            Item {

                ColumnLayout {
                    width: parent.width
                Kirigami.PlaceholderMessage {
                    visible: backend.hasDevice && backend.tracks.length === 0
                    width: parent.width
                    text: "No tracks on this disc"
                }

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    model: backend.tracks
                    clip: true
                    delegate: Controls.ItemDelegate {
                        required property var modelData
                        width: ListView.view.width
                        background: Rectangle { color: "transparent" }
                        contentItem: RowLayout {
                            spacing: Kirigami.Units.smallSpacing
                            Controls.Label {
                                text: modelData.number
                                Layout.minimumWidth: Kirigami.Units.gridUnit * 1.2
                                horizontalAlignment: Text.AlignRight
                            }
                            Controls.Label {
                                text: modelData.title !== "" ? modelData.title : "(untitled)"
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Controls.Label {
                                text: modelData.timeText
                                color: Kirigami.Theme.disabledTextColor
                            }
                            Controls.ToolButton {
                                icon.name: "overflow-menu-symbolic"
                                enabled: !backend.busy
                                display: Controls.AbstractButton.IconOnly
                                onClicked: trackMenu.popup()
                                Controls.Menu {
                                    id: trackMenu
                                    Controls.MenuItem {
                                        text: "Play from here"
                                        icon.name: "media-playback-start-symbolic"
                                        onTriggered: { backend.gotoTrack(modelData.number); backend.play(); }
                                    }
                                    Controls.MenuItem {
                                        text: "Rename"
                                        icon.name: "edit-symbolic"
                                        onTriggered: { renameTrackField.text = modelData.title; root.renameTrackNumber = modelData.number; renameTrackDialog.open(); }
                                    }
                                    Controls.MenuItem {
                                        text: "Move up"
                                        icon.name: "go-up-symbolic"
                                        enabled: modelData.number > 1
                                        onTriggered: backend.moveTrack(modelData.number, modelData.number - 1)
                                    }
                                    Controls.MenuItem {
                                        text: "Move down"
                                        icon.name: "go-down-symbolic"
                                        onTriggered: backend.moveTrack(modelData.number, modelData.number + 1)
                                    }
                                    Controls.MenuSeparator { }
                                    Controls.MenuItem {
                                        text: "Delete track"
                                        icon.name: "delete-symbolic"
                                        onTriggered: { root.deleteTrackNumber = modelData.number; deleteDialog.open(); }
                                    }
                                }
                            }
                        }
                    }
                }
            }

                }

            // Record page
            Item {

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.smallSpacing
                    Kirigami.Heading {
                        level: 2
                        text: "Record to disc"
                    }
                        RowLayout {
                            Layout.fillWidth: true
                            Controls.TextField {
                                id: recordPathField
                                readOnly: true
                                placeholderText: "No file selected"
                                Layout.fillWidth: true
                            }
                            Controls.Button {
                                text: "Choose WAV"
                                icon.name: "document-open-symbolic"
                                enabled: backend.hasDevice && !backend.busy
                                onClicked: fileDialog.open()
                            }
                        }
                        Controls.TextField {
                            id: recordTitleField
                            placeholderText: "Track title (optional)"
                            Layout.fillWidth: true
                        }
                        Controls.ProgressBar {
                            visible: backend.busy
                            value: backend.recordProgress
                            Layout.fillWidth: true
                        }
                        Controls.Label {
                            text: "44.1kHz 16-bit PCM WAV (stereo or mono), or pre-encoded ATRAC3 WAV (LP2/LP4)."
                            color: Kirigami.Theme.disabledTextColor
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                        Controls.Button {
                            text: "Record"
                            icon.name: "media-record"
                            enabled: backend.hasDevice && !backend.busy && recordPathField.text !== ""
                            Layout.alignment: Qt.AlignRight
                            onClicked: backend.recordFile(recordPathField.text, recordTitleField.text)
                        }
                }
            }

            // Disc page
            Item {

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.largeSpacing

                    Kirigami.Heading {
                        level: 2
                        text: "Disc title"
                    }
                    RowLayout {
                        Controls.Label {
                            text: backend.discTitle !== "" ? backend.discTitle : "(untitled)"
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                        }
                        Controls.Button {
                            text: "Rename disc"
                            icon.name: "edit-symbolic"
                            enabled: backend.hasDevice && !backend.busy
                            onClicked: { discRenameField.text = backend.discTitle; discRenameDialog.open(); }
                        }
                    }

                    Kirigami.Separator { Layout.fillWidth: true }

                    Kirigami.Heading {
                        level: 2
                        text: "Groups"
                    }
                    ListView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        model: backend.groups
                        clip: true
                        delegate: Controls.ItemDelegate {
                            required property var modelData
                            width: ListView.view.width
                            background: Rectangle { color: "transparent" }
                            contentItem: RowLayout {
                                spacing: Kirigami.Units.smallSpacing
                                Controls.Label {
                                    text: modelData.name !== "" ? modelData.name : "(untitled)"
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Controls.Label {
                                    text: modelData.range
                                    color: Kirigami.Theme.disabledTextColor
                                }
                                Controls.ToolButton {
                                    icon.name: "edit-symbolic"
                                    enabled: !backend.busy
                                    display: Controls.AbstractButton.IconOnly
                                    onClicked: { groupRenameField.text = modelData.name; root.groupRenameIndex = modelData.index; groupRenameDialog.open(); }
                                }
                                Controls.ToolButton {
                                    icon.name: "delete-symbolic"
                                    visible: modelData.index > 0
                                    enabled: !backend.busy
                                    display: Controls.AbstractButton.IconOnly
                                    onClicked: backend.deleteGroup(modelData.index)
                                }
                            }
                        }
                    }
                    RowLayout {
                        Controls.Button {
                            text: "Add group"
                            icon.name: "list-add-symbolic"
                            enabled: backend.hasDevice && !backend.busy
                            onClicked: { groupAddField.text = ""; groupAddDialog.open(); }
                        }
                        Controls.Button {
                            text: "Wipe disc"
                            icon.name: "delete-symbolic"
                            enabled: backend.hasDevice && !backend.busy
                            onClicked: wipeDialog.open()
                        }
                    }
                }
            }
        }
    }

    FileDialog {
        id: fileDialog
        title: "Choose a WAV file"
        nameFilters: ["WAV files (*.wav)"]
        onAccepted: recordPathField.text = decodeURIComponent(selectedFile.toString().replace("file://", ""))
    }

    Controls.Dialog {
        id: renameTrackDialog
        modal: true
        title: "Rename track"
        standardButtons: Controls.Dialog.Ok | Controls.Dialog.Cancel
        anchors.centerIn: Overlay.overlay
        implicitWidth: 360
        contentItem: Controls.TextField { id: renameTrackField }
        onAccepted: backend.renameTrack(root.renameTrackNumber, renameTrackField.text)
    }

    Controls.Dialog {
        id: discRenameDialog
        modal: true
        title: "Rename disc"
        standardButtons: Controls.Dialog.Ok | Controls.Dialog.Cancel
        anchors.centerIn: Overlay.overlay
        implicitWidth: 360
        contentItem: Controls.TextField { id: discRenameField }
        onAccepted: backend.renameDisc(discRenameField.text)
    }

    Controls.Dialog {
        id: groupAddDialog
        modal: true
        title: "New group"
        standardButtons: Controls.Dialog.Ok | Controls.Dialog.Cancel
        anchors.centerIn: Overlay.overlay
        implicitWidth: 360
        contentItem: Controls.TextField { id: groupAddField }
        onAccepted: backend.createGroup(groupAddField.text)
    }

    Controls.Dialog {
        id: groupRenameDialog
        modal: true
        title: "Rename group"
        standardButtons: Controls.Dialog.Ok | Controls.Dialog.Cancel
        anchors.centerIn: Overlay.overlay
        implicitWidth: 360
        contentItem: Controls.TextField { id: groupRenameField }
        onAccepted: backend.renameGroup(root.groupRenameIndex, groupRenameField.text)
    }

    Controls.Dialog {
        id: deleteDialog
        modal: true
        title: "Delete track"
        standardButtons: Controls.Dialog.Ok | Controls.Dialog.Cancel
        anchors.centerIn: Overlay.overlay
        implicitWidth: 360
        implicitHeight: 120
        contentItem: Controls.Label {
            text: "Delete track " + root.deleteTrackNumber + "? This cannot be undone."
            wrapMode: Text.WordWrap
        }
        onAccepted: backend.deleteTrack(root.deleteTrackNumber)
    }

    Controls.Dialog {
        id: wipeDialog
        modal: true
        title: "Wipe disc"
        standardButtons: Controls.Dialog.Ok | Controls.Dialog.Cancel
        anchors.centerIn: Overlay.overlay
        implicitWidth: 360
        implicitHeight: 120
        contentItem: Controls.Label {
            text: "Delete every track on this disc? This cannot be undone."
            wrapMode: Text.WordWrap
        }
        onAccepted: backend.wipe()
    }

    Connections {
        target: backend
        function onMessageChanged() {
            if (backend.message !== "")
                root.showPassiveNotification(backend.message);
        }
    }
}