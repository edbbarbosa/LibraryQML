import QtQuick
import QtQuick.Controls
import LibraryQML 1.0


ApplicationWindow {
    width: 800
    height: 600
    visible: true
    title: "Library"

    MySqlModel {
        id: dbModel
    }

    Column {
            anchors.fill: parent
            spacing: 0
            padding: 10

            // Botão para disparar a conexão e carregar os dados
            Button {
                text: "Carregar Dados do MySQL"
                onClicked: {
                    // Substitua com os dados reais do seu servidor MySQL
                    dbModel.connect("127.0.0.1", "db", "root", "123456789", "SELECT * FROM books");
                }
                LayoutMirroring.enabled: false
                anchors.bottomMargin: 10
            }

            Item {
                width: 1;
                height: 10
            }

            Row {
                id: headerRow
                z: 2

                function getColumnWidth(colIndex){
                    switch (colIndex){
                    case 0:
                        return 140; // ISBN
                    case 1:
                        return 260; // Title
                    case 2:
                        return 200; // Author
                    case 3:
                        return 180; // Publisher
                    case 4:
                        return 100; // Price
                    case 5:
                        return 80; // Year
                    case 6:
                        return 80; // Edition
                    default:
                        return 100;
                    }
                }

                Repeater {
                    model: ["ISBN", "Title", "Author", "Publisher", "Price", "Year", "Edition"]

                    delegate: Rectangle {
                        required property int index
                        required property string modelData

                        width: headerRow.getColumnWidth(index)
                        height: 40
                        color: "#333333"
                        border.color: "#555555"

                        Text {
                            text: modelData
                            color: "#ffffff"
                            font {
                                bold: true
                                pixelSize: 13
                            }
                            anchors.centerIn: parent
                        }
                    }
                }
            }

            // Tabela visual para renderizar os registros
            TableView {
                id: tableView
                width: parent.width
                height: parent.height - 130
                clip: true

                model: dbModel

                delegate: Rectangle {
                    width: headerRow.getColumnWidth(column)
                    height: 45
                    color: row % 2 === 0 ? "#f9f9f9" : "#ffffff"
                    border.color: "#e0e0e0"

                    Text {
                        text: display !== undefined ? display : ""
                        anchors.centerIn: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        elide: Text.ElideRight
                        font.pixelSize: 13
                    }
                }
            }
        }
}