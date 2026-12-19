import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: pagina

    property bool compacto: width < 1000 || height < 650
    property int margen: compacto ? 16 : 24

    // ALARMAS DE DEMOSTRACIÓN

    property var alarmas: [
        {
            prioridad: "Alta",
            incidencia: "Bomba averiada",
            lugar: "Invernadero 3\nBomba 1",
            desde: "5/12 · 08:15",
            reconocida: false
        }
    ]

    property int alarmaSeleccionada: 0

    // ORDENACIÓN POR PRIORIDAD

    function nivelPrioridad(prioridad) {
        if (prioridad === "Crítica")
            return 3

        if (prioridad === "Alta")
            return 2

        return 1
    }

    property var alarmasOrdenadas: alarmas.slice().sort(
        function(a, b) {
            return nivelPrioridad(b.prioridad)
                   - nivelPrioridad(a.prioridad)
        }
    )

    // RECONOCER ALARMA SIN ELIMINARLA

    function reconocerAlarma() {
        var copia = JSON.parse(JSON.stringify(alarmas))

        if (alarmaSeleccionada >= 0 &&
                alarmaSeleccionada < copia.length) {

            copia[alarmaSeleccionada].reconocida = true
            alarmas = copia
        }
    }

    // VENTANA DE DETALLE

    DetalleAlarma {
        id: detalleAlarma

        compacto: pagina.compacto

        onAlarmaReconocida: pagina.reconocerAlarma()
    }

    // CELDA REUTILIZABLE

    component Celda: Rectangle {
        id: celda

        property string texto: ""
        property bool cabecera: false

        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumWidth: 0

        color: cabecera ? "#e9ecef" : "#ffffff"
        border.color: "#c5cbd0"
        radius: 4

        Label {
            anchors.fill: parent
            anchors.margins: 8

            text: celda.texto

            color: "#263238"
            font.bold: celda.cabecera
            font.pixelSize: pagina.compacto ? 13 : 16

            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.WordWrap
        }
    }

    // ETIQUETA DE PRIORIDAD

    component Prioridad: Rectangle {
        id: etiquetaPrioridad

        property string texto: ""
        property color colorTexto: "#263238"

        radius: 4
        border.color: "#c5cbd0"

        Label {
            anchors.fill: parent
            anchors.margins: 4

            text: etiquetaPrioridad.texto
            color: etiquetaPrioridad.colorTexto

            font.bold: true
            font.pixelSize: pagina.compacto ? 13 : 16

            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.WordWrap
        }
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
            spacing: pagina.compacto ? 12 : 18

            // TÍTULO

            Label {
                text: "Alarmas activas"

                font.pixelSize: pagina.compacto ? 24 : 29
                font.bold: true
                color: "#263238"
            }

            Label {
                text: "Ordenadas por prioridad"

                font.pixelSize: pagina.compacto ? 14 : 16
                color: "#59636a"
            }

            // RESUMEN DE ALARMAS

            Label {
                text: pagina.alarmas.length +
                      (pagina.alarmas.length === 1
                       ? " alarma activa"
                       : " alarmas activas") +
                      " · " +
                      pagina.alarmas.filter(function(a) {
                          return !a.reconocida
                      }).length +
                      " pendientes de reconocimiento"

                font.pixelSize: pagina.compacto ? 12 : 14
                font.bold: true
                color: "#263238"
            }

            // TABLA

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                // CABECERA

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    spacing: 0

                    Repeater {
                        model: [
                            "Prioridad",
                            "Incidencia",
                            "Lugar",
                            "Desde",
                            "Acción"
                        ]

                        delegate: Celda {
                            required property int index
                            required property string modelData

                            texto: modelData
                            cabecera: true

                            Layout.preferredWidth:
                                [15, 23, 24, 18, 20][index]
                        }
                    }
                }

                // ALARMAS ACTIVAS

                Repeater {
                    model: pagina.alarmasOrdenadas

                    delegate: RowLayout {
                        id: fila

                        required property var modelData

                        Layout.fillWidth: true

                        Layout.preferredHeight:
                            pagina.compacto ? 88 : 105

                        spacing: 0

                        // PRIORIDAD

                        Celda {
                            Layout.preferredWidth: 15

                            Prioridad {
                                anchors.centerIn: parent

                                width: parent.width - 12
                                height: 40

                                texto:
                                    fila.modelData.prioridad === "Crítica"
                                    ? "⚠ Crítica"
                                    : fila.modelData.prioridad === "Alta"
                                      ? "⚠ Alta"
                                      : "? Sin datos"

                                color:
                                    fila.modelData.prioridad === "Crítica"
                                    ? "#fce4e4"
                                    : fila.modelData.prioridad === "Alta"
                                      ? "#fff1d5"
                                      : "#eeeeee"

                                colorTexto:
                                    fila.modelData.prioridad === "Crítica"
                                    ? "#a52222"
                                    : fila.modelData.prioridad === "Alta"
                                      ? "#805a16"
                                      : "#626262"

                                border.color:
                                    fila.modelData.prioridad === "Crítica"
                                    ? "#c62828"
                                    : fila.modelData.prioridad === "Alta"
                                      ? "#d5a84d"
                                      : "#b0b0b0"
                            }
                        }

                        // INCIDENCIA Y RECONOCIMIENTO

                        Celda {
                            Layout.preferredWidth: 23

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 8

                                spacing: 4

                                Label {
                                    Layout.fillWidth: true

                                    text: fila.modelData.incidencia

                                    font.bold: true
                                    font.pixelSize:
                                        pagina.compacto ? 13 : 16

                                    color: "#263238"
                                    wrapMode: Text.WordWrap
                                }

                                Label {
                                    Layout.fillWidth: true

                                    text: fila.modelData.reconocida
                                          ? "✓ Reconocida"
                                          : "Pendiente de reconocer"

                                    font.pixelSize:
                                        pagina.compacto ? 11 : 13

                                    color: fila.modelData.reconocida
                                           ? "#59636a" : "#805a16"

                                    wrapMode: Text.WordWrap
                                }
                            }
                        }

                        // LUGAR

                        Celda {
                            texto: fila.modelData.lugar
                            Layout.preferredWidth: 24
                        }

                        // ACTIVACIÓN

                        Celda {
                            texto: fila.modelData.desde
                            Layout.preferredWidth: 18
                        }

                        // VER DETALLE

                        Celda {
                            Layout.preferredWidth: 20

                            Button {
                                id: botonDetalle

                                anchors.centerIn: parent

                                width: parent.width - 16
                                height: 48

                                text: "Ver detalle"

                                onClicked: {
                                    pagina.alarmaSeleccionada =
                                        pagina.alarmas.indexOf(
                                            fila.modelData
                                        )

                                    detalleAlarma.reconocida =
                                        fila.modelData.reconocida

                                    detalleAlarma.open()
                                }

                                background: Rectangle {
                                    radius: 5

                                    color: botonDetalle.down
                                           ? "#263238"
                                           : botonDetalle.hovered
                                             ? "#465a64"
                                             : "#34454d"

                                    border.color:
                                        botonDetalle.activeFocus
                                        ? "#90a4ae" : "#34454d"

                                    border.width:
                                        botonDetalle.activeFocus ? 2 : 1
                                }

                                contentItem: Text {
                                    text: botonDetalle.text

                                    color: "#ffffff"
                                    font.bold: true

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
            }

            // MENSAJE SIN ALARMAS

            Rectangle {
                visible: pagina.alarmas.length === 0

                Layout.fillWidth: true
                Layout.preferredHeight: 55

                color: "#e5f1e8"
                border.color: "#8bb49a"
                radius: 5

                Label {
                    anchors.fill: parent
                    anchors.margins: 10

                    text: "✓ No hay alarmas activas"

                    font.bold: true
                    font.pixelSize: 15
                    color: "#305b49"

                    verticalAlignment: Text.AlignVCenter
                }
            }

            Label {
                visible: pagina.alarmas.length > 0

                text: "No hay más alarmas activas"

                font.pixelSize: pagina.compacto ? 14 : 16
                color: "#59636a"
            }

            // INFORMACIÓN SOBRE RECONOCIMIENTO

            Rectangle {
                Layout.fillWidth: true

                Layout.preferredHeight:
                    aviso.implicitHeight + 20

                color: "#e9ecef"
                radius: 5

                Label {
                    id: aviso

                    anchors.fill: parent
                    anchors.margins: 10

                    text: "Reconocer una alarma indica que el usuario " +
                          "ha sido informado. La alarma permanecerá " +
                          "activa hasta que se resuelva la incidencia."

                    font.pixelSize: pagina.compacto ? 12 : 14
                    color: "#59636a"

                    verticalAlignment: Text.AlignVCenter
                    wrapMode: Text.WordWrap
                }
            }

            // LEYENDA

            Label {
                text: "Leyenda de estados"

                font.pixelSize: pagina.compacto ? 14 : 16
                font.bold: true
                color: "#263238"
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: pagina.compacto ? 10 : 14

                Prioridad {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 44

                    texto: "✓ Normal"
                    color: "#e5f1e8"
                    colorTexto: "#305b49"
                    border.color: "#8bb49a"
                }

                Prioridad {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 44

                    texto: "⚠ Alta"
                    color: "#fff1d5"
                    colorTexto: "#805a16"
                    border.color: "#d5a84d"
                }

                Prioridad {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 44

                    texto: "⚠ Crítica"
                    color: "#fce4e4"
                    colorTexto: "#a52222"
                    border.color: "#c62828"
                }

                Prioridad {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 44

                    texto: "? Sin datos"
                    color: "#eeeeee"
                    colorTexto: "#626262"
                    border.color: "#b0b0b0"
                }
            }
        }
    }
}