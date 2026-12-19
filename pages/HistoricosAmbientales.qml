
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

    property int variableActual: 0
    property int puntoSeleccionado: -1

    property var variables: [
        "Temperatura interior",
        "Temperatura exterior",
        "Humedad interior",
        "Humedad exterior",
        "Radiación solar",
        "Humedad del suelo – Sector 1",
        "Humedad del suelo – Sector 2"
    ]

    property var unidades: [
        "°C", "°C", "%", "%", "W/m²", "%", "%"
    ]

    // DATOS DE DEMOSTRACIÓN
    property var series: [
        [19, 21, 20, 23, 25, 27, 26, 24, 22, 21, 20, 19],
        [12, 13, 14, 14, 16, 17, 18, 17, 16, 15, 14, 13],
        [65, 67, 69, 72, 74, 73, 71, 69, 67, 65, 64, 63],
        [50, 52, 54, 57, 59, 58, 56, 54, 52, 51, 50, 49],
        [0, 0, 0, 0, 0, 0, 0, 0, 0, 10, 40, 100],
        [46, 45, 44, 43, 42, 41, 40, 39, 38, 42, 45, 46],
        [39, 38, 37, 36, 35, 34, 33, 32, 31, 35, 38, 39]
    ]

    property var valores: series[0]

    property string desdeConsultado: "14/12 · 22:00"
    property string hastaConsultado: "15/12 · 08:00"

    property real minimo: variableActual < 2 ? 10 : 0

    property real maximo: variableActual < 2 ? 30 :
                          variableActual === 4 ? 150 : 100

    // CONSULTAR DATOS
    function consultar() {

        if (!campoDesde.fechaValida ||
            !campoHasta.fechaValida)
            return

        variableActual = selectorVariable.currentIndex

        var diferencia = invernaderoSeleccionado - 1

        valores = series[variableActual].map(function(valor) {
            if (variableActual === 4)
                return valor

            return valor + diferencia
        })

        desdeConsultado = campoDesde.text
        hastaConsultado = campoHasta.text

        puntoSeleccionado = -1
        grafica.requestPaint()
    }

    onInvernaderoSeleccionadoChanged: {
        if (selectorVariable && grafica &&
            campoDesde && campoHasta)
            consultar()
    }

    // COMPONENTE DE FECHA Y HORA
    component CampoFecha: TextField {

        Layout.fillWidth: true
        Layout.minimumWidth: 0
        Layout.preferredHeight: pagina.compacto ? 44 : 52

        font.pixelSize: pagina.compacto ? 13 : 15
        color: "#252b28"

        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter

        // Separadores fijos y dos cifras por apartado
        inputMask: "00/00 · 00:00;_"

        inputMethodHints: Qt.ImhDigitsOnly

        selectByMouse: true
        readOnly: false

        // Validación sin bloquear la escritura
        property bool fechaValida:
            /^(0[1-9]|[12][0-9]|3[01])\/(0[1-9]|1[0-2]) · ([01][0-9]|2[0-3]):[0-5][0-9]$/.test(text)

        background: Rectangle {
            color: "white"
            border.color: "#bfc7c1"
            radius: 4
        }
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
                text: "Históricos ambientales · Inv. " +
                      pagina.invernaderoSeleccionado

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

            // FILTROS DE CONSULTA
            RowLayout {
                Layout.fillWidth: true
                spacing: pagina.compacto ? 8 : 12

                // VARIABLE AMBIENTAL
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 30
                    Layout.minimumWidth: 0

                    spacing: 5

                    Label {
                        text: "Variable ambiental"
                        font.pixelSize: pagina.compacto ? 13 : 16
                        color: "#252b28"
                    }

                    ComboBox {
                        id: selectorVariable

                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.preferredHeight:
                            pagina.compacto ? 44 : 52

                        model: pagina.variables

                        // FLECHA DEL DESPLEGABLE
                        indicator: Text {
                            x: selectorVariable.width - width - 12
                            y: (selectorVariable.height - height) / 2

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
                            text: selectorVariable.displayText
                            color: "#252b28"

                            font.pixelSize:
                                pagina.compacto ? 12 : 15

                            leftPadding: 6
                            rightPadding: 24

                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter

                            elide: Text.ElideRight
                        }
                    }
                }

                // FECHA Y HORA DESDE
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 22
                    Layout.minimumWidth: 0

                    spacing: 5

                    Label {
                        text: "Desde"
                        font.pixelSize: pagina.compacto ? 13 : 16
                        color: "#252b28"
                    }

                    CampoFecha {
                        id: campoDesde
                        text: "14/12 · 22:00"
                    }
                }

                // FECHA Y HORA HASTA
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 22
                    Layout.minimumWidth: 0

                    spacing: 5

                    Label {
                        text: "Hasta"
                        font.pixelSize: pagina.compacto ? 13 : 16
                        color: "#252b28"
                    }

                    CampoFecha {
                        id: campoHasta
                        text: "15/12 · 08:00"
                    }
                }

                // BOTÓN CONSULTAR
                Button {
                    id: botonConsultar

                    Layout.fillWidth: true
                    Layout.preferredWidth: 20
                    Layout.minimumWidth: 0

                    Layout.preferredHeight:
                        pagina.compacto ? 44 : 52

                    Layout.alignment: Qt.AlignBottom

                    text: "Consultar"

                    enabled: campoDesde.fechaValida &&
                             campoHasta.fechaValida

                    onClicked: pagina.consultar()

                    background: Rectangle {
                        color: !botonConsultar.enabled
                               ? "#a8b5ae"
                               : botonConsultar.down
                                 ? "#24483b"
                                 : "#315c4d"

                        radius: 4
                    }

                    contentItem: Text {
                        text: botonConsultar.text
                        color: "white"

                        font.pixelSize:
                            pagina.compacto ? 13 : 15

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            // CONTENEDOR DE LA GRÁFICA
            Rectangle {
                Layout.fillWidth: true

                Layout.preferredHeight: Math.max(
                    pagina.compacto ? 300 : 360,
                    scroll.availableHeight -
                    (pagina.compacto ? 155 : 205)
                )

                color: "white"
                border.color: "#d5dcd7"
                radius: 8

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: pagina.compacto ? 12 : 18

                    spacing: 8

                    Label {
                        Layout.fillWidth: true

                        text: pagina.variables[pagina.variableActual] +
                              " (" +
                              pagina.unidades[pagina.variableActual] +
                              ") · Última noche"

                        font.pixelSize: pagina.compacto ? 17 : 21
                        font.bold: true
                        color: "#252b28"

                        wrapMode: Text.WordWrap
                    }

                    // GRÁFICA DE LÍNEAS
                    Canvas {
                        id: grafica

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 180

                        property real izquierda: 40
                        property real derecha: 20
                        property real superior: 15
                        property real inferior: 30

                        function posicionX(indice) {
                            return izquierda +
                                indice *
                                (width - izquierda - derecha) /
                                (pagina.valores.length - 1)
                        }

                        function posicionY(valor) {
                            return height - inferior -
                                (valor - pagina.minimo) /
                                (pagina.maximo - pagina.minimo) *
                                (height - superior - inferior)
                        }

                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()

                        onPaint: {
                            var ctx = getContext("2d")

                            ctx.clearRect(0, 0, width, height)

                            ctx.font = "12px sans-serif"
                            ctx.lineWidth = 1

                            // LÍNEAS HORIZONTALES Y EJE Y
                            for (var i = 0; i <= 4; i++) {

                                var valor = pagina.minimo +
                                    i * (pagina.maximo -
                                    pagina.minimo) / 4

                                var y = posicionY(valor)

                                ctx.strokeStyle = "#dce1dd"

                                ctx.beginPath()
                                ctx.moveTo(izquierda, y)
                                ctx.lineTo(width - derecha, y)
                                ctx.stroke()

                                ctx.fillStyle = "#68746c"
                                ctx.textAlign = "right"

                                ctx.fillText(
                                    Math.round(valor),
                                    izquierda - 8,
                                    y + 4
                                )
                            }

                            // LÍNEA DE DATOS
                            ctx.strokeStyle = "#315c4d"
                            ctx.lineWidth = 2

                            ctx.beginPath()

                            for (var j = 0;
                                 j < pagina.valores.length; j++) {

                                var x = posicionX(j)
                                var py = posicionY(pagina.valores[j])

                                if (j === 0)
                                    ctx.moveTo(x, py)
                                else
                                    ctx.lineTo(x, py)
                            }

                            ctx.stroke()

                            // PUNTOS DE LA GRÁFICA
                            for (var k = 0;
                                 k < pagina.valores.length; k++) {

                                var seleccionado =
                                    k === pagina.puntoSeleccionado

                                ctx.fillStyle = seleccionado
                                                ? "#956a20"
                                                : "#315c4d"

                                ctx.beginPath()

                                ctx.arc(
                                    posicionX(k),
                                    posicionY(pagina.valores[k]),
                                    seleccionado ? 5 : 3,
                                    0,
                                    Math.PI * 2
                                )

                                ctx.fill()
                            }

                            // ETIQUETAS DEL EJE X
                            ctx.fillStyle = "#68746c"
                            ctx.textAlign = "left"

                            ctx.fillText(
                                pagina.desdeConsultado,
                                izquierda,
                                height - 8
                            )

                            ctx.textAlign = "right"

                            ctx.fillText(
                                pagina.hastaConsultado,
                                width - derecha,
                                height - 8
                            )
                        }

                        // SELECCIONAR UN PUNTO
                        MouseArea {
                            anchors.fill: parent

                            onClicked: function(mouse) {

                                var indice = Math.round(
                                    (mouse.x - grafica.izquierda) /
                                    (grafica.width -
                                     grafica.izquierda -
                                     grafica.derecha) *
                                    (pagina.valores.length - 1)
                                )

                                pagina.puntoSeleccionado =
                                    Math.max(0, Math.min(
                                        pagina.valores.length - 1,
                                        indice
                                    ))

                                grafica.requestPaint()
                            }
                        }
                    }

                    // INFORMACIÓN DEL PUNTO SELECCIONADO
                    Label {
                        Layout.fillWidth: true

                        text: pagina.puntoSeleccionado >= 0
                              ? "Punto seleccionado: " +
                                pagina.valores[pagina.puntoSeleccionado] +
                                " " +
                                pagina.unidades[pagina.variableActual] +
                                ". Toca otro punto para ver su valor."

                              : "Toca un punto para consultar su valor."

                        font.pixelSize: pagina.compacto ? 12 : 14
                        color: "#68746c"

                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true

                        text: "Datos de demostración."

                        font.pixelSize: 11
                        color: "#68746c"
                    }
                }
            }
        }
    }
}
