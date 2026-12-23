// BotonApp.qml — botón reutilizable de la aplicación.
// Práctica S2 (propiedades y componentes) y S8 (estilos):
//   un solo botón evita repetir el mismo Rectangle en cada pantalla.
import QtQuick
import QtQuick.Controls
import INVERNADERO

Button {
    id: boton

    property bool principal: true

    implicitHeight: Estilo.alturaBoton
    font.family: Estilo.fuente
    font.pixelSize: Estilo.fuenteCuerpo
    font.bold: true

    background: Rectangle {
        radius: Estilo.radioSuave
        color: !boton.enabled ? "#E2E5E7"
               : boton.principal
                 ? (boton.down ? Estilo.estructuraOsc
                    : boton.hovered ? "#465A64" : Estilo.estructura)
                 : (boton.down ? "#D5DCE0"
                    : boton.hovered ? "#F2F4F5" : Estilo.superficie)
        border.color: boton.activeFocus ? "#90A4AE" : Estilo.borde
        border.width: boton.activeFocus ? 2 : 1
    }

    contentItem: Text {
        text: boton.text
        color: !boton.enabled ? Estilo.textoDeshab
               : boton.principal ? Estilo.textoSobreOsc : Estilo.texto
        font: boton.font
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
    }
}
