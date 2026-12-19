import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: addBookDialog
    title: qsTr("Add book")
    modal: true
    anchors.centerIn: Overlay.overlay
    width: 420
    standardButtons: Dialog.Ok | Dialog.Cancel

    signal bookAdded()

    onAboutToShow: {
        isbnField.text = ""
        titleField.text = ""
        authorField.text = ""
        publisherField.text = ""
        priceField.text = ""
        yearField.text = ""
        editionField.text = ""
        isbnField.forceActiveFocus()
    }

    onAccepted: {
        const price = priceField.text.replace(",", ".")
        const ok = appDb.addBook(
                     isbnField.text,
                     titleField.text,
                     authorField.text,
                     publisherField.text,
                     price,
                     yearField.text,
                     editionField.text
                     )
        if (ok) {
            addBookDialog.bookAdded()
        }
    }

    GridLayout {
        anchors.fill: parent
        columns: 2
        rowSpacing: 8
        columnSpacing: 10

        Label {
            text: qsTr("ISBN-13:")
        }
        TextField {
            id: isbnField
            Layout.fillWidth: true
            maximumLength: 13
            validator: RegularExpressionValidator { regularExpression: /^[0-9]+$/ }
        }

        Label {
            text: qsTr("Title:")
        }
        TextField {
            id: titleField
            Layout.fillWidth: true
        }

        Label {
            text: qsTr("Author:")
        }
        TextField {
            id: authorField
            Layout.fillWidth: true
        }

        Label {
            text: qsTr("Publisher:")
        }
        TextField {
            id: publisherField
            Layout.fillWidth: true
        }

        Label {
            text: qsTr("Price:")
        }
        TextField {
            id: priceField
            Layout.fillWidth: true
            validator: DoubleValidator {
                bottom: 0.0
                top: 10000.0
                decimals: 2
                notation: DoubleValidator.StandardNotation
            }
        }

        Label {
            text: qsTr("Year:")
        }
        TextField {
            id: yearField
            Layout.fillWidth: true
            validator: RegularExpressionValidator { regularExpression: /^[0-9]{0,4}$/ }
        }

        Label {
            text: qsTr("Edition:")
        }
        TextField {
            id: editionField
            Layout.fillWidth: true
        }
    }

}
