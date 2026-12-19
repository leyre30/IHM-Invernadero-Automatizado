
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: tarjeta

    property var datos
    property bool compacto: false

    signal verDetalles()

    Layout.fillWidth: true
    Layout.minimumWidth: 0
    Layout.preferredWidth: 1
    Layout.preferredHeight: compacto ? 350 : 430

    color: "white"
    border.color: "#c8d1cb"
    radius: 7

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: tarjeta.compacto ? 10 : 16
        spacing: tarjeta.compacto ? 5 : 8

        Label {
            Layout.fillWidth: true

            text: "Invernadero " + tarjeta.datos.numero
            font.pixelSize: tarjeta.compacto ? 17 : 21
            font.bold: true
            color: "#252b28"
        }

        Label {
            text: tarjeta.datos.cultivo
            font.pixelSize: tarjeta.compacto ? 13 : 15
            color: "#68746c"
        }

        // ESTADO DEL INVERNADERO
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight:
                tarjeta.compacto ? 40 : 55

            radius: 6

            color: tarjeta.datos.averia
                   ? "#fff1d5" : "#e7f2e9"

            border.color: tarjeta.datos.averia
                          ? "#d5a84d" : "#8bb49a"

            Label {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 8

                text: tarjeta.datos.averia
                      ? "⚠  ALARMA ALTA"
                      : "✓  Normal"

                font.bold: true
                font.pixelSize:
                    tarjeta.compacto ? 13 : 15

                color: tarjeta.datos.averia
                       ? "#805a16" : "#315c4d"

                verticalAlignment: Text.AlignVCenter
            }
        }

        Item {
            Layout.preferredHeight: 4
        }

        // TEMPERATURA
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Label {
                text: "Temperatura interior"
                font.pixelSize: tarjeta.compacto ? 12 : 14
                color: "#252b28"
            }

            Label {
                text: tarjeta.datos.temperatura
                font.pixelSize: tarjeta.compacto ? 24 : 29
                font.bold: true
                color: "#252b28"
            }
        }

        // HUMEDAD
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Label {
                text: "Humedad interior"
                font.pixelSize: tarjeta.compacto ? 12 : 14
                color: "#252b28"
            }

            Label {
                text: tarjeta.datos.humedad
                font.pixelSize: tarjeta.compacto ? 24 : 29
                font.bold: true
                color: "#252b28"
            }
        }

        // SEPARADOR
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#c8d1cb"
        }

        // ESTADO DEL RIEGO
        Label {
            Layout.fillWidth: true

            text: "Riego: " + tarjeta.datos.riego
            font.pixelSize: tarjeta.compacto ? 12 : 14
            font.bold: true
            color: "#252b28"
            wrapMode: Text.WordWrap
        }

        // ESTADO DE LOS EQUIPOS
        Label {
            Layout.fillWidth: true

            text: "Equipos: " + tarjeta.datos.equipos
            font.pixelSize: tarjeta.compacto ? 12 : 14

            color: tarjeta.datos.averia
                   ? "#805a16" : "#252b28"

            wrapMode: Text.WordWrap
        }

        Item {
            Layout.fillHeight: true
        }

        // BOTÓN VER DETALLES
        Button {
            text: "Ver detalles"

            Layout.fillWidth: true
            Layout.preferredHeight:
                tarjeta.compacto ? 44 : 48

            onClicked: tarjeta.verDetalles()

            background: Rectangle {
                color: "white"
                border.color: "#c8d1cb"
                radius: 5
            }

            contentItem: Text {
                text: "Ver detalles"
                color: "#252b28"
                font.bold: true
                font.pixelSize:
                    tarjeta.compacto ? 13 : 15

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
