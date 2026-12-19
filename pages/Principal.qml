import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../components"

Item {
    id: principal

    property var invernaderos: []

    // Adaptación a pantallas pequeñas
    property bool compacto: width < 1000 || height < 650
    property int margen: compacto ? 16 : 24

    signal verInvernadero(int numero)
    signal consultarAlarma()

    ScrollView {
        id: scroll

        anchors.fill: parent
        anchors.margins: principal.margen
        clip: true

        contentWidth: availableWidth
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        ColumnLayout {
            width: scroll.availableWidth
            spacing: principal.compacto ? 12 : 18

            // TÍTULO
            Label {
                text: "Supervisión general"
                font.pixelSize: principal.compacto ? 24 : 29
                font.bold: true
                color: "#252b28"
            }

            // TARJETAS DE LOS TRES INVERNADEROS
            RowLayout {
                Layout.fillWidth: true
                spacing: principal.compacto ? 10 : 14

                Repeater {
                    model: principal.invernaderos

                    delegate: TarjetaInvernadero {
                        datos: modelData
                        compacto: principal.compacto

                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.preferredWidth: 1

                        onVerDetalles: {
                            principal.verInvernadero(datos.numero)
                        }
                    }
                }
            }

            // AVISO DE ALARMA
            RowLayout {
                Layout.fillWidth: true
                spacing: principal.compacto ? 10 : 14

                Rectangle {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    Layout.preferredHeight:
                        principal.compacto ? 44 : 55

                    color: "#fff1d5"
                    border.color: "#d5a84d"
                    radius: 6

                    Label {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10

                        text: "⚠  Alarma alta · Bomba averiada · Invernadero 3"

                        color: "#805a16"
                        font.bold: true
                        font.pixelSize:
                            principal.compacto ? 12 : 14

                        verticalAlignment: Text.AlignVCenter
                        wrapMode: Text.WordWrap
                    }
                }

                Button {
                    text: "Consultar alarma"

                    Layout.preferredWidth:
                        principal.compacto ? 155 : 205

                    Layout.preferredHeight:
                        principal.compacto ? 44 : 55

                    onClicked: principal.consultarAlarma()

                    background: Rectangle {
                        color: "#315c4d"
                        radius: 5
                    }

                    contentItem: Text {
                        text: "Consultar alarma"
                        color: "white"
                        font.bold: true
                        font.pixelSize:
                            principal.compacto ? 12 : 14

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
}
