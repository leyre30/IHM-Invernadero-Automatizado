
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

    // FILTRAR INCIDENCIAS
    function filtrar() {

        return incidencias.filter(function(item) {

            var coincideInvernadero =
                filtroInvernadero.currentIndex === 0 ||
                item.invernadero ===
                filtroInvernadero.currentIndex

            var coincideEquipo =
                filtroEquipo.currentIndex === 0 ||
                item.categoria === filtroEquipo.currentText

            var coincidePeriodo = true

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
        })
    }

    // COMPONENTE REUTILIZABLE DE DESPLEGABLE
    component Filtro: ComboBox {
        id: desplegable

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.minimumWidth: 0

        Layout.preferredHeight:
            pagina.compacto ? 44 : 52

        indicator: Text {
            x: desplegable.width - width - 12
            y: (desplegable.height - height) / 2

            text: "▾"
            font.pixelSize: 16
            color: "#252b28"
        }

        background: Rectangle {
            color: "white"
            border.color: "#bfc7c1"
            radius: 4
        }

        contentItem: Text {
            text: desplegable.displayText
            color: "#252b28"

            font.pixelSize: pagina.compacto ? 13 : 16

            leftPadding: 6
            rightPadding: 24

            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter

            elide: Text.ElideRight
        }
    }

    // COMPONENTE REUTILIZABLE DE CELDA
    component Celda: Text {

        property real proporcion: 1

        Layout.fillWidth: true
        Layout.preferredWidth: proporcion
        Layout.minimumWidth: 0

        font.pixelSize: pagina.compacto ? 12 : 15
        color: "#252b28"

        verticalAlignment: Text.AlignVCenter

        wrapMode: Text.WordWrap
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
            spacing: pagina.compacto ? 16 : 24

            // TÍTULO
            Label {
                text: "Histórico de incidencias"

                font.pixelSize: pagina.compacto ? 24 : 30
                font.bold: true
                color: "#252b28"
            }

            // FILTROS SUPERIORES
            RowLayout {
                Layout.fillWidth: true
                spacing: pagina.compacto ? 12 : 24

                // FILTRO INVERNADERO
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 29
                    Layout.minimumWidth: 0

                    spacing: 6

                    Label {
                        text: "Invernadero"
                        font.pixelSize: pagina.compacto ? 14 : 17
                        color: "#252b28"
                    }

                    Filtro {
                        id: filtroInvernadero
                        model: pagina.invernaderos
                        currentIndex: 0
                    }
                }

                // FILTRO EQUIPOS
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 33
                    Layout.minimumWidth: 0

                    spacing: 6

                    Label {
                        text: "Equipos"
                        font.pixelSize: pagina.compacto ? 14 : 17
                        color: "#252b28"
                    }

                    Filtro {
                        id: filtroEquipo
                        model: pagina.equipos
                        currentIndex: 0
                    }
                }

                // FILTRO PERIODO
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 33
                    Layout.minimumWidth: 0

                    spacing: 6

                    Label {
                        text: "Periodo"
                        font.pixelSize: pagina.compacto ? 14 : 17
                        color: "#252b28"
                    }

                    Filtro {
                        id: filtroPeriodo
                        model: pagina.periodos
                        currentIndex: 1
                    }
                }
            }

            // CONTENEDOR DE LA TABLA
            Rectangle {
                Layout.fillWidth: true

                Layout.preferredHeight: Math.max(
                    tabla.implicitHeight + 10,
                    scroll.availableHeight -
                    (pagina.compacto ? 135 : 170)
                )

                color: "white"
                border.color: "#bfc7c1"
                radius: 5

                ColumnLayout {
                    id: tabla

                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 5

                    spacing: 3

                    // CABECERA DE LA TABLA
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight:
                            pagina.compacto ? 38 : 45

                        Layout.leftMargin: 5
                        Layout.rightMargin: 5

                        spacing: 8

                        Celda {
                            text: "Incidencia"
                            proporcion: 21
                        }

                        Celda {
                            text: "Invernadero"
                            proporcion: 13
                        }

                        Celda {
                            text: "Equipo"
                            proporcion: 14
                        }

                        Celda {
                            text: "Activación"
                            proporcion: 19
                        }

                        Celda {
                            text: "Finalización"
                            proporcion: 18
                        }

                        Celda {
                            text: "Estado"
                            proporcion: 15
                        }
                    }

                    // FILAS DE INCIDENCIAS
                    Repeater {
                        id: listado

                        model: pagina.filtrar()

                        delegate: Rectangle {

                            required property var modelData
                            required property int index

                            Layout.fillWidth: true

                            Layout.preferredHeight:
                                pagina.compacto ? 52 : 62

                            color: index % 2 === 0
                                   ? "#ffffff"
                                   : "#f4f6f4"

                            border.color: "#bfc7c1"
                            radius: 4

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 5
                                anchors.rightMargin: 5

                                spacing: 8

                                Celda {
                                    text: modelData.incidencia
                                    proporcion: 21
                                }

                                Celda {
                                    text: "Inv. " +
                                          modelData.invernadero

                                    proporcion: 13
                                }

                                Celda {
                                    text: modelData.equipo
                                    proporcion: 14
                                }

                                Celda {
                                    text: modelData.activacion
                                    proporcion: 19
                                }

                                Celda {
                                    text: modelData.finalizacion
                                    proporcion: 18
                                }

                                Celda {
                                    text: modelData.estado
                                    proporcion: 15

                                    color: modelData.estado === "ACTIVA"
                                           ? "#a33b36"
                                           : "#252b28"
                                }
                            }
                        }
                    }

                    // MENSAJE SI NO HAY RESULTADOS
                    Label {
                        Layout.fillWidth: true
                        Layout.topMargin: 24
                        Layout.bottomMargin: 24

                        visible: listado.count === 0

                        text: "No hay incidencias para los filtros seleccionados."

                        font.pixelSize: pagina.compacto ? 13 : 16
                        color: "#68746c"

                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }
}
