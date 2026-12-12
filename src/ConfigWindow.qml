import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: configDialog
    title: qsTr("Configuration")
    modal: true
    anchors.centerIn: Overlay.overlay
    width: 400
    standardButtons: Dialog.Ok | Dialog.Cancel

    signal configSaved()

    function openWithCurrentConfig() {
        appConfig.readJson()
        hostnameField.text = appConfig.hostname
        databaseField.text = appConfig.database
        usernameField.text = appConfig.username
        passwordField.text = appConfig.password
        open()
    }

    onAccepted: {
        appConfig.hostname = hostnameField.text
        appConfig.database = databaseField.text
        appConfig.username = usernameField.text
        appConfig.password = passwordField.text

        if (appConfig.saveJson()) {
            configDialog.configSaved()
        }
    }

    GridLayout {
        anchors.fill: parent
        columns: 2
        rowSpacing: 8
        columnSpacing: 10

        Label {
            text: qsTr("Hostname:")
        }
        TextField {
            id: hostnameField
            Layout.fillWidth: true
        }

        Label {
            text: qsTr("Database:")
        }
        TextField {
            id: databaseField
            Layout.fillWidth: true
        }

        Label {
            text: qsTr("Username:")
        }
        TextField {
            id: usernameField
            Layout.fillWidth: true
        }

        Label {
            text: qsTr("Password:")
        }
        TextField {
            id: passwordField
            Layout.fillWidth: true
            echoMode: TextInput.Password
        }
    }
}
