import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../components"

Item {
    id: pagina

    property int invernaderoSeleccionado: 1

    property bool compacto: width < 1000 || height < 650
    property int margen: compacto ? 16 : 24

    signal cambiarInvernadero(int numero)
    signal abrirRiegoClima()
    signal abrirActuadores()

    // DATOS DE DEMOSTRACIÓN
    property var datosInvernaderos: [
        {
            nombre: "Tomate",
            temperaturaInterior: "24 °C",
            temperaturaExterior: "18 °C",
            humedadInterior: "65 %",
            humedadExterior: "52 %",
            radiacion: "420 W/m²",
            suelo: "S1: 46 % · S2: 39 %",
            actuadores: [
                { nombre: "Bomba", estado: "Activa" },
                { nombre: "Válvulas", estado: "Abiertas" },
                { nombre: "Ventanas", estado: "25 %" },
                { nombre: "Calefacción", estado: "Inactiva" },
                { nombre: "Mallas", estado: "50 %" }
            ]
        },
        {
            nombre: "Pimiento",
            temperaturaInterior: "26 °C",
            temperaturaExterior: "19 °C",
            humedadInterior: "61 %",
            humedadExterior: "54 %",
            radiacion: "410 W/m²",
            suelo: "S1: 38 % · S2: 28 %",
            actuadores: [
                { nombre: "Bomba", estado: "Activa" },
                { nombre: "Válvulas", estado: "Abiertas" },
                { nombre: "Ventanas", estado: "30 %" },
                { nombre: "Calefacción", estado: "Inactiva" },
                { nombre: "Mallas", estado: "50 %" }
            ]
        },
        {
            nombre: "Tomate",
            temperaturaInterior: "23 °C",
            temperaturaExterior: "18 °C",
            humedadInterior: "58 %",
            humedadExterior: "50 %",
            radiacion: "430 W/m²",
            suelo: "S1: 38 % · S2: 28 %",
            actuadores: [
                { nombre: "Bomba", estado: "Averiada" },
                { nombre: "Válvulas", estado: "Abiertas" },
                { nombre: "Ventanas", estado: "30 %" },
                { nombre: "Calefacción", estado: "Inactiva" },
                { nombre: "Mallas", estado: "50 %" }
            ]
        }
    ]

    property var datosActuales:
        datosInvernaderos[invernaderoSeleccionado - 1]

    // Comprobar disponibilidad de una lectura
    function datoDisponible(valor) {
        return valor !== undefined
                && valor !== null
                && valor !== ""
                && valor !== "Sin datos"
    }

    // FONDO GENERAL
    Rectangle {
        anchors.fill: parent
        color: "#f4f5f6"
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

            // TÍTULO
            Label {
                text: "Invernadero " +
                      pagina.invernaderoSeleccionado +
                      " · " + pagina.datosActuales.nombre

                font.pixelSize: pagina.compacto ? 24 : 29
                font.bold: true
                color: "#263238"
            }

            // SELECTOR DE INVERNADERO
            SelectorInvernadero {
                seleccionado: pagina.invernaderoSeleccionado
                compacto: pagina.compacto

                onInvernaderoCambiado: function(numero) {
                    pagina.cambiarInvernadero(numero)
                }
            }

            // VARIABLES AMBIENTALES
            GridLayout {
                Layout.fillWidth: true

                columns: 3
                columnSpacing: pagina.compacto ? 10 : 14
                rowSpacing: pagina.compacto ? 10 : 12

                Repeater {
                    model: [
                        {
                            nombre: "Temperatura interior",
                            valor: pagina.datosActuales.temperaturaInterior
                        },
                        {
                            nombre: "Temperatura exterior",
                            valor: pagina.datosActuales.temperaturaExterior
                        },
                        {
                            nombre: "Humedad interior",
                            valor: pagina.datosActuales.humedadInterior
                        },
                        {
                            nombre: "Humedad exterior",
                            valor: pagina.datosActuales.humedadExterior
                        },
                        {
                            nombre: "Radiación solar",
                            valor: pagina.datosActuales.radiacion
                        },
                        {
                            nombre: "Humedad del suelo",
                            valor: pagina.datosActuales.suelo
                        }
                    ]

                    delegate: Rectangle {
                        id: variable

                        required property var modelData

                        property bool disponible:
                            pagina.datoDisponible(modelData.valor)

                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.preferredWidth: 1

                        Layout.preferredHeight:
                            pagina.compacto ? 78 : 105

                        color: variable.disponible
                               ? "#ffffff" : "#eeeeee"

                        border.color: variable.disponible
                                      ? "#c5cbd0" : "#b0b0b0"

                        radius: 7

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins:
                                pagina.compacto ? 10 : 14

                            spacing: pagina.compacto ? 4 : 8

                            Label {
                                Layout.fillWidth: true

                                text: variable.modelData.nombre

                                font.pixelSize:
                                    pagina.compacto ? 12 : 14

                                font.bold: true
                                color: "#59636a"
                                wrapMode: Text.WordWrap
                            }

                            Label {
                                Layout.fillWidth: true

                                text: variable.disponible
                                      ? variable.modelData.valor
                                      : "? Sin datos"

                                font.pixelSize:
                                    !variable.disponible
                                    ? (pagina.compacto ? 15 : 19)
                                    : pagina.compacto
                                      ? (variable.modelData.nombre ===
                                         "Humedad del suelo" ? 16 : 21)
                                      : (variable.modelData.nombre ===
                                         "Humedad del suelo" ? 21 : 25)

                                font.bold: true

                                color: variable.disponible
                                       ? "#263238" : "#626262"

                                wrapMode: Text.WordWrap
                            }
                        }
                    }
                }
            }

            // ESTADO DE LOS ACTUADORES
            Rectangle {
                Layout.fillWidth: true

                Layout.preferredHeight:
                    pagina.compacto ? 115 : 155

                color: "#ffffff"
                border.color: "#c5cbd0"
                radius: 7

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins:
                        pagina.compacto ? 10 : 14

                    spacing: pagina.compacto ? 8 : 16

                    Label {
                        text: "Estado de actuadores"

                        font.pixelSize:
                            pagina.compacto ? 17 : 20

                        font.bold: true
                        color: "#263238"
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Repeater {
                            model: pagina.datosActuales.actuadores

                            delegate: ColumnLayout {
                                id: equipo

                                required property var modelData

                                property bool averiado:
                                    modelData.estado === "Averiada"
                                    || modelData.estado === "Averiado"

                                property bool sinDatos:
                                    !pagina.datoDisponible(modelData.estado)

                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredWidth: 1

                                spacing: 5

                                Label {
                                    Layout.fillWidth: true

                                    text: equipo.modelData.nombre

                                    font.pixelSize:
                                        pagina.compacto ? 12 : 14

                                    font.bold: true
                                    color: "#263238"
                                    wrapMode: Text.WordWrap
                                }

                                Rectangle {
                                    Layout.fillWidth: true

                                    Layout.preferredHeight:
                                        pagina.compacto ? 34 : 40

                                    radius: 4

                                    color: equipo.averiado
                                           ? "#fff1d5"
                                           : equipo.sinDatos
                                             ? "#eeeeee"
                                             : "#f4f5f6"

                                    border.color: equipo.averiado
                                                  ? "#d5a84d"
                                                  : "#dce0e3"

                                    Label {
                                        anchors.fill: parent
                                        anchors.margins: 4

                                        text: equipo.averiado
                                              ? "⚠ " + equipo.modelData.estado
                                              : equipo.sinDatos
                                                ? "? Sin datos"
                                                : equipo.modelData.estado

                                        font.pixelSize:
                                            pagina.compacto ? 12 : 15

                                        font.bold: equipo.averiado

                                        color: equipo.averiado
                                               ? "#805a16"
                                               : equipo.sinDatos
                                                 ? "#626262"
                                                 : "#263238"

                                        horizontalAlignment:
                                            Text.AlignHCenter

                                        verticalAlignment:
                                            Text.AlignVCenter

                                        wrapMode: Text.WordWrap
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ACCESOS DIRECTOS
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Repeater {
                    model: ["Riego y clima", "Actuadores"]

                    delegate: Button {
                        id: botonAcceso

                        required property int index
                        required property string modelData

                        text: modelData

                        Layout.fillWidth: true
                        Layout.preferredWidth: 1

                        Layout.preferredHeight:
                            pagina.compacto ? 48 : 50

                        onClicked: {
                            if (index === 0)
                                pagina.abrirRiegoClima()
                            else
                                pagina.abrirActuadores()
                        }

                        background: Rectangle {
                            radius: 5

                            color: botonAcceso.down
                                   ? "#263238"
                                   : botonAcceso.hovered
                                     ? "#465a64"
                                     : "#34454d"

                            border.color: botonAcceso.activeFocus
                                          ? "#90a4ae"
                                          : "#34454d"

                            border.width:
                                botonAcceso.activeFocus ? 2 : 1
                        }

                        contentItem: Text {
                            text: botonAcceso.text
                            color: "#ffffff"
                            font.bold: true
                            font.pixelSize: 14

                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }
    }
}