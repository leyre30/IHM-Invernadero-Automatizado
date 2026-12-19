import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../components"

Item {
    id: pagina

    property int invernaderoSeleccionado: 1
    property int pestana: 0

    property bool compacto: width < 1000 || height < 650
    property int margen: compacto ? 16 : 24
    property int alturaCampo: compacto ? 48 : 50

    signal cambiarInvernadero(int numero)

    property int sectorSeleccionado: 0
    property int variableSeleccionada: 0
    property bool cambiosGuardados: false

    // DATOS DE DEMOSTRACIÓN

    property var datosRiego: [
        [46, 39],
        [38, 28],
        [38, 28]
    ]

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

    property var consignas: [
        [23, 18, 65, 52, 420, 46, 39],
        [25, 19, 61, 54, 410, 38, 28],
        [22, 18, 58, 50, 430, 38, 28]
    ]

    property var programaciones: [
        [
            { hora: "08:00", duracion: 15 },
            { hora: "08:00", duracion: 15 }
        ],
        [
            { hora: "08:00", duracion: 15 },
            { hora: "08:00", duracion: 15 }
        ],
        [
            { hora: "08:00", duracion: 15 },
            { hora: "08:00", duracion: 15 }
        ]
    ]

    property string unidadConsigna:
        unidades[variableSeleccionada]

    property real consignaActual:
        consignas[invernaderoSeleccionado - 1]
                 [variableSeleccionada]

    property var programacionActual:
        programaciones[invernaderoSeleccionado - 1]
                      [sectorSeleccionado]

    // Límites provisionales de demostración

    property real minimoConsigna:
        unidadConsigna === "°C" ? -20 : 0

    property real maximoConsigna:
        unidadConsigna === "W/m²" ? 1500
        : unidadConsigna === "%" ? 100 : 60

    // VALIDACIÓN

    property bool horaValida:
        /^([01][0-9]|2[0-3]):[0-5][0-9]$/.test(campoHora.text)

    property bool duracionValida:
        campoDuracion.acceptableInput &&
        Number(campoDuracion.text) >= 1 &&
        Number(campoDuracion.text) <= 180

    property real nuevaConsigna:
        Number(campoConsigna.text.replace(",", "."))

    property bool consignaValida:
        /^-?\d+([.,]\d{1,2})?$/.test(campoConsigna.text)
        && nuevaConsigna >= minimoConsigna
        && nuevaConsigna <= maximoConsigna

    property bool riegoModificado:
        campoHora.text !== programacionActual.hora
        || Number(campoDuracion.text) !== programacionActual.duracion

    property bool climaModificado:
        nuevaConsigna !== consignaActual

    // FUNCIONES

    function cargarRiego() {
        campoHora.text = programacionActual.hora
        campoDuracion.text = String(programacionActual.duracion)
        cambiosGuardados = false
    }

    function cargarClima() {
        campoConsigna.text = String(consignaActual)
        cambiosGuardados = false
    }

    function guardarRiego() {
        if (!horaValida || !duracionValida || !riegoModificado)
            return

        var copia = JSON.parse(JSON.stringify(programaciones))

        copia[invernaderoSeleccionado - 1][sectorSeleccionado] = {
            hora: campoHora.text,
            duracion: Number(campoDuracion.text)
        }

        programaciones = copia
        cambiosGuardados = true
    }

    function guardarClima() {
        if (!consignaValida || !climaModificado)
            return

        var copia = JSON.parse(JSON.stringify(consignas))

        copia[invernaderoSeleccionado - 1]
             [variableSeleccionada] = nuevaConsigna

        consignas = copia
        cambiosGuardados = true
    }

    onInvernaderoSeleccionadoChanged: {
        if (campoHora && campoConsigna) {
            cargarRiego()
            cargarClima()
        }
    }

    Component.onCompleted: {
        cargarRiego()
        cargarClima()
    }

    // COMPONENTES REUTILIZABLES

    component BotonAccion: Button {
        id: boton

        property bool principal: true

        Layout.preferredHeight: pagina.alturaCampo

        background: Rectangle {
            radius: 5

            color: !boton.enabled ? "#e2e5e7"
                   : boton.principal
                     ? (boton.down ? "#263238"
                        : boton.hovered ? "#465a64" : "#34454d")
                     : (boton.down ? "#d5dce0"
                        : boton.hovered ? "#f2f4f5" : "#ffffff")

            border.color: boton.activeFocus
                          ? "#90a4ae" : "#c5cbd0"

            border.width: boton.activeFocus ? 2 : 1
        }

        contentItem: Text {
            text: boton.text

            color: !boton.enabled ? "#68747b"
                   : boton.principal ? "#ffffff" : "#263238"

            font.bold: true
            font.pixelSize: 14

            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    component Etiqueta: Label {
        Layout.fillWidth: true

        font.pixelSize: pagina.compacto ? 13 : 16
        font.bold: true
        color: "#263238"

        wrapMode: Text.WordWrap
    }

    component Ayuda: Label {
        Layout.fillWidth: true

        font.pixelSize: pagina.compacto ? 11 : 13
        color: "#59636a"

        wrapMode: Text.WordWrap
    }

    component Grupo: ColumnLayout {
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.minimumWidth: 0

        spacing: 6
    }

    component Campo: TextField {
        id: campo

        property bool valido: true

        Layout.fillWidth: true
        Layout.preferredHeight: pagina.alturaCampo

        font.pixelSize: pagina.compacto ? 14 : 16
        font.bold: true
        color: "#263238"

        selectByMouse: true

        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter

        background: Rectangle {
            radius: 5
            color: "#ffffff"

            border.color: !campo.valido
                          ? "#c62828"
                          : campo.activeFocus
                            ? "#607d8b" : "#c5cbd0"

            border.width:
                campo.activeFocus || !campo.valido ? 2 : 1
        }
    }

    component Lectura: Rectangle {
        id: lectura

        property string valor: ""

        Layout.fillWidth: true
        Layout.preferredHeight: pagina.alturaCampo

        color: "#f0f2f3"
        border.color: "#c5cbd0"
        radius: 5

        Label {
            anchors.fill: parent

            text: lectura.valor
            color: "#263238"
            font.bold: true
            font.pixelSize: pagina.compacto ? 15 : 18

            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    component Desplegable: ComboBox {
        id: desplegable

        Layout.fillWidth: true
        Layout.preferredHeight: pagina.alturaCampo

        font.pixelSize: pagina.compacto ? 13 : 15

        background: Rectangle {
            color: "#ffffff"
            radius: 5

            border.color: desplegable.activeFocus
                          ? "#607d8b" : "#c5cbd0"

            border.width: desplegable.activeFocus ? 2 : 1
        }

        indicator: Text {
            x: desplegable.width - width - 12
            y: (desplegable.height - height) / 2

            text: "▾"
            color: "#263238"
            font.pixelSize: 16
        }

        contentItem: Text {
            text: desplegable.displayText

            color: "#263238"
            font.bold: true
            font.pixelSize: pagina.compacto ? 13 : 15

            leftPadding: 8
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
                color: "#263238"
                font.pixelSize: pagina.compacto ? 13 : 15

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter

                elide: Text.ElideRight
            }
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
            spacing: pagina.compacto ? 10 : 16

            // TÍTULO

            Label {
                text: "Riego y clima · Invernadero " +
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

            // PESTAÑAS

            RowLayout {
                Layout.fillWidth: true
                spacing: 14

                Repeater {
                    model: ["Riego", "Clima"]

                    delegate: BotonAccion {
                        required property string modelData
                        required property int index

                        text: modelData
                        principal: pagina.pestana === index

                        Layout.preferredWidth:
                            pagina.compacto ? 115 : 150

                        onClicked: {
                            pagina.pestana = index
                            pagina.cambiosGuardados = false
                        }
                    }
                }
            }

            // ==================================
            // RIEGO
            // ==================================

            Rectangle {
                visible: pagina.pestana === 0

                Layout.fillWidth: true
                Layout.preferredHeight:
                    contenidoRiego.implicitHeight +
                    (pagina.compacto ? 24 : 36)

                color: "#ffffff"
                border.color: "#c5cbd0"
                radius: 5

                ColumnLayout {
                    id: contenidoRiego

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top

                    anchors.margins: pagina.compacto ? 12 : 18

                    spacing: pagina.compacto ? 10 : 20

                    GridLayout {
                        Layout.fillWidth: true

                        columns: 3
                        columnSpacing: pagina.compacto ? 20 : 40

                        Grupo {
                            Etiqueta {
                                text: "Sector de cultivo"
                            }

                            Desplegable {
                                model: ["Sector 1", "Sector 2"]

                                currentIndex: pagina.sectorSeleccionado

                                onActivated: function(index) {
                                    pagina.sectorSeleccionado = index
                                    pagina.cargarRiego()
                                }
                            }
                        }

                        Grupo {
                            Etiqueta {
                                text: "Humedad suelo"
                            }

                            Label {
                                Layout.preferredHeight: pagina.alturaCampo

                                text: pagina.datosRiego
                                      [pagina.invernaderoSeleccionado - 1]
                                      [pagina.sectorSeleccionado] + " %"

                                font.pixelSize: pagina.compacto ? 25 : 29
                                font.bold: true
                                color: "#263238"

                                verticalAlignment: Text.AlignVCenter
                            }
                        }

                        Grupo {
                            Etiqueta {
                                text: "Modo"
                            }

                            Lectura {
                                valor: "Automático"
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: "#c5cbd0"
                    }

                    Label {
                        text: "Programación de riego"

                        font.pixelSize: pagina.compacto ? 19 : 23
                        font.bold: true
                        color: "#263238"
                    }

                    GridLayout {
                        Layout.fillWidth: true

                        columns: 3
                        columnSpacing: pagina.compacto ? 20 : 40

                        Grupo {
                            Etiqueta {
                                text: "Hora de inicio"
                            }

                            Campo {
                                id: campoHora

                                text: "08:00"
                                inputMask: "99:99"

                                valido: pagina.horaValida

                                onTextEdited:
                                    pagina.cambiosGuardados = false
                            }

                            Ayuda {
                                text: pagina.horaValida
                                      ? "Formato HH:MM"
                                      : "Introduce una hora válida"

                                color: pagina.horaValida
                                       ? "#59636a" : "#a52222"
                            }
                        }

                        Grupo {
                            Etiqueta {
                                text: "Duración (min)"
                            }

                            Campo {
                                id: campoDuracion

                                text: "15"
                                inputMethodHints: Qt.ImhDigitsOnly

                                valido: pagina.duracionValida

                                validator: IntValidator {
                                    bottom: 1
                                    top: 180
                                }

                                onTextEdited:
                                    pagina.cambiosGuardados = false
                            }

                            Ayuda {
                                text: "Entre 1 y 180 min"

                                color: pagina.duracionValida
                                       ? "#59636a" : "#a52222"
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0
                        }
                    }

                    Ayuda {
                        text: "Los cambios se aplicarán tras la confirmación."
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        BotonAccion {
                            text: "Cancelar"
                            principal: false

                            Layout.preferredWidth:
                                pagina.compacto ? 140 : 180

                            onClicked: pagina.cargarRiego()
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        BotonAccion {
                            text: "Guardar cambios"

                            Layout.preferredWidth:
                                pagina.compacto ? 210 : 280

                            enabled: pagina.horaValida
                                     && pagina.duracionValida
                                     && pagina.riegoModificado

                            onClicked: confirmacion.open()
                        }
                    }

                    Ayuda {
                        visible: pagina.cambiosGuardados

                        text: "✓ Programación guardada localmente."
                        color: "#305b49"
                        font.bold: true
                    }
                }
            }

            // ==================================
            // CLIMA
            // ==================================

            Rectangle {
                visible: pagina.pestana === 1

                Layout.fillWidth: true

                Layout.preferredHeight:
                    contenidoClima.implicitHeight +
                    (pagina.compacto ? 24 : 40)

                color: "#ffffff"
                border.color: "#c5cbd0"
                radius: 5

                ColumnLayout {
                    id: contenidoClima

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top

                    anchors.margins: pagina.compacto ? 12 : 20

                    spacing: pagina.compacto ? 18 : 28

                    GridLayout {
                        Layout.fillWidth: true

                        columns: 2
                        columnSpacing: pagina.compacto ? 20 : 32

                        Grupo {
                            Etiqueta {
                                text: "Variable climática"
                            }

                            Desplegable {
                                model: pagina.variables

                                currentIndex: pagina.variableSeleccionada

                                onActivated: function(index) {
                                    pagina.variableSeleccionada = index
                                    pagina.cargarClima()
                                }
                            }
                        }

                        Grupo {
                            Etiqueta {
                                text: "Consigna actual"
                            }

                            Lectura {
                                valor: pagina.consignaActual +
                                       " " + pagina.unidadConsigna
                            }
                        }
                    }

                    GridLayout {
                        Layout.fillWidth: true

                        columns: 2
                        columnSpacing: pagina.compacto ? 20 : 32

                        Grupo {
                            Etiqueta {
                                text: "Nueva consigna (" +
                                      pagina.unidadConsigna + ")"
                            }

                            Campo {
                                id: campoConsigna

                                text: "24"

                                valido: pagina.consignaValida

                                inputMethodHints:
                                    Qt.ImhFormattedNumbersOnly

                                validator: RegularExpressionValidator {
                                    regularExpression:
                                        /^-?\d*([.,]\d{0,2})?$/
                                }

                                onTextEdited:
                                    pagina.cambiosGuardados = false
                            }

                            Ayuda {
                                text: "Rango de prueba: " +
                                      pagina.minimoConsigna + " a " +
                                      pagina.maximoConsigna + " " +
                                      pagina.unidadConsigna

                                color: pagina.consignaValida
                                       ? "#59636a" : "#a52222"
                            }
                        }

                        Grupo {
                            Etiqueta {
                                text: "Modo"
                            }

                            Lectura {
                                valor: "Automático"
                            }

                            Ayuda {
                                text: "Valor de ejemplo"
                            }
                        }
                    }

                    Item {
                        Layout.preferredHeight:
                            pagina.compacto ? 10 : 25
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        BotonAccion {
                            text: "Cancelar"
                            principal: false

                            Layout.preferredWidth:
                                pagina.compacto ? 180 : 260

                            onClicked: pagina.cargarClima()
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        BotonAccion {
                            text: "Revisar cambios"

                            Layout.preferredWidth:
                                pagina.compacto ? 230 : 310

                            enabled: pagina.consignaValida
                                     && pagina.climaModificado

                            onClicked: confirmacion.open()
                        }
                    }

                    Ayuda {
                        visible: pagina.cambiosGuardados

                        text: "✓ Consigna guardada localmente."
                        color: "#305b49"
                        font.bold: true
                    }
                }
            }
        }
    }

    // ==================================
    // CONFIRMACIÓN
    // ==================================

    Dialog {
        id: confirmacion

        anchors.centerIn: parent

        width: Math.min(460, pagina.width - 40)

        modal: true
        padding: 22

        closePolicy: Popup.NoAutoClose

        background: Rectangle {
            color: "#ffffff"
            border.color: "#c5cbd0"
            radius: 7
        }

        header: Label {
            text: "Confirmar cambios"

            padding: 20

            font.pixelSize: 21
            font.bold: true
            color: "#263238"
        }

        contentItem: ColumnLayout {
            spacing: 16

            Label {
                Layout.fillWidth: true

                text: pagina.pestana === 0
                      ? "¿Deseas confirmar la programación del riego?"
                      : "¿Deseas confirmar la nueva consigna climática?"

                font.pixelSize: 15
                color: "#263238"

                wrapMode: Text.WordWrap
            }

            Rectangle {
                Layout.fillWidth: true

                Layout.preferredHeight:
                    resumen.implicitHeight + 24

                color: "#f4f5f6"
                border.color: "#c5cbd0"
                radius: 5

                Label {
                    id: resumen

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 12

                    text: pagina.pestana === 0
                          ? "Invernadero " +
                            pagina.invernaderoSeleccionado +
                            "\nSector " +
                            (pagina.sectorSeleccionado + 1) +
                            "\nHora anterior: " +
                            pagina.programacionActual.hora +
                            "\nNueva hora: " +
                            campoHora.text +
                            "\nDuración anterior: " +
                            pagina.programacionActual.duracion + " min" +
                            "\nNueva duración: " +
                            campoDuracion.text + " min"

                          : "Invernadero " +
                            pagina.invernaderoSeleccionado +
                            "\n" +
                            pagina.variables[pagina.variableSeleccionada] +
                            "\nConsigna actual: " +
                            pagina.consignaActual + " " +
                            pagina.unidadConsigna +
                            "\nNueva consigna: " +
                            campoConsigna.text + " " +
                            pagina.unidadConsigna

                    font.pixelSize: 15
                    color: "#263238"

                    wrapMode: Text.WordWrap
                }
            }

            Ayuda {
                text: "El cambio se guardará en los datos locales de prueba."
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                BotonAccion {
                    text: "Cancelar"
                    principal: false

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1

                    onClicked: confirmacion.reject()
                }

                BotonAccion {
                    text: "Aceptar"

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1

                    enabled: pagina.pestana === 0
                             ? pagina.horaValida
                               && pagina.duracionValida
                               && pagina.riegoModificado
                             : pagina.consignaValida
                               && pagina.climaModificado

                    onClicked: confirmacion.accept()
                }
            }
        }

        onAccepted: {
            if (pagina.pestana === 0)
                pagina.guardarRiego()
            else
                pagina.guardarClima()
        }
    }
}