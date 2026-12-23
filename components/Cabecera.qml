// Cabecera.qml — zona fija superior.
// Práctica S1 (anchors/layouts) y S7 (ApplicationWindow: barra común).
// Sin título interior: el nombre ya va en la barra de la ventana.
// Avisos (círculo azul) junto a conexión; campana si hay alarmas; reloj a la derecha.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import INVERNADERO

Rectangle {
    id: cabecera

    color: Estilo.cabecera

    property bool compacto: width < 1300
    property int numeroAlarmas: 0
    property int numeroAvisos: 0
    property bool alarmaCritica: false
    property bool conectado: false
    property string fechaHora: ""

    signal alarmaClicked()
    signal avisosClicked()

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: cabecera.compacto ? 12 : 20
        anchors.rightMargin: cabecera.compacto ? 12 : 20
        spacing: 12

        Label {
            text: cabecera.conectado
                  ? "● Conectado"
                  : "? Sin conexión"
            font.family: Estilo.fuente
            font.pixelSize: Estilo.fuenteCuerpo
            color: cabecera.conectado ? Estilo.normalTexto : Estilo.sinDatosTexto
        }

        // Círculo azul compacto con número de avisos → pestaña Avisos
        Button {
            id: badgeAvisos
            Layout.preferredWidth: 28
            Layout.preferredHeight: 28
            Accessible.name: "Avisos activos"
            onClicked: cabecera.avisosClicked()

            background: Rectangle {
                radius: width / 2
                color: Estilo.avisoInfo
                border.color: Estilo.avisoInfoBorde
            }

            contentItem: Text {
                text: String(cabecera.numeroAvisos)
                font.family: Estilo.fuente
                font.pixelSize: 12
                font.bold: true
                color: "white"
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        // Campana: visible en cuanto hay alarmas. Color + icono + texto.
        Button {
            id: campana

            visible: cabecera.numeroAlarmas > 0
            Layout.preferredWidth: cabecera.compacto ? 56 : 64
            Layout.preferredHeight: 48

            Accessible.name: "Alarmas activas"
            onClicked: cabecera.alarmaClicked()

            background: Rectangle {
                radius: Estilo.radio
                color: cabecera.alarmaCritica ? Estilo.critica : Estilo.alta
                border.color: cabecera.alarmaCritica
                              ? Estilo.criticaBorde : Estilo.altaBorde
            }

            contentItem: Text {
                text: "🔔"
                font.pixelSize: 22
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Label {
            visible: cabecera.numeroAlarmas > 0
            text: cabecera.numeroAlarmas === 1
                  ? (cabecera.alarmaCritica ? "⛔ 1 crítica" : "⚠ 1 alarma")
                  : (cabecera.alarmaCritica
                     ? "⛔ " + cabecera.numeroAlarmas + " · crítica"
                     : "⚠ " + cabecera.numeroAlarmas + " alarmas")
            font.family: Estilo.fuente
            font.pixelSize: Estilo.fuenteCuerpo
            font.bold: true
            color: cabecera.alarmaCritica ? Estilo.critica : Estilo.altaTexto
        }

        Item { Layout.fillWidth: true }

        // Reloj: práctica S3, el Supervisor emite relojChanged cada segundo
        Label {
            text: cabecera.fechaHora
            font.family: Estilo.fuente
            font.pixelSize: Estilo.fuenteCuerpo
            font.bold: true
            color: Estilo.texto
        }
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Estilo.borde
    }
}
