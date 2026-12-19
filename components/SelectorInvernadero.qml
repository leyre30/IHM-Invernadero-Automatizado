import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
    id: selector

    property int seleccionado: 1
    property bool compacto: false

    signal invernaderoCambiado(int numero)

    spacing: compacto ? 10 : 12

    Label {
        text: "Invernadero seleccionado"
        font.pixelSize: selector.compacto ? 13 : 15
        font.bold: true
        color: "#263238"
    }

    Item {
        Layout.preferredWidth: selector.compacto ? 12 : 25
    }

    Repeater {
        model: [1, 2, 3]

        Button {
            id: boton

            required property int modelData

            property bool activo:
                selector.seleccionado === modelData

            Layout.preferredWidth:
                selector.compacto ? 48 : 58

            Layout.preferredHeight: 48

            text: String(modelData)

            onClicked: {
                selector.invernaderoCambiado(modelData)
            }

            background: Rectangle {
                radius: 5

                color: boton.activo
                       ? "#34454d"
                       : boton.down
                         ? "#d5dce0"
                         : boton.hovered
                           ? "#f2f4f5"
                           : "#ffffff"

                border.color: boton.activeFocus
                              ? "#607d8b"
                              : boton.activo
                                ? "#34454d"
                                : "#c5cbd0"

                border.width: boton.activeFocus ? 2 : 1
            }

            contentItem: Text {
                text: boton.text

                color: boton.activo
                       ? "#ffffff"
                       : "#263238"

                font.pixelSize:
                    selector.compacto ? 14 : 16

                font.bold: true

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}