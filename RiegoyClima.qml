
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
    property int alturaCampo: compacto ? 44 : 50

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

    // FUNCIONES

    function cargarRiego() {
        var datos = programaciones
            [invernaderoSeleccionado - 1]
            [sectorSeleccionado]

        campoHora.text = datos.hora
        campoDuracion.text = String(datos.duracion)

        cambiosGuardados = false
    }

    function cargarClima() {
        campoConsigna.text = String(consignaActual)
        cambiosGuardados = false
    }

    function guardarRiego() {
        var copia = JSON.parse(
                    JSON.stringify(programaciones))

        copia[invernaderoSeleccionado - 1]
             [sectorSeleccionado] = {
                 hora: campoHora.text,
                 duracion: Number(campoDuracion.text)
             }

        programaciones = copia
        cambiosGuardados = true
    }

    function guardarClima() {
        var copia = JSON.parse(
                    JSON.stringify(consignas))

        copia[invernaderoSeleccionado - 1]
             [variableSeleccionada] =
                Number(campoConsigna.text.replace(",", "."))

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

    component BotonVerde: Button {
        id: botonVerde

        Layout.preferredHeight: pagina.alturaCampo

        background: Rectangle {
            radius: 5
            color: botonVerde.enabled
                   ? "#315c4d" : "#a8b5ae"
        }

        contentItem: Text {
            text: botonVerde.text
            color: "white"
            font.bold: true
            font.pixelSize: 14

            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    component BotonBlanco: Button {
        id: botonBlanco

        Layout.preferredHeight: pagina.alturaCampo

        background: Rectangle {
            radius: 5
            color: "white"
            border.color: "#c8d1cb"
        }

        contentItem: Text {
            text: botonBlanco.text
            color: "#252b28"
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
        color: "#252b28"

        wrapMode: Text.WordWrap
    }

    component Campo: TextField {
        Layout.fillWidth: true
        Layout.preferredHeight: pagina.alturaCampo

        font.pixelSize: pagina.compacto ? 14 : 16
        font.bold: true

        color: "#252b28"

        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter

        background: Rectangle {
            color: "white"
            radius: 5
            border.color: "#c8d1cb"
        }
    }

    component Desplegable: ComboBox {
        id: desplegable

        Layout.fillWidth: true
        Layout.preferredHeight: pagina.alturaCampo

        font.pixelSize: pagina.compacto ? 13 : 15

        background: Rectangle {
            color: "white"
            border.color: "#c8d1cb"
            radius: 5
        }

        indicator: Text {
            x: desplegable.width - width - 12
            y: (desplegable.height - height) / 2

            text: "▾"
            color: "#252b28"
            font.pixelSize: 13
        }

        contentItem: Text {
            text: desplegable.displayText

            color: "#252b28"
            font.bold: true
            font.pixelSize: pagina.compacto ? 13 : 15

            leftPadding: 8
            rightPadding: 22

            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter

            elide: Text.ElideRight
        }

        delegate: ItemDelegate {
            required property string modelData
            required property int index

            width: desplegable.width
            height: 44

            contentItem: Text {
                text: modelData
                color: "#252b28"

                font.pixelSize:
                    pagina.compacto ? 13 : 15

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter

                elide: Text.ElideRight
            }

            highlighted:
                desplegable.highlightedIndex === index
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

            spacing: pagina.compacto ? 10 : 16

            // TÍTULO

            Label {
                text: "Riego y clima · Invernadero " +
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

            // PESTAÑAS RIEGO Y CLIMA

            RowLayout {
                Layout.fillWidth: true
                spacing: 14

                Repeater {
                    model: ["Riego", "Clima"]

                    delegate: Button {
                        id: pestanaBoton

                        required property string modelData
                        required property int index

                        text: modelData

                        Layout.preferredWidth:
                            pagina.compacto ? 115 : 150

                        Layout.preferredHeight:
                            pagina.alturaCampo

                        onClicked: {
                            pagina.pestana = index
                            pagina.cambiosGuardados = false
                        }

                        background: Rectangle {
                            radius: 5

                            color: pagina.pestana === index
                                   ? "#315c4d" : "white"

                            border.color: "#c8d1cb"
                        }

                        contentItem: Text {
                            text: pestanaBoton.text

                            color: pagina.pestana === index
                                   ? "white" : "#252b28"

                            font.bold: true
                            font.pixelSize: 15

                            horizontalAlignment:
                                Text.AlignHCenter

                            verticalAlignment:
                                Text.AlignVCenter
                        }
                    }
                }
            }

            // ====================================
            // PESTAÑA RIEGO
            // ====================================

            Rectangle {
                visible: pagina.pestana === 0

                Layout.fillWidth: true

                Layout.preferredHeight:
                    contenidoRiego.implicitHeight +
                    (pagina.compacto ? 24 : 36)

                color: "white"
                border.color: "#c8d1cb"
                radius: 5

                ColumnLayout {
                    id: contenidoRiego

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top

                    anchors.margins:
                        pagina.compacto ? 12 : 18

                    spacing: pagina.compacto ? 10 : 20

                    // SECTOR, HUMEDAD Y MODO

                    GridLayout {
                        Layout.fillWidth: true

                        columns: 3
                        columnSpacing:
                            pagina.compacto ? 20 : 40

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0

                            spacing: 7

                            Etiqueta {
                                text: "Sector de cultivo"
                            }

                            Desplegable {
                                id: selectorSector

                                model: ["Sector 1", "Sector 2"]

                                currentIndex:
                                    pagina.sectorSeleccionado

                                onActivated: function(index) {
                                    pagina.sectorSeleccionado =
                                            index

                                    pagina.cargarRiego()
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0

                            spacing: 7

                            Etiqueta {
                                text: "Humedad suelo"
                            }

                            Label {
                                Layout.preferredHeight:
                                    pagina.alturaCampo

                                text: pagina.datosRiego
                                      [pagina.invernaderoSeleccionado - 1]
                                      [pagina.sectorSeleccionado]
                                      + " %"

                                font.pixelSize:
                                    pagina.compacto ? 25 : 29

                                font.bold: true
                                color: "#252b28"

                                verticalAlignment:
                                    Text.AlignVCenter
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0

                            spacing: 7

                            Etiqueta {
                                text: "Modo"
                            }

                            Label {
                                Layout.preferredHeight:
                                    pagina.alturaCampo

                                text: "Automático"

                                font.pixelSize:
                                    pagina.compacto ? 17 : 20

                                font.bold: true
                                color: "#252b28"

                                verticalAlignment:
                                    Text.AlignVCenter
                            }
                        }
                    }

                    // LÍNEA SEPARADORA

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1

                        color: "#c8d1cb"
                    }

                    // PROGRAMACIÓN DEL RIEGO

                    Label {
                        text: "Programación de riego"

                        font.pixelSize:
                            pagina.compacto ? 19 : 23

                        font.bold: true
                        color: "#252b28"
                    }

                    GridLayout {
                        Layout.fillWidth: true

                        columns: 3
                        columnSpacing:
                            pagina.compacto ? 20 : 40

                        // HORA DE INICIO

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0

                            spacing: 7

                            Etiqueta {
                                text: "Hora de inicio"
                            }

                            Campo {
                                id: campoHora

                                text: "08:00"
                                placeholderText: "HH:MM"
                                inputMask: "99:99"

                                validator: RegularExpressionValidator {
                                    regularExpression:
                                        /^([01][0-9]|2[0-3]):[0-5][0-9]$/
                                }

                                onTextEdited: {
                                    pagina.cambiosGuardados = false
                                }
                            }
                        }

                        // DURACIÓN

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0

                            spacing: 7

                            Etiqueta {
                                text: "Duración (min)"
                            }

                            Campo {
                                id: campoDuracion

                                text: "15"

                                inputMethodHints:
                                    Qt.ImhDigitsOnly

                                validator: IntValidator {
                                    bottom: 1
                                    top: 180
                                }

                                onTextEdited: {
                                    pagina.cambiosGuardados = false
                                }
                            }
                        }

                        // TERCERA COLUMNA VACÍA

                        Item {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0
                        }
                    }

                    Label {
                        Layout.fillWidth: true

                        text: "Los cambios se aplicarán tras la confirmación."

                        font.pixelSize:
                            pagina.compacto ? 12 : 15

                        color: "#252b28"
                        wrapMode: Text.WordWrap
                    }

                    Item {
                        Layout.preferredHeight:
                            pagina.compacto ? 2 : 16
                    }

                    // BOTONES INFERIORES

                    RowLayout {
                        Layout.fillWidth: true

                        BotonBlanco {
                            text: "Cancelar"

                            Layout.preferredWidth:
                                pagina.compacto ? 140 : 180

                            onClicked: pagina.cargarRiego()
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        BotonVerde {
                            text: "Guardar cambios"

                            Layout.preferredWidth:
                                pagina.compacto ? 210 : 280

                            enabled:
                                campoHora.acceptableInput &&
                                campoDuracion.acceptableInput

                            onClicked: confirmacion.open()
                        }
                    }

                    Label {
                        visible: pagina.cambiosGuardados

                        text: "✓ Cambios confirmados en modo demostración."

                        color: "#315c4d"
                        font.bold: true
                        font.pixelSize: 13
                    }
                }
            }

            // ====================================
            // PESTAÑA CLIMA
            // ====================================

            Rectangle {
                visible: pagina.pestana === 1

                Layout.fillWidth: true

                Layout.preferredHeight:
                    contenidoClima.implicitHeight +
                    (pagina.compacto ? 24 : 40)

                color: "white"
                border.color: "#c8d1cb"
                radius: 5

                ColumnLayout {
                    id: contenidoClima

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top

                    anchors.margins:
                        pagina.compacto ? 12 : 20

                    spacing: pagina.compacto ? 18 : 28

                    // VARIABLE Y CONSIGNA ACTUAL

                    GridLayout {
                        Layout.fillWidth: true

                        columns: 2
                        columnSpacing:
                            pagina.compacto ? 20 : 32

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0

                            spacing: 7

                            Etiqueta {
                                text: "Variable climática"
                            }

                            Desplegable {
                                id: selectorVariable

                                model: pagina.variables

                                currentIndex:
                                    pagina.variableSeleccionada

                                onActivated: function(index) {
                                    pagina.variableSeleccionada =
                                            index

                                    pagina.cargarClima()
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0

                            spacing: 7

                            Etiqueta {
                                text: "Consigna actual"
                            }

                            Rectangle {
                                Layout.fillWidth: true

                                Layout.preferredHeight:
                                    pagina.alturaCampo

                                color: "white"
                                border.color: "#c8d1cb"
                                radius: 5

                                Label {
                                    anchors.fill: parent

                                    text: pagina.consignaActual +
                                          " " +
                                          pagina.unidadConsigna

                                    font.pixelSize:
                                        pagina.compacto ? 14 : 16

                                    font.bold: true
                                    color: "#252b28"

                                    horizontalAlignment:
                                        Text.AlignHCenter

                                    verticalAlignment:
                                        Text.AlignVCenter
                                }
                            }
                        }
                    }

                    // NUEVA CONSIGNA Y MODO

                    GridLayout {
                        Layout.fillWidth: true

                        columns: 2
                        columnSpacing:
                            pagina.compacto ? 20 : 32

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0

                            spacing: 7

                            Etiqueta {
                                text: "Nueva consigna"
                            }

                            Rectangle {
                                Layout.fillWidth: true

                                Layout.preferredHeight:
                                    pagina.alturaCampo

                                color: "white"
                                border.color: "#c8d1cb"
                                radius: 5

                                RowLayout {
                                    anchors.centerIn: parent
                                    spacing: 4

                                    TextField {
                                        id: campoConsigna

                                        Layout.preferredWidth: 65

                                        Layout.preferredHeight:
                                            pagina.alturaCampo - 4

                                        text: "24"

                                        font.pixelSize:
                                            pagina.compacto ? 14 : 16

                                        font.bold: true
                                        color: "#252b28"

                                        horizontalAlignment:
                                            Text.AlignRight

                                        verticalAlignment:
                                            Text.AlignVCenter

                                        background: Rectangle {
                                            color: "transparent"
                                        }

                                        validator: DoubleValidator {
                                            bottom:
                                                pagina.unidadConsigna === "°C"
                                                ? -20 : 0

                                            top:
                                                pagina.unidadConsigna === "W/m²"
                                                ? 1500
                                                : pagina.unidadConsigna === "%"
                                                  ? 100 : 60

                                            decimals: 2
                                            notation:
                                                DoubleValidator.StandardNotation
                                        }

                                        onTextEdited: {
                                            pagina.cambiosGuardados =
                                                    false
                                        }
                                    }

                                    Label {
                                        text: pagina.unidadConsigna

                                        font.pixelSize:
                                            pagina.compacto ? 14 : 16

                                        font.bold: true
                                        color: "#252b28"
                                    }
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0

                            Item {
                                Layout.preferredHeight:
                                    pagina.compacto ? 15 : 20
                            }

                            Label {
                                Layout.fillWidth: true

                                Layout.preferredHeight:
                                    pagina.alturaCampo

                                text: "Modo: AUTOMÁTICO · Valor de ejemplo"

                                font.pixelSize:
                                    pagina.compacto ? 13 : 16

                                font.bold: true
                                color: "#252b28"

                                wrapMode: Text.WordWrap

                                verticalAlignment:
                                    Text.AlignVCenter
                            }
                        }
                    }

                    // ESPACIO ANTES DE LOS BOTONES

                    Item {
                        Layout.preferredHeight:
                            pagina.compacto ? 20 : 36
                    }

                    // BOTONES INFERIORES

                    RowLayout {
                        Layout.fillWidth: true

                        BotonBlanco {
                            text: "Cancelar"

                            Layout.preferredWidth:
                                pagina.compacto ? 180 : 260

                            onClicked: pagina.cargarClima()
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        BotonVerde {
                            text: "Revisar cambios"

                            Layout.preferredWidth:
                                pagina.compacto ? 230 : 310

                            enabled:
                                campoConsigna.acceptableInput &&
                                campoConsigna.text.length > 0

                            onClicked: confirmacion.open()
                        }
                    }

                    Label {
                        visible: pagina.cambiosGuardados

                        text: "✓ Cambios confirmados en modo demostración."

                        color: "#315c4d"
                        font.bold: true
                        font.pixelSize: 13
                    }
                }
            }
        }
    }

    // ====================================
    // VENTANA DE CONFIRMACIÓN
    // ====================================

    Dialog {
        id: confirmacion

        anchors.centerIn: parent

        width: Math.min(460, pagina.width - 40)

        modal: true
        padding: 22

        closePolicy: Popup.NoAutoClose

        background: Rectangle {
            color: "white"
            border.color: "#c8d1cb"
            radius: 7
        }

        header: Label {
            text: "Confirmar cambios"

            padding: 20

            font.pixelSize: 21
            font.bold: true
            color: "#252b28"
        }

        contentItem: ColumnLayout {
            spacing: 16

            Label {
                Layout.fillWidth: true

                text: pagina.pestana === 0
                      ? "¿Deseas confirmar la programación del riego?"
                      : "¿Deseas confirmar la nueva consigna climática?"

                font.pixelSize: 15
                color: "#252b28"

                wrapMode: Text.WordWrap
            }

            Rectangle {
                Layout.fillWidth: true

                Layout.preferredHeight:
                    resumen.implicitHeight + 24

                color: "#f7f8f7"
                border.color: "#c8d1cb"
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
                            "\nHora de inicio: " +
                            campoHora.text +
                            "\nDuración: " +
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
                    color: "#252b28"

                    wrapMode: Text.WordWrap
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                BotonBlanco {
                    text: "Cancelar"

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1

                    onClicked: confirmacion.reject()
                }

                BotonVerde {
                    text: "Aceptar"

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1

                    onClicked: confirmacion.accept()
                }
            }
        }

        onAccepted: {
            if (pagina.pestana === 0) {
                pagina.guardarRiego()
            } else {
                pagina.guardarClima()
            }
        }
    }
}
