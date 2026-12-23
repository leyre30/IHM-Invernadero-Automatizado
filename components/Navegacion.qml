// Navegacion.qml — menú lateral permanente (RNF-08).
// Práctica S2 (Repeater) y S7 (navegación entre vistas).
// La rueda de configuración queda abajo a la izquierda, como pidió el grupo.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import INVERNADERO

Rectangle {
    id: navegacion

    color: Estilo.navegacion

    property int currentIndex: 0
    property bool compacto: true

    signal pageSelected(int index)
    signal configuracionPedida()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        Label {
            text: "MENÚ"
            font.family: Estilo.fuente
            font.bold: true
            font.pixelSize: Estilo.fuenteCuerpo
            color: Estilo.textoSec
        }

        Repeater {
            model: [
                "Principal",
                "Invernadero",
                "Riego y clima",
                "Actuadores",
                "Alarmas",
                "Históricos",
                "Historial alarmas"
            ]

            Button {
                id: boton

                required property int index
                required property string modelData

                property bool seleccionado:
                    navegacion.currentIndex === index

                Layout.fillWidth: true
                Layout.preferredHeight: navegacion.compacto ? 48 : 54
                Layout.minimumHeight: 48

                text: modelData
                onClicked: navegacion.pageSelected(index)

                background: Rectangle {
                    radius: Estilo.radio
                    color: boton.seleccionado ? Estilo.estructura
                           : boton.down ? "#D5DCE0"
                           : boton.hovered ? "#F2F4F5"
                           : Estilo.superficie
                    border.color: boton.activeFocus ? "#607D8B"
                                  : boton.seleccionado ? Estilo.estructura
                                  : Estilo.borde
                    border.width: boton.activeFocus ? 2 : 1
                }

                contentItem: Text {
                    text: boton.text
                    color: boton.seleccionado ? Estilo.textoSobreOsc : Estilo.texto
                    font.family: Estilo.fuente
                    font.pixelSize: Estilo.fuenteCuerpo
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    wrapMode: Text.WordWrap
                }
            }
        }

        Item { Layout.fillHeight: true }

        // Configuración: abajo a la izquierda
        Button {
            id: botonAjustes

            Layout.fillWidth: true
            Layout.preferredHeight: 48

            text: "⚙  Ajustes"
            Accessible.name: "Configuración"
            onClicked: navegacion.configuracionPedida()

            background: Rectangle {
                radius: Estilo.radio
                color: navegacion.currentIndex === 7 ? Estilo.estructura
                       : botonAjustes.down ? "#D5DCE0"
                       : Estilo.superficie
                border.color: Estilo.borde
            }

            contentItem: Text {
                text: botonAjustes.text
                color: navegacion.currentIndex === 7
                       ? Estilo.textoSobreOsc : Estilo.texto
                font.family: Estilo.fuente
                font.pixelSize: Estilo.fuenteCuerpo
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    Rectangle {
        anchors.right: parent.right
        height: parent.height
        width: 1
        color: Estilo.borde
    }
}
