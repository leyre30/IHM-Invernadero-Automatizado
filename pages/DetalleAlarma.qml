// DetalleAlarma.qml — causa, consecuencia y actuación (memoria 3.5).
// Práctica S7: Dialog modal.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import INVERNADERO

import "../components"

Dialog {
    id: detalle

    property bool compacto: true
    property bool reconocida: false
    property int invernadero: 1

    // INFORMACIÓN DE LA ALARMA
    property string incidencia: ""
    property string lugar: ""
    property string prioridad: ""
    property string desde: ""

    property string causa: ""
    property string consecuencia: ""
    property string actuacion: ""

    signal alarmaReconocida()
    signal irAEquipo()

    anchors.centerIn: parent

    width: Math.min(parent.width - 40, 800)
    padding: compacto ? 20 : 28

    modal: true
    dim: true
    closePolicy: Popup.NoAutoClose

    background: Rectangle {
        color: "#ffffff"
        border.color: "#c5cbd0"
        radius: 7
    }

    contentItem: ColumnLayout {
        spacing: detalle.compacto ? 10 : 16

        // TÍTULO
        Label {
            Layout.fillWidth: true

            text: detalle.incidencia

            font.pixelSize: detalle.compacto ? 24 : 29
            font.bold: true
            color: "#263238"

            wrapMode: Text.WordWrap
        }

        // LUGAR
        Label {
            Layout.fillWidth: true

            text: detalle.lugar.replace("\n", " · ")

            font.pixelSize: detalle.compacto ? 14 : 17
            color: "#59636a"

            wrapMode: Text.WordWrap
        }

        // PRIORIDAD
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 40

            radius: 5

            color: detalle.prioridad === "Crítica"
                   ? "#D32F2F"
                   : detalle.prioridad === "Alta"
                     ? "#FFB300"
                     : "#CFD8DC"

            border.color: detalle.prioridad === "Crítica"
                          ? "#B71C1C"
                          : detalle.prioridad === "Alta"
                            ? "#E69B00"
                            : "#90A4AE"

            Label {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12

                text: detalle.prioridad === "Sin datos"
                      ? "Sin datos"
                      : detalle.prioridad === "Crítica"
                        ? "Prioridad crítica"
                        : detalle.prioridad === "Alta"
                          ? "Prioridad alta"
                          : "Prioridad " + detalle.prioridad

                font.family: Estilo.fuente
                font.bold: true
                font.pixelSize: 15

                color: detalle.prioridad === "Crítica"
                       ? "#ffffff"
                       : detalle.prioridad === "Alta"
                         ? "#332300"
                         : "#626262"

                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
        }

        Label {
            text: "Desde: " + detalle.desde

            font.pixelSize: detalle.compacto ? 14 : 16
            color: "#263238"
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#c5cbd0"
        }

        // INFORMACIÓN PARA EL DIAGNÓSTICO
        Repeater {
            model: [
                {
                    titulo: "Causa",
                    descripcion: detalle.causa
                },
                {
                    titulo: "Consecuencias",
                    descripcion: detalle.consecuencia
                },
                {
                    titulo: "Actuación recomendada",
                    descripcion: detalle.actuacion
                }
            ]

            delegate: ColumnLayout {
                required property var modelData

                Layout.fillWidth: true
                spacing: 4

                Label {
                    text: modelData.titulo

                    font.bold: true
                    font.pixelSize: detalle.compacto ? 14 : 16
                    color: "#263238"
                }

                Label {
                    Layout.fillWidth: true

                    text: modelData.descripcion

                    font.pixelSize: detalle.compacto ? 13 : 15
                    color: "#59636a"

                    wrapMode: Text.WordWrap
                }
            }
        }

        // ESTADO DEL RECONOCIMIENTO
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: mensaje.implicitHeight + 20

            color: "#e9ecef"
            radius: 5

            Label {
                id: mensaje

                anchors.fill: parent
                anchors.margins: 10

                text: detalle.reconocida
                      ? "✓ Alarma reconocida. La incidencia sigue activa."
                      : "Reconocer la alarma no soluciona la incidencia."

                font.pixelSize: detalle.compacto ? 12 : 14
                color: "#59636a"

                wrapMode: Text.WordWrap
                verticalAlignment: Text.AlignVCenter
            }
        }

        // BOTONES: tres columnas iguales, texto corto y sin solaparse
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Button {
                id: botonEquipo
                Layout.fillWidth: true
                Layout.preferredHeight: detalle.compacto ? 48 : 54
                text: "Ver equipo"
                onClicked: {
                    detalle.irAEquipo()
                    detalle.close()
                }

                background: Rectangle {
                    color: botonEquipo.down ? "#d5dce0"
                         : botonEquipo.hovered ? "#f2f4f5" : "#ffffff"
                    border.color: botonEquipo.activeFocus ? "#607d8b" : "#c5cbd0"
                    border.width: botonEquipo.activeFocus ? 2 : 1
                    radius: 5
                }
                contentItem: Text {
                    text: botonEquipo.text
                    color: "#263238"
                    font.family: Estilo.fuente
                    font.pixelSize: 14
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }

            Button {
                id: botonVolver
                Layout.fillWidth: true
                Layout.preferredHeight: detalle.compacto ? 48 : 54
                text: "Volver"
                onClicked: detalle.close()

                background: Rectangle {
                    color: botonVolver.down ? "#d5dce0"
                         : botonVolver.hovered ? "#f2f4f5" : "#ffffff"
                    border.color: botonVolver.activeFocus ? "#607d8b" : "#c5cbd0"
                    border.width: botonVolver.activeFocus ? 2 : 1
                    radius: 5
                }
                contentItem: Text {
                    text: botonVolver.text
                    color: "#263238"
                    font.family: Estilo.fuente
                    font.pixelSize: 14
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Button {
                id: botonReconocer
                Layout.fillWidth: true
                Layout.preferredHeight: detalle.compacto ? 48 : 54
                text: detalle.reconocida ? "Reconocida" : "Reconocer"
                enabled: !detalle.reconocida
                onClicked: {
                    detalle.reconocida = true
                    detalle.alarmaReconocida()
                    detalle.close()
                }

                background: Rectangle {
                    color: !botonReconocer.enabled ? "#e2e5e7"
                         : botonReconocer.down ? "#263238"
                         : botonReconocer.hovered ? "#465a64" : "#34454d"
                    border.color: botonReconocer.activeFocus ? "#90a4ae" : "#c5cbd0"
                    border.width: botonReconocer.activeFocus ? 2 : 1
                    radius: 5
                }
                contentItem: Text {
                    text: botonReconocer.text
                    color: botonReconocer.enabled ? "#ffffff" : "#68747b"
                    font.family: Estilo.fuente
                    font.pixelSize: 14
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }
        }
    }
}
