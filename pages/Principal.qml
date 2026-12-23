// Principal.qml — supervisión de los tres invernaderos (RF-01).
// Práctica S2: Repeater y bindings. Se eliminó el aviso inferior
// duplicado: las alarmas ya están en la cabecera y en cada tarjeta.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import INVERNADERO

import "../components"

Item {
    id: principal

    property var invernaderos: []
    property bool compacto: width < 900 || height < 520
    property int margen: compacto ? 12 : 20

    signal verInvernadero(int numero)

    Rectangle {
        anchors.fill: parent
        color: Estilo.fondo
    }

    ScrollView {
        id: scroll
        anchors.fill: parent
        anchors.margins: principal.margen
        clip: true
        contentWidth: availableWidth
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        ColumnLayout {
            width: scroll.availableWidth
            spacing: principal.compacto ? 10 : 16

            Label {
                text: "Supervisión general"
                font.family: Estilo.fuente
                font.pixelSize: principal.compacto ? 22 : 28
                font.bold: true
                color: Estilo.texto
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: principal.compacto ? 8 : 12

                Repeater {
                    model: principal.invernaderos.length

                    delegate: TarjetaInvernadero {
                        required property int index
                        datos: principal.invernaderos[index]
                        compacto: principal.compacto
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.preferredWidth: 1
                        onVerDetalles: principal.verInvernadero(datos.numero)
                    }
                }
            }
        }
    }
}
