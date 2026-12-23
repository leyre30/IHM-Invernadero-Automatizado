// PestanaCarpeta.qml — pestaña estilo "carpeta" unida al panel (Gestalt: región común).
// Práctica S2: componente reutilizable con propiedades (texto, activa, badge).
// Práctica S7: pestañas / cambio de vista. Activa blanca y unida al contenido.
import QtQuick
import QtQuick.Controls
import INVERNADERO

Item {
    id: raiz

    property string texto: ""
    property bool activa: false
    property int badge: 0
    property int ancho: 140

    signal clicked()

    width: ancho
    height: 40

    Button {
        id: boton
        anchors.fill: parent
        flat: true
        onClicked: raiz.clicked()

        background: Item {
            // Pestaña activa: blanca y sin borde inferior, para unirse al panel
            Rectangle {
                anchors.fill: parent
                radius: Estilo.radio
                color: raiz.activa ? Estilo.superficie : Estilo.superficieSec
                border.color: Estilo.borde
                border.width: 1
            }
            // Cuadrado inferior: tapa el redondeo de abajo.
            // Si está activa, baja un poco para tapar la línea superior del panel.
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.bottomMargin: raiz.activa ? -3 : 0
                height: raiz.activa ? Estilo.radio + 3 : Estilo.radio
                color: raiz.activa ? Estilo.superficie : Estilo.superficieSec
            }
            Rectangle {
                visible: raiz.activa
                anchors.left: parent.left
                anchors.top: parent.bottom
                width: 1
                height: 3
                color: Estilo.borde
            }
            Rectangle {
                visible: raiz.activa
                anchors.right: parent.right
                anchors.top: parent.bottom
                width: 1
                height: 3
                color: Estilo.borde
            }
            // Laterales: el Rectangle de arriba pierde el trazo al tapar la base
            Rectangle {
                visible: !raiz.activa
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                width: 1
                height: Estilo.radio
                color: Estilo.borde
            }
            Rectangle {
                visible: !raiz.activa
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                width: 1
                height: Estilo.radio
                color: Estilo.borde
            }
        }

        contentItem: Item {
            Label {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: raiz.badge > 0 ? -6 : 0
                text: raiz.texto
                font.family: Estilo.fuente
                font.pixelSize: Estilo.fuenteCuerpo
                font.bold: true
                color: raiz.activa ? Estilo.avisoInfo : Estilo.texto
                elide: Text.ElideRight
            }
        }
    }

    // Badge anclado: centro del cuadrado = esquina superior derecha del tab
    Rectangle {
        id: badgeRect
        visible: raiz.badge > 0
        width: Math.max(22, String(raiz.badge).length * 10 + 10)
        height: 22
        radius: Estilo.radio
        color: Estilo.avisoInfo
        border.color: Estilo.avisoInfoBorde

        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: -width / 2
        anchors.topMargin: -height / 2
        z: 2

        Label {
            anchors.centerIn: parent
            text: String(raiz.badge)
            color: "white"
            font.family: Estilo.fuente
            font.bold: true
            font.pixelSize: 12
        }
    }
}
