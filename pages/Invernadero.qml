
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../components"

Item {
    id: pagina

    property int invernaderoSeleccionado: 1

    // Adaptación a ambas resoluciones
    property bool compacto: width < 1000 || height < 650
    property int margen: compacto ? 16 : 24

    // Señales de navegación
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
                color: "#252b28"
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
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.preferredWidth: 1

                        Layout.preferredHeight:
                            pagina.compacto ? 78 : 105

                        color: "white"
                        border.color: "#c8d1cb"
                        radius: 7

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins:
                                pagina.compacto ? 10 : 14

                            spacing: pagina.compacto ? 4 : 8

                            Label {
                                Layout.fillWidth: true

                                text: modelData.nombre
                                font.pixelSize:
                                    pagina.compacto ? 12 : 14

                                font.bold: true
                                color: "#68746c"
                                wrapMode: Text.WordWrap
                            }

                            Label {
                                Layout.fillWidth: true

                                text: modelData.valor

                                font.pixelSize:
                                    pagina.compacto
                                    ? (modelData.nombre ===
                                       "Humedad del suelo" ? 16 : 21)
                                    : (modelData.nombre ===
                                       "Humedad del suelo" ? 21 : 25)

                                font.bold: true
                                color: "#252b28"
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

                color: "white"
                border.color: "#c8d1cb"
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
                        color: "#252b28"
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Repeater {
                            model: pagina.datosActuales.actuadores

                            delegate: ColumnLayout {
                                required property var modelData

                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredWidth: 1

                                spacing: 5

                                Label {
                                    Layout.fillWidth: true

                                    text: modelData.nombre

                                    font.pixelSize:
                                        pagina.compacto ? 12 : 14

                                    font.bold: true
                                    color: "#252b28"
                                    wrapMode: Text.WordWrap
                                }

                                Label {
                                    Layout.fillWidth: true

                                    text: modelData.estado

                                    font.pixelSize:
                                        pagina.compacto ? 13 : 16

                                    font.bold:
                                        modelData.estado === "Averiada"

                                    color: modelData.estado === "Averiada"
                                           ? "#a66b12" : "#252b28"

                                    wrapMode: Text.WordWrap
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

                Button {
                    text: "Riego y clima"

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.preferredHeight:
                        pagina.compacto ? 44 : 50

                    onClicked: pagina.abrirRiegoClima()

                    background: Rectangle {
                        color: "#315c4d"
                        radius: 5
                    }

                    contentItem: Text {
                        text: "Riego y clima"
                        color: "white"
                        font.bold: true
                        font.pixelSize: 14

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Button {
                    text: "Actuadores"

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.preferredHeight:
                        pagina.compacto ? 44 : 50

                    onClicked: pagina.abrirActuadores()

                    background: Rectangle {
                        color: "white"
                        border.color: "#c8d1cb"
                        radius: 5
                    }

                    contentItem: Text {
                        text: "Actuadores"
                        color: "#252b28"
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
