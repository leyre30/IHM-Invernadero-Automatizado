import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: cabecera

    color: "#e2e5e7"

    property bool compacto: width < 1300
    property int numeroAlarmas: 1
    property bool alarmaCritica: false
    property bool conectado: false

    signal alarmaClicked()

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: cabecera.compacto ? 16 : 25
        anchors.rightMargin: cabecera.compacto ? 16 : 25
        spacing: 16

        ColumnLayout {
            spacing: 3

            Label {
                text: "INVERNADERO AUTOMATIZADO"
                font.pixelSize: cabecera.compacto ? 20 : 23
                font.bold: true
                color: "#263238"
            }

            RowLayout {
                spacing: 6

                Rectangle {
                    Layout.preferredWidth: 8
                    Layout.preferredHeight: 8
                    radius: 4

                    color: cabecera.conectado
                           ? "#287a4b"
                           : "#858e89"
                }

                Label {
                    text: cabecera.conectado
                          ? "Sistema conectado"
                          : "Sin conexión al simulador"

                    font.pixelSize: 12
                    color: "#59636a"
                }
            }
        }

        Item {
            Layout.fillWidth: true
        }

        Button {
            id: botonAlarmas

            Layout.preferredWidth: cabecera.compacto ? 210 : 240
            Layout.preferredHeight: 48

            text: cabecera.numeroAlarmas === 0
                  ? "✓  Sin alarmas activas"
                  : cabecera.numeroAlarmas === 1
                    ? "⚠  1 alarma activa"
                    : "⚠  " + cabecera.numeroAlarmas
                      + " alarmas activas"

            onClicked: cabecera.alarmaClicked()

            background: Rectangle {
                radius: 6
                border.width: 1

                color: cabecera.numeroAlarmas === 0
                       ? "#ffffff"
                       : cabecera.alarmaCritica
                         ? "#fce4e4"
                         : "#fff1d5"

                border.color: cabecera.numeroAlarmas === 0
                              ? "#b9c3bc"
                              : cabecera.alarmaCritica
                                ? "#c62828"
                                : "#d5a84d"
            }

            contentItem: Text {
                text: botonAlarmas.text

                color: cabecera.numeroAlarmas === 0
                       ? "#46534b"
                       : cabecera.alarmaCritica
                         ? "#a52222"
                         : "#805a16"

                font.bold: true
                font.pixelSize: 15

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: "#c5cbd0"
    }
}