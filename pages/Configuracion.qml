// Configuracion.qml — pestañas Invernaderos / Añadir nuevo.
// Práctica S8: formularios y validación. Estilo carpeta como Alarmas.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import INVERNADERO

import "../components"

Item {
    id: pagina

    property var invernaderos: []
    property int invernaderoSeleccionado: 1
    property bool compacto: width < 900 || height < 520
    property int margen: compacto ? 12 : 16
    property int pestana: 0

    signal cambiarInvernadero(int numero)

    property string mensaje: ""
    property bool error: false
    property var varsNuevas: ({})

    function cargar() {
        if (!supervisor.consignas.length)
            return
        if (invernaderoSeleccionado > supervisor.numInvernaderos)
            invernaderoSeleccionado = 1
        campoTemp.text = String(supervisor.consignas[invernaderoSeleccionado - 1][0])
        campoHum.text = String(supervisor.consignas[invernaderoSeleccionado - 1][1])
        campoRad.text = String(supervisor.consignas[invernaderoSeleccionado - 1][2])
        campoHora1.text = supervisor.programaciones[invernaderoSeleccionado - 1][0].hora
        campoDur1.text = String(supervisor.programaciones[invernaderoSeleccionado - 1][0].duracion)
        campoHora2.text = supervisor.programaciones[invernaderoSeleccionado - 1][1].hora
        campoDur2.text = String(supervisor.programaciones[invernaderoSeleccionado - 1][1].duracion)
        campoHelada.text = String(supervisor.umbrales.helada)
        campoSuelo.text = String(supervisor.umbrales.sueloMin)
        mensaje = ""
    }

    function horaOk(t) {
        return /^([01][0-9]|2[0-3]):[0-5][0-9]$/.test(t)
    }

    function variablesMarcadas() {
        var lista = []
        for (var i = 0; i < supervisor.variablesDisponibles.length; ++i) {
            var clave = supervisor.variablesDisponibles[i].clave
            if (pagina.varsNuevas[clave])
                lista.push(clave)
        }
        return lista
    }

    Component.onCompleted: {
        var init = {}
        for (var i = 0; i < supervisor.variablesDisponibles.length; ++i)
            init[supervisor.variablesDisponibles[i].clave] = true
        varsNuevas = init
        cargar()
    }
    onInvernaderoSeleccionadoChanged: cargar()
    onVisibleChanged: if (visible) cargar()

    Rectangle {
        anchors.fill: parent
        color: Estilo.fondo
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: pagina.margen
        spacing: 0

        Label {
            text: "AJUSTES"
            font.family: Estilo.fuente
            font.pixelSize: pagina.compacto ? 22 : 26
            font.bold: true
            color: Estilo.texto
            Layout.bottomMargin: 8
        }

        RowLayout {
            z: 2
            Layout.fillWidth: true
            spacing: 4
            Layout.leftMargin: 4
            Layout.topMargin: 8
            Layout.rightMargin: 12
            Layout.bottomMargin: -2

            PestanaCarpeta {
                texto: "Invernaderos"
                activa: pagina.pestana === 0
                ancho: 150
                onClicked: pagina.pestana = 0
            }
            PestanaCarpeta {
                texto: "Añadir nuevo"
                activa: pagina.pestana === 1
                ancho: 150
                onClicked: pagina.pestana = 1
            }
            Item { Layout.fillWidth: true }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Estilo.superficie
            border.color: Estilo.borde
            radius: Estilo.radio

            // —— Invernaderos existentes ——
            ScrollView {
                id: scrollInv
                anchors.fill: parent
                anchors.margins: 14
                visible: pagina.pestana === 0
                clip: true
                contentWidth: availableWidth
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                ColumnLayout {
                    width: scrollInv.availableWidth
                    spacing: 12

                    Label {
                        Layout.fillWidth: true
                        visible: pagina.mensaje !== ""
                        text: pagina.mensaje
                        font.family: Estilo.fuente
                        font.bold: true
                        font.pixelSize: Estilo.fuenteCuerpo
                        color: pagina.error ? Estilo.error : Estilo.exito
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Aquí se programan las consignas, el riego y los umbrales. En Invernadero y en Riego y clima solo se consultan."
                        font.family: Estilo.fuente
                        font.pixelSize: Estilo.fuenteCuerpo
                        color: Estilo.textoSec
                        wrapMode: Text.WordWrap
                    }

                    SelectorInvernadero {
                        seleccionado: pagina.invernaderoSeleccionado
                        compacto: pagina.compacto
                        onInvernaderoCambiado: function(numero) {
                            pagina.cambiarInvernadero(numero)
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: climaCol.implicitHeight + 24
                        color: Estilo.fondo
                        border.color: Estilo.borde
                        radius: Estilo.radioSuave

                        ColumnLayout {
                            id: climaCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 12
                            spacing: 8

                            Label {
                                text: "Consignas climáticas"
                                font.family: Estilo.fuente
                                font.bold: true
                                font.pixelSize: 18
                                color: Estilo.texto
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 2
                                columnSpacing: 12
                                rowSpacing: 8

                                Label {
                                    text: "Temp. interior (°C)"
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                }
                                TextField {
                                    id: campoTemp
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 48
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                    leftPadding: 10
                                    rightPadding: 10
                                    validator: DoubleValidator { bottom: 5; top: 40 }
                                }

                                Label {
                                    text: "Humedad máx. (%)"
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                }
                                TextField {
                                    id: campoHum
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 48
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                    leftPadding: 10
                                    rightPadding: 10
                                    validator: DoubleValidator { bottom: 30; top: 95 }
                                }

                                Label {
                                    text: "Radiación máx. (W/m²)"
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                }
                                TextField {
                                    id: campoRad
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 48
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                    leftPadding: 10
                                    rightPadding: 10
                                    validator: DoubleValidator { bottom: 100; top: 1000 }
                                }
                            }

                            BotonApp {
                                text: "Guardar consignas"
                                enabled: supervisor.conectado
                                onClicked: confirmacion.abrir("clima")
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: riegoCol.implicitHeight + 24
                        color: Estilo.fondo
                        border.color: Estilo.borde
                        radius: Estilo.radioSuave

                        ColumnLayout {
                            id: riegoCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 12
                            spacing: 8

                            Label {
                                text: "Programación de riego"
                                font.family: Estilo.fuente
                                font.bold: true
                                font.pixelSize: 18
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 3
                                columnSpacing: 10
                                Label {
                                    text: "Sector 1"
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                }
                                TextField {
                                    id: campoHora1
                                    inputMask: "99:99"
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 48
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                    leftPadding: 8
                                }
                                TextField {
                                    id: campoDur1
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 48
                                    font.family: Estilo.fuente
                                    leftPadding: 8
                                    validator: IntValidator { bottom: 1; top: 180 }
                                    placeholderText: "min"
                                }

                                Label {
                                    text: "Sector 2"
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                }
                                TextField {
                                    id: campoHora2
                                    inputMask: "99:99"
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 48
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                    leftPadding: 8
                                }
                                TextField {
                                    id: campoDur2
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 48
                                    font.family: Estilo.fuente
                                    leftPadding: 8
                                    validator: IntValidator { bottom: 1; top: 180 }
                                    placeholderText: "min"
                                }
                            }

                            BotonApp {
                                text: "Guardar riego"
                                enabled: supervisor.conectado
                                onClicked: confirmacion.abrir("riego")
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: umbralCol.implicitHeight + 24
                        color: Estilo.fondo
                        border.color: Estilo.borde
                        radius: Estilo.radioSuave

                        ColumnLayout {
                            id: umbralCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 12
                            spacing: 8

                            Label {
                                text: "Umbrales de alarma"
                                font.family: Estilo.fuente
                                font.bold: true
                                font.pixelSize: 18
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 2
                                columnSpacing: 12
                                rowSpacing: 8
                                Label {
                                    text: "Helada si temp. < (°C)"
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                    wrapMode: Text.WordWrap
                                }
                                TextField {
                                    id: campoHelada
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 48
                                    font.family: Estilo.fuente
                                    leftPadding: 10
                                    validator: DoubleValidator { bottom: -5; top: 10 }
                                }
                                Label {
                                    text: "Humedad suelo mínima (%)"
                                    font.family: Estilo.fuente
                                    font.pixelSize: Estilo.fuenteCuerpo
                                    wrapMode: Text.WordWrap
                                }
                                TextField {
                                    id: campoSuelo
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 48
                                    font.family: Estilo.fuente
                                    leftPadding: 10
                                    validator: DoubleValidator { bottom: 10; top: 60 }
                                }
                            }

                            BotonApp {
                                text: "Guardar umbrales"
                                onClicked: confirmacion.abrir("umbrales")
                            }
                        }
                    }
                }
            }

            // —— Añadir nuevo invernadero ——
            ScrollView {
                id: scrollNuevo
                anchors.fill: parent
                anchors.margins: 14
                visible: pagina.pestana === 1
                clip: true
                contentWidth: availableWidth
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                ColumnLayout {
                    width: scrollNuevo.availableWidth
                    spacing: 12

                    Label {
                        Layout.fillWidth: true
                        text: "Configura el cultivo y las variables que se medirán. " +
                              "Máximo " + 6 + " invernaderos (" +
                              supervisor.numInvernaderos + " actuales)."
                        font.family: Estilo.fuente
                        font.pixelSize: Estilo.fuenteCuerpo
                        color: Estilo.textoSec
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        text: "Cultivo"
                        font.family: Estilo.fuente
                        font.bold: true
                        font.pixelSize: Estilo.fuenteCuerpo
                    }

                    ComboBox {
                        id: comboCultivo
                        Layout.fillWidth: true
                        Layout.preferredHeight: 48
                        model: ["Tomate", "Pimiento", "Pepino", "Lechuga"]
                        font.family: Estilo.fuente
                        font.pixelSize: Estilo.fuenteCuerpo
                    }

                    Label {
                        text: "Variables a medir"
                        font.family: Estilo.fuente
                        font.bold: true
                        font.pixelSize: Estilo.fuenteCuerpo
                    }

                    Repeater {
                        model: supervisor.variablesDisponibles

                        CheckBox {
                            id: check
                            required property var modelData
                            Layout.fillWidth: true
                            text: modelData.nombre
                            checked: pagina.varsNuevas[modelData.clave] === true
                            font.family: Estilo.fuente
                            font.pixelSize: Estilo.fuenteCuerpo
                            onToggled: {
                                var copia = Object.assign({}, pagina.varsNuevas)
                                copia[modelData.clave] = checked
                                pagina.varsNuevas = copia
                            }
                        }
                    }

                    BotonApp {
                        text: "Añadir invernadero"
                        enabled: supervisor.numInvernaderos < 6
                                 && pagina.variablesMarcadas().length > 0
                        Layout.preferredWidth: 220
                        onClicked: {
                            var ok = supervisor.anadirInvernadero(
                                comboCultivo.currentText,
                                pagina.variablesMarcadas()
                            )
                            pagina.error = !ok
                            pagina.mensaje = ok
                                ? "✓ Invernadero " + supervisor.numInvernaderos
                                  + " añadido (" + comboCultivo.currentText + ")."
                                : "⚠ No se ha podido añadir. Revisa el límite o las variables."
                            if (ok) {
                                pagina.cambiarInvernadero(supervisor.numInvernaderos)
                                pagina.pestana = 0
                            }
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        visible: pagina.mensaje !== "" && pagina.pestana === 1
                        text: pagina.mensaje
                        font.family: Estilo.fuente
                        font.bold: true
                        color: pagina.error ? Estilo.error : Estilo.exito
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }

    Dialog {
        id: confirmacion
        property string tipo: ""
        function abrir(t) { tipo = t; open() }

        anchors.centerIn: Overlay.overlay
        parent: Overlay.overlay
        modal: true
        width: Math.min(460, pagina.width - 40)
        title: "Confirmar cambios"
        standardButtons: Dialog.NoButton

        contentItem: ColumnLayout {
            spacing: 12
            Label {
                Layout.fillWidth: true
                text: "¿Deseas aplicar estos cambios? Quedarán guardados."
                font.family: Estilo.fuente
                font.pixelSize: Estilo.fuenteCuerpo
                wrapMode: Text.WordWrap
            }
            RowLayout {
                BotonApp {
                    Layout.fillWidth: true
                    principal: false
                    text: "Cancelar"
                    onClicked: confirmacion.close()
                }
                BotonApp {
                    Layout.fillWidth: true
                    text: "Aceptar"
                    onClicked: {
                        var ok = true
                        if (confirmacion.tipo === "clima") {
                            ok = supervisor.guardarConsigna(pagina.invernaderoSeleccionado, 0, Number(campoTemp.text))
                                 && supervisor.guardarConsigna(pagina.invernaderoSeleccionado, 1, Number(campoHum.text))
                                 && supervisor.guardarConsigna(pagina.invernaderoSeleccionado, 2, Number(campoRad.text))
                        } else if (confirmacion.tipo === "riego") {
                            ok = pagina.horaOk(campoHora1.text) && pagina.horaOk(campoHora2.text)
                                 && supervisor.guardarRiego(pagina.invernaderoSeleccionado, 0, campoHora1.text, Number(campoDur1.text))
                                 && supervisor.guardarRiego(pagina.invernaderoSeleccionado, 1, campoHora2.text, Number(campoDur2.text))
                        } else {
                            ok = supervisor.guardarUmbral("helada", Number(campoHelada.text))
                                 && supervisor.guardarUmbral("sueloMin", Number(campoSuelo.text))
                        }
                        pagina.error = !ok
                        pagina.mensaje = ok ? "✓ Cambios guardados."
                                            : "⚠ No se han podido guardar. Revisa los valores."
                        confirmacion.close()
                        if (ok)
                            pagina.cargar()
                    }
                }
            }
        }
    }
}
