// Alarmas.qml — pestañas carpeta Alarmas / Avisos.
// Práctica S6 (tablas) y S7 (pestañas). Badge centrado en esquina superior derecha.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import INVERNADERO

import "../components"

Item {
    id: pagina

    property bool compacto: width < 1000 || height < 650
    property int margen: compacto ? 12 : 16

    property var alarmas: []
    property int alarmaSeleccionada: -1
    property int pestana: 0
    property int invAvisos: 1
    property bool verHistorialAvisos: false

    signal irAEquipo(int numero)
    signal verHistorial()

    property var alarmasOrdenadas: alarmas.slice().sort(function(a, b) {
        var pa = a.prioridad === "Crítica" ? 3 : a.prioridad === "Alta" ? 2 : 1
        var pb = b.prioridad === "Crítica" ? 3 : b.prioridad === "Alta" ? 2 : 1
        return pb - pa
    })

    property var avisosSuelo: supervisor.avisos.filter(function(a) {
        return a.tipo === "suelo" && a.invernadero === pagina.invAvisos
    })

    property var avisosOtros: supervisor.avisos.filter(function(a) {
        return a.tipo !== "suelo"
    })

    function contarAvisosInv(n) {
        return supervisor.avisos.filter(function(a) {
            return a.tipo === "suelo" && a.invernadero === n
        }).length
    }

    function reconocerAlarma() {
        supervisor.reconocerAlarma(alarmaSeleccionada)
    }

    DetalleAlarma {
        id: detalleAlarma
        compacto: pagina.compacto
        onAlarmaReconocida: pagina.reconocerAlarma()
        onIrAEquipo: pagina.irAEquipo(detalleAlarma.invernadero)
    }

    component FilaLeyenda: RowLayout {
        property string etiqueta: ""
        property color muestra: "transparent"
        spacing: 10
        Label {
            text: etiqueta
            font.family: Estilo.fuente
            font.pixelSize: Estilo.fuenteCuerpo
            color: Estilo.texto
            Layout.preferredWidth: 120
        }
        Rectangle {
            Layout.preferredWidth: 36
            Layout.preferredHeight: 18
            color: muestra
            border.color: Estilo.borde
            radius: Estilo.radioSuave
        }
    }

    // Fila de aviso azul: mensaje completo sin recortes
    component FilaAviso: Rectangle {
        property string mensaje: ""
        property string col2: ""
        property string col3: ""
        property string col4: ""

        Layout.fillWidth: true
        Layout.preferredHeight: Math.max(52, textoMsg.implicitHeight + 16)
        color: Estilo.avisoInfoFondo
        border.color: Estilo.avisoInfoBorde
        radius: Estilo.radioSuave

        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 8

            Label {
                id: textoMsg
                Layout.fillWidth: true
                Layout.preferredWidth: 3
                text: mensaje
                font.family: Estilo.fuente
                font.pixelSize: Estilo.fuenteCuerpo
                color: Estilo.avisoInfoTexto
                wrapMode: Text.WordWrap
            }
            Label {
                Layout.preferredWidth: 70
                text: col2
                font.family: Estilo.fuente
                font.pixelSize: Estilo.fuenteCuerpo
                color: Estilo.texto
                horizontalAlignment: Text.AlignHCenter
            }
            Label {
                Layout.preferredWidth: 80
                text: col3
                font.family: Estilo.fuente
                font.bold: true
                font.pixelSize: Estilo.fuenteCuerpo
                color: Estilo.avisoInfo
                horizontalAlignment: Text.AlignHCenter
            }
            Label {
                Layout.preferredWidth: 100
                text: col4
                font.family: Estilo.fuente
                font.pixelSize: Estilo.fuenteCuerpo
                color: Estilo.texto
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Estilo.fondo
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: pagina.margen
        spacing: 0

        Label {
            text: "ALARMAS"
            font.family: Estilo.fuente
            font.pixelSize: pagina.compacto ? 22 : 26
            font.bold: true
            color: Estilo.texto
            Layout.bottomMargin: 8
        }

        // Barra de pestañas: la activa se solapa con el panel (sin línea de separación)
        RowLayout {
            z: 2
            Layout.fillWidth: true
            spacing: 4
            Layout.leftMargin: 4
            Layout.rightMargin: 12
            Layout.topMargin: 8
            Layout.bottomMargin: -2

            PestanaCarpeta {
                texto: "Alarmas"
                activa: pagina.pestana === 0
                badge: pagina.alarmas.length
                ancho: 130
                onClicked: {
                    pagina.pestana = 0
                    pagina.verHistorialAvisos = false
                }
            }
            PestanaCarpeta {
                texto: "Avisos"
                activa: pagina.pestana === 1
                badge: supervisor.avisos.length
                ancho: 130
                onClicked: {
                    pagina.pestana = 1
                    pagina.verHistorialAvisos = false
                }
            }
            Item { Layout.fillWidth: true }
        }

        // Panel de contenido unido a la pestaña activa
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Estilo.superficie
            border.color: Estilo.borde
            radius: Estilo.radio

            // —— ALARMAS ——
            Item {
                anchors.fill: parent
                anchors.margins: 14
                visible: pagina.pestana === 0

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 10

                    Label {
                        Layout.fillWidth: true
                        text: pagina.alarmas.length +
                              (pagina.alarmas.length === 1
                               ? " alarma activa · ordenadas por prioridad"
                               : " alarmas activas · ordenadas por prioridad")
                        font.family: Estilo.fuente
                        font.pixelSize: Estilo.fuenteCuerpo
                        color: Estilo.textoSec
                        wrapMode: Text.WordWrap
                    }

                    // Cabecera tabla
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        color: Estilo.superficieSec
                        radius: Estilo.radioSuave
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            Label {
                                Layout.preferredWidth: 100
                                text: "Prioridad"
                                font.family: Estilo.fuente
                                font.bold: true
                                font.pixelSize: Estilo.fuenteCuerpo
                            }
                            Label {
                                Layout.fillWidth: true
                                text: "Incidencia"
                                font.family: Estilo.fuente
                                font.bold: true
                                font.pixelSize: Estilo.fuenteCuerpo
                            }
                            Label {
                                Layout.preferredWidth: 140
                                text: "Lugar"
                                font.family: Estilo.fuente
                                font.bold: true
                                font.pixelSize: Estilo.fuenteCuerpo
                            }
                            Label {
                                Layout.preferredWidth: 100
                                text: "Desde"
                                font.family: Estilo.fuente
                                font.bold: true
                                font.pixelSize: Estilo.fuenteCuerpo
                            }
                            Label {
                                Layout.preferredWidth: 110
                                text: "Acción"
                                font.family: Estilo.fuente
                                font.bold: true
                                font.pixelSize: Estilo.fuenteCuerpo
                            }
                        }
                    }

                    ScrollView {
                        id: scrollAlarmas
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                        ColumnLayout {
                            width: scrollAlarmas.availableWidth
                            spacing: 6

                            Repeater {
                                model: pagina.alarmasOrdenadas
                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 72
                                    color: Estilo.fondo
                                    border.color: Estilo.borde
                                    radius: Estilo.radioSuave

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.margins: 8
                                        spacing: 8

                                        Rectangle {
                                            Layout.preferredWidth: 100
                                            Layout.preferredHeight: 36
                                            radius: Estilo.radioSuave
                                            color: modelData.prioridad === "Crítica"
                                                   ? Estilo.critica : Estilo.alta
                                            Label {
                                                anchors.centerIn: parent
                                                text: modelData.prioridad === "Crítica"
                                                      ? "⛔ Crítica" : "⚠ Alta"
                                                color: modelData.prioridad === "Crítica"
                                                       ? Estilo.criticaTexto : Estilo.altaTexto
                                                font.family: Estilo.fuente
                                                font.bold: true
                                                font.pixelSize: Estilo.fuenteCuerpo
                                            }
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2
                                            Label {
                                                Layout.fillWidth: true
                                                text: modelData.incidencia
                                                font.family: Estilo.fuente
                                                font.bold: true
                                                font.pixelSize: Estilo.fuenteCuerpo
                                                color: Estilo.texto
                                                wrapMode: Text.WordWrap
                                            }
                                            Label {
                                                text: modelData.reconocida
                                                      ? "✓ Reconocida" : "Pendiente"
                                                font.family: Estilo.fuente
                                                font.pixelSize: 14
                                                color: Estilo.textoSec
                                            }
                                        }

                                        Label {
                                            Layout.preferredWidth: 140
                                            text: modelData.lugar.replace("\n", " · ")
                                            font.family: Estilo.fuente
                                            font.pixelSize: Estilo.fuenteCuerpo
                                            color: Estilo.texto
                                            wrapMode: Text.WordWrap
                                        }
                                        Label {
                                            Layout.preferredWidth: 100
                                            text: modelData.desde
                                            font.family: Estilo.fuente
                                            font.pixelSize: Estilo.fuenteCuerpo
                                            color: Estilo.texto
                                        }
                                        BotonApp {
                                            Layout.preferredWidth: 110
                                            text: "Ver detalle"
                                            onClicked: {
                                                var a = modelData
                                                pagina.alarmaSeleccionada = a.id
                                                detalleAlarma.incidencia = a.incidencia
                                                detalleAlarma.lugar = a.lugar
                                                detalleAlarma.prioridad = a.prioridad
                                                detalleAlarma.desde = a.desde
                                                detalleAlarma.causa = a.causa
                                                detalleAlarma.consecuencia = a.consecuencia
                                                detalleAlarma.actuacion = a.actuacion
                                                detalleAlarma.reconocida = a.reconocida
                                                detalleAlarma.invernadero = a.invernadero
                                                detalleAlarma.open()
                                            }
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                visible: pagina.alarmas.length === 0
                                Layout.fillWidth: true
                                Layout.preferredHeight: 48
                                color: Estilo.normal
                                border.color: Estilo.normalBorde
                                radius: Estilo.radioSuave
                                Label {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    text: "✓ No hay alarmas activas"
                                    font.family: Estilo.fuente
                                    font.bold: true
                                    font.pixelSize: Estilo.fuenteCuerpo
                                    color: Estilo.normalTexto
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: leyendaCol.implicitHeight + 8

                        ColumnLayout {
                            id: leyendaCol
                            anchors.left: parent.left
                            anchors.bottom: parent.bottom
                            spacing: 6
                            Label {
                                text: "Leyenda:"
                                font.family: Estilo.fuente
                                font.bold: true
                                font.pixelSize: Estilo.fuenteCuerpo
                            }
                            FilaLeyenda { etiqueta: "Riesgo alto"; muestra: Estilo.critica }
                            FilaLeyenda { etiqueta: "Alta"; muestra: Estilo.alta }
                            FilaLeyenda { etiqueta: "Normal"; muestra: Estilo.normal }
                            FilaLeyenda { etiqueta: "Sin datos"; muestra: Estilo.sinDatos }
                        }

                        BotonApp {
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            width: 140
                            text: "Historial"
                            principal: false
                            onClicked: pagina.verHistorial()
                        }
                    }
                }
            }

            // —— AVISOS ——
            Item {
                anchors.fill: parent
                anchors.margins: 14
                visible: pagina.pestana === 1

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 12

                    // Tabla 1 suelo
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredHeight: 1
                        color: Estilo.superficie
                        border.color: Estilo.borde
                        radius: Estilo.radio
                        clip: false

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 8

                            Label {
                                text: "Tabla 1: Suelo — nutrientes"
                                font.family: Estilo.fuente
                                font.bold: true
                                font.pixelSize: Estilo.fuenteCuerpo
                                color: Estilo.avisoInfoTexto
                            }

                            RowLayout {
                                spacing: 8
                                Layout.topMargin: 10
                                Layout.rightMargin: 14

                                Repeater {
                                    model: supervisor.numInvernaderos
                                    PestanaCarpeta {
                                        required property int index
                                        texto: "Inv. " + (index + 1)
                                        activa: pagina.invAvisos === index + 1
                                        badge: pagina.contarAvisosInv(index + 1)
                                        ancho: 110
                                        onClicked: pagina.invAvisos = index + 1
                                    }
                                }
                                Item { Layout.fillWidth: true }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                color: Estilo.fondo
                                border.color: Estilo.borde
                                radius: Estilo.radioSuave

                                ScrollView {
                                    id: scrollSuelo
                                    anchors.fill: parent
                                    anchors.margins: 8
                                    clip: true
                                    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                                    ColumnLayout {
                                        width: scrollSuelo.availableWidth
                                        spacing: 6

                                        RowLayout {
                                            Layout.fillWidth: true
                                            Label {
                                                Layout.fillWidth: true
                                                Layout.preferredWidth: 3
                                                text: "Aviso"
                                                font.family: Estilo.fuente
                                                font.bold: true
                                            }
                                            Label {
                                                Layout.preferredWidth: 70
                                                text: "Sector"
                                                font.family: Estilo.fuente
                                                font.bold: true
                                                horizontalAlignment: Text.AlignHCenter
                                            }
                                            Label {
                                                Layout.preferredWidth: 80
                                                text: "Estado"
                                                font.family: Estilo.fuente
                                                font.bold: true
                                                horizontalAlignment: Text.AlignHCenter
                                            }
                                            Label {
                                                Layout.preferredWidth: 100
                                                text: "Desde"
                                                font.family: Estilo.fuente
                                                font.bold: true
                                                horizontalAlignment: Text.AlignHCenter
                                            }
                                        }

                                        Repeater {
                                            model: pagina.avisosSuelo
                                            FilaAviso {
                                                required property var modelData
                                                mensaje: modelData.mensaje
                                                col2: "S" + modelData.sector
                                                col3: modelData.estado
                                                col4: modelData.desde
                                            }
                                        }

                                        Label {
                                            visible: pagina.avisosSuelo.length === 0
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 40
                                            text: "Sin avisos de nutrientes en este invernadero."
                                            font.family: Estilo.fuente
                                            font.pixelSize: Estilo.fuenteCuerpo
                                            color: Estilo.textoSec
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Tabla 2 humedad
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredHeight: 1
                        color: Estilo.superficie
                        border.color: Estilo.borde
                        radius: Estilo.radio

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 8

                            Label {
                                text: "Tabla 2: Humedad y revisión"
                                font.family: Estilo.fuente
                                font.bold: true
                                font.pixelSize: Estilo.fuenteCuerpo
                                color: Estilo.avisoInfoTexto
                            }

                            ScrollView {
                                id: scrollOtros
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                clip: true
                                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                                ColumnLayout {
                                    width: scrollOtros.availableWidth
                                    spacing: 6

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Label {
                                            Layout.fillWidth: true
                                            Layout.preferredWidth: 3
                                            text: "Aviso"
                                            font.family: Estilo.fuente
                                            font.bold: true
                                        }
                                        Label {
                                            Layout.preferredWidth: 70
                                            text: "Inv."
                                            font.family: Estilo.fuente
                                            font.bold: true
                                            horizontalAlignment: Text.AlignHCenter
                                        }
                                        Label {
                                            Layout.preferredWidth: 80
                                            text: "Sector"
                                            font.family: Estilo.fuente
                                            font.bold: true
                                            horizontalAlignment: Text.AlignHCenter
                                        }
                                        Label {
                                            Layout.preferredWidth: 100
                                            text: "Desde"
                                            font.family: Estilo.fuente
                                            font.bold: true
                                            horizontalAlignment: Text.AlignHCenter
                                        }
                                    }

                                    Repeater {
                                        model: pagina.avisosOtros
                                        FilaAviso {
                                            required property var modelData
                                            mensaje: modelData.mensaje
                                            col2: String(modelData.invernadero)
                                            col3: "S" + modelData.sector
                                            col4: modelData.desde
                                        }
                                    }

                                    Label {
                                        visible: pagina.avisosOtros.length === 0
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 40
                                        text: "Sin avisos de humedad ni revisión."
                                        font.family: Estilo.fuente
                                        font.pixelSize: Estilo.fuenteCuerpo
                                        color: Estilo.textoSec
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Item { Layout.fillWidth: true }
                        BotonApp {
                            text: pagina.verHistorialAvisos ? "Ocultar historial" : "Historial"
                            principal: false
                            Layout.preferredWidth: 170
                            onClicked: pagina.verHistorialAvisos = !pagina.verHistorialAvisos
                        }
                    }

                    Rectangle {
                        visible: pagina.verHistorialAvisos
                        Layout.fillWidth: true
                        Layout.preferredHeight: 140
                        color: Estilo.superficieSec
                        border.color: Estilo.borde
                        radius: Estilo.radioSuave

                        ScrollView {
                            anchors.fill: parent
                            anchors.margins: 10
                            clip: true
                            ColumnLayout {
                                width: parent.width
                                spacing: 4
                                Label {
                                    text: "Historial de avisos"
                                    font.family: Estilo.fuente
                                    font.bold: true
                                    font.pixelSize: Estilo.fuenteCuerpo
                                }
                                Repeater {
                                    model: supervisor.historialAvisos
                                    Label {
                                        required property var modelData
                                        Layout.fillWidth: true
                                        text: modelData.desde + " · Inv. "
                                              + modelData.invernadero + " · "
                                              + modelData.mensaje
                                        font.family: Estilo.fuente
                                        font.pixelSize: 14
                                        color: Estilo.avisoInfoTexto
                                        wrapMode: Text.WordWrap
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
