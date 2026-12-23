// HistoricosAmbientales.qml — tendencias (RF-11).
// Práctica S4: MouseArea / Canvas para elegir un punto de la gráfica.
// Práctica S8: ComboBox de variable e intervalo; validación de fechas.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import INVERNADERO

import "../components"

Item {
    id: pagina

    property int invernaderoSeleccionado: 1
    property bool compacto: width < 1000 || height < 650
    property int margen: compacto ? 16 : 24

    signal cambiarInvernadero(int numero)

    property int variableActual: 0
    property int puntoSeleccionado: -1
    property int invernaderoConsultado: 1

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

    // MEDIDAS GUARDADAS EN EL FICHERO SQLITE
    // Un valor nulo indica que en ese momento no había datos

    property var valores: []
    property var fechasValores: []

    property string desdeConsultado: ""
    property string hastaConsultado: ""

    // Límites del eje vertical: se ajustan a los datos
    property real minimo: 0
    property real maximo: 100

    property bool hayDatos: valores.some(function(v) {
        return v !== null
    })

    property bool intervaloValido:
        campoDesde.fechaValida &&
        campoHasta.fechaValida &&
        convertirFecha(campoDesde.text) <
        convertirFecha(campoHasta.text)

    // FUNCIONES DE FECHA

    function convertirFecha(texto) {
        var partes = texto.match(
            /^(\d{2})\/(\d{2}) · (\d{2}):(\d{2})$/
        )

        if (!partes)
            return NaN

        var dia = Number(partes[1])
        var mes = Number(partes[2])
        var hora = Number(partes[3])
        var minuto = Number(partes[4])

        var anyo = new Date().getFullYear()
        var fecha = new Date(anyo, mes - 1, dia, hora, minuto)

        // En enero, una fecha de diciembre es del año anterior
        if (fecha.getTime() > Date.now() + 24 * 3600 * 1000)
            fecha = new Date(anyo - 1, mes - 1, dia, hora, minuto)

        if (fecha.getDate() !== dia ||
            fecha.getMonth() !== mes - 1 ||
            fecha.getHours() !== hora ||
            fecha.getMinutes() !== minuto)
            return NaN

        return fecha.getTime()
    }

    function dosCifras(numero) {
        return numero < 10
               ? "0" + numero
               : String(numero)
    }

    function formatearFecha(instante) {
        var fecha = new Date(instante)

        return dosCifras(fecha.getDate()) + "/" +
               dosCifras(fecha.getMonth() + 1) + " · " +
               dosCifras(fecha.getHours()) + ":" +
               dosCifras(fecha.getMinutes())
    }

    // CONSULTAR DATOS

    function consultar() {
        if (!intervaloValido)
            return

        variableActual = selectorVariable.currentIndex
        invernaderoConsultado = invernaderoSeleccionado

        desdeConsultado = campoDesde.text
        hastaConsultado = campoHasta.text

        actualizarGrafica()
    }

    function actualizarGrafica() {

        var puntos = supervisor.historicoVariable(
            invernaderoConsultado,
            variableActual,
            convertirFecha(desdeConsultado),
            convertirFecha(hastaConsultado) + 59999
        )

        var nuevosValores = []
        var nuevasFechas = []
        var menor = Infinity
        var mayor = -Infinity

        for (var i = 0; i < puntos.length; i++) {
            var valor = puntos[i].valor

            if (valor === undefined || valor === null) {
                valor = null
            } else {
                valor = Math.round(valor * 10) / 10
                menor = Math.min(menor, valor)
                mayor = Math.max(mayor, valor)
            }

            nuevosValores.push(valor)
            nuevasFechas.push(puntos[i].instante)
        }

        // Margen por arriba y por abajo, en múltiplos de 4 para que
        // las líneas horizontales coincidan con números enteros
        if (menor <= mayor) {
            var paso = variableActual === 4 ? 100 : 4

            minimo = Math.floor((menor - 1) / paso) * paso
            maximo = Math.ceil((mayor + 1) / paso) * paso

            // Las humedades y la radiación no pueden ser negativas
            if (variableActual >= 2)
                minimo = Math.max(0, minimo)
        }

        puntoSeleccionado = -1
        valores = nuevosValores
        fechasValores = nuevasFechas

        grafica.requestPaint()
    }

    // Últimos 10 minutos, incluido el minuto actual

    function mostrarRecientes() {
        campoDesde.text = formatearFecha(Date.now() - 10 * 60000)
        campoHasta.text = formatearFecha(Date.now())
        consultar()
    }

    Component.onCompleted: mostrarRecientes()

    // Al entrar en la pantalla se cargan las medidas más recientes,
    // salvo que el usuario haya elegido otro intervalo
    property bool intervaloPropio: false

    onVisibleChanged: {
        if (visible && !intervaloPropio)
            mostrarRecientes()
    }

    onInvernaderoSeleccionadoChanged: {
        if (grafica && desdeConsultado !== "") {
            invernaderoConsultado = invernaderoSeleccionado
            actualizarGrafica()
        }
    }

    // COMPONENTE DE FECHA Y HORA

    component CampoFecha: TextField {
        id: campo

        Layout.fillWidth: true
        Layout.minimumWidth: 0
        Layout.preferredHeight: pagina.compacto ? 48 : 52

        font.pixelSize: pagina.compacto ? 13 : 15
        color: "#263238"

        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter

        inputMask: "00/00 · 00:00;_"
        inputMethodHints: Qt.ImhDigitsOnly

        selectByMouse: true
        readOnly: false

        property bool fechaValida:
            !isNaN(pagina.convertirFecha(text))

        background: Rectangle {
            color: "#ffffff"

            border.color: !campo.fechaValida
                          ? "#c62828"
                          : campo.activeFocus
                            ? "#607d8b" : "#c5cbd0"

            border.width: campo.activeFocus ? 2 : 1
            radius: 5
        }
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

            Label {
                text: "Históricos ambientales · Inv. " +
                      pagina.invernaderoSeleccionado

                font.pixelSize: pagina.compacto ? 24 : 29
                font.bold: true
                color: "#263238"
            }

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
                    Layout.preferredWidth: 34
                    Layout.minimumWidth: 0

                    spacing: 5

                    Label {
                        text: "Variable ambiental"
                        font.pixelSize: pagina.compacto ? 13 : 16
                        color: "#263238"
                    }

                    ComboBox {
                        id: selectorVariable

                        Layout.fillWidth: true
                        Layout.minimumWidth: 0

                        Layout.preferredHeight:
                            pagina.compacto ? 48 : 52

                        model: pagina.variables

                        indicator: Text {
                            x: selectorVariable.width - width - 12
                            y: (selectorVariable.height - height) / 2

                            text: "▾"
                            font.pixelSize: 16
                            color: "#263238"
                        }

                        background: Rectangle {
                            color: "#ffffff"

                            border.color:
                                selectorVariable.activeFocus
                                ? "#607d8b" : "#c5cbd0"

                            border.width:
                                selectorVariable.activeFocus ? 2 : 1

                            radius: 5
                        }

                        contentItem: Text {
                            text: selectorVariable.displayText
                            color: "#263238"

                            font.pixelSize:
                                pagina.compacto ? 12 : 15

                            leftPadding: 6
                            rightPadding: 24

                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter

                            elide: Text.ElideRight
                        }

                        delegate: ItemDelegate {
                            required property string modelData
                            required property int index

                            width: selectorVariable.width
                            height: 48

                            highlighted:
                                selectorVariable.highlightedIndex
                                === index

                            contentItem: Text {
                                text: modelData

                                font.pixelSize: 13
                                color: "#263238"

                                wrapMode: Text.WordWrap
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }
                }

                // FECHA DESDE

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 23
                    Layout.minimumWidth: 0

                    spacing: 5

                    Label {
                        text: "Desde"
                        font.pixelSize: pagina.compacto ? 13 : 16
                        color: "#263238"
                    }

                    CampoFecha {
                        id: campoDesde

                        onTextEdited: pagina.intervaloPropio = true
                    }
                }

                // FECHA HASTA

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 23
                    Layout.minimumWidth: 0

                    spacing: 5

                    Label {
                        text: "Hasta"
                        font.pixelSize: pagina.compacto ? 13 : 16
                        color: "#263238"
                    }

                    CampoFecha {
                        id: campoHasta

                        onTextEdited: pagina.intervaloPropio = true
                    }
                }

                // BOTÓN CONSULTAR

                Button {
                    id: botonConsultar

                    Layout.fillWidth: true
                    Layout.preferredWidth: 20
                    Layout.minimumWidth: 0

                    Layout.preferredHeight:
                        pagina.compacto ? 48 : 52

                    Layout.alignment: Qt.AlignBottom

                    text: "Consultar"

                    enabled: pagina.intervaloValido

                    onClicked: pagina.consultar()

                    background: Rectangle {
                        color: !botonConsultar.enabled
                               ? "#e2e5e7"
                               : botonConsultar.down
                                 ? "#263238"
                                 : botonConsultar.hovered
                                   ? "#465a64"
                                   : "#34454d"

                        border.color:
                            botonConsultar.activeFocus
                            ? "#90a4ae" : "#c5cbd0"

                        border.width:
                            botonConsultar.activeFocus ? 2 : 1

                        radius: 5
                    }

                    contentItem: Text {
                        text: botonConsultar.text

                        color: botonConsultar.enabled
                               ? "#ffffff" : "#68747b"

                        font.bold: true
                        font.pixelSize:
                            pagina.compacto ? 13 : 15

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            // VALIDACIÓN DEL INTERVALO

            Label {
                Layout.fillWidth: true

                visible: !pagina.intervaloValido

                text: "Introduce fechas válidas. Desde debe " +
                      "ser anterior a Hasta."

                color: "#a52222"
                font.pixelSize: 13

                wrapMode: Text.WordWrap
            }

            // AVISO DE FILTROS MODIFICADOS

            Label {
                Layout.fillWidth: true

                visible: pagina.intervaloValido &&
                         (
                             selectorVariable.currentIndex !==
                             pagina.variableActual ||

                             campoDesde.text !==
                             pagina.desdeConsultado ||

                             campoHasta.text !==
                             pagina.hastaConsultado
                         )

                text: "Pulsa Consultar para actualizar la gráfica."

                color: "#59636a"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }

            // CONTENEDOR DE LA GRÁFICA

            Rectangle {
                Layout.fillWidth: true

                Layout.preferredHeight: Math.max(
                    pagina.compacto ? 300 : 360,
                    scroll.availableHeight -
                    (pagina.compacto ? 175 : 205)
                )

                color: "#ffffff"
                border.color: "#c5cbd0"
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
                              ") · Inv. " +
                              pagina.invernaderoConsultado

                        font.pixelSize: pagina.compacto ? 17 : 21
                        font.bold: true
                        color: "#263238"

                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true

                        text: pagina.desdeConsultado +
                              "  —  " +
                              pagina.hastaConsultado

                        font.pixelSize: pagina.compacto ? 12 : 14
                        color: "#59636a"
                    }

                    // GRÁFICA DE LÍNEAS

                    Canvas {
                        id: grafica

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 160

                        property real izquierda: 40
                        property real derecha: 20
                        property real superior: 15
                        property real inferior: 30

                        function posicionX(indice) {

                            var inicio = pagina.convertirFecha(
                                pagina.desdeConsultado
                            )

                            var fin = pagina.convertirFecha(
                                pagina.hastaConsultado
                            )

                            if (fin <= inicio ||
                                indice >= pagina.fechasValores.length)
                                return izquierda

                            return izquierda +
                                (pagina.fechasValores[indice] - inicio) /
                                (fin - inicio) *
                                (width - izquierda - derecha)
                        }

                        function posicionY(valor) {
                            return height - inferior -
                                (valor - pagina.minimo) /
                                (pagina.maximo - pagina.minimo) *
                                (height - superior - inferior)
                        }

                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()
                        onAvailableChanged: {
                            if (available)
                                requestPaint()
                        }

                        onPaint: {
                            var ctx = getContext("2d")

                            ctx.clearRect(0, 0, width, height)

                            if (!pagina.hayDatos) {

                                ctx.fillStyle = "#59636a"
                                ctx.font = "14px sans-serif"
                                ctx.textAlign = "center"

                                ctx.fillText(
                                    "No hay datos disponibles para este periodo.",
                                    width / 2,
                                    height / 2
                                )

                                return
                            }

                            ctx.font = "12px sans-serif"
                            ctx.lineWidth = 1

                            // EJE Y Y LÍNEAS HORIZONTALES

                            for (var i = 0; i <= 4; i++) {

                                var valor = pagina.minimo +
                                    i * (pagina.maximo -
                                    pagina.minimo) / 4

                                var y = posicionY(valor)

                                ctx.strokeStyle = "#e2e5e7"

                                ctx.beginPath()
                                ctx.moveTo(izquierda, y)
                                ctx.lineTo(width - derecha, y)
                                ctx.stroke()

                                ctx.fillStyle = "#59636a"
                                ctx.textAlign = "right"

                                ctx.fillText(
                                    Math.round(valor),
                                    izquierda - 8,
                                    y + 4
                                )
                            }

                            // LÍNEA DE DATOS

                            ctx.strokeStyle = "#34454d"
                            ctx.lineWidth = 2.5

                            ctx.beginPath()

                            // Donde no hay datos la línea se corta
                            var cortada = true

                            for (var j = 0;
                                 j < pagina.valores.length; j++) {

                                if (pagina.valores[j] === null) {
                                    cortada = true
                                    continue
                                }

                                var x = posicionX(j)
                                var py = posicionY(pagina.valores[j])

                                if (cortada)
                                    ctx.moveTo(x, py)
                                else
                                    ctx.lineTo(x, py)

                                cortada = false
                            }

                            ctx.stroke()

                            // PUNTOS

                            for (var k = 0;
                                 k < pagina.valores.length; k++) {

                                if (pagina.valores[k] === null)
                                    continue

                                var seleccionado =
                                    k === pagina.puntoSeleccionado

                                ctx.fillStyle = "#34454d"

                                ctx.beginPath()

                                ctx.arc(
                                    posicionX(k),
                                    posicionY(pagina.valores[k]),
                                    seleccionado ? 7 : 3,
                                    0,
                                    Math.PI * 2
                                )

                                ctx.fill()

                                if (seleccionado) {
                                    ctx.strokeStyle = "#ffffff"
                                    ctx.lineWidth = 2
                                    ctx.stroke()

                                    ctx.beginPath()

                                    ctx.arc(
                                        posicionX(k),
                                        posicionY(pagina.valores[k]),
                                        9,
                                        0,
                                        Math.PI * 2
                                    )

                                    ctx.strokeStyle = "#263238"
                                    ctx.lineWidth = 1.5
                                    ctx.stroke()
                                }
                            }

                            // EJE X

                            ctx.fillStyle = "#59636a"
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

                                if (!pagina.hayDatos)
                                    return

                                if (mouse.x < grafica.izquierda ||
                                    mouse.x > grafica.width -
                                              grafica.derecha ||
                                    mouse.y < grafica.superior ||
                                    mouse.y > grafica.height -
                                              grafica.inferior)
                                    return

                                var indice = 0
                                var distanciaMinima = Infinity

                                for (var i = 0;
                                     i < pagina.valores.length; i++) {

                                    var distancia = Math.abs(
                                        mouse.x - grafica.posicionX(i)
                                    )

                                    if (distancia < distanciaMinima) {
                                        distanciaMinima = distancia
                                        indice = i
                                    }
                                }

                                pagina.puntoSeleccionado = indice

                                grafica.requestPaint()
                            }
                        }
                    }

                    // INFORMACIÓN DEL PUNTO SELECCIONADO

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42

                        color: "#e9ecef"
                        radius: 5

                        Label {
                            anchors.fill: parent
                            anchors.margins: 8

                            text: pagina.puntoSeleccionado >= 0
                                  ? pagina.formatearFecha(
                                        pagina.fechasValores[
                                            pagina.puntoSeleccionado
                                        ]
                                    ) +
                                    "  |  " +
                                    (pagina.valores[
                                        pagina.puntoSeleccionado
                                    ] === null
                                     ? "Sin datos"
                                     : pagina.valores[
                                           pagina.puntoSeleccionado
                                       ] + " " +
                                       pagina.unidades[
                                           pagina.variableActual
                                       ])

                                  : !pagina.hayDatos
                                    ? "Selecciona otro periodo de consulta."
                                    : "Toca un punto para consultar su fecha y valor."

                            font.pixelSize: pagina.compacto ? 12 : 14

                            font.bold:
                                pagina.puntoSeleccionado >= 0

                            color: "#263238"

                            verticalAlignment: Text.AlignVCenter
                            wrapMode: Text.WordWrap
                        }
                    }

                    Label {
                        Layout.fillWidth: true

                        text: "Medidas guardadas cada 5 segundos."
                        font.pixelSize: 11
                        color: "#59636a"
                    }
                }
            }
        }
    }
}
