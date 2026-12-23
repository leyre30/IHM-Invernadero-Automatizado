import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Ventana aparte para provocar los fallos durante las pruebas.
// No forma parte de la interfaz del usuario final.
// Práctica S1: Window secundaria. Práctica S7: Shortcut F2 en Main.qml.

Window {
    id: panel

    width: 420
    minimumWidth: 420
    height: 560

    title: "Simulador · provocar fallos"
    color: "#f4f5f6"

    property int invernadero: 1

    // Se vuelve a leer el estado al cambiar un fallo
    property int cambios: 0

    property var fallos: [
        { nombre: "Helada", ayuda: "Tarda unos 30 segundos" },
        { nombre: "Bomba averiada", ayuda: "Inmediato" },
        { nombre: "Sensor sin datos", ayuda: "Temperatura interior" },
        { nombre: "Corte de agua", ayuda: "Inmediato" }
    ]

    Connections {
        target: simulador

        function onFallosChanged() {
            panel.cambios++
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        Label {
            Layout.fillWidth: true

            text: "Provocar fallos"
            font.pixelSize: 20
            font.bold: true
            color: "#263238"
        }

        SelectorInvernadero {
            seleccionado: panel.invernadero
            compacto: true
            spacing: 6

            onInvernaderoCambiado: function(numero) {
                panel.invernadero = numero
            }
        }

        Repeater {
            model: panel.fallos

            delegate: Rectangle {
                id: fila

                required property int index
                required property var modelData

                property bool activo: {
                    panel.cambios
                    return simulador.falloActivo(
                        panel.invernadero, fila.index
                    )
                }

                Layout.fillWidth: true
                Layout.preferredHeight: 62

                color: fila.activo ? "#fff1d5" : "#ffffff"
                border.color: fila.activo ? "#d5a84d" : "#c5cbd0"
                radius: 5

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Label {
                            Layout.fillWidth: true

                            text: fila.modelData.nombre
                            font.pixelSize: 14
                            font.bold: true
                            color: "#263238"
                        }

                        Label {
                            Layout.fillWidth: true

                            text: fila.activo
                                  ? "Fallo provocado"
                                  : fila.modelData.ayuda

                            font.pixelSize: 12
                            color: "#59636a"
                        }
                    }

                    Switch {
                        checked: fila.activo

                        onToggled: {
                            simulador.provocarFallo(
                                panel.invernadero,
                                fila.index,
                                checked
                            )

                            // Mantener el enlace con el estado real
                            checked = Qt.binding(function() {
                                return fila.activo
                            })
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#c5cbd0"
        }

        RowLayout {
            Layout.fillWidth: true

            Label {
                Layout.fillWidth: true

                text: "Simulador conectado"
                font.pixelSize: 14
                font.bold: true
                color: "#263238"
            }

            Switch {
                checked: simulador.activo
                onToggled: simulador.activo = checked
            }
        }

        Label {
            Layout.fillWidth: true

            text: "Ventana solo para pruebas. Si se cierra, " +
                  "se vuelve a abrir con F2."

            font.pixelSize: 12
            color: "#59636a"
            wrapMode: Text.WordWrap
        }

        Item {
            Layout.fillHeight: true
        }
    }
}
