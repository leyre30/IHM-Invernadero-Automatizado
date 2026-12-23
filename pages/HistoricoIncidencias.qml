// HistoricoIncidencias.qml — historial de alarmas y eventos (RF-08).
// Práctica S6: tabla filtrable. Al pulsar una fila se ven los detalles.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import INVERNADERO

Item {
    id: pagina

    property var registroDetalle: null
    property bool mostrarVolver: false

    property bool compacto: width < 1000 || height < 650
    property int margen: compacto ? 16 : 24

    signal volverAAlarmas()

    // OPCIONES DE LOS FILTROS

    property var invernaderos: [
        "Todos",
        "Invernadero 1",
        "Invernadero 2",
        "Invernadero 3"
    ]

    property var equipos: [
        "Todos los equipos",
        "Bombas",
        "Válvulas",
        "Ventanas",
        "Calefacción",
        "Mallas",
        "Sensores",
        "Suministro de agua"
    ]

    property var periodos: [
        "Últimas 24 horas",
        "Últimos 7 días",
        "Últimos 30 días",
        "Todo el histórico"
    ]

    // REGISTROS GUARDADOS EN EL FICHERO SQLITE

    property var incidencias: []

    property var resultados: filtrar()

    // FILTRAR INCIDENCIAS

    function filtrar() {

        if (!filtroInvernadero ||
            !filtroEquipo ||
            !filtroPeriodo)
            return []

        return incidencias.filter(function(item) {

            var coincideInvernadero =
                filtroInvernadero.currentIndex === 0 ||
                item.invernadero ===
                filtroInvernadero.currentIndex

            var coincideEquipo =
                filtroEquipo.currentIndex === 0 ||
                item.categoria === filtroEquipo.currentText

            // LAS INCIDENCIAS ACTIVAS SIGUEN MOSTRÁNDOSE

            var dias = [1, 7, 30, Infinity]
                       [filtroPeriodo.currentIndex]

            var antiguedad = (Date.now() - item.instante) /
                             (24 * 3600 * 1000)

            var coincidePeriodo =
                item.estado === "ACTIVA" || antiguedad <= dias

            return coincideInvernadero &&
                   coincideEquipo &&
                   coincidePeriodo

        })

        // El orden (activas primero y después las más recientes)
        // ya viene dado por la consulta a la base de datos
    }

    function restablecerFiltros() {
        filtroInvernadero.currentIndex = 0
        filtroEquipo.currentIndex = 0
        filtroPeriodo.currentIndex = 1
    }

    // COMPONENTE DESPLEGABLE

    component Filtro: ComboBox {
        id: desplegable

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.minimumWidth: 0

        Layout.preferredHeight:
            pagina.compacto ? 48 : 52

        indicator: Text {
            x: desplegable.width - width - 12
            y: (desplegable.height - height) / 2

            text: "▾"
            font.pixelSize: 16
            color: "#263238"
        }

        background: Rectangle {
            color: "#ffffff"

            border.color: desplegable.activeFocus
                          ? "#607d8b" : "#c5cbd0"

            border.width: desplegable.activeFocus ? 2 : 1

            radius: 5
        }

        contentItem: Text {
            text: desplegable.displayText
            color: "#263238"

            font.pixelSize: pagina.compacto ? 13 : 16

            leftPadding: 6
            rightPadding: 24

            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter

            elide: Text.ElideRight
        }

        delegate: ItemDelegate {
            required property string modelData
            required property int index

            width: desplegable.width
            height: 48

            highlighted:
                desplegable.highlightedIndex === index

            contentItem: Text {
                text: modelData

                font.pixelSize: 14
                color: "#263238"

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter

                wrapMode: Text.WordWrap
            }
        }
    }

    // COMPONENTE CELDA

    component Celda: Text {

        property real proporcion: 1

        Layout.fillWidth: true
        Layout.preferredWidth: proporcion
        Layout.minimumWidth: 0

        font.pixelSize: pagina.compacto ? 12 : 15
        color: "#263238"

        verticalAlignment: Text.AlignVCenter

        wrapMode: Text.WordWrap
    }

    // FONDO GENERAL

    Rectangle {
        anchors.fill: parent
        color: "#f4f5f6"
    }

    // INTERFAZ PRINCIPAL

    ScrollView {
        id: scroll

        anchors.fill: parent
        anchors.margins: pagina.margen

        clip: true
        contentWidth: availableWidth

        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        ColumnLayout {
            width: scroll.availableWidth

            spacing: pagina.compacto ? 12 : 20

            // Flecha atrás: solo si se llegó desde la pestaña Alarmas
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Button {
                    id: botonVolver
                    visible: pagina.mostrarVolver
                    Layout.preferredWidth: 48
                    Layout.preferredHeight: 48
                    Accessible.name: "Volver a alarmas"
                    onClicked: pagina.volverAAlarmas()

                    background: Rectangle {
                        radius: Estilo.radioSuave
                        color: botonVolver.down ? "#D5DCE0" : Estilo.superficie
                        border.color: Estilo.borde
                    }

                    contentItem: Text {
                        text: "←"
                        font.family: Estilo.fuente
                        font.pixelSize: 22
                        font.bold: true
                        color: Estilo.texto
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "Historial de alarmas e incidencias"
                    font.family: Estilo.fuente
                    font.pixelSize: pagina.compacto ? 22 : 28
                    font.bold: true
                    color: Estilo.texto
                }
            }

            // FILTROS SUPERIORES

            RowLayout {
                Layout.fillWidth: true

                spacing: pagina.compacto ? 12 : 24

                // INVERNADERO

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 29
                    Layout.minimumWidth: 0

                    spacing: 6

                    Label {
                        text: "Invernadero"

                        font.pixelSize: pagina.compacto ? 14 : 17
                        color: "#263238"
                    }

                    Filtro {
                        id: filtroInvernadero

                        model: pagina.invernaderos
                        currentIndex: 0
                    }
                }

                // EQUIPOS

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 33
                    Layout.minimumWidth: 0

                    spacing: 6

                    Label {
                        text: "Equipos"

                        font.pixelSize: pagina.compacto ? 14 : 17
                        color: "#263238"
                    }

                    Filtro {
                        id: filtroEquipo

                        model: pagina.equipos
                        currentIndex: 0
                    }
                }

                // PERIODO

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 33
                    Layout.minimumWidth: 0

                    spacing: 6

                    Label {
                        text: "Periodo"

                        font.pixelSize: pagina.compacto ? 14 : 17
                        color: "#263238"
                    }

                    Filtro {
                        id: filtroPeriodo

                        model: pagina.periodos
                        currentIndex: 1
                    }
                }
            }

            // RESUMEN DE RESULTADOS

            RowLayout {
                Layout.fillWidth: true

                Label {
                    Layout.fillWidth: true

                    text: pagina.resultados.length +
                          (pagina.resultados.length === 1
                           ? " registro encontrado"
                           : " registros encontrados")

                    font.pixelSize: pagina.compacto ? 13 : 15
                    font.bold: true
                    color: "#263238"
                }

                Button {
                    id: botonRestablecer

                    text: "Restablecer filtros"

                    Layout.preferredWidth:
                        pagina.compacto ? 155 : 190

                    Layout.preferredHeight: 48

                    enabled:
                        filtroInvernadero.currentIndex !== 0 ||
                        filtroEquipo.currentIndex !== 0 ||
                        filtroPeriodo.currentIndex !== 1

                    onClicked: pagina.restablecerFiltros()

                    background: Rectangle {
                        color: !botonRestablecer.enabled
                               ? "#e2e5e7"
                               : botonRestablecer.down
                                 ? "#d5dce0"
                                 : botonRestablecer.hovered
                                   ? "#f2f4f5"
                                   : "#ffffff"

                        border.color:
                            botonRestablecer.activeFocus
                            ? "#607d8b" : "#c5cbd0"

                        border.width:
                            botonRestablecer.activeFocus ? 2 : 1

                        radius: 5
                    }

                    contentItem: Text {
                        text: botonRestablecer.text

                        color: botonRestablecer.enabled
                               ? "#263238" : "#68747b"

                        font.bold: true
                        font.pixelSize: pagina.compacto ? 12 : 14

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            // CONTENEDOR DE LA TABLA

            Rectangle {
                Layout.fillWidth: true

                Layout.preferredHeight:
                    tabla.implicitHeight + 16

                color: "#ffffff"
                border.color: "#c5cbd0"
                radius: 7

                ColumnLayout {
                    id: tabla

                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 8

                    spacing: 4

                    // CABECERA

                    Rectangle {
                        Layout.fillWidth: true

                        Layout.preferredHeight:
                            pagina.compacto ? 44 : 50

                        color: "#e9ecef"
                        border.color: "#c5cbd0"
                        radius: 4

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8

                            spacing: 8

                            Repeater {
                                model: [
                                    "Incidencia",
                                    "Invernadero",
                                    "Equipo",
                                    "Activación",
                                    "Finalización",
                                    "Estado"
                                ]

                                delegate: Celda {
                                    required property int index
                                    required property string modelData

                                    text: modelData

                                    proporcion:
                                        [21, 13, 14, 19, 18, 15][index]

                                    font.bold: true
                                }
                            }
                        }
                    }

                    // FILAS DE INCIDENCIAS

                    Repeater {
                        id: listado

                        model: pagina.resultados

                        delegate: Rectangle {
                            id: fila

                            required property var modelData
                            required property int index

                            Layout.fillWidth: true

                            Layout.preferredHeight:
                                pagina.compacto ? 56 : 64

                            color: index % 2 === 0
                                   ? "#ffffff"
                                   : "#f4f5f6"

                            border.color: "#c5cbd0"
                            radius: 4

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    pagina.registroDetalle = fila.modelData
                                    dialogoDetalle.open()
                                }
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8

                                spacing: 8

                                Celda {
                                    text: fila.modelData.incidencia
                                    proporcion: 21
                                    font.bold: true
                                }

                                Celda {
                                    text: "Inv. " +
                                          fila.modelData.invernadero

                                    proporcion: 13
                                }

                                Celda {
                                    text: fila.modelData.equipo
                                    proporcion: 14
                                }

                                Celda {
                                    text: fila.modelData.activacion
                                    proporcion: 19
                                }

                                Celda {
                                    text: fila.modelData.finalizacion
                                    proporcion: 18
                                }

                                // ESTADO

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 15
                                    Layout.minimumWidth: 0
                                    Layout.preferredHeight: 34

                                    radius: 4

                                    color:
                                        fila.modelData.estado === "ACTIVA"
                                        ? "#fff1d5"
                                        : "#e9ecef"

                                    border.color:
                                        fila.modelData.estado === "ACTIVA"
                                        ? "#d5a84d"
                                        : "#c5cbd0"

                                    Label {
                                        anchors.fill: parent
                                        anchors.margins: 3

                                        text:
                                            fila.modelData.estado === "ACTIVA"
                                            ? "⚠ ACTIVA"
                                            : fila.modelData.estado

                                        color:
                                            fila.modelData.estado === "ACTIVA"
                                            ? "#805a16"
                                            : "#59636a"

                                        font.bold: true

                                        font.pixelSize:
                                            pagina.compacto ? 11 : 13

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

                    // SIN RESULTADOS

                    Label {
                        Layout.fillWidth: true
                        Layout.topMargin: 24
                        Layout.bottomMargin: 24

                        visible: listado.count === 0

                        text: "No hay registros para los filtros seleccionados."

                        font.pixelSize: pagina.compacto ? 13 : 16
                        color: "#59636a"

                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // INFORMACIÓN SOBRE EL FILTRADO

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

                    text: "Las incidencias activas se muestran " +
                          "aunque su fecha de activación sea anterior " +
                          "al periodo seleccionado."

                    font.pixelSize: pagina.compacto ? 12 : 14
                    color: "#59636a"

                    verticalAlignment: Text.AlignVCenter
                    wrapMode: Text.WordWrap
                }
            }

            Label {
                Layout.fillWidth: true

                text: "Los registros marcados como «Evento» son cambios de " +
                      "modo, órdenes manuales y ajustes."

                font.pixelSize: 11
                color: "#59636a"
                wrapMode: Text.WordWrap
            }
        }
    }

    Dialog {
        id: dialogoDetalle
        anchors.centerIn: Overlay.overlay
        parent: Overlay.overlay
        modal: true
        width: Math.min(520, pagina.width - 40)
        title: "Detalle del registro"
        standardButtons: Dialog.Close

        contentItem: Label {
            width: dialogoDetalle.availableWidth
            wrapMode: Text.WordWrap
            font.family: Estilo.fuente
            font.pixelSize: Estilo.fuenteCuerpo
            text: pagina.registroDetalle
                  ? pagina.registroDetalle.incidencia
                    + "\nInvernadero " + pagina.registroDetalle.invernadero
                    + " · " + pagina.registroDetalle.equipo
                    + "\nActivación: " + pagina.registroDetalle.activacion
                    + "\nFinalización: " + pagina.registroDetalle.finalizacion
                    + "\nEstado: " + pagina.registroDetalle.estado
                    + (pagina.registroDetalle.reconocida
                       ? "\nReconocida: sí" : "\nReconocida: no")
                  : ""
        }
    }
}
