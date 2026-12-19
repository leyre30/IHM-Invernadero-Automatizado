import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "components"
import "pages"

ApplicationWindow {
    id: window

    visible: true

    width: 1024
    height: 600

    minimumWidth: 1024
    minimumHeight: 600

    title: "Invernadero automatizado"
    color: "#f4f5f6"

    // ADAPTACIÓN A LA RESOLUCIÓN

    property bool compacto: width < 1300 || height < 750

    // NAVEGACIÓN GENERAL

    property int paginaActual: 0
    property int invernaderoActual: 1

    // CONEXIÓN AL SIMULADOR

    property bool conectado: false

    // INFORMACIÓN GENERAL DE LOS INVERNADEROS

    property var invernaderos: [
        {
            numero: 1,
            cultivo: "Tomate",
            estado: "Normal",
            temperatura: "24 °C",
            humedad: "65 %",
            riego: "automático",
            equipos: "normales",
            averia: false,
            critica: false,
            sinDatos: false,
            temperaturaDisponible: true,
            humedadDisponible: true
        },
        {
            numero: 2,
            cultivo: "Pimiento",
            estado: "Normal",
            temperatura: "26 °C",
            humedad: "61 %",
            riego: "automático",
            equipos: "normales",
            averia: false,
            critica: false,
            sinDatos: false,
            temperaturaDisponible: true,
            humedadDisponible: true
        },
        {
            numero: 3,
            cultivo: "Tomate",
            estado: "ALARMA ALTA",
            temperatura: "23 °C",
            humedad: "58 %",
            riego: "interrumpido",
            equipos: "Bomba 1: averiada",
            averia: true,
            critica: false,
            sinDatos: false,
            temperaturaDisponible: true,
            humedadDisponible: true
        }
    ]

    // INFORMACIÓN DE ALARMAS

    property int numeroAlarmas:
        paginaAlarmas.alarmas.length

    property bool alarmaCritica:
        paginaAlarmas.alarmas.some(function(alarma) {
            return alarma.prioridad === "Crítica"
        })

    // FUNCIONES DE NAVEGACIÓN

    function seleccionarInvernadero(numero) {
        if (numero >= 1 && numero <= 3)
            invernaderoActual = numero
    }

    function abrirPagina(indice) {
        if (indice >= 0 && indice <= 6)
            paginaActual = indice
    }

    // ESTRUCTURA GENERAL

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // CABECERA

        Cabecera {
            Layout.fillWidth: true

            Layout.preferredHeight:
                window.compacto ? 60 : 72

            conectado: window.conectado
            numeroAlarmas: window.numeroAlarmas
            alarmaCritica: window.alarmaCritica

            onAlarmaClicked: {
                window.abrirPagina(4)
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true

            spacing: 0

            // MENÚ LATERAL

            Navegacion {
                Layout.preferredWidth: Math.max(
                    200,
                    Math.min(290, window.width * 0.195)
                )

                Layout.fillHeight: true

                currentIndex: window.paginaActual

                onPageSelected: function(index) {
                    window.abrirPagina(index)
                }
            }

            // PANTALLAS DE LA APLICACIÓN

            StackLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true

                currentIndex: window.paginaActual

                // 0. PRINCIPAL

                Principal {
                    id: paginaPrincipal

                    invernaderos: window.invernaderos

                    onVerInvernadero: function(numero) {
                        window.seleccionarInvernadero(numero)
                        window.abrirPagina(1)
                    }

                    onConsultarAlarma: {
                        window.abrirPagina(4)
                    }
                }

                // 1. INVERNADERO

                Invernadero {
                    id: paginaInvernadero

                    invernaderoSeleccionado:
                        window.invernaderoActual

                    onCambiarInvernadero: function(numero) {
                        window.seleccionarInvernadero(numero)
                    }

                    onAbrirRiegoClima: {
                        window.abrirPagina(2)
                    }

                    onAbrirActuadores: {
                        window.abrirPagina(3)
                    }
                }

                // 2. RIEGO Y CLIMA

                RiegoyClima {
                    id: paginaRiegoClima

                    invernaderoSeleccionado:
                        window.invernaderoActual

                    onCambiarInvernadero: function(numero) {
                        window.seleccionarInvernadero(numero)
                    }
                }

                // 3. ACTUADORES

                Actuadores {
                    id: paginaActuadores

                    invernaderoSeleccionado:
                        window.invernaderoActual

                    onCambiarInvernadero: function(numero) {
                        window.seleccionarInvernadero(numero)
                    }
                }

                // 4. ALARMAS

                Alarmas {
                    id: paginaAlarmas
                }

                // 5. HISTÓRICOS AMBIENTALES

                HistoricosAmbientales {
                    id: paginaHistoricosAmbientales

                    invernaderoSeleccionado:
                        window.invernaderoActual

                    onCambiarInvernadero: function(numero) {
                        window.seleccionarInvernadero(numero)
                    }
                }

                // 6. HISTÓRICO DE INCIDENCIAS

                HistoricoIncidencias {
                    id: paginaHistoricoIncidencias
                }
            }
        }
    }
}