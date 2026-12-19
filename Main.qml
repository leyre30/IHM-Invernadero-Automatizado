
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
    color: "#f7f8f7"

    property int paginaActual: 0
    property int invernaderoActual: 1

    property var invernaderos: [
        {
            numero: 1,
            cultivo: "Tomate",
            estado: "Normal",
            temperatura: "24 °C",
            humedad: "65 %",
            riego: "automático",
            equipos: "normales",
            averia: false
        },
        {
            numero: 2,
            cultivo: "Pimiento",
            estado: "Normal",
            temperatura: "26 °C",
            humedad: "61 %",
            riego: "automático",
            equipos: "normales",
            averia: false
        },
        {
            numero: 3,
            cultivo: "Tomate",
            estado: "ALARMA ALTA",
            temperatura: "23 °C",
            humedad: "58 %",
            riego: "interrumpido",
            equipos: "Bomba 1: averiada",
            averia: true
        }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Cabecera {
            Layout.fillWidth: true
            Layout.preferredHeight: 60

            onAlarmaClicked: {
                window.paginaActual = 4
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            Navegacion {
                Layout.preferredWidth: window.width * 0.195
                Layout.fillHeight: true

                currentIndex: window.paginaActual

                onPageSelected: function(index) {
                    window.paginaActual = index
                }
            }

            StackLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true

                currentIndex: window.paginaActual

                // 0. PRINCIPAL
                Principal {
                    invernaderos: window.invernaderos

                    onVerInvernadero: function(numero) {
                        window.invernaderoActual = numero
                        window.paginaActual = 1
                    }

                    onConsultarAlarma: {
                        window.paginaActual = 4
                    }
                }

                // 1. INVERNADERO
                Invernadero {
                    invernaderoSeleccionado:
                        window.invernaderoActual

                    onCambiarInvernadero: function(numero) {
                        window.invernaderoActual = numero
                    }

                    onAbrirRiegoClima: {
                        window.paginaActual = 2
                    }

                    onAbrirActuadores: {
                        window.paginaActual = 3
                    }
                }

                // 2. RIEGO Y CLIMA
                RiegoyClima {
                    invernaderoSeleccionado:
                        window.invernaderoActual

                    onCambiarInvernadero: function(numero) {
                        window.invernaderoActual = numero
                    }
                }

                // 3. ACTUADORES
                Actuadores {
                    invernaderoSeleccionado:
                        window.invernaderoActual

                    onCambiarInvernadero: function(numero) {
                        window.invernaderoActual = numero
                    }
                }

                // 4. ALARMAS
                Alarmas {}

                // 5. HISTÓRICOS AMBIENTALES
                HistoricosAmbientales {
                    invernaderoSeleccionado:
                        window.invernaderoActual

                    onCambiarInvernadero: function(numero) {
                        window.invernaderoActual = numero
                    }
                }

                // 6. HISTÓRICO DE INCIDENCIAS
                HistoricoIncidencias {}
            }
        }
    }
}
