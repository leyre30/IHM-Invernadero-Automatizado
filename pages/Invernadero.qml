// Invernadero.qml — detalle de un invernadero.
// Práctica S2 (pestañas como estados) y S7 (varias vistas en una página).
// Pestañas Ambiente / Suelo / Equipos para caber en 1024 × 600 sin
// saturar: humedad por sector, macros, micros, pH, CE y textura.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import INVERNADERO

import "../components"

Item {
    id: pagina

    property int invernaderoSeleccionado: 1
    property var datosActuales
    property int pestana: 0
    property int sector: 0

    property bool compacto: width < 900 || height < 520
    property int margen: compacto ? 12 : 20

    signal cambiarInvernadero(int numero)

    function datoDisponible(valor) {
        return valor !== undefined && valor !== null
                && valor !== "" && valor !== "Sin datos"
    }

    property var sectorActual: {
        if (!datosActuales || !datosActuales.sectores)
            return null
        return datosActuales.sectores[sector]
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
            spacing: pagina.compacto ? 8 : 12

            Label {
                text: "Invernadero " + pagina.invernaderoSeleccionado
                      + " · " + (pagina.datosActuales ? pagina.datosActuales.cultivo : "")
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

            Label {
                Layout.fillWidth: true
                text: !pagina.datosActuales ? ""
                      : pagina.datosActuales.sinDatos
                        ? "? Sin conexión · lecturas no disponibles"
                        : "Riego: " + pagina.datosActuales.modoRiego
                          + " · " + pagina.datosActuales.estadoRiego
                font.family: Estilo.fuente
                font.bold: true
                font.pixelSize: Estilo.fuenteCuerpo
                color: Estilo.texto
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: ["Ambiente", "Suelo", "Equipos"]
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

            // ── AMBIENTE ──────────────────────────────────────────────
            GridLayout {
                visible: pagina.pestana === 0
                Layout.fillWidth: true
                columns: 3
                columnSpacing: 8
                rowSpacing: 8

                Repeater {
                    model: [
                        { nombre: "Temp. interior", clave: "temperaturaInterior" },
                        { nombre: "Hum. interior", clave: "humedadInterior" },
                        { nombre: "Radiación", clave: "radiacion" },
                        { nombre: "Temp. exterior", clave: "temperaturaExterior" },
                        { nombre: "Hum. exterior", clave: "humedadExterior" },
                        { nombre: "Suelo S1 / S2", clave: "suelo" }
                    ]

                    delegate: Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: pagina.compacto ? 78 : 96
                        color: Estilo.superficie
                        border.color: Estilo.borde
                        radius: Estilo.radio

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            Label {
                                text: modelData.nombre
                                font.family: Estilo.fuente
                                font.pixelSize: Estilo.fuenteCuerpo
                                color: Estilo.textoSec
                            }
                            Label {
                                Layout.fillWidth: true
                                text: {
                                    if (!pagina.datosActuales)
                                        return "? Sin datos"
                                    if (modelData.clave === "suelo") {
                                        var s1 = pagina.datosActuales.suelo1 || "—"
                                        var s2 = pagina.datosActuales.suelo2 || "—"
                                        return s1 + "  ·  " + s2
                                    }
                                    var v = pagina.datosActuales[modelData.clave]
                                    return pagina.datoDisponible(v) ? v : "? Sin datos"
                                }
                                font.family: Estilo.fuente
                                font.pixelSize: pagina.compacto ? 18 : 22
                                font.bold: true
                                color: Estilo.texto
                                wrapMode: Text.WordWrap
                            }
                        }
                    }
                }
            }

            // ── SUELO: sectores, macros y micros ──────────────────────
            ColumnLayout {
                visible: pagina.pestana === 1
                Layout.fillWidth: true
                spacing: 8

                Label {
                    Layout.fillWidth: true
                    text: "Consulta de suelo. Los umbrales y el riego se cambian en Ajustes."
                    font.family: Estilo.fuente
                    font.pixelSize: Estilo.fuenteCuerpo
                    color: Estilo.textoSec
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Repeater {
                        model: ["Sector 1", "Sector 2"]
                        BotonApp {
                            required property string modelData
                            required property int index
                            text: modelData
                            principal: pagina.sector === index
                            Layout.preferredWidth: 140
                            onClicked: pagina.sector = index
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: resumenSuelo.implicitHeight + 20
                    color: Estilo.superficie
                    border.color: Estilo.borde
                    radius: Estilo.radio

                    GridLayout {
                        id: resumenSuelo
                        anchors.fill: parent
                        anchors.margins: 10
                        columns: pagina.compacto ? 2 : 4

                        Repeater {
                            model: pagina.sectorActual ? [
                                { t: "Humedad", v: pagina.sectorActual.humedad
                                      || "? Sin datos",
                                  e: pagina.sectorActual.estadoHumedad },
                                { t: "Textura", v: pagina.sectorActual.textura, e: "" },
                                { t: "pH", v: pagina.sectorActual.ph, e: "" },
                                { t: "CE", v: pagina.sectorActual.ce, e: "" }
                            ] : []

                            delegate: ColumnLayout {
                                required property var modelData
                                Label {
                                    text: modelData.t
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                    color: Estilo.textoSec
                                }
                                Label {
                                    text: modelData.v
                                    font.family: Estilo.fuente
                                    font.bold: true
                                    font.pixelSize: 20
                                    color: modelData.e === "Baja"
                                           ? Estilo.aviso : Estilo.texto
                                }
                                Label {
                                    visible: modelData.e !== ""
                                    text: modelData.e
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                    color: Estilo.textoSec
                                }
                            }
                        }
                    }
                }

                Label {
                    text: "Macronutrientes"
                    font.family: Estilo.fuente
                    font.bold: true
                    font.pixelSize: 18
                    color: Estilo.texto
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: pagina.compacto ? 2 : 3
                    columnSpacing: 8
                    rowSpacing: 8

                    Repeater {
                        model: pagina.sectorActual ? pagina.sectorActual.macros : []
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 72
                            color: modelData.estado === "Adecuado"
                                   ? Estilo.superficie : "#FFF8E1"
                            border.color: modelData.estado === "Adecuado"
                                          ? Estilo.borde : Estilo.altaBorde
                            radius: Estilo.radio
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 8
                                Label {
                                    text: modelData.nombre
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                    color: Estilo.textoSec
                                }
                                Label {
                                    text: modelData.valor + " " + modelData.unidad
                                          + " · " + modelData.estado
                                    font.family: Estilo.fuente
                                    font.bold: true
                                    font.pixelSize: Estilo.fuenteCuerpo
                                    color: Estilo.texto
                                }
                            }
                        }
                    }
                }

                Label {
                    text: "Micronutrientes"
                    font.family: Estilo.fuente
                    font.bold: true
                    font.pixelSize: 18
                    color: Estilo.texto
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: pagina.compacto ? 2 : 3
                    columnSpacing: 8
                    rowSpacing: 8

                    Repeater {
                        model: pagina.sectorActual ? pagina.sectorActual.micros : []
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 72
                            color: modelData.estado === "Adecuado"
                                   ? Estilo.superficie : "#FFF8E1"
                            border.color: modelData.estado === "Adecuado"
                                          ? Estilo.borde : Estilo.altaBorde
                            radius: Estilo.radio
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 8
                                Label {
                                    text: modelData.nombre
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                    color: Estilo.textoSec
                                }
                                Label {
                                    text: modelData.valor + " " + modelData.unidad
                                          + " · " + modelData.estado
                                    font.family: Estilo.fuente
                                    font.bold: true
                                    font.pixelSize: Estilo.fuenteCuerpo
                                    color: Estilo.texto
                                }
                            }
                        }
                    }
                }
            }

            // ── EQUIPOS ───────────────────────────────────────────────
            Rectangle {
                visible: pagina.pestana === 2
                Layout.fillWidth: true
                Layout.preferredHeight: listaEquipos.implicitHeight + 24
                color: Estilo.superficie
                border.color: Estilo.borde
                radius: Estilo.radio

                ColumnLayout {
                    id: listaEquipos
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 12
                    spacing: 8

                    Repeater {
                        model: pagina.datosActuales
                               ? pagina.datosActuales.listaEquipos : []
                        delegate: RowLayout {
                            required property var modelData
                            Layout.fillWidth: true
                            Label {
                                Layout.fillWidth: true
                                text: modelData.nombre
                                font.family: Estilo.fuente
                                font.bold: true
                                font.pixelSize: Estilo.fuenteCuerpo
                                color: Estilo.texto
                            }
                            Label {
                                text: modelData.disponible
                                      ? ((modelData.averiado ? "⚠ " : "")
                                         + modelData.estado + " · " + modelData.modo)
                                      : "? Sin datos"
                                font.family: Estilo.fuente
                                font.pixelSize: Estilo.fuenteCuerpo
                                color: modelData.averiado ? Estilo.aviso : Estilo.texto
                            }
                        }
                    }
                }
            }
        }
    }
}
