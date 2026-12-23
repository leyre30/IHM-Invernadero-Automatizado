// Estilo.qml — Singleton de estilos de la aplicación.
// Práctica S8 (formularios y estilos) y S9 (Style.qml del examen):
//   un único fichero concentra colores, tipografía y medidas para que
//   todas las pantallas compartan el mismo aspecto (RNF-08).
//
// Tipografía: sans-serif (Tema 2, texto en pantalla) y tamaño mínimo 16 px.
// Color: regla 60-30-10 y códigos de estado (Tema 2). El rojo, el ámbar y
// el verde se reservan para alarmas y resultados; no se usan como único
// indicador: siempre van con icono y texto (RNF-04).
pragma Singleton
import QtQuick

QtObject {
    id: raiz

    // ── 60 % color dominante: fondos neutros ──────────────────────────────
    readonly property color fondo:          "#F4F5F6"
    readonly property color superficie:     "#FFFFFF"
    readonly property color superficieSec:  "#E9ECEF"
    readonly property color borde:          "#C5CBD0"
    readonly property color bordeActivo:    "#34454D"

    // ── 30 % color secundario: estructura (cabecera, menú, botones) ───────
    readonly property color estructura:     "#34454D"
    readonly property color estructuraOsc:  "#263238"
    readonly property color cabecera:       "#E2E5E7"
    readonly property color navegacion:     "#E9ECEF"

    // ── Texto ────────────────────────────────────────────────────────────
    readonly property color texto:          "#263238"
    readonly property color textoSec:       "#59636A"
    readonly property color textoSobreOsc:  "#FFFFFF"
    readonly property color textoDeshab:    "#68747B"

    // ── 10 % acento: solo estados y acciones críticas ────────────────────
    readonly property color normal:         "#C8E6C9"
    readonly property color normalBorde:    "#81C784"
    readonly property color normalTexto:    "#1B5E20"
    readonly property color alta:           "#FFB300"
    readonly property color altaBorde:      "#E69B00"
    readonly property color altaTexto:      "#332300"
    readonly property color critica:        "#D32F2F"
    readonly property color criticaBorde:   "#B71C1C"
    readonly property color criticaTexto:   "#FFFFFF"
    readonly property color sinDatos:       "#CFD8DC"
    readonly property color sinDatosBorde:  "#90A4AE"
    readonly property color sinDatosTexto:  "#626262"
    readonly property color error:          "#A52222"
    readonly property color exito:          "#305B49"
    readonly property color aviso:          "#805A16"
    // Avisos (no críticos): azul informativo — 10 % de acento
    readonly property color avisoInfo:      "#1565C0"
    readonly property color avisoInfoFondo: "#E3F2FD"
    readonly property color avisoInfoBorde: "#90CAF9"
    readonly property color avisoInfoTexto: "#0D47A1"

    // ── Tipografía (Tema 2: sans-serif en pantalla) ───────────────────────
    readonly property string fuente:        "Sans Serif"
    readonly property int fuenteMin:        16
    readonly property int fuenteCuerpo:     16
    readonly property int fuentePequena:    16
    readonly property int fuenteTitulo:     24
    readonly property int fuenteTituloG:    28
    readonly property int fuenteValor:      22
    readonly property int fuenteValorG:     28

    // ── Medidas táctiles (RNF-05). Radio bajo = aspecto más cuadrado ─────
    readonly property int alturaCampo:      48
    readonly property int alturaBoton:      48
    // Radio suave: aspecto amigable sin perder claridad industrial
    readonly property int radio:            8
    readonly property int radioSuave:       6
    readonly property int radioCero:        0
    readonly property int margen:           16
    readonly property int margenAmplio:     24
}
