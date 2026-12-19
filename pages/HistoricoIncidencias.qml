import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: pagina

    property bool compacto: width < 1000 || height < 650
    property int margen: compacto ? 16 : 24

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
        "Ventiladores",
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

    // DATOS DE DEMOSTRACIÓN

    property var incidencias: [
        {
            incidencia: "Bomba averiada",
            invernadero: 3,
            equipo: "Bomba 1",
            categoria: "Bombas",
            activacion: "5/12 · 08:15",
            finalizacion: "—",
            estado: "ACTIVA",
            dias: 10
        },
        {
            incidencia: "Bomba averiada",
            invernadero: 3,
            equipo: "Bomba 1",
            categoria: "Bombas",
            activacion: "12/12 · 10:20",
            finalizacion: "12/12 · 11:10",
            estado: "Finalizada",
            dias: 3
        },
        {
            incidencia: "Sensor sin datos",
            invernadero: 1,
            equipo: "Sensor 1",
            categoria: "Sensores",
            activacion: "12/12 · 09:00",
            finalizacion: "12/12 · 09:33",
            estado: "Finalizada",
            dias: 3
        },
        {
            incidencia: "Helada",
            invernadero: 2,
            equipo: "Calefacción",
            categoria: "Calefacción",
            activacion: "11/12 · 04:12",
            finalizacion: "11/12 · 06:00",
            estado: "Finalizada",
            dias: 4
        }
    ]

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

            var coincidePeriodo = true

            // LAS INCIDENCIAS ACTIVAS SIGUEN MOSTRÁNDOSE

            if (item.estado !== "ACTIVA") {

                switch (filtroPeriodo.currentIndex) {

                case 0:
                    coincidePeriodo = item.dias < 1
                    break

                case 1:
                    coincidePeriodo = item.dias <= 7
                    break

                case 2:
                    coincidePeriodo = item.dias <= 30
                    break

                case 3:
                    coincidePeriodo = true
                    break
                }
            }

            return coincideInvernadero &&
                   coincideEquipo &&
                   coincidePeriodo

        }).sort(function(a, b) {

            // PRIMERO LAS INCIDENCIAS ACTIVAS

            if (a.estado === "ACTIVA" &&
                b.estado !== "ACTIVA")
                return -1

            if (b.estado === "ACTIVA" &&
                a.estado !== "ACTIVA")
                return 1

            // DESPUÉS LAS MÁS RECIENTES

            return fechaOrden(b.activacion) -
                   fechaOrden(a.activacion)
        })
    }

    function fechaOrden(texto) {

        var partes = texto.match(
            /^(\d{1,2})\/(\d{1,2}) · (\d{2}):(\d{2})$/
        )

        if (!partes)
            return 0

        return new Date(
            2026,
            Number(partes[2]) - 1,
            Number(partes[1]),
            Number(partes[3]),
            Number(partes[4])
        ).getTime()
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

            // TÍTULO

            Label {
                text: "Histórico de incidencias"

                font.pixelSize: pagina.compacto ? 24 : 30
                font.bold: true
                color: "#263238"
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
                           ? " incidencia encontrada"
                           : " incidencias encontradas")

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
                                            : "Finalizada"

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

                        text: "No hay incidencias para los filtros seleccionados."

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

                text: "Datos de demostración."

                font.pixelSize: 11
                color: "#59636a"
            }
        }
    }
}