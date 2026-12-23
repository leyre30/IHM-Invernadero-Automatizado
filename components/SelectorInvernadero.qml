// SelectorInvernadero.qml — botones dinámicos 1…N.
// Práctica S2: Repeater y propiedad seleccionado.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import INVERNADERO

RowLayout {
    id: selector

    property int seleccionado: 1
    property bool compacto: false
    property int cantidad: supervisor.numInvernaderos

    signal invernaderoCambiado(int numero)

    spacing: compacto ? 8 : 12

    Label {
        text: "Invernadero"
        font.family: Estilo.fuente
        font.pixelSize: Estilo.fuenteCuerpo
        font.bold: true
        color: Estilo.texto
    }

    Repeater {
        model: selector.cantidad

        Button {
            id: boton
            required property int index
            property int numero: index + 1
            property bool activo: selector.seleccionado === numero

            Layout.preferredWidth: selector.compacto ? 48 : 56
            Layout.preferredHeight: 48
            text: String(numero)
            onClicked: selector.invernaderoCambiado(numero)

            background: Rectangle {
                radius: Estilo.radioSuave
                color: boton.activo ? Estilo.estructura
                       : boton.down ? "#D5DCE0"
                       : Estilo.superficie
                border.color: boton.activo ? Estilo.estructura : Estilo.borde
            }

            contentItem: Text {
                text: boton.text
                color: boton.activo ? Estilo.textoSobreOsc : Estilo.texto
                font.family: Estilo.fuente
                font.pixelSize: Estilo.fuenteCuerpo
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
