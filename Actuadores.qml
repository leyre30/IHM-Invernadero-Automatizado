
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

    // MODOS
    property string modoBomba: "Automático"
    property string modoValvula: "Manual"
    property string modoVentanas: "Automático"
    property string modoCalefaccion: "Automático"
    property string modoMallas: "Automático"

    // ESTADOS
    property bool bombaEncendida: true
    property bool valvulaAbierta: true
    property int ventanasApertura: 30
    property bool calefaccionActiva: false
    property int mallasApertura: 50

    // FALLO DE DEMOSTRACIÓN
    property bool bombaAveriada: invernaderoSeleccionado === 3

    property string equipoSeleccionado: ""
    property int valorTemporal: 0
    property string accionSeleccionada: ""

    // ABRIR CONTROL
    function abrirControl(equipo) {
        equipoSeleccionado = equipo

        if (equipo === "Bomba 1")
            accionSeleccionada = bombaEncendida ? "Encender" : "Apagar"

        else if (equipo === "Válvula 1")
            accionSeleccionada = valvulaAbierta ? "Abrir" : "Cerrar"

        else if (equipo === "Calefacción")
            accionSeleccionada = calefaccionActiva ? "Encender" : "Apagar"

        else if (equipo === "Ventanas")
            valorTemporal = ventanasApertura

        else if (equipo === "Mallas")
            valorTemporal = mallasApertura

        dialogoControl.open()
    }

    // APLICAR CONTROL
    function aplicarControl() {
        if (equipoSeleccionado === "Bomba 1") {
            if (!bombaAveriada)
                bombaEncendida = accionSeleccionada === "Encender"
        }

        else if (equipoSeleccionado === "Válvula 1")
            valvulaAbierta = accionSeleccionada === "Abrir"

        else if (equipoSeleccionado === "Calefacción")
            calefaccionActiva = accionSeleccionada === "Encender"

        else if (equipoSeleccionado === "Ventanas")
            ventanasApertura = valorTemporal

        else if (equipoSeleccionado === "Mallas")
            mallasApertura = valorTemporal
    }

    // FILA REUTILIZABLE
    component FilaActuador: RowLayout {
        id: fila

        property string equipo: ""
        property string estado: ""
        property string modo: "Automático"
        property bool bloqueado: false

        signal controlSolicitado(string nombreEquipo)
        signal modoCambiado(string nuevoModo)

        Layout.fillWidth: true
        Layout.preferredHeight: pagina.compacto ? 48 : 58

        spacing: 12

        Label {
            text: fila.equipo

            Layout.preferredWidth: pagina.compacto ? 130 : 175
            Layout.minimumWidth: 0
            Layout.fillWidth: true

            font.pixelSize: pagina.compacto ? 13 : 15
            font.bold: true
            color: "#252b28"

            verticalAlignment: Text.AlignVCenter
        }

        Label {
            text: fila.estado

            Layout.preferredWidth: pagina.compacto ? 115 : 160
            Layout.minimumWidth: 0
            Layout.fillWidth: true

            font.pixelSize: pagina.compacto ? 13 : 15
            color: fila.bloqueado ? "#956a20" : "#252b28"

            verticalAlignment: Text.AlignVCenter
        }

        ComboBox {
            id: selectorModo

            Layout.preferredWidth: pagina.compacto ? 125 : 155
            Layout.minimumWidth: 0
            Layout.fillWidth: true
            Layout.preferredHeight: pagina.compacto ? 44 : 42

            model: ["Automático", "Manual"]

            currentIndex: fila.modo === "Manual" ? 1 : 0

            onActivated: function(index) {
                fila.modoCambiado(
                    index === 1 ? "Manual" : "Automático"
                )
            }

            contentItem: Text {
                text: selectorModo.displayText

                font.pixelSize: pagina.compacto ? 13 : 14
                color: "#252b28"

                rightPadding: 18

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter

                elide: Text.ElideRight
            }

            delegate: ItemDelegate {
                width: selectorModo.width
                height: 44

                contentItem: Text {
                    text: modelData

                    font.pixelSize: 14
                    color: "#252b28"

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        Item {
            Layout.preferredWidth: pagina.compacto ? 100 : 125
            Layout.preferredHeight: pagina.compacto ? 44 : 42

            Button {
                id: botonControl

                anchors.fill: parent

                visible: fila.modo === "Manual" ||
                         fila.bloqueado

                enabled: !fila.bloqueado

                text: fila.bloqueado ? "Averiada" : "Control"

                onClicked: {
                    fila.controlSolicitado(fila.equipo)
                }

                background: Rectangle {
                    color: botonControl.enabled
                           ? "#315c4d" : "#eeeeee"

                    border.color: "#c8d1cb"
                    radius: 5
                }

                contentItem: Text {
                    text: botonControl.text

                    color: botonControl.enabled
                           ? "white" : "#777777"

                    font.bold: true
                    font.pixelSize: pagina.compacto ? 13 : 14

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Label {
                anchors.centerIn: parent

                visible: fila.modo === "Automático" &&
                         !fila.bloqueado

                text: "—"
                color: "#888888"
                font.pixelSize: 17
            }
        }
    }

    // INTERFAZ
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

            Label {
                text: "Actuadores · Invernadero " +
                      pagina.invernaderoSeleccionado

                font.pixelSize: pagina.compacto ? 24 : 29
                font.bold: true
                color: "#252b28"
            }

            SelectorInvernadero {
                seleccionado: pagina.invernaderoSeleccionado
                compacto: pagina.compacto

                onInvernaderoCambiado: function(numero) {
                    pagina.cambiarInvernadero(numero)
                }
            }

            // TABLA DE ACTUADORES
            Rectangle {
                Layout.fillWidth: true

                implicitHeight: tablaContenido.implicitHeight +
                                (pagina.compacto ? 20 : 32)

                color: "white"
                border.color: "#c8d1cb"
                radius: 7

                ColumnLayout {
                    id: tablaContenido

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top

                    anchors.margins: pagina.compacto ? 10 : 16

                    spacing: 0

                    // CABECERA DE LA TABLA
                    RowLayout {
                        Layout.fillWidth: true

                        Layout.preferredHeight:
                            pagina.compacto ? 36 : 42

                        spacing: 12

                        Label {
                            text: "Equipo"

                            Layout.fillWidth: true
                            Layout.minimumWidth: 0

                            Layout.preferredWidth:
                                pagina.compacto ? 130 : 175

                            font.pixelSize: pagina.compacto ? 13 : 15
                            font.bold: true
                            color: "#252b28"
                        }

                        Label {
                            text: "Estado"

                            Layout.fillWidth: true
                            Layout.minimumWidth: 0

                            Layout.preferredWidth:
                                pagina.compacto ? 115 : 160

                            font.pixelSize: pagina.compacto ? 13 : 15
                            font.bold: true
                            color: "#252b28"
                        }

                        Label {
                            text: "Modo"

                            Layout.fillWidth: true
                            Layout.minimumWidth: 0

                            Layout.preferredWidth:
                                pagina.compacto ? 125 : 155

                            font.pixelSize: pagina.compacto ? 13 : 15
                            font.bold: true
                            color: "#252b28"
                        }

                        Label {
                            text: "Acción"

                            Layout.preferredWidth:
                                pagina.compacto ? 100 : 125

                            font.pixelSize: pagina.compacto ? 13 : 15
                            font.bold: true
                            color: "#252b28"
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: "#c8d1cb"
                    }

                    // BOMBA
                    FilaActuador {
                        equipo: "Bomba 1"

                        estado: pagina.bombaAveriada ? "⚠ Averiada" :
                                pagina.bombaEncendida ? "Encendida" : "Apagada"

                        modo: pagina.modoBomba
                        bloqueado: pagina.bombaAveriada

                        onModoCambiado: function(nuevoModo) {
                            pagina.modoBomba = nuevoModo
                        }

                        onControlSolicitado: function(nombreEquipo) {
                            pagina.abrirControl(nombreEquipo)
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: "#c8d1cb"
                    }

                    // VÁLVULA
                    FilaActuador {
                        equipo: "Válvula 1"

                        estado: pagina.valvulaAbierta
                                ? "Abierta" : "Cerrada"

                        modo: pagina.modoValvula

                        onModoCambiado: function(nuevoModo) {
                            pagina.modoValvula = nuevoModo
                        }

                        onControlSolicitado: function(nombreEquipo) {
                            pagina.abrirControl(nombreEquipo)
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: "#c8d1cb"
                    }

                    // VENTANAS
                    FilaActuador {
                        equipo: "Ventanas"

                        estado: pagina.ventanasApertura + " %"
                        modo: pagina.modoVentanas

                        onModoCambiado: function(nuevoModo) {
                            pagina.modoVentanas = nuevoModo
                        }

                        onControlSolicitado: function(nombreEquipo) {
                            pagina.abrirControl(nombreEquipo)
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: "#c8d1cb"
                    }

                    // CALEFACCIÓN
                    FilaActuador {
                        equipo: "Calefacción"

                        estado: pagina.calefaccionActiva
                                ? "Activa" : "Inactiva"

                        modo: pagina.modoCalefaccion

                        onModoCambiado: function(nuevoModo) {
                            pagina.modoCalefaccion = nuevoModo
                        }

                        onControlSolicitado: function(nombreEquipo) {
                            pagina.abrirControl(nombreEquipo)
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: "#c8d1cb"
                    }

                    // MALLAS
                    FilaActuador {
                        equipo: "Mallas"

                        estado: pagina.mallasApertura + " %"
                        modo: pagina.modoMallas

                        onModoCambiado: function(nuevoModo) {
                            pagina.modoMallas = nuevoModo
                        }

                        onControlSolicitado: function(nombreEquipo) {
                            pagina.abrirControl(nombreEquipo)
                        }
                    }
                }
            }

            // AVISO INFERIOR
            Rectangle {
                Layout.fillWidth: true

                Layout.preferredHeight: pagina.compacto ? 44 : 48

                color: "#eeeeee"
                radius: 5

                Label {
                    anchors.fill: parent
                    anchors.margins: pagina.compacto ? 8 : 12

                    text: "El control manual solo está disponible cuando el equipo está en modo manual."

                    font.pixelSize: pagina.compacto ? 12 : 13
                    color: "#555555"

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

        title: "Control manual · " + pagina.equipoSeleccionado

        ColumnLayout {
            width: parent.width
            spacing: 16

            ComboBox {
                id: selectorAccion

                Layout.fillWidth: true
                Layout.preferredHeight: 44

                visible: pagina.equipoSeleccionado === "Bomba 1" ||
                         pagina.equipoSeleccionado === "Válvula 1" ||
                         pagina.equipoSeleccionado === "Calefacción"

                model: {
                    if (pagina.equipoSeleccionado === "Válvula 1")
                        return ["Abrir", "Cerrar"]

                    return ["Encender", "Apagar"]
                }

                currentIndex:
                    pagina.accionSeleccionada === "Encender" ||
                    pagina.accionSeleccionada === "Abrir" ? 0 : 1

                onActivated: function(index) {
                    pagina.accionSeleccionada = currentText
                }
            }

            Label {
                visible: pagina.equipoSeleccionado === "Ventanas" ||
                         pagina.equipoSeleccionado === "Mallas"

                text: pagina.equipoSeleccionado === "Ventanas"
                      ? "Porcentaje de apertura"
                      : "Porcentaje de despliegue"

                font.pixelSize: 14
                font.bold: true
                color: "#68746c"
            }

            Slider {
                Layout.fillWidth: true

                visible: pagina.equipoSeleccionado === "Ventanas" ||
                         pagina.equipoSeleccionado === "Mallas"

                from: 0
                to: 100
                stepSize: 1

                value: pagina.valorTemporal

                onMoved: {
                    pagina.valorTemporal = Math.round(value)
                }
            }

            Label {
                visible: pagina.equipoSeleccionado === "Ventanas" ||
                         pagina.equipoSeleccionado === "Mallas"

                text: pagina.valorTemporal + " %"

                font.pixelSize: 24
                font.bold: true
                color: "#315c4d"

                Layout.alignment: Qt.AlignHCenter
            }

            Label {
                Layout.fillWidth: true

                text: "Los cambios se aplicarán al confirmar."

                color: "#68746c"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }
        }

        // BOTONES DE CONFIRMACIÓN
        footer: RowLayout {
            width: parent.width
            spacing: 12

            Button {
                text: "Cancelar"

                Layout.preferredWidth: 150
                Layout.preferredHeight: 46

                onClicked: dialogoControl.reject()
            }

            Item {
                Layout.fillWidth: true
            }

            Button {
                text: "Aceptar"

                Layout.preferredWidth: 150
                Layout.preferredHeight: 46

                onClicked: {
                    pagina.aplicarControl()
                    dialogoControl.accept()
                }

                background: Rectangle {
                    color: "#315c4d"
                    radius: 5
                }

                contentItem: Text {
                    text: "Aceptar"

                    color: "white"
                    font.bold: true

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}
