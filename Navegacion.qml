
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: navegacion

    color: "#edf3ee"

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
            color: "#68746c"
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
                required property int index
                required property string modelData

                Layout.fillWidth: true
                Layout.preferredHeight: 55

                text: modelData

                onClicked: {
                    navegacion.pageSelected(index)
                }

                background: Rectangle {
                    radius: 5

                    color: navegacion.currentIndex === index
                           ? "#315c4d" : "white"

                    border.color: "#c8d1cb"
                }

                contentItem: Text {
                    text: modelData

                    color: navegacion.currentIndex === index
                           ? "white" : "#252b28"

                    font.pixelSize: 14
                    font.bold: true

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        Item {
            Layout.fillHeight: true
        }

        Label {
            text: "Modo de demostración"
            color: "#68746c"
            font.pixelSize: 12
        }
    }
}
