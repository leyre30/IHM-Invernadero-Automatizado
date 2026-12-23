// RiegoyClima.qml — consulta de riego y clima (RF-12, solo lectura).
// Los valores se MUESTRAN aquí. La programación se hace en Ajustes.
// Práctica S2 (selector) y S7 (navegación a otra vista).
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import INVERNADERO

import "../components"

Item {
    id: pagina

    property int invernaderoSeleccionado: 1
    property int pestana: 0
    property int sectorSeleccionado: 0
    property int variableSeleccionada: 0

    property bool compacto: width < 1000 || height < 650
    property int margen: compacto ? 16 : 24
    property int alturaCampo: compacto ? 48 : 50

    signal cambiarInvernadero(int numero)
    signal irAAjustes()

    property var invernaderos: []

    property var datosActuales:
        invernaderos[invernaderoSeleccionado - 1]

    property string humedadSuelo:
        sectorSeleccionado === 0
        ? datosActuales.suelo1 : datosActuales.suelo2

    property string modoRiego:
        datosActuales && datosActuales.listaEquipos
        ? datosActuales.listaEquipos[1 + sectorSeleccionado].modo
        : "—"

    property var programacionActual:
        supervisor.programaciones[invernaderoSeleccionado - 1]
                                 [sectorSeleccionado]

    property var variable:
        supervisor.variablesClima[variableSeleccionada]

    property string unidadConsigna: variable.unidad

    property real consignaActual:
        supervisor.consignas[invernaderoSeleccionado - 1]
                            [variableSeleccionada]

    property var equipoConsigna:
        datosActuales && datosActuales.listaEquipos
        ? datosActuales.listaEquipos[variable.equipo]
        : ({ nombre: "—" })

    function textoNumero(numero) {
        return String(numero).replace(".", ",")
    }

    component Etiqueta: Label {
        Layout.fillWidth: true
        font.family: Estilo.fuente
        font.pixelSize: pagina.compacto ? 13 : 16
        font.bold: true
        color: Estilo.texto
        wrapMode: Text.WordWrap
    }

    component Ayuda: Label {
        Layout.fillWidth: true
        font.family: Estilo.fuente
        font.pixelSize: pagina.compacto ? 12 : 14
        color: Estilo.textoSec
        wrapMode: Text.WordWrap
    }

    component Grupo: ColumnLayout {
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.minimumWidth: 0
        spacing: 6
    }

    // Valor de consulta: no es un campo editable
    component Lectura: Rectangle {
        id: lectura
        property string valor: ""
        Layout.fillWidth: true
        Layout.preferredHeight: pagina.alturaCampo
        color: Estilo.fondo
        border.color: Estilo.borde
        radius: Estilo.radioSuave

        Label {
            anchors.fill: parent
            anchors.margins: 8
            text: lectura.valor
            color: Estilo.texto
            font.family: Estilo.fuente
            font.bold: true
            font.pixelSize: pagina.compacto ? 15 : 18
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }

    component Desplegable: ComboBox {
        id: desplegable
        Layout.fillWidth: true
        Layout.preferredHeight: pagina.alturaCampo
        font.family: Estilo.fuente
        font.pixelSize: pagina.compacto ? 13 : 15

        background: Rectangle {
            color: Estilo.superficie
            radius: Estilo.radioSuave
            border.color: desplegable.activeFocus ? "#607d8b" : Estilo.borde
            border.width: desplegable.activeFocus ? 2 : 1
        }

        contentItem: Text {
            text: desplegable.displayText
            color: Estilo.texto
            font.family: Estilo.fuente
            font.bold: true
            font.pixelSize: pagina.compacto ? 13 : 15
            leftPadding: 8
            rightPadding: 24
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Estilo.fondo
    }

    ScrollView {
        id: scroll
        anchors.fill: parent
        anchors.margins: pagina.margen
        clip: true
        contentWidth: availableWidth
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        ColumnLayout {
            width: scroll.availableWidth
            spacing: pagina.compacto ? 10 : 16

            Label {
                text: "Riego y clima · Invernadero " +
                      pagina.invernaderoSeleccionado
                font.family: Estilo.fuente
                font.pixelSize: pagina.compacto ? 22 : 28
                font.bold: true
                color: Estilo.texto
            }

            SelectorInvernadero {
                seleccionado: pagina.invernaderoSeleccionado
                compacto: pagina.compacto
                onInvernaderoCambiado: function(numero) {
                    pagina.cambiarInvernadero(numero)
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: avisoConsulta.implicitHeight + 20
                color: Estilo.superficie
                border.color: Estilo.borde
                radius: Estilo.radioSuave

                RowLayout {
                    id: avisoConsulta
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 10

                    Label {
                        Layout.fillWidth: true
                        text: "Consulta de valores. El riego y las consignas se programan en Ajustes."
                        font.family: Estilo.fuente
                        font.pixelSize: Estilo.fuenteCuerpo
                        color: Estilo.texto
                        wrapMode: Text.WordWrap
                    }

                    BotonApp {
                        text: "Ir a Ajustes"
                        Layout.preferredWidth: pagina.compacto ? 130 : 150
                        onClicked: pagina.irAAjustes()
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: ["Riego", "Clima"]
                    BotonApp {
                        required property string modelData
                        required property int index
                        text: modelData
                        principal: pagina.pestana === index
                        Layout.fillWidth: true
                        onClicked: pagina.pestana = index
                    }
                }
            }

            Label {
                Layout.fillWidth: true
                visible: !supervisor.conectado
                text: "? Sin conexión al simulador. Lecturas no disponibles."
                font.family: Estilo.fuente
                font.bold: true
                color: Estilo.sinDatosTexto
                wrapMode: Text.WordWrap
            }

            // —— RIEGO: solo consulta ——
            Rectangle {
                visible: pagina.pestana === 0
                Layout.fillWidth: true
                Layout.preferredHeight: contenidoRiego.implicitHeight +
                                        (pagina.compacto ? 24 : 36)
                color: Estilo.superficie
                border.color: Estilo.borde
                radius: Estilo.radio

                ColumnLayout {
                    id: contenidoRiego
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: pagina.compacto ? 12 : 18
                    spacing: pagina.compacto ? 10 : 16

                    GridLayout {
                        Layout.fillWidth: true
                        columns: pagina.compacto ? 1 : 3
                        columnSpacing: pagina.compacto ? 10 : 24
                        rowSpacing: 10

                        Grupo {
                            Etiqueta { text: "Sector de cultivo" }
                            Desplegable {
                                model: ["Sector 1", "Sector 2"]
                                currentIndex: pagina.sectorSeleccionado
                                onActivated: function(index) {
                                    pagina.sectorSeleccionado = index
                                }
                            }
                        }

                        Grupo {
                            Etiqueta { text: "Humedad suelo" }
                            Lectura {
                                valor: pagina.humedadSuelo || "? Sin datos"
                            }
                        }

                        Grupo {
                            Etiqueta { text: "Modo" }
                            Lectura { valor: pagina.modoRiego }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: Estilo.borde
                    }

                    Label {
                        text: "Programación de riego"
                        font.family: Estilo.fuente
                        font.pixelSize: pagina.compacto ? 18 : 22
                        font.bold: true
                        color: Estilo.texto
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: pagina.compacto ? 1 : 2
                        columnSpacing: pagina.compacto ? 10 : 24
                        rowSpacing: 10

                        Grupo {
                            Etiqueta { text: "Hora de inicio" }
                            Lectura {
                                valor: pagina.programacionActual
                                       ? pagina.programacionActual.hora : "—"
                            }
                        }

                        Grupo {
                            Etiqueta { text: "Duración" }
                            Lectura {
                                valor: pagina.programacionActual
                                       ? (pagina.programacionActual.duracion + " min")
                                       : "—"
                            }
                        }
                    }

                    Ayuda {
                        text: pagina.modoRiego === "Manual"
                              ? "La válvula está en modo manual: la programación no se aplicará hasta volver al automático."
                              : "Estos datos no se editan aquí. Cambia la hora o la duración en Ajustes."
                    }
                }
            }

            // —— CLIMA: solo consulta ——
            Rectangle {
                visible: pagina.pestana === 1
                Layout.fillWidth: true
                Layout.preferredHeight: contenidoClima.implicitHeight +
                                        (pagina.compacto ? 24 : 40)
                color: Estilo.superficie
                border.color: Estilo.borde
                radius: Estilo.radio

                ColumnLayout {
                    id: contenidoClima
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: pagina.compacto ? 12 : 20
                    spacing: pagina.compacto ? 12 : 18

                    GridLayout {
                        Layout.fillWidth: true
                        columns: pagina.compacto ? 1 : 2
                        columnSpacing: pagina.compacto ? 10 : 24
                        rowSpacing: 10

                        Grupo {
                            Etiqueta { text: "Variable climática" }
                            Desplegable {
                                model: supervisor.variablesClima.map(
                                    function(v) { return v.nombre }
                                )
                                currentIndex: pagina.variableSeleccionada
                                onActivated: function(index) {
                                    pagina.variableSeleccionada = index
                                }
                            }
                        }

                        Grupo {
                            Etiqueta { text: "Consigna actual" }
                            Lectura {
                                valor: pagina.textoNumero(pagina.consignaActual)
                                       + " " + pagina.unidadConsigna
                            }
                        }
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: pagina.compacto ? 1 : 2
                        columnSpacing: pagina.compacto ? 10 : 24
                        rowSpacing: 10

                        Grupo {
                            Etiqueta { text: "Valor medido" }
                            Lectura {
                                valor: pagina.variableSeleccionada === 0
                                       ? (pagina.datosActuales.temperaturaInterior || "? Sin datos")
                                       : pagina.variableSeleccionada === 1
                                         ? (pagina.datosActuales.humedadInterior || "? Sin datos")
                                         : (pagina.datosActuales.radiacion || "? Sin datos")
                            }
                        }

                        Grupo {
                            Etiqueta { text: "Equipo que la aplica" }
                            Lectura {
                                valor: pagina.equipoConsigna
                                       ? pagina.equipoConsigna.nombre : "—"
                            }
                        }
                    }

                    Ayuda {
                        text: "La consigna se modifica en Ajustes, no en esta pantalla de consulta."
                    }
                }
            }
        }
    }
}
