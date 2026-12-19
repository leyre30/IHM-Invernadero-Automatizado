import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../components"

Item {
    id: principal

    property var invernaderos: []

    property bool compacto: width < 1000 || height < 650
    property int margen: compacto ? 16 : 24

    // Invernaderos con incidencias
    property var incidencias: invernaderos.filter(function(inv) {
        return inv.averia || inv.critica || inv.sinDatos
    })

    // Seleccionar la incidencia de mayor prioridad
    property var incidenciaPrioritaria: {
        var critica = incidencias.find(function(inv) {
            return inv.critica
        })

        if (critica)
            return critica

        var alta = incidencias.find(function(inv) {
            return inv.averia
        })

        return alta || incidencias[0] || null
    }

    property bool hayAlarmas: incidencias.length > 0

    signal verInvernadero(int numero)
    signal consultarAlarma()

    // FONDO GENERAL
    Rectangle {
        anchors.fill: parent
        color: "#f4f5f6"
    }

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
                color: "#263238"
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

            // AVISO GENERAL
            RowLayout {
                Layout.fillWidth: true
                spacing: principal.compacto ? 10 : 14

                Rectangle {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0

                    Layout.preferredHeight:
                        principal.compacto ? 48 : 55

                    radius: 6

                    color: !principal.hayAlarmas
                           ? "#e5f1e8"
                           : principal.incidenciaPrioritaria.critica
                             ? "#fce4e4"
                             : principal.incidenciaPrioritaria.averia
                               ? "#fff1d5"
                               : "#eeeeee"

                    border.color: !principal.hayAlarmas
                                  ? "#8bb49a"
                                  : principal.incidenciaPrioritaria.critica
                                    ? "#c62828"
                                    : principal.incidenciaPrioritaria.averia
                                      ? "#d5a84d"
                                      : "#b0b0b0"

                    Label {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10

                        text: {
                            if (!principal.hayAlarmas)
                                return "✓ Sin incidencias detectadas"

                            var inv = principal.incidenciaPrioritaria

                            var prioridad = inv.critica
                                            ? "⚠ Alarma crítica"
                                            : inv.averia
                                              ? "⚠ Alarma alta"
                                              : "? Sin datos"

                            var descripcion = inv.sinDatos && !inv.averia
                                              && !inv.critica
                                              ? "Sensor sin datos"
                                              : inv.equipos

                            return prioridad + " · "
                                   + descripcion
                                   + " · Invernadero "
                                   + inv.numero
                        }

                        color: !principal.hayAlarmas
                               ? "#305b49"
                               : principal.incidenciaPrioritaria.critica
                                 ? "#a52222"
                                 : principal.incidenciaPrioritaria.averia
                                   ? "#805a16"
                                   : "#626262"

                        font.bold: true
                        font.pixelSize:
                            principal.compacto ? 12 : 14

                        verticalAlignment: Text.AlignVCenter
                        wrapMode: Text.WordWrap
                    }
                }

                // BOTÓN CONSULTAR ALARMA
                Button {
                    id: botonAlarma

                    text: "Consultar alarma"

                    enabled: principal.hayAlarmas

                    Layout.preferredWidth:
                        principal.compacto ? 155 : 205

                    Layout.preferredHeight:
                        principal.compacto ? 48 : 55

                    onClicked: principal.consultarAlarma()

                    background: Rectangle {
                        radius: 5

                        color: !botonAlarma.enabled
                               ? "#e2e5e7"
                               : botonAlarma.down
                                 ? "#263238"
                                 : botonAlarma.hovered
                                   ? "#465a64"
                                   : "#34454d"

                        border.color: botonAlarma.activeFocus
                                      ? "#90a4ae"
                                      : "#c5cbd0"

                        border.width:
                            botonAlarma.activeFocus ? 2 : 1
                    }

                    contentItem: Text {
                        text: botonAlarma.text

                        color: botonAlarma.enabled
                               ? "#ffffff"
                               : "#68747b"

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