import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: navegacion

    color: "#e9ecef"

    property int currentIndex: 0

    signal pageSelected(int index)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        Label {
            text: "NAVEGACIÓN"
            font.bold: true
            font.pixelSize: 13
            color: "#59636a"
            Layout.bottomMargin: 5
        }

        Repeater {
            model: [
                "Principal",
                "Invernadero",
                "Riego y clima",
                "Actuadores",
                "Alarmas",
                "Históricos ambientales",
                "Histórico incidencias"
            ]

            Button {
                id: boton

                required property int index
                required property string modelData

                property bool seleccionado:
                    navegacion.currentIndex === index

                Layout.fillWidth: true
                Layout.preferredHeight: 55
                Layout.minimumHeight: 48

                text: modelData

                onClicked: {
                    navegacion.pageSelected(index)
                }

                background: Rectangle {
                    radius: 5

                    color: boton.seleccionado
                           ? "#34454d"
                           : boton.down
                             ? "#d5dce0"
                             : boton.hovered
                               ? "#f2f4f5"
                               : "#ffffff"

                    border.color: boton.activeFocus
                                  ? "#607d8b"
                                  : boton.seleccionado
                                    ? "#34454d"
                                    : "#c5cbd0"

                    border.width: boton.activeFocus ? 2 : 1

                    Rectangle {
                        visible: boton.seleccionado

                        anchors.left: parent.left
                        anchors.leftMargin: 4
                        anchors.verticalCenter: parent.verticalCenter

                        width: 4
                        height: parent.height - 16
                        radius: 2

                        color: "#ffffff"
                    }
                }

                contentItem: Text {
                    text: boton.text

                    color: boton.seleccionado
                           ? "#ffffff"
                           : "#263238"

                    font.pixelSize: 14
                    font.bold: true

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter

                    wrapMode: Text.WordWrap
                }
            }
        }

        Item {
            Layout.fillHeight: true
        }
    }

    Rectangle {
        anchors.right: parent.right
        height: parent.height
        width: 1
        color: "#c5cbd0"
    }
}