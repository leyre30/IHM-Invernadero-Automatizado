// TarjetaInvernadero.qml — resumen de un invernadero en Principal.
// Práctica S2: propiedades y estados visuales (normal / alarma / sin datos).
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import INVERNADERO

Rectangle {
    id: tarjeta

    property var datos
    property bool compacto: false

    // Estados recibidos del simulador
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
    Layout.preferredHeight: compacto ? 400 : 460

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
                   ? "#D32F2F"
                   : tarjeta.datos.averia
                     ? "#FFB300"
                     : tarjeta.sinDatos
                       ? "#CFD8DC"
                       : "#C8E6C9"

            border.color: tarjeta.critica
                          ? "#B71C1C"
                          : tarjeta.datos.averia
                            ? "#E69B00"
                            : tarjeta.sinDatos
                              ? "#90A4AE"
                              : "#81C784"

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
                       ? "#ffffff"
                       : tarjeta.datos.averia
                         ? "#332300"
                         : tarjeta.sinDatos
                           ? "#626262"
                           : "#1B5E20"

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
                      ? tarjeta.datos.temperaturaInterior
                      : "— °C"

                font.pixelSize: tarjeta.compacto ? 24 : 29
                font.bold: true

                color: tarjeta.temperaturaDisponible
                       ? "#263238" : "#626262"
            }

            Label {
                visible: !tarjeta.temperaturaDisponible
                text: tarjeta.sinDatos ? "Sin conexión" : "Sensor sin datos"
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
                      ? tarjeta.datos.humedadInterior
                      : "— %"

                font.pixelSize: tarjeta.compacto ? 24 : 29
                font.bold: true

                color: tarjeta.humedadDisponible
                       ? "#263238" : "#626262"
            }

            Label {
                visible: !tarjeta.humedadDisponible
                text: tarjeta.sinDatos ? "Sin conexión" : "Sensor sin datos"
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

            text: "Riego: " + (tarjeta.datos.sinDatos ? "Sin datos" : tarjeta.datos.modoRiego)
                  + "\n" + (tarjeta.datos.estadoRiego === "Regando" ? "● " : "")
                  + tarjeta.datos.estadoRiego
            font.pixelSize: tarjeta.compacto ? 12 : 14
            font.bold: true
            color: tarjeta.datos.estadoRiego === "Interrumpido"
                   ? (tarjeta.critica ? "#B71C1C" : "#795000")
                   : tarjeta.datos.estadoRiego === "Regando" ? "#1B5E20" : "#263238"
            wrapMode: Text.WordWrap
        }

        // ESTADO DE LOS EQUIPOS
        Label {
            Layout.fillWidth: true

            text: (tarjeta.critica || tarjeta.datos.averia ? "⚠ " : "Equipos: ") + ((tarjeta.critica || tarjeta.datos.averia) ? tarjeta.datos.incidencia : tarjeta.datos.equipos)
            font.bold: tarjeta.critica || tarjeta.datos.averia
            font.pixelSize: tarjeta.compacto ? 12 : 14

            color: tarjeta.critica
                   ? "#B71C1C"
                   : tarjeta.datos.averia
                     ? "#332300"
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
