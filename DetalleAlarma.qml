
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: detalle

    property bool compacto: true
    property bool reconocida: false

    signal alarmaReconocida()

    anchors.centerIn: parent

    width: Math.min(parent.width - 40, 800)
    padding: compacto ? 20 : 28

    modal: true
    dim: false
    closePolicy: Popup.NoAutoClose

    background: Rectangle {
        color: "white"
        border.color: "#bfc7c1"
        radius: 5
    }

    contentItem: ColumnLayout {
        spacing: 12

        Label {
            text: "Bomba 1 averiada"
            font.pixelSize: detalle.compacto ? 24 : 29
            color: "#252b28"
        }

        Label {
            text: "Invernadero 3 · Prioridad alta"
            font.pixelSize: detalle.compacto ? 15 : 17
            color: "#252b28"
        }

        Label {
            text: "Desde: 5/12 · 08:15"
            font.pixelSize: detalle.compacto ? 15 : 17
            color: "#252b28"
        }

        Item {
            Layout.preferredHeight: detalle.compacto ? 35 : 60
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            Button {
                id: botonVolver

                text: "Volver"

                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.preferredHeight: detalle.compacto ? 46 : 54

                onClicked: detalle.close()

                background: Rectangle {
                    color: "white"
                    border.color: "#bfc7c1"
                    radius: 4
                }

                contentItem: Text {
                    text: botonVolver.text
                    color: "#252b28"
                    font.pixelSize: 15

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Item {
                Layout.preferredWidth: detalle.compacto ? 35 : 90
            }

            Button {
                id: botonReconocer

                text: detalle.reconocida
                      ? "Alarma reconocida"
                      : "Reconocer alarma"

                enabled: !detalle.reconocida

                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.preferredHeight: detalle.compacto ? 46 : 54

                onClicked: {
                    detalle.reconocida = true
                    detalle.alarmaReconocida()
                    detalle.close()
                }

                background: Rectangle {
                    color: botonReconocer.enabled
                           ? "#315c4d" : "#a8b5ae"

                    radius: 4
                }

                contentItem: Text {
                    text: botonReconocer.text
                    color: "white"
                    font.pixelSize: 15

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}
