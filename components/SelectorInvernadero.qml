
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
        color: "#252b28"
    }

    Item {
        Layout.preferredWidth: selector.compacto ? 12 : 25
    }

    Repeater {
        model: [1, 2, 3]

        Button {
            required property int modelData

            Layout.preferredWidth:
                selector.compacto ? 48 : 58

            Layout.preferredHeight:
                selector.compacto ? 44 : 48

            text: String(modelData)

            onClicked: {
                selector.invernaderoCambiado(modelData)
            }

            background: Rectangle {
                radius: 5

                color: selector.seleccionado === modelData
                       ? "#315c4d" : "white"

                border.color: "#c8d1cb"
            }

            contentItem: Text {
                text: String(modelData)

                color: selector.seleccionado === modelData
                       ? "white" : "#252b28"

                font.pixelSize: selector.compacto ? 14 : 16
                font.bold: true

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
