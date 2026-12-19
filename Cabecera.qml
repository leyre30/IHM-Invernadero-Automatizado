
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: cabecera

    color: "#eaf1eb"

    signal alarmaClicked()

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 25
        anchors.rightMargin: 25

        Label {
            text: "INVERNADERO AUTOMATIZADO"
            font.pixelSize: 23
            font.bold: true
            color: "#252b28"
        }

        Item {
            Layout.fillWidth: true
        }

        Button {
            text: "⚠  1 alarma activa"

            Layout.preferredWidth: 210
            Layout.preferredHeight: 45

            onClicked: cabecera.alarmaClicked()

            background: Rectangle {
                color: "#fff1d5"
                border.color: "#d5a84d"
                radius: 6
            }

            contentItem: Text {
                text: "⚠  1 alarma activa"
                color: "#805a16"
                font.bold: true
                font.pixelSize: 15
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
