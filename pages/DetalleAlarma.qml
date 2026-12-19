import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: detalle

    property bool compacto: true
    property bool reconocida: false

    // INFORMACIÓN DE LA ALARMA
    property string incidencia: "Bomba averiada"
    property string lugar: "Invernadero 3\nBomba 1"
    property string prioridad: "Alta"
    property string desde: "5/12 · 08:15"

    property string causa: "Causa técnica pendiente de diagnóstico."
    property string consecuencia: "El suministro de riego puede verse interrumpido."
    property string actuacion: "Avisar al técnico de mantenimiento y comprobar el estado del equipo."

    signal alarmaReconocida()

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
                   ? "#fce4e4"
                   : detalle.prioridad === "Alta"
                     ? "#fff1d5"
                     : "#eeeeee"

            border.color: detalle.prioridad === "Crítica"
                          ? "#c62828"
                          : detalle.prioridad === "Alta"
                            ? "#d5a84d"
                            : "#b0b0b0"

            Label {
                anchors.fill: parent
                anchors.leftMargin: 12

                text: detalle.prioridad === "Sin datos"
                      ? "? Sin datos"
                      : "⚠ Prioridad " + detalle.prioridad.toLowerCase()

                font.bold: true
                font.pixelSize: 15

                color: detalle.prioridad === "Crítica"
                       ? "#a52222"
                       : detalle.prioridad === "Alta"
                         ? "#805a16"
                         : "#626262"

                verticalAlignment: Text.AlignVCenter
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

        // BOTONES
        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            Button {
                id: botonVolver

                text: "Volver"

                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.preferredHeight: detalle.compacto ? 48 : 54

                onClicked: detalle.close()

                background: Rectangle {
                    color: botonVolver.down
                           ? "#d5dce0"
                           : botonVolver.hovered
                             ? "#f2f4f5"
                             : "#ffffff"

                    border.color: botonVolver.activeFocus
                                  ? "#607d8b" : "#c5cbd0"

                    border.width: botonVolver.activeFocus ? 2 : 1
                    radius: 5
                }

                contentItem: Text {
                    text: botonVolver.text
                    color: "#263238"
                    font.pixelSize: 15
                    font.bold: true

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
                Layout.preferredHeight: detalle.compacto ? 48 : 54

                onClicked: {
                    detalle.reconocida = true
                    detalle.alarmaReconocida()
                    detalle.close()
                }

                background: Rectangle {
                    color: !botonReconocer.enabled
                           ? "#e2e5e7"
                           : botonReconocer.down
                             ? "#263238"
                             : botonReconocer.hovered
                               ? "#465a64"
                               : "#34454d"

                    border.color: botonReconocer.activeFocus
                                  ? "#90a4ae" : "#c5cbd0"

                    border.width: botonReconocer.activeFocus ? 2 : 1
                    radius: 5
                }

                contentItem: Text {
                    text: botonReconocer.text

                    color: botonReconocer.enabled
                           ? "#ffffff" : "#68747b"

                    font.pixelSize: 15
                    font.bold: true

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}