#include "Supervisor.h"

#include <QLocale>
#include <QTime>
#include <QtMath>
#include <algorithm>
#include <cmath>

using Sim = SimuladorInvernadero;

namespace {

// Los umbrales de helada se pueden cambiar en Configuración.
// El de resolución es 2 °C mayor para que la alarma no oscile.

// Las medidas se guardan cada 5 segundos
constexpr int PeriodoMedidas = 5000;

// Si en 3 segundos no llegan datos, se considera que no hay conexión
constexpr int EsperaConexion = 3000;

const char *const CultivosIniciales[] = { "Tomate", "Pimiento", "Tomate" };

const QStringList VariablesTodas = {
    "tempInterior", "tempExterior", "humInterior", "humExterior",
    "radiacion", "suelo", "nutrientes", "ph", "ce"
};

struct InfoEquipo {
    const char *nombre;
    const char *tipo;
    const char *categoria;
    bool porcentual;
};

const InfoEquipo Equipos[] = {
    { "Bomba 1", "bomba", "Bombas", false },
    { "Válvula 1", "valvula", "Válvulas", false },
    { "Válvula 2", "valvula", "Válvulas", false },
    { "Ventanas", "ventanas", "Ventanas", true },
    { "Calefacción", "calefaccion", "Calefacción", false },
    { "Mallas", "mallas", "Mallas", true }
};

struct InfoConsigna {
    const char *nombre;
    const char *unidad;
    double minimo;
    double maximo;
    int equipo; // equipo que utiliza la consigna
};

const InfoConsigna Consignas[] = {
    { "Temperatura interior", "°C", 5, 40, Sim::Calefaccion },
    { "Humedad interior máxima", "%", 30, 95, Sim::Ventanas },
    { "Radiación máxima (mallas)", "W/m²", 100, 1000, Sim::Mallas }
};

struct InfoAlarma {
    const char *nombre;
    const char *categoria;
    bool critica;
    const char *causa;
    const char *consecuencia;
    const char *actuacion;
};

// En el mismo orden que TipoAlarma
const InfoAlarma Alarmas[] = {
    { "Helada", "Calefacción", true,
      "La temperatura interior ha bajado de 2 °C.",
      "Puede provocar daños graves en el cultivo.",
      "Comprobar la temperatura y el estado de la calefacción, "
      "y mantener las ventanas cerradas." },
    { "Corte de agua", "Suministro de agua", true,
      "No llega agua al sistema de riego.",
      "No se puede regar ningún sector del invernadero.",
      "Comprobar el suministro y revisar el sistema de riego." },
    { "Bomba averiada", "Bombas", false,
      "La bomba ha dejado de funcionar.",
      "El riego del invernadero queda interrumpido.",
      "Avisar al técnico de mantenimiento y comprobar el estado "
      "del equipo." },
    { "Sensor sin datos", "Sensores", false,
      "El sensor ha dejado de enviar medidas.",
      "No se conoce el valor real, por lo que el control automático "
      "que depende de él queda en pausa.",
      "Revisar el sensor y su conexión." }
};

struct InfoSensor {
    const char *clave;
    const char *nombre;
    const char *unidad;
};

// En el orden de la pantalla de históricos ambientales
const InfoSensor Sensores[] = {
    { "tempInterior", "Temperatura interior", "°C" },
    { "tempExterior", "Temperatura exterior", "°C" },
    { "humInterior", "Humedad interior", "%" },
    { "humExterior", "Humedad exterior", "%" },
    { "radiacion", "Radiación solar", "W/m²" },
    { "suelo1", "Humedad del suelo – Sector 1", "%" },
    { "suelo2", "Humedad del suelo – Sector 2", "%" }
};

struct InfoNutriente {
    const char *clave;
    const char *nombre;
    const char *unidad;
    bool macro;
    double minTomate;
    double maxTomate;
    double minPimiento;
    double maxPimiento;
};

// Macronutrientes y micronutrientes del suelo (memoria, entrevistas:
// composición nutricional según cultivo). Rangos orientativos en mg/kg.
const InfoNutriente Nutrientes[] = {
    { "N",  "Nitrógeno (N)",   "mg/kg", true,  120, 200, 100, 180 },
    { "P",  "Fósforo (P)",     "mg/kg", true,   40,  70,  35,  65 },
    { "K",  "Potasio (K)",     "mg/kg", true,  200, 320, 180, 300 },
    { "Ca", "Calcio (Ca)",     "mg/kg", true,  150, 250, 140, 230 },
    { "Mg", "Magnesio (Mg)",   "mg/kg", true,   40,  80,  35,  75 },
    { "S",  "Azufre (S)",      "mg/kg", true,   40,  90,  40,  85 },
    { "Fe", "Hierro (Fe)",     "mg/kg", false, 2.0, 5.0, 2.0, 4.5 },
    { "Mn", "Manganeso (Mn)",  "mg/kg", false, 1.0, 3.0, 1.0, 2.8 },
    { "Zn", "Zinc (Zn)",       "mg/kg", false, 0.5, 1.5, 0.4, 1.4 },
    { "Cu", "Cobre (Cu)",      "mg/kg", false, 0.2, 0.8, 0.2, 0.7 },
    { "B",  "Boro (B)",        "mg/kg", false, 0.3, 0.8, 0.3, 0.7 },
    { "Mo", "Molibdeno (Mo)",  "mg/kg", false, 0.05, 0.15, 0.04, 0.14 }
};

const QLocale Espanol(QLocale::Spanish, QLocale::Spain);

// Texto de una medida con su unidad. Vacío si no hay dato.
QString texto(const QVariant &valor, const QString &unidad, int decimales)
{
    if (!valor.isValid())
        return {};

    return Espanol.toString(valor.toDouble(), 'f', decimales) + " " + unidad;
}

} // namespace

Supervisor::Supervisor(SimuladorInvernadero *simulador, QObject *parent)
    : QObject(parent)
    , m_simulador(simulador)
{
    const double temperaturas[] = { 23, 25, 22 };

    m_umbralHelada = m_historico.ajuste("umbral/helada", 2.0).toDouble();
    m_umbralHeladaFin = m_umbralHelada + 2.0;
    m_humedadSueloMin = m_historico.ajuste("umbral/sueloMin", 30.0).toDouble();

    iniciarSuelo();

    // Recuperar la programación y las consignas guardadas
    m_numInv = qBound(3, MaxInv, m_historico.ajuste("numInv", NSim).toInt());

    for (int i = 0; i < MaxInv; ++i) {
        const double porDefecto[] = {
            i < 3 ? temperaturas[i] : 23.0, 80, 400
        };

        m_estado[i].cultivo = m_historico.ajuste(
            QString("cultivo/%1").arg(i),
            i < 3 ? CultivosIniciales[i] : "Tomate").toString();
        m_estado[i].extra = i >= NSim;
        m_estado[i].variables = m_historico.ajuste(
            QString("vars/%1").arg(i), VariablesTodas.join(",")).toString()
                                    .split(",", Qt::SkipEmptyParts);

        for (int s = 0; s < 2; ++s) {
            const QString clave = QString("riego/%1/%2/").arg(i).arg(s);
            m_estado[i].riego[s] = {
                m_historico.ajuste(clave + "hora", "08:00").toString(),
                m_historico.ajuste(clave + "duracion", 15).toInt()
            };
        }

        for (int c = 0; c < NumConsignas; ++c)
            m_estado[i].consignas[c] =
                m_historico.ajuste(QString("consigna/%1/%2").arg(i).arg(c),
                                   porDefecto[c]).toDouble();
    }

    // Recuperar las alarmas que seguían activas al cerrar la aplicación.
    // Si el problema ya no existe, se finalizarán en la primera lectura.
    actualizarIncidencias();

    for (const QVariant &v : std::as_const(m_incidencias)) {
        const QVariantMap fila = v.toMap();

        if (fila["estado"].toString() != "ACTIVA")
            continue;

        for (int t = AlarmaHelada; t <= AlarmaSensor; ++t) {
            if (fila["incidencia"].toString() == Alarmas[t].nombre)
                m_alarmas.append({ fila["id"].toInt(), TipoAlarma(t),
                                   fila["invernadero"].toInt(),
                                   fila["equipo"].toString(),
                                   fila["instante"].toLongLong(),
                                   fila["reconocida"].toBool() });
        }
    }

    // CONEXIÓN CON EL SIMULADOR

    m_vigilancia.setSingleShot(true);
    m_vigilancia.setInterval(EsperaConexion);

    connect(&m_vigilancia, &QTimer::timeout,
            this, &Supervisor::perderConexion);
    connect(m_simulador, &SimuladorInvernadero::datosActualizados,
            this, &Supervisor::actualizar);

    m_reloj.setInterval(1000);
    connect(&m_reloj, &QTimer::timeout, this, [this]() {
        emit relojChanged();
    });
    m_reloj.start();

    prepararDatos();
    actualizarAvisos();
}

// CICLO PRINCIPAL: se ejecuta cada vez que el simulador envía datos

void Supervisor::actualizar()
{
    m_vigilancia.start();

    if (!m_conectado) {
        m_conectado = true;
        emit conectadoChanged();
    }

    leerDatos();
    avanzarSuelo();

    for (int numero = 1; numero <= m_numInv; ++numero) {
        if (numero <= NSim) {
            comprobarAlarmas(numero);
            controlAutomatico(numero);
        }
    }

    leerDatos();
    guardarMedidas();
    prepararDatos();
    actualizarAvisos();
}

void Supervisor::perderConexion()
{
    m_conectado = false;
    emit conectadoChanged();
    prepararDatos();
}

void Supervisor::leerDatos()
{
    for (int i = 0; i < m_numInv; ++i) {
        if (i < NSim) {
            m_estado[i].lecturas = m_simulador->lecturas(i + 1);
        } else {
            // Invernaderos añadidos: lecturas sintéticas (no del simulador)
            m_estado[i].lecturas = {
                { "tempInterior", 22.0 + i },
                { "tempExterior", 14.0 },
                { "humInterior", 60.0 },
                { "humExterior", 55.0 },
                { "radiacion", 300.0 },
                { "suelo1", 40.0 },
                { "suelo2", 38.0 },
                { "equipos", QVariantList { 0, 0, 0, 0, 0, 0 } },
                { "bombaAveriada", false },
                { "hayAgua", true }
            };
        }
    }
}

// CONTROL AUTOMÁTICO

bool Supervisor::horaDeRiego(const Programacion &p) const
{
    const QTime inicio = QTime::fromString(p.hora, "HH:mm");
    int transcurrido = inicio.secsTo(QTime::currentTime());

    // Un riego puede empezar un día y terminar al siguiente
    if (transcurrido < 0)
        transcurrido += 24 * 3600;

    return transcurrido < p.duracion * 60;
}

void Supervisor::controlAutomatico(int numero)
{
    const Invernadero &inv = m_estado[numero - 1];
    const QVariant temperatura = inv.lecturas["tempInterior"];
    const QVariant humedad = inv.lecturas["humInterior"];
    const QVariant radiacion = inv.lecturas["radiacion"];
    const bool hayAgua = inv.lecturas["hayAgua"].toBool();

    // VÁLVULAS: se abren a la hora programada de su sector

    for (int s = 0; s < 2; ++s) {
        if (!inv.manual[Sim::Valvula1 + s])
            ordenar(numero, Sim::Valvula1 + s, horaDeRiego(inv.riego[s]));
    }

    // BOMBA: funciona si hay alguna válvula abierta y llega agua

    if (!inv.manual[Sim::Bomba]) {
        const bool abierta = valorEquipo(numero, Sim::Valvula1) > 0
                             || valorEquipo(numero, Sim::Valvula2) > 0;
        ordenar(numero, Sim::Bomba, abierta && hayAgua);
    }

    // CALEFACCIÓN: mantiene la temperatura de consigna.
    // Sin medida de temperatura se queda como estaba.

    if (!inv.manual[Sim::Calefaccion] && temperatura.isValid()) {
        if (temperatura.toDouble() < inv.consignas[0] - 1)
            ordenar(numero, Sim::Calefaccion, 1);
        else if (temperatura.toDouble() > inv.consignas[0])
            ordenar(numero, Sim::Calefaccion, 0);
    }

    // VENTANAS: se abren por exceso de temperatura o de humedad

    if (!inv.manual[Sim::Ventanas] && temperatura.isValid()) {
        const double exceso = temperatura.toDouble() - inv.consignas[0] - 2;
        double apertura = std::clamp(exceso * 20, 0.0, 100.0);

        if (humedad.isValid() && humedad.toDouble() > inv.consignas[1]
            && temperatura.toDouble() > inv.consignas[0] - 3)
            apertura = std::max(apertura, 30.0);

        ordenar(numero, Sim::Ventanas, qRound(apertura));
    }

    // MALLAS: se despliegan al superar la radiación máxima

    if (!inv.manual[Sim::Mallas] && radiacion.isValid()) {
        const double exceso = radiacion.toDouble() - inv.consignas[2];
        ordenar(numero, Sim::Mallas,
                exceso > 0 ? qRound(std::min(100.0, 50 + exceso / 4)) : 0);
    }
}

void Supervisor::ordenar(int numero, int equipo, double valor)
{
    if (numero <= NSim) {
        m_simulador->ordenar(numero, equipo, valor);
        m_estado[numero - 1].lecturas = m_simulador->lecturas(numero);
    } else {
        QVariantList equipos = m_estado[numero - 1].lecturas["equipos"].toList();
        while (equipos.size() < NumEquipos)
            equipos.append(0.0);
        equipos[equipo] = valor;
        m_estado[numero - 1].lecturas["equipos"] = equipos;
    }
}

double Supervisor::valorEquipo(int numero, int equipo) const
{
    return m_estado[numero - 1].lecturas["equipos"]
        .toList().value(equipo).toDouble();
}

// ALARMAS

void Supervisor::comprobarAlarmas(int numero)
{
    const QVariantMap &datos = m_estado[numero - 1].lecturas;

    // Sensores que han dejado de enviar datos
    for (const InfoSensor &sensor : Sensores)
        comprobarAlarma(AlarmaSensor, numero, sensor.nombre,
                        !datos[sensor.clave].isValid());

    comprobarAlarma(AlarmaBomba, numero, Equipos[Sim::Bomba].nombre,
                    datos["bombaAveriada"].toBool());

    comprobarAlarma(AlarmaCorteAgua, numero, "Suministro",
                    !datos["hayAgua"].toBool());

    // Helada. Sin medida de temperatura no se puede saber si continúa,
    // así que la alarma se queda como estaba.
    const QVariant temperatura = datos["tempInterior"];

    if (temperatura.isValid()) {
        const bool yaActiva = buscarAlarma(AlarmaHelada, numero, "Calefacción");
        const double limite = yaActiva ? m_umbralHeladaFin : m_umbralHelada;

        comprobarAlarma(AlarmaHelada, numero, "Calefacción",
                        temperatura.toDouble() < limite);
    }
}

Supervisor::Alarma *Supervisor::buscarAlarma(TipoAlarma tipo, int numero,
                                             const QString &equipo)
{
    for (Alarma &a : m_alarmas) {
        if (a.tipo == tipo && a.invernadero == numero && a.equipo == equipo)
            return &a;
    }

    return nullptr;
}

void Supervisor::comprobarAlarma(TipoAlarma tipo, int numero,
                                 const QString &equipo, bool activa)
{
    Alarma *alarma = buscarAlarma(tipo, numero, equipo);

    if (activa == (alarma != nullptr))
        return; // no ha cambiado nada

    if (activa) {
        const int id = m_historico.nuevaIncidencia(
            Alarmas[tipo].nombre, numero, equipo, Alarmas[tipo].categoria);

        m_alarmas.append({ id, tipo, numero, equipo,
                           QDateTime::currentMSecsSinceEpoch(), false });
    } else {
        m_historico.finalizarIncidencia(alarma->id);
        m_alarmas.removeAt(alarma - m_alarmas.data());
    }

    emit alarmasChanged();
    actualizarIncidencias();
}

void Supervisor::reconocerAlarma(int id)
{
    for (Alarma &a : m_alarmas) {
        if (a.id == id && !a.reconocida) {
            a.reconocida = true;
            m_historico.reconocerIncidencia(id);
            actualizarIncidencias();
            emit alarmasChanged();
            return;
        }
    }
}

void Supervisor::reconocerTodas()
{
    bool cambio = false;

    for (Alarma &a : m_alarmas) {
        if (!a.reconocida) {
            a.reconocida = true;
            m_historico.reconocerIncidencia(a.id);
            cambio = true;
        }
    }

    if (cambio) {
        actualizarIncidencias();
        emit alarmasChanged();
    }
}

int Supervisor::alarmasPendientes() const
{
    int n = 0;
    for (const Alarma &a : m_alarmas) {
        if (!a.reconocida)
            ++n;
    }
    return n;
}

QString Supervisor::fechaHora() const
{
    return QDateTime::currentDateTime().toString("dd/MM/yyyy  HH:mm:ss");
}

QVariantMap Supervisor::umbrales() const
{
    return {
        { "helada", m_umbralHelada },
        { "sueloMin", m_humedadSueloMin }
    };
}

bool Supervisor::guardarUmbral(const QString &clave, double valor)
{
    if (clave == "helada") {
        if (valor < -5 || valor > 10)
            return false;
        m_umbralHelada = valor;
        m_umbralHeladaFin = valor + 2.0;
        m_historico.guardarAjuste("umbral/helada", valor);
    } else if (clave == "sueloMin") {
        if (valor < 10 || valor > 60)
            return false;
        m_humedadSueloMin = valor;
        m_historico.guardarAjuste("umbral/sueloMin", valor);
    } else {
        return false;
    }

    m_historico.nuevoEvento("Umbral " + clave + ": " + QString::number(valor),
                            0, "Configuración", "Sensores");
    emit ajustesChanged();
    actualizarIncidencias();
    return true;
}

QVariantList Supervisor::alarmas() const
{
    QVariantList lista;

    for (const Alarma &a : m_alarmas) {
        const InfoAlarma &info = Alarmas[a.tipo];

        lista.append(QVariantMap {
            { "id", a.id },
            { "prioridad", info.critica ? "Crítica" : "Alta" },
            { "incidencia", info.nombre },
            { "invernadero", a.invernadero },
            { "equipo", a.equipo },
            { "lugar", QString("Invernadero %1\n%2")
                           .arg(a.invernadero).arg(a.equipo) },
            { "desde", QDateTime::fromMSecsSinceEpoch(a.desde)
                           .toString("dd/MM · HH:mm") },
            { "reconocida", a.reconocida },
            { "causa", info.causa },
            { "consecuencia", info.consecuencia },
            { "actuacion", info.actuacion }
        });
    }

    return lista;
}

void Supervisor::actualizarIncidencias()
{
    m_incidencias = m_historico.incidencias();
    emit incidenciasChanged();
}

// ACCIONES DEL USUARIO

bool Supervisor::cambiarModo(int invernadero, int equipo, bool manual)
{
    if (!m_conectado || invernadero < 1 || invernadero > m_numInv
        || equipo < 0 || equipo >= NumEquipos)
        return false;

    Invernadero &inv = m_estado[invernadero - 1];

    if (equipo == Sim::Bomba && inv.lecturas["bombaAveriada"].toBool())
        return false;

    if (inv.manual[equipo] == manual)
        return true;

    inv.manual[equipo] = manual;

    m_historico.nuevoEvento(manual ? "Cambio a modo manual"
                                   : "Cambio a modo automático",
                            invernadero, Equipos[equipo].nombre,
                            Equipos[equipo].categoria);
    actualizarIncidencias();

    controlAutomatico(invernadero);
    prepararDatos();
    return true;
}

bool Supervisor::controlar(int invernadero, int equipo, double valor)
{
    if (!m_conectado || invernadero < 1 || invernadero > m_numInv
        || equipo < 0 || equipo >= NumEquipos
        || !m_estado[invernadero - 1].manual[equipo])
        return false;

    ordenar(invernadero, equipo, valor);

    // Se comprueba que el equipo ha obedecido antes de darlo por hecho
    if (!qFuzzyCompare(valorEquipo(invernadero, equipo) + 1, valor + 1)) {
        prepararDatos();
        return false;
    }

    m_historico.nuevoEvento("Orden manual: "
                                + textoEstado(invernadero, equipo).toLower(),
                            invernadero, Equipos[equipo].nombre,
                            Equipos[equipo].categoria);
    actualizarIncidencias();

    controlAutomatico(invernadero);
    prepararDatos();
    return true;
}

bool Supervisor::guardarRiego(int invernadero, int sector,
                              const QString &hora, int duracion)
{
    if (!m_conectado || invernadero < 1 || invernadero > m_numInv
        || sector < 0 || sector > 1
        || !QTime::fromString(hora, "HH:mm").isValid()
        || duracion < 1 || duracion > 180)
        return false;

    m_estado[invernadero - 1].riego[sector] = { hora, duracion };

    const QString clave =
        QString("riego/%1/%2/").arg(invernadero - 1).arg(sector);
    m_historico.guardarAjuste(clave + "hora", hora);
    m_historico.guardarAjuste(clave + "duracion", duracion);

    m_historico.nuevoEvento(QString("Riego a las %1, %2 min")
                                .arg(hora).arg(duracion),
                            invernadero,
                            Equipos[Sim::Valvula1 + sector].nombre,
                            "Válvulas");

    emit ajustesChanged();
    actualizarIncidencias();
    return true;
}

bool Supervisor::guardarConsigna(int invernadero, int variable, double valor)
{
    if (!m_conectado || invernadero < 1 || invernadero > m_numInv
        || variable < 0 || variable >= NumConsignas
        || valor < Consignas[variable].minimo
        || valor > Consignas[variable].maximo)
        return false;

    m_estado[invernadero - 1].consignas[variable] = valor;

    m_historico.guardarAjuste(QString("consigna/%1/%2")
                                  .arg(invernadero - 1).arg(variable), valor);

    const InfoEquipo &equipo = Equipos[Consignas[variable].equipo];
    m_historico.nuevoEvento(
        "Consigna: " + Espanol.toString(valor, 'g', 6) + " "
            + Consignas[variable].unidad,
        invernadero, equipo.nombre, equipo.categoria);

    emit ajustesChanged();
    actualizarIncidencias();
    return true;
}

// DATOS PARA LAS PANTALLAS

QString Supervisor::textoEstado(int numero, int equipo) const
{
    const double valor = valorEquipo(numero, equipo);

    switch (equipo) {
    case Sim::Bomba:
        if (m_estado[numero - 1].lecturas["bombaAveriada"].toBool())
            return "Averiada";
        return valor > 0 ? "Encendida" : "Apagada";
    case Sim::Valvula1:
    case Sim::Valvula2:
        return valor > 0 ? "Abierta" : "Cerrada";
    case Sim::Calefaccion:
        return valor > 0 ? "Activa" : "Inactiva";
    default:
        return QString::number(qRound(valor)) + " %";
    }
}

void Supervisor::prepararDatos()
{
    QVariantList lista;

    for (int numero = 1; numero <= m_numInv; ++numero) {
        const Invernadero &inv = m_estado[numero - 1];

        // Sin conexión no se enseñan medidas antiguas como si fueran
        // actuales: todo aparece como «Sin datos»
        const QVariantMap d = m_conectado ? inv.lecturas : QVariantMap();

        // Alarma más importante de este invernadero

        const Alarma *principal = nullptr;

        for (const Alarma &a : m_alarmas) {
            if (a.invernadero == numero
                && (!principal || (Alarmas[a.tipo].critica
                                   && !Alarmas[principal->tipo].critica)))
                principal = &a;
        }

        const bool critica = principal && Alarmas[principal->tipo].critica;

        // Estado del riego

        const bool averiada = d["bombaAveriada"].toBool();
        const bool regando = m_conectado
                             && valorEquipo(numero, Sim::Bomba) > 0
                             && (valorEquipo(numero, Sim::Valvula1) > 0
                                 || valorEquipo(numero, Sim::Valvula2) > 0);
        QString riego = inv.manual[Sim::Bomba] ? "manual" : "automático";

        if (!m_conectado)
            riego = "sin datos";
        else if (averiada || !d["hayAgua"].toBool())
            riego = "interrumpido";
        else if (regando)
            riego += " · regando";

        // Equipos

        QVariantList equipos;

        for (int e = 0; e < NumEquipos; ++e) {
            const double valor = valorEquipo(numero, e);

            equipos.append(QVariantMap {
                { "nombre", Equipos[e].nombre },
                { "tipo", Equipos[e].tipo },
                { "modo", inv.manual[e] ? "Manual" : "Automático" },
                { "valor", Equipos[e].porcentual ? QVariant(qRound(valor))
                                                 : QVariant(valor > 0) },
                { "estado", m_conectado ? textoEstado(numero, e)
                                        : QString() },
                { "averiado", e == Sim::Bomba && averiada },
                { "disponible", m_conectado },
                { "porcentual", Equipos[e].porcentual }
            });
        }

        // Resumen de las dos válvulas

        const int abiertas = (valorEquipo(numero, Sim::Valvula1) > 0)
                             + (valorEquipo(numero, Sim::Valvula2) > 0);
        const QString valvulas = !m_conectado ? QString()
                                 : abiertas == 2 ? "Abiertas"
                                 : abiertas == 1 ? "1 abierta"
                                                 : "Cerradas";

        const auto estadoDe = [&](int e) {
            return equipos[e].toMap()["estado"];
        };

        lista.append(QVariantMap {
            { "numero", numero },
            { "cultivo", inv.cultivo },
            { "variables", inv.variables },
            { "extra", inv.extra },

            { "critica", critica },
            { "averia", principal && !critica },
            { "sinDatos", !m_conectado },
            { "incidencia", principal
                  ? QString(Alarmas[principal->tipo].nombre) + " ("
                        + principal->equipo + ")"
                  : QString() },

            { "riego", riego },
            { "modoRiego", inv.manual[Sim::Bomba] ? "Manual" : "Automático" },
            { "estadoRiego", !m_conectado ? "Sin datos"
                : averiada || !d["hayAgua"].toBool() ? "Interrumpido"
                : regando ? "Regando" : "En espera" },
            { "equipos", !m_conectado ? "sin datos"
                         : averiada ? "Bomba 1 averiada" : "normales" },

            { "temperaturaDisponible", d["tempInterior"].isValid() },
            { "humedadDisponible", d["humInterior"].isValid() },
            { "temperaturaInterior", texto(d["tempInterior"], "°C", 1) },
            { "temperaturaExterior", texto(d["tempExterior"], "°C", 1) },
            { "humedadInterior", texto(d["humInterior"], "%", 0) },
            { "humedadExterior", texto(d["humExterior"], "%", 0) },
            { "radiacion", texto(d["radiacion"], "W/m²", 0) },
            { "suelo1", texto(d["suelo1"], "%", 0) },
            { "suelo2", texto(d["suelo2"], "%", 0) },
            { "sueloMin", m_humedadSueloMin },
            { "sectores", QVariantList { mapaSector(numero, 0),
                                         mapaSector(numero, 1) } },

            { "listaEquipos", equipos },
            { "actuadores", QVariantList {
                  QVariantMap { { "nombre", "Bomba" },
                                { "estado", estadoDe(Sim::Bomba) } },
                  QVariantMap { { "nombre", "Válvulas" },
                                { "estado", valvulas } },
                  QVariantMap { { "nombre", "Ventanas" },
                                { "estado", estadoDe(Sim::Ventanas) } },
                  QVariantMap { { "nombre", "Calefacción" },
                                { "estado", estadoDe(Sim::Calefaccion) } },
                  QVariantMap { { "nombre", "Mallas" },
                                { "estado", estadoDe(Sim::Mallas) } } } }
        });
    }

    m_invernaderos = lista;
    emit datosChanged();
}

QVariantList Supervisor::programaciones() const
{
    QVariantList lista;

    for (int i = 0; i < m_numInv; ++i) {
        QVariantList sectores;

        for (const Programacion &p : m_estado[i].riego)
            sectores.append(QVariantMap { { "hora", p.hora },
                                          { "duracion", p.duracion } });

        lista.append(QVariant(sectores));
    }

    return lista;
}

QVariantList Supervisor::consignas() const
{
    QVariantList lista;

    for (int i = 0; i < m_numInv; ++i)
        lista.append(QVariant(QVariantList(m_estado[i].consignas.begin(),
                                           m_estado[i].consignas.end())));

    return lista;
}

QVariantList Supervisor::variablesDisponibles() const
{
    return {
        QVariantMap { { "clave", "tempInterior" }, { "nombre", "Temperatura interior" } },
        QVariantMap { { "clave", "tempExterior" }, { "nombre", "Temperatura exterior" } },
        QVariantMap { { "clave", "humInterior" }, { "nombre", "Humedad interior" } },
        QVariantMap { { "clave", "humExterior" }, { "nombre", "Humedad exterior" } },
        QVariantMap { { "clave", "radiacion" }, { "nombre", "Radiación solar" } },
        QVariantMap { { "clave", "suelo" }, { "nombre", "Humedad del suelo" } },
        QVariantMap { { "clave", "nutrientes" }, { "nombre", "Macro y micronutrientes" } },
        QVariantMap { { "clave", "ph" }, { "nombre", "pH del suelo" } },
        QVariantMap { { "clave", "ce" }, { "nombre", "Conductividad (CE)" } }
    };
}

bool Supervisor::anadirInvernadero(const QString &cultivo,
                                   const QVariantList &variables)
{
    if (m_numInv >= MaxInv || cultivo.trimmed().isEmpty() || variables.isEmpty())
        return false;

    const int i = m_numInv;
    m_estado[i].cultivo = cultivo.trimmed();
    m_estado[i].extra = true;
    m_estado[i].variables.clear();
    for (const QVariant &v : variables)
        m_estado[i].variables.append(v.toString());

    m_estado[i].riego[0] = { "08:00", 15 };
    m_estado[i].riego[1] = { "08:00", 15 };
    m_estado[i].consignas = { 23, 80, 400 };
    m_estado[i].sectores[0] = {
        "Franco", 6.5, 1.8,
        { 140, 45, 220, 170, 48, 55, 2.5, 1.5, 0.7, 0.3, 0.4, 0.07 }
    };
    m_estado[i].sectores[1] = m_estado[i].sectores[0];

    m_historico.guardarAjuste(QString("cultivo/%1").arg(i), m_estado[i].cultivo);
    m_historico.guardarAjuste(QString("vars/%1").arg(i),
                              m_estado[i].variables.join(","));
    ++m_numInv;
    m_historico.guardarAjuste("numInv", m_numInv);
    m_historico.nuevoEvento("Nuevo invernadero: " + m_estado[i].cultivo,
                            m_numInv, "Configuración", "Sensores");

    prepararDatos();
    actualizarAvisos();
    actualizarIncidencias();
    return true;
}

QVariantList Supervisor::variablesClima() const
{
    QVariantList lista;

    for (const InfoConsigna &c : Consignas)
        lista.append(QVariantMap { { "nombre", c.nombre },
                                   { "unidad", c.unidad },
                                   { "minimo", c.minimo },
                                   { "maximo", c.maximo },
                                   { "equipo", c.equipo } });

    return lista;
}

// HISTÓRICO DE MEDIDAS

void Supervisor::guardarMedidas()
{
    const qint64 ahora = QDateTime::currentMSecsSinceEpoch();

    // Margen de 500 ms por las pequeñas variaciones del reloj
    if (ahora - m_ultimaMedida < PeriodoMedidas - 500)
        return;

    m_ultimaMedida = ahora;

    for (int i = 0; i < m_numInv; ++i) {
        QVariantList valores;

        for (const InfoSensor &sensor : Sensores)
            valores.append(m_estado[i].lecturas[sensor.clave]);

        m_historico.guardarMedidas(i + 1, valores);
    }
}

QVariantList Supervisor::historicoVariable(int invernadero, int variable,
                                           double desde, double hasta) const
{
    return m_historico.medidas(invernadero, variable,
                               qint64(desde), qint64(hasta));
}

// SUELO: textura, pH, CE y nutrientes.
// El simulador oficial no entrega estos datos. Se mantienen en el
// Supervisor para no modificar su interfaz pública (RNF-07) y para
// cubrir lo pedido en las entrevistas de la memoria.

void Supervisor::iniciarSuelo()
{
    // Valores iniciales distintos por invernadero y sector, para poder
    // comparar tomate y pimiento y suelos más porosos o arcillosos.
    const SectorSuelo base[3][2] = {
        {
            { "Franco-arenoso", 6.4, 1.8,
              { 165, 52, 260, 190, 55, 62, 3.1, 1.8, 0.9, 0.4, 0.5, 0.08 } },
            { "Franco", 6.2, 2.0,
              { 148, 48, 240, 175, 50, 58, 2.8, 1.6, 0.8, 0.35, 0.45, 0.07 } }
        },
        {
            { "Franco-arcilloso", 6.6, 2.2,
              { 130, 44, 220, 170, 48, 55, 2.6, 1.5, 0.7, 0.32, 0.42, 0.07 } },
            { "Franco", 6.5, 1.9,
              { 118, 40, 205, 160, 44, 50, 2.4, 1.4, 0.65, 0.30, 0.40, 0.06 } }
        },
        {
            { "Franco-arenoso", 6.3, 1.7,
              { 158, 50, 250, 185, 52, 60, 3.0, 1.7, 0.85, 0.38, 0.48, 0.08 } },
            { "Franco", 6.1, 1.6,
              { 90, 32, 170, 130, 34, 38, 1.6, 0.8, 0.35, 0.15, 0.22, 0.03 } }
        }
    };

    for (int i = 0; i < MaxInv; ++i) {
        for (int s = 0; s < 2; ++s) {
            const SectorSuelo &ref = base[qMin(i, 2)][s];
            m_estado[i].sectores[s] = ref;
            const QString pref = QString("suelo/%1/%2/").arg(i).arg(s);
            m_estado[i].sectores[s].ph =
                m_historico.ajuste(pref + "ph", ref.ph).toDouble();
            m_estado[i].sectores[s].ce =
                m_historico.ajuste(pref + "ce", ref.ce).toDouble();
        }
    }
}

void Supervisor::avanzarSuelo()
{
    // Variación lenta: el análisis de suelo no cambia cada segundo
    // como la temperatura, pero sí responde al riego.
    for (int i = 0; i < m_numInv; ++i) {
        for (int s = 0; s < 2; ++s) {
            SectorSuelo &sec = m_estado[i].sectores[s];
            const bool riego = valorEquipo(i + 1, Sim::Valvula1 + s) > 0
                               && valorEquipo(i + 1, Sim::Bomba) > 0;
            const double paso = riego ? 0.004 : -0.001;

            for (int n = 0; n < NumNutrientes; ++n)
                sec.nutrientes[n] = std::max(0.01, sec.nutrientes[n] + paso);

            sec.ce = std::clamp(sec.ce + (riego ? -0.002 : 0.0005), 0.8, 3.5);
        }
    }
}

QVariantList Supervisor::listaNutrientes(int invernadero, int sector,
                                         bool macros) const
{
    QVariantList lista;
    const bool tomate = m_estado[invernadero - 1].cultivo == "Tomate";
    const SectorSuelo &sec = m_estado[invernadero - 1].sectores[sector];

    for (int n = 0; n < NumNutrientes; ++n) {
        const InfoNutriente &info = Nutrientes[n];
        if (info.macro != macros)
            continue;

        const double valor = sec.nutrientes[n];
        const double minimo = tomate ? info.minTomate : info.minPimiento;
        const double maximo = tomate ? info.maxTomate : info.maxPimiento;
        QString estado = "Adecuado";
        if (valor < minimo)
            estado = "Bajo";
        else if (valor > maximo)
            estado = "Alto";

        lista.append(QVariantMap {
            { "clave", info.clave },
            { "nombre", info.nombre },
            { "unidad", info.unidad },
            { "valor", Espanol.toString(valor, 'f', info.macro ? 0 : 2) },
            { "minimo", minimo },
            { "maximo", maximo },
            { "estado", estado }
        });
    }

    return lista;
}

QVariantMap Supervisor::mapaSector(int invernadero, int sector) const
{
    const SectorSuelo &sec = m_estado[invernadero - 1].sectores[sector];
    const QVariant humedad = m_conectado
        ? m_estado[invernadero - 1].lecturas[sector == 0 ? "suelo1" : "suelo2"]
        : QVariant();

    QString estadoHumedad = "Sin datos";
    if (humedad.isValid()) {
        estadoHumedad = humedad.toDouble() < m_humedadSueloMin
                            ? "Baja" : "Adecuada";
    }

    return {
        { "numero", sector + 1 },
        { "textura", sec.textura },
        { "ph", Espanol.toString(sec.ph, 'f', 1) },
        { "ce", Espanol.toString(sec.ce, 'f', 1) + " dS/m" },
        { "humedad", texto(humedad, "%", 0) },
        { "estadoHumedad", estadoHumedad },
        { "macros", listaNutrientes(invernadero, sector, true) },
        { "micros", listaNutrientes(invernadero, sector, false) }
    };
}

// Avisos no críticos (azul): nutrientes fuera de rango y humedad baja.
// No son alarmas; informan al usuario sin interrumpir.

void Supervisor::actualizarAvisos()
{
    QVariantList activos;
    const qint64 ahora = QDateTime::currentMSecsSinceEpoch();
    const QString marca = QDateTime::currentDateTime().toString("dd/MM · HH:mm");

    for (int i = 1; i <= m_numInv; ++i) {
        for (int s = 0; s < 2; ++s) {
            const QVariantList nutrientes = listaNutrientes(i, s, true)
                                            + listaNutrientes(i, s, false);

            for (const QVariant &v : nutrientes) {
                const QVariantMap n = v.toMap();
                if (n["estado"].toString() == "Adecuado")
                    continue;

                const QString clave = QString("nut/%1/%2/%3")
                                          .arg(i).arg(s).arg(n["clave"].toString());
                const QString mensaje = QString("%1 %2 en sector %3 (%4 %5)")
                                            .arg(n["estado"].toString(),
                                                 n["nombre"].toString())
                                            .arg(s + 1)
                                            .arg(n["valor"].toString(),
                                                 n["unidad"].toString());

                activos.append(QVariantMap {
                    { "id", clave },
                    { "tipo", "suelo" },
                    { "invernadero", i },
                    { "sector", s + 1 },
                    { "titulo", n["nombre"].toString() },
                    { "mensaje", mensaje },
                    { "estado", n["estado"].toString() },
                    { "desde", marca },
                    { "instante", ahora }
                });

                if (!m_avisosVistos.contains(clave)) {
                    m_avisosVistos.insert(clave);
                    QVariantMap hist = activos.last().toMap();
                    hist["finalizacion"] = "—";
                    m_historialAvisos.prepend(hist);
                }
            }

            const QVariant humedad = m_conectado
                ? m_estado[i - 1].lecturas[s == 0 ? "suelo1" : "suelo2"]
                : QVariant();
            if (humedad.isValid() && humedad.toDouble() < m_humedadSueloMin) {
                const QString clave = QString("hum/%1/%2").arg(i).arg(s);
                activos.append(QVariantMap {
                    { "id", clave },
                    { "tipo", "humedad" },
                    { "invernadero", i },
                    { "sector", s + 1 },
                    { "titulo", "Humedad del suelo" },
                    { "mensaje", QString("Humedad baja en sector %1 (%2 %)")
                                     .arg(s + 1)
                                     .arg(Espanol.toString(humedad.toDouble(), 'f', 0)) },
                    { "estado", "Baja" },
                    { "desde", marca },
                    { "instante", ahora }
                });

                if (!m_avisosVistos.contains(clave)) {
                    m_avisosVistos.insert(clave);
                    QVariantMap hist = activos.last().toMap();
                    hist["finalizacion"] = "—";
                    m_historialAvisos.prepend(hist);
                }
            }

            const SectorSuelo &sec = m_estado[i - 1].sectores[s];
            if (sec.ph < 5.5 || sec.ph > 7.5) {
                const QString clave = QString("ph/%1/%2").arg(i).arg(s);
                activos.append(QVariantMap {
                    { "id", clave },
                    { "tipo", "humedad" },
                    { "invernadero", i },
                    { "sector", s + 1 },
                    { "titulo", "pH del suelo" },
                    { "mensaje", QString("pH fuera de rango en sector %1 (%2)")
                                     .arg(s + 1)
                                     .arg(Espanol.toString(sec.ph, 'f', 1)) },
                    { "estado", "Revisión" },
                    { "desde", marca },
                    { "instante", ahora }
                });

                if (!m_avisosVistos.contains(clave)) {
                    m_avisosVistos.insert(clave);
                    QVariantMap hist = activos.last().toMap();
                    hist["finalizacion"] = "—";
                    m_historialAvisos.prepend(hist);
                }
            }
        }
    }

    while (m_historialAvisos.size() > 100)
        m_historialAvisos.removeLast();

    m_avisos = activos;
    emit datosChanged();
    emit avisosHistorialChanged();
}
