// Main.qml — ventana principal.
// Práctica S1: ApplicationWindow y layouts.
// Práctica S3: propiedades enlazadas al Supervisor de C++.
// Práctica S7: StackLayout, Dialog modal y navegación.
// Práctica S8: estilo Basic + singleton Estilo.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import INVERNADERO

import "components"
import "pages"

ApplicationWindow {
    id: window

    visible: true

    // RNF-01: panel táctil 1024 × 600. Se puede ampliar a 1920 × 1080 (RNF-02).
    width: 1024
    height: 600
    minimumWidth: 1024
    minimumHeight: 600

    title: "Invernadero automatizado"
    color: Estilo.fondo
    font.family: Estilo.fuente
    font.pixelSize: Estilo.fuenteCuerpo

    property bool compacto: width < 1400 || height < 800

    property int paginaActual: 0
    property int invernaderoActual: 1
    // Si el historial se abrió desde Alarmas, se muestra flecha «atrás»
    property bool historialDesdeAlarmas: false

    property bool conectado: supervisor.conectado
    property var invernaderos: supervisor.invernaderos
    property int numeroAlarmas: supervisor.alarmas.length

    property bool alarmaCritica:
        supervisor.alarmas.some(function(alarma) {
            return alarma.prioridad === "Crítica"
        })

    property int numeroAvisos: supervisor.avisos.length

    // Popup solo cuando aparece una alarma crítica nueva (S7: Dialog modal)
    property var alarmaEmergente: null
    property var idsCriticasAvisadas: []

    function evaluarPopupCritica() {
        var criticas = supervisor.alarmas.filter(function(a) {
            return a.prioridad === "Crítica"
        })

        for (var i = 0; i < criticas.length; i++) {
            var id = criticas[i].id
            if (window.idsCriticasAvisadas.indexOf(id) < 0) {
                window.idsCriticasAvisadas = window.idsCriticasAvisadas.concat([id])
                window.alarmaEmergente = criticas[i]
                avisoAlarma.open()
                return
            }
        }

        if (avisoAlarma.visible && window.alarmaEmergente) {
            var sigue = criticas.some(function(a) {
                return a.id === window.alarmaEmergente.id
            })
            if (!sigue)
                avisoAlarma.close()
        }
    }

    Connections {
        target: supervisor
        function onAlarmasChanged() {
            window.evaluarPopupCritica()
        }
    }

    // Por si ya hay una crítica al conectar el simulador
    Component.onCompleted: Qt.callLater(evaluarPopupCritica)

    Dialog {
        id: avisoAlarma
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(560, parent.width - 40)
        modal: true
        closePolicy: Popup.NoAutoClose
        padding: 16

        header: Rectangle {
            implicitHeight: 56
            color: Estilo.critica
            Label {
                anchors.centerIn: parent
                text: "⛔  ALARMA CRÍTICA"
                color: Estilo.criticaTexto
                font.family: Estilo.fuente
                font.bold: true
                font.pixelSize: 22
            }
        }

        contentItem: ColumnLayout {
            spacing: 10

            Label {
                Layout.fillWidth: true
                text: window.alarmaEmergente
                      ? window.alarmaEmergente.incidencia : ""
                font.family: Estilo.fuente
                font.bold: true
                font.pixelSize: 20
                wrapMode: Text.WordWrap
            }
            Label {
                Layout.fillWidth: true
                text: window.alarmaEmergente
                      ? window.alarmaEmergente.lugar.replace("\n", " · ") : ""
                font.family: Estilo.fuente
                font.pixelSize: Estilo.fuenteCuerpo
                wrapMode: Text.WordWrap
            }
            Label {
                Layout.fillWidth: true
                text: window.alarmaEmergente
                      ? "Causa: " + window.alarmaEmergente.causa
                        + "\nConsecuencia: " + window.alarmaEmergente.consecuencia
                        + "\nActuación: " + window.alarmaEmergente.actuacion
                        + "\nDesde: " + window.alarmaEmergente.desde
                      : ""
                font.family: Estilo.fuente
                font.pixelSize: Estilo.fuenteCuerpo
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                BotonApp {
                    Layout.fillWidth: true
                    text: "Reconocer"
                    onClicked: {
                        if (window.alarmaEmergente)
                            supervisor.reconocerAlarma(window.alarmaEmergente.id)
                        avisoAlarma.close()
                    }
                }
                BotonApp {
                    Layout.fillWidth: true
                    principal: false
                    text: "Ver alarmas"
                    onClicked: {
                        window.abrirAlarmas(0)
                        avisoAlarma.close()
                    }
                }
            }
        }
    }

    PanelSimulador {
        id: panelSimulador
        visible: true
        transientParent: null
        x: Math.max(0, Math.min(
            window.x + window.width + 10,
            Screen.desktopAvailableWidth - width - 10
        ))
        y: window.y
    }

    Shortcut {
        sequence: "F2"
        onActivated: {
            panelSimulador.show()
            panelSimulador.raise()
        }
    }

    onClosing: Qt.quit()

    function seleccionarInvernadero(numero) {
        if (numero >= 1 && numero <= supervisor.numInvernaderos)
            invernaderoActual = numero
    }

    function abrirPagina(indice) {
        if (indice >= 0 && indice <= 7) {
            // Solo se llega «desde Alarmas» con el botón Historial de esa pestaña
            if (indice !== 6)
                historialDesdeAlarmas = false
            paginaActual = indice
        }
    }

    function abrirHistorialDesdeAlarmas() {
        historialDesdeAlarmas = true
        paginaActual = 6
    }

    function abrirAlarmas(pestana) {
        paginaAlarmas.pestana = pestana
        paginaAlarmas.verHistorialAvisos = false
        abrirPagina(4)
    }

    function irAEquipoAfectado(numeroInvernadero) {
        seleccionarInvernadero(numeroInvernadero)
        abrirPagina(3)
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Cabecera {
            Layout.fillWidth: true
            Layout.preferredHeight: window.compacto ? 56 : 64
            conectado: window.conectado
            numeroAlarmas: window.numeroAlarmas
            numeroAvisos: window.numeroAvisos
            alarmaCritica: window.alarmaCritica
            fechaHora: supervisor.fechaHora
            onAlarmaClicked: window.abrirAlarmas(0)
            onAvisosClicked: window.abrirAlarmas(1)
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            Navegacion {
                Layout.preferredWidth: window.compacto ? 188 : 230
                Layout.fillHeight: true
                compacto: window.compacto
                currentIndex: window.paginaActual
                onPageSelected: function(index) {
                    window.historialDesdeAlarmas = false
                    window.abrirPagina(index)
                }
                onConfiguracionPedida: window.abrirPagina(7)
            }

            StackLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: window.paginaActual

                Principal {
                    invernaderos: window.invernaderos
                    onVerInvernadero: function(numero) {
                        window.seleccionarInvernadero(numero)
                        window.abrirPagina(1)
                    }
                }

                Invernadero {
                    datosActuales: window.invernaderos[window.invernaderoActual - 1]
                    invernaderoSeleccionado: window.invernaderoActual
                    onCambiarInvernadero: function(numero) {
                        window.seleccionarInvernadero(numero)
                    }
                }

                RiegoyClima {
                    invernaderos: window.invernaderos
                    invernaderoSeleccionado: window.invernaderoActual
                    onCambiarInvernadero: function(numero) {
                        window.seleccionarInvernadero(numero)
                    }
                    onIrAAjustes: window.abrirPagina(7)
                }

                Actuadores {
                    invernaderos: window.invernaderos
                    invernaderoSeleccionado: window.invernaderoActual
                    onCambiarInvernadero: function(numero) {
                        window.seleccionarInvernadero(numero)
                    }
                }

                Alarmas {
                    id: paginaAlarmas
                    alarmas: supervisor.alarmas
                    onIrAEquipo: function(numero) {
                        window.irAEquipoAfectado(numero)
                    }
                    onVerHistorial: window.abrirHistorialDesdeAlarmas()
                }

                HistoricosAmbientales {
                    invernaderoSeleccionado: window.invernaderoActual
                    onCambiarInvernadero: function(numero) {
                        window.seleccionarInvernadero(numero)
                    }
                }

                HistoricoIncidencias {
                    incidencias: supervisor.incidencias
                    mostrarVolver: window.historialDesdeAlarmas
                    onVolverAAlarmas: {
                        window.historialDesdeAlarmas = false
                        window.abrirPagina(4)
                    }
                }

                Configuracion {
                    invernaderos: window.invernaderos
                    invernaderoSeleccionado: window.invernaderoActual
                    onCambiarInvernadero: function(numero) {
                        window.seleccionarInvernadero(numero)
                    }
                }
            }
        }
    }
}
