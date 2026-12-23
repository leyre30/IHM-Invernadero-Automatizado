// Actuadores.qml — modo manual/automático y control (RF-09, RF-10).
// Práctica S8: ComboBox, Slider y validación.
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

    // DATOS DE LOS EQUIPOS

    property var invernaderos: []

    property var equiposActuales:
        invernaderos[invernaderoSeleccionado - 1].listaEquipos

    property int equipoSeleccionado: 0
    property int invernaderoControl: 1

    property var equipoControl:
        invernaderos[invernaderoControl - 1]
            .listaEquipos[equipoSeleccionado]

    property int valorTemporal: 0
    property bool accionTemporal: false

    property string mensaje: ""
    property bool error: false
    property bool ordenPendiente: false

    // FUNCIONES

    function textoEstado(equipo) {
        if (!equipo.disponible)
            return "? Sin datos"

        return (equipo.averiado ? "⚠ " : "") + equipo.estado
    }

    function mostrarResultado(correcto, texto) {
        error = !correcto
        mensaje = correcto
                  ? "✓ " + texto
                  : "⚠ No se ha podido realizar la operación."
    }

    function cambiarModo(indice, nuevoModo) {
        var correcto = supervisor.cambiarModo(
            invernaderoSeleccionado, indice, nuevoModo === "Manual"
        )

        mostrarResultado(
            correcto,
            equiposActuales[indice].nombre + ": modo " +
            nuevoModo.toLowerCase() + "."
        )
    }

    function abrirControl(indice) {
        var equipo = equiposActuales[indice]

        if (!equipo.disponible || equipo.averiado || equipo.modo !== "Manual")
            return

        invernaderoControl = invernaderoSeleccionado
        equipoSeleccionado = indice

        if (equipo.porcentual) {
            valorTemporal = equipo.valor
            campoPorcentaje.text = String(valorTemporal)
        } else {
            accionTemporal = equipo.valor
        }

        mensaje = ""
        dialogoControl.open()
    }

    function aplicarControl() {
        var equipo = equipoControl

        if (!equipo.disponible || equipo.averiado || equipo.modo !== "Manual")
            return

        if (equipo.porcentual && !campoPorcentaje.acceptableInput)
            return

        var inv = invernaderoControl
        var indice = equipoSeleccionado
        var valor = equipo.porcentual ? Number(campoPorcentaje.text)
                                     : (accionTemporal ? 1 : 0)
        error = false
        mensaje = "Orden enviada: " + equipo.nombre + "."
        ordenPendiente = true
        Qt.callLater(function() {
            var correcto = supervisor.controlar(inv, indice, valor)
            ordenPendiente = false
            var confirmado = pagina.invernaderos[inv - 1].listaEquipos[indice]
            mostrarResultado(correcto, confirmado.nombre + ": estado confirmado · "
                             + confirmado.estado.toLowerCase() + ".")
        })
    }

    onInvernaderoSeleccionadoChanged: mensaje = ""

    // COMPONENTE BOTÓN

    component BotonAccion: Button {
        id: boton

        property bool principal: true

        Layout.preferredHeight: 48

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
            font.pixelSize: pagina.compacto ? 13 : 14

            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    // COMPONENTE DESPLEGABLE

    component Desplegable: ComboBox {
        id: desplegable

        Layout.preferredHeight: 48

        background: Rectangle {
            radius: 5

            color: desplegable.enabled
                   ? "#ffffff" : "#e2e5e7"

            border.color: desplegable.activeFocus
                          ? "#607d8b" : "#c5cbd0"

            border.width: desplegable.activeFocus ? 2 : 1
        }

        indicator: Text {
            x: desplegable.width - width - 10
            y: (desplegable.height - height) / 2

            text: "▾"
            font.pixelSize: 15

            color: desplegable.enabled
                   ? "#263238" : "#68747b"
        }

        contentItem: Text {
            text: desplegable.displayText

            font.pixelSize: pagina.compacto ? 13 : 14

            color: desplegable.enabled
                   ? "#263238" : "#68747b"

            leftPadding: 5
            rightPadding: 20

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
            }
        }
    }

    // COMPONENTE FILA DE ACTUADOR

    component FilaActuador: RowLayout {
        id: fila

        property var equipo
        property int indice: 0

        Layout.fillWidth: true
        Layout.preferredHeight: pagina.compacto ? 54 : 62

        spacing: 12

        // EQUIPO

        Label {
            text: fila.equipo.nombre

            Layout.preferredWidth: pagina.compacto ? 130 : 175
            Layout.minimumWidth: 0
            Layout.fillWidth: true

            font.pixelSize: pagina.compacto ? 13 : 15
            font.bold: true
            color: "#263238"

            wrapMode: Text.WordWrap
        }

        // ESTADO REAL

        Item {
            Layout.preferredWidth: pagina.compacto ? 115 : 160
            Layout.minimumWidth: 0
            Layout.fillWidth: true
            Layout.preferredHeight: 40

            Rectangle {
                anchors.fill: parent
                anchors.rightMargin: 8

                visible: fila.equipo.averiado

                color: "#fff1d5"
                border.color: "#d5a84d"
                radius: 5
            }

            Label {
                anchors.fill: parent
                anchors.leftMargin: 5

                text: pagina.textoEstado(fila.equipo)

                font.pixelSize: pagina.compacto ? 13 : 15
                font.bold: fila.equipo.averiado

                color: fila.equipo.averiado
                       ? "#805a16" : "#263238"

                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.WordWrap
            }
        }

        // MODO AUTOMÁTICO / MANUAL

        Desplegable {
            Layout.preferredWidth: pagina.compacto ? 125 : 155
            Layout.minimumWidth: 0
            Layout.fillWidth: true

            model: ["Automático", "Manual"]

            enabled: !pagina.ordenPendiente && !fila.equipo.averiado
                     && fila.equipo.disponible

            currentIndex:
                fila.equipo.modo === "Manual" ? 1 : 0

            onActivated: function(index) {
                pagina.cambiarModo(
                    fila.indice,
                    index === 1 ? "Manual" : "Automático"
                )
            }
        }

        // CONTROL MANUAL

        BotonAccion {
            text: "Control"

            Layout.preferredWidth:
                pagina.compacto ? 100 : 125

            enabled: !pagina.ordenPendiente && fila.equipo.modo === "Manual"
                     && !fila.equipo.averiado
                     && fila.equipo.disponible

            onClicked: pagina.abrirControl(fila.indice)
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

            spacing: pagina.compacto ? 10 : 20

            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                Label {
                    text: "Actuadores · Invernadero " +
                          pagina.invernaderoSeleccionado

                    font.pixelSize: pagina.compacto ? 24 : 29
                    font.bold: true
                    color: "#263238"
                }

                // Resultado de la última acción

                Label {
                    Layout.fillWidth: true

                    text: pagina.mensaje

                    font.pixelSize: pagina.compacto ? 13 : 15
                    font.bold: true
                    color: pagina.error ? "#a52222" : pagina.ordenPendiente ? "#37474F" : "#305b49"

                    horizontalAlignment: Text.AlignRight
                    wrapMode: Text.WordWrap
                }
            }

            SelectorInvernadero {
                seleccionado: pagina.invernaderoSeleccionado
                compacto: pagina.compacto

                onInvernaderoCambiado: function(numero) {
                    pagina.cambiarInvernadero(numero)
                }
            }

            // TABLA

            Rectangle {
                Layout.fillWidth: true

                implicitHeight: tablaContenido.implicitHeight +
                                (pagina.compacto ? 20 : 32)

                color: "#ffffff"
                border.color: "#c5cbd0"
                radius: 7

                ColumnLayout {
                    id: tablaContenido

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top

                    anchors.margins:
                        pagina.compacto ? 10 : 16

                    spacing: 0

                    // CABECERA

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40

                        spacing: 12

                        Repeater {
                            model: ["Equipo", "Estado", "Modo", "Acción"]

                            delegate: Label {
                                required property int index
                                required property string modelData

                                text: modelData

                                Layout.fillWidth: index !== 3
                                Layout.minimumWidth: 0

                                Layout.preferredWidth:
                                    pagina.compacto
                                    ? [130, 115, 125, 100][index]
                                    : [175, 160, 155, 125][index]

                                font.pixelSize:
                                    pagina.compacto ? 13 : 15

                                font.bold: true
                                color: "#263238"
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: "#c5cbd0"
                    }

                    // FILAS

                    Repeater {
                        // Número de equipos: así las filas no se
                        // vuelven a crear cada vez que llegan datos
                        model: pagina.equiposActuales.length

                        delegate: ColumnLayout {
                            required property int index

                            Layout.fillWidth: true
                            spacing: 0

                            FilaActuador {
                                equipo: pagina.equiposActuales[index]
                                indice: index
                            }

                            Rectangle {
                                visible: index <
                                         pagina.equiposActuales.length - 1

                                Layout.fillWidth: true
                                Layout.preferredHeight: 1

                                color: "#c5cbd0"
                            }
                        }
                    }
                }
            }

            // INFORMACIÓN INFERIOR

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

                    text: "El control manual solo está disponible " +
                          "en modo manual y sin averías."

                    font.pixelSize: pagina.compacto ? 12 : 13
                    color: "#59636a"

                    verticalAlignment: Text.AlignVCenter
                    wrapMode: Text.WordWrap
                }
            }

        }
    }

    // VENTANA DE CONTROL MANUAL

    Dialog {
        id: dialogoControl

        anchors.centerIn: parent

        width: Math.min(pagina.width - 40, 480)

        modal: true
        padding: 22

        closePolicy: Popup.NoAutoClose

        background: Rectangle {
            color: "#ffffff"
            border.color: "#c5cbd0"
            radius: 7
        }

        header: Label {
            text: "Control manual · " +
                  pagina.equipoControl.nombre

            padding: 20

            font.pixelSize: 21
            font.bold: true
            color: "#263238"

            wrapMode: Text.WordWrap
        }

        contentItem: ColumnLayout {
            spacing: 14

            Label {
                Layout.fillWidth: true

                text: "Invernadero " +
                      pagina.invernaderoControl

                font.pixelSize: 15
                font.bold: true
                color: "#263238"
            }

            // ESTADO ACTUAL

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 48

                color: "#f0f2f3"
                border.color: "#c5cbd0"
                radius: 5

                Label {
                    anchors.fill: parent

                    text: "Estado actual: " +
                          pagina.textoEstado(pagina.equipoControl)

                    font.pixelSize: 15
                    font.bold: true
                    color: "#263238"

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            // EQUIPOS BINARIOS

            Label {
                visible: !pagina.equipoControl.porcentual

                text: "Acción solicitada"

                font.pixelSize: 14
                font.bold: true
                color: "#263238"
            }

            Desplegable {
                id: selectorAccion

                visible: !pagina.equipoControl.porcentual

                Layout.fillWidth: true

                model: pagina.equipoControl.tipo === "valvula"
                       ? ["Abrir", "Cerrar"]
                       : ["Encender", "Apagar"]

                currentIndex: pagina.accionTemporal ? 0 : 1

                onActivated: function(index) {
                    pagina.accionTemporal = index === 0
                }
            }

            // EQUIPOS PORCENTUALES

            Label {
                visible: pagina.equipoControl.porcentual

                text: pagina.equipoControl.nombre === "Ventanas"
                      ? "Nueva apertura"
                      : "Nuevo despliegue"

                font.pixelSize: 14
                font.bold: true
                color: "#263238"
            }

            Slider {
                id: deslizador

                visible: pagina.equipoControl.porcentual

                Layout.fillWidth: true
                Layout.preferredHeight: 48

                from: 0
                to: 100
                stepSize: 1

                value: pagina.valorTemporal

                onMoved: {
                    pagina.valorTemporal = Math.round(value)

                    campoPorcentaje.text =
                        String(pagina.valorTemporal)
                }

                background: Rectangle {
                    x: deslizador.leftPadding

                    y: deslizador.topPadding +
                       (deslizador.availableHeight - height) / 2

                    width: deslizador.availableWidth
                    height: 6
                    radius: 3

                    color: "#d5dce0"

                    Rectangle {
                        width: deslizador.visualPosition *
                               parent.width

                        height: parent.height
                        radius: 3
                        color: "#34454d"
                    }
                }

                handle: Rectangle {
                    x: deslizador.leftPadding +
                       deslizador.visualPosition *
                       (deslizador.availableWidth - width)

                    y: deslizador.topPadding +
                       (deslizador.availableHeight - height) / 2

                    width: 30
                    height: 30
                    radius: 15

                    color: deslizador.pressed
                           ? "#263238" : "#34454d"

                    border.color: "#ffffff"
                    border.width: 2
                }
            }

            RowLayout {
                visible: pagina.equipoControl.porcentual

                Layout.alignment: Qt.AlignHCenter

                TextField {
                    id: campoPorcentaje

                    Layout.preferredWidth: 90
                    Layout.preferredHeight: 48

                    text: "0"

                    font.pixelSize: 20
                    font.bold: true
                    color: "#263238"

                    horizontalAlignment: Text.AlignHCenter
                    selectByMouse: true

                    inputMethodHints: Qt.ImhDigitsOnly

                    validator: IntValidator {
                        bottom: 0
                        top: 100
                    }

                    onTextEdited: {
                        if (acceptableInput)
                            pagina.valorTemporal = Number(text)
                    }

                    background: Rectangle {
                        color: "#ffffff"
                        radius: 5

                        border.color:
                            !campoPorcentaje.acceptableInput
                            ? "#c62828"
                            : campoPorcentaje.activeFocus
                              ? "#607d8b" : "#c5cbd0"
                    }
                }

                Label {
                    text: "%"
                    font.pixelSize: 20
                    font.bold: true
                    color: "#263238"
                }
            }

            Label {
                visible: pagina.equipoControl.porcentual

                Layout.fillWidth: true

                text: "Introduce un valor entre 0 y 100 %."

                font.pixelSize: 13

                color: campoPorcentaje.acceptableInput
                       ? "#59636a" : "#a52222"
            }

            Label {
                Layout.fillWidth: true

                text: "La orden se enviará al equipo al confirmar."

                color: "#59636a"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }

            // BOTONES

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                BotonAccion {
                    text: "Cancelar"
                    principal: false

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1

                    onClicked: dialogoControl.reject()
                }

                BotonAccion {
                    text: "Aceptar"

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1

                    enabled: !pagina.equipoControl.averiado
                             && pagina.equipoControl.disponible
                             && pagina.equipoControl.modo === "Manual"
                             && (
                                 pagina.equipoControl.porcentual
                                 ? campoPorcentaje.acceptableInput
                                   && Number(campoPorcentaje.text)
                                      !== pagina.equipoControl.valor
                                 : pagina.accionTemporal
                                   !== pagina.equipoControl.valor
                             )

                    onClicked: dialogoControl.accept()
                }
            }
        }

        onAccepted: pagina.aplicarControl()
    }
}
