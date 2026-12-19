import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: tarjeta

    property var datos
    property bool compacto: false

    // Estados preparados para el simulador
    property bool critica: datos.critica === true
    property bool sinDatos: datos.sinDatos === true
    property bool temperaturaDisponible:
        datos.temperaturaDisponible !== false
    property bool humedadDisponible:
        datos.humedadDisponible !== false

    signal verDetalles()

    Layout.fillWidth: true
    Layout.minimumWidth: 0
    Layout.preferredWidth: 1
    Layout.preferredHeight: compacto ? 350 : 430

    color: "#ffffff"
    border.color: "#c5cbd0"
    radius: 7

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: tarjeta.compacto ? 10 : 16
        spacing: tarjeta.compacto ? 5 : 8

        // IDENTIFICACIÓN DEL INVERNADERO
        Label {
            Layout.fillWidth: true

            text: "Invernadero " + tarjeta.datos.numero
            font.pixelSize: tarjeta.compacto ? 17 : 21
            font.bold: true
            color: "#263238"
        }

        Label {
            text: tarjeta.datos.cultivo
            font.pixelSize: tarjeta.compacto ? 13 : 15
            color: "#59636a"
        }

        // ESTADO DEL INVERNADERO
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight:
                tarjeta.compacto ? 40 : 55

            radius: 6

            color: tarjeta.critica
                   ? "#fce4e4"
                   : tarjeta.datos.averia
                     ? "#fff1d5"
                     : tarjeta.sinDatos
                       ? "#eeeeee"
                       : "#e5f1e8"

            border.color: tarjeta.critica
                          ? "#c62828"
                          : tarjeta.datos.averia
                            ? "#d5a84d"
                            : tarjeta.sinDatos
                              ? "#b0b0b0"
                              : "#8bb49a"

            Label {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 8

                text: tarjeta.critica
                      ? "⚠  ALARMA CRÍTICA"
                      : tarjeta.datos.averia
                        ? "⚠  ALARMA ALTA"
                        : tarjeta.sinDatos
                          ? "?  Sin datos"
                          : "✓  Normal"

                font.bold: true
                font.pixelSize:
                    tarjeta.compacto ? 13 : 15

                color: tarjeta.critica
                       ? "#a52222"
                       : tarjeta.datos.averia
                         ? "#805a16"
                         : tarjeta.sinDatos
                           ? "#626262"
                           : "#305b49"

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
                color: "#59636a"
            }

            Label {
                text: tarjeta.temperaturaDisponible
                      ? tarjeta.datos.temperatura
                      : "— °C"

                font.pixelSize: tarjeta.compacto ? 24 : 29
                font.bold: true

                color: tarjeta.temperaturaDisponible
                       ? "#263238" : "#626262"
            }

            Label {
                visible: !tarjeta.temperaturaDisponible
                text: "Sensor sin datos"
                font.pixelSize: 12
                color: "#626262"
            }
        }

        // HUMEDAD
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Label {
                text: "Humedad interior"
                font.pixelSize: tarjeta.compacto ? 12 : 14
                color: "#59636a"
            }

            Label {
                text: tarjeta.humedadDisponible
                      ? tarjeta.datos.humedad
                      : "— %"

                font.pixelSize: tarjeta.compacto ? 24 : 29
                font.bold: true

                color: tarjeta.humedadDisponible
                       ? "#263238" : "#626262"
            }

            Label {
                visible: !tarjeta.humedadDisponible
                text: "Sensor sin datos"
                font.pixelSize: 12
                color: "#626262"
            }
        }

        // SEPARADOR
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#c5cbd0"
        }

        // ESTADO DEL RIEGO
        Label {
            Layout.fillWidth: true

            text: "Riego: " + tarjeta.datos.riego
            font.pixelSize: tarjeta.compacto ? 12 : 14
            font.bold: true
            color: "#263238"
            wrapMode: Text.WordWrap
        }

        // ESTADO DE LOS EQUIPOS
        Label {
            Layout.fillWidth: true

            text: "Equipos: " + tarjeta.datos.equipos
            font.pixelSize: tarjeta.compacto ? 12 : 14

            color: tarjeta.critica
                   ? "#a52222"
                   : tarjeta.datos.averia
                     ? "#805a16"
                     : "#263238"

            wrapMode: Text.WordWrap
        }

        Item {
            Layout.fillHeight: true
        }

        // BOTÓN VER DETALLES
        Button {
            id: botonDetalles

            text: "Ver detalles"

            Layout.fillWidth: true
            Layout.preferredHeight: 48

            onClicked: tarjeta.verDetalles()

            background: Rectangle {
                radius: 5

                color: botonDetalles.down
                       ? "#263238"
                       : botonDetalles.hovered
                         ? "#465a64"
                         : "#34454d"

                border.color: botonDetalles.activeFocus
                              ? "#90a4ae"
                              : "#34454d"

                border.width:
                    botonDetalles.activeFocus ? 2 : 1
            }

            contentItem: Text {
                text: botonDetalles.text
                color: "#ffffff"
                font.bold: true

                font.pixelSize:
                    tarjeta.compacto ? 13 : 15

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}