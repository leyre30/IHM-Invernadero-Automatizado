
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: pagina

    property bool compacto: width < 1000 || height < 650
    property int margen: compacto ? 16 : 24

    // VENTANA DE DETALLE CONECTADA
    DetalleAlarma {
        id: detalleAlarma
        compacto: pagina.compacto
    }

    // CELDA REUTILIZABLE DE LA TABLA
    component Celda: Rectangle {
        property string texto: ""
        property bool cabecera: false

        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumWidth: 0

        color: cabecera ? "#edf2ee" : "white"
        border.color: "#bfc7c1"
        radius: 4

        Label {
            anchors.fill: parent
            anchors.margins: 8

            text: parent.texto
            color: "#252b28"
            font.pixelSize: pagina.compacto ? 13 : 16

            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.WordWrap
        }
    }

    // ETIQUETA DE PRIORIDAD
    component Prioridad: Rectangle {
        property string texto: ""
        property color colorTexto: "#252b28"

        radius: 4
        border.color: "#bfc7c1"

        Label {
            anchors.centerIn: parent

            text: parent.texto
            color: parent.colorTexto
            font.pixelSize: pagina.compacto ? 13 : 16
        }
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
            spacing: pagina.compacto ? 12 : 18

            // TÍTULO
            Label {
                text: "Alarmas activas"
                font.pixelSize: pagina.compacto ? 24 : 29
                font.bold: true
                color: "#252b28"
            }

            Label {
                text: "Ordenadas por prioridad"
                font.pixelSize: pagina.compacto ? 14 : 16
                color: "#252b28"
            }

            // TABLA DE ALARMAS
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                // CABECERA
                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    spacing: 0

                    Celda {
                        texto: "Prioridad"
                        cabecera: true
                        Layout.preferredWidth: 15
                    }

                    Celda {
                        texto: "Incidencia"
                        cabecera: true
                        Layout.preferredWidth: 23
                    }

                    Celda {
                        texto: "Lugar"
                        cabecera: true
                        Layout.preferredWidth: 24
                    }

                    Celda {
                        texto: "Desde"
                        cabecera: true
                        Layout.preferredWidth: 18
                    }

                    Celda {
                        cabecera: true
                        Layout.preferredWidth: 20
                    }
                }

                // ALARMA ACTIVA
                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: pagina.compacto ? 78 : 95
                    spacing: 0

                    Celda {
                        Layout.preferredWidth: 15

                        Prioridad {
                            anchors.centerIn: parent

                            width: parent.width - 16
                            height: 36

                            texto: "⚠ Alta"
                            color: "#fff1d5"
                            colorTexto: "#805b00"
                        }
                    }

                    Celda {
                        texto: "Bomba averiada"
                        Layout.preferredWidth: 23
                    }

                    Celda {
                        texto: "Invernadero 3\nBomba 1"
                        Layout.preferredWidth: 24
                    }

                    Celda {
                        texto: "5/12 · 08:15"
                        Layout.preferredWidth: 18
                    }

                    Celda {
                        Layout.preferredWidth: 20

                        Button {
                            id: botonDetalle

                            anchors.centerIn: parent

                            width: parent.width - 16
                            height: 44

                            text: "Ver detalle"

                            // ABRIR VENTANA EMERGENTE
                            onClicked: detalleAlarma.open()

                            background: Rectangle {
                                color: botonDetalle.down
                                       ? "#edf2ee" : "white"

                                border.color: "#bfc7c1"
                                radius: 4
                            }

                            contentItem: Text {
                                text: botonDetalle.text
                                color: "#252b28"

                                font.pixelSize:
                                    pagina.compacto ? 13 : 16

                                horizontalAlignment:
                                    Text.AlignHCenter

                                verticalAlignment:
                                    Text.AlignVCenter
                            }
                        }
                    }
                }
            }

            Item {
                Layout.preferredHeight: 4
            }

            Label {
                text: "No hay más alarmas activas"
                font.pixelSize: pagina.compacto ? 14 : 16
                color: "#252b28"
            }

            Item {
                Layout.preferredHeight: 4
            }

            // LEYENDA DE COLORES
            RowLayout {
                Layout.fillWidth: true
                spacing: pagina.compacto ? 10 : 14

                Prioridad {
                    Layout.preferredWidth: pagina.compacto ? 130 : 160
                    Layout.preferredHeight: 44

                    texto: "✓ Normal"
                    color: "#e1f0e3"
                    colorTexto: "#315c4d"
                }

                Prioridad {
                    Layout.preferredWidth: pagina.compacto ? 130 : 160
                    Layout.preferredHeight: 44

                    texto: "⚠ Alerta"
                    color: "#fff1d5"
                    colorTexto: "#805b00"
                }

                Prioridad {
                    Layout.preferredWidth: pagina.compacto ? 130 : 160
                    Layout.preferredHeight: 44

                    texto: "● Crítica"
                    color: "#fbe1e1"
                    colorTexto: "#a52525"
                }

                Prioridad {
                    Layout.preferredWidth: pagina.compacto ? 130 : 160
                    Layout.preferredHeight: 44

                    texto: "? Sin datos"
                    color: "#e9ecea"
                    colorTexto: "#68746c"
                }

                Item {
                    Layout.fillWidth: true
                }
            }
        }
    }
}
