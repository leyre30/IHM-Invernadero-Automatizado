#include "SimuladorInvernadero.h"

#include <QRandomGenerator>
#include <QTime>
#include <QtMath>
#include <algorithm>

namespace {

// Pequeña variación aleatoria entre -amplitud y +amplitud
double ruido(double amplitud)
{
    return (QRandomGenerator::global()->generateDouble() * 2 - 1) * amplitud;
}

// Acerca un valor a su objetivo poco a poco
void acercar(double &valor, double objetivo, double velocidad)
{
    valor += (objetivo - valor) * velocidad;
}

double tempExteriorNormal(double hora)
{
    // Mínima de madrugada y máxima sobre las 15:00
    return 13 + 5 * qCos((hora - 15) / 24 * 2 * M_PI);
}

double radiacionNormal(double hora)
{
    // Solo hay sol entre las 7:30 y las 17:30
    if (hora < 7.5 || hora > 17.5)
        return 0;

    return 550 * qSin((hora - 7.5) / 10 * M_PI);
}

} // namespace

SimuladorInvernadero::SimuladorInvernadero(QObject *parent)
    : QObject(parent)
{
    const QTime t = QTime::currentTime();
    const double hora = t.hour() + t.minute() / 60.0;
    const double ext = tempExteriorNormal(hora);
    const double rad = radiacionNormal(hora);

    m_estados[0] = { 22.5, ext, 65, 60, rad, { 46, 39 } };
    m_estados[1] = { 24.5, ext, 61, 60, rad, { 38, 28 } };
    m_estados[2] = { 21.5, ext, 58, 60, rad, { 42, 35 } };

    connect(&m_reloj, &QTimer::timeout, this, &SimuladorInvernadero::avanzar);
    m_reloj.start(1000);
}

bool SimuladorInvernadero::valido(int invernadero)
{
    return invernadero >= 1 && invernadero <= NumInvernaderos;
}

void SimuladorInvernadero::setActivo(bool activo)
{
    if (m_activo == activo)
        return;

    m_activo = activo;

    if (activo)
        m_reloj.start(1000);
    else
        m_reloj.stop();

    emit activoChanged();
}

QVariantMap SimuladorInvernadero::lecturas(int invernadero) const
{
    if (!valido(invernadero))
        return {};

    const Estado &e = m_estados[invernadero - 1];

    return {
        { "tempInterior", e.fallos[SensorSinDatos] ? QVariant()
                                                   : QVariant(e.tempInterior) },
        { "tempExterior", e.tempExterior },
        { "humInterior", e.humInterior },
        { "humExterior", e.humExterior },
        { "radiacion", e.radiacion },
        { "suelo1", e.suelo[0] },
        { "suelo2", e.suelo[1] },
        { "equipos", QVariantList(e.equipos.begin(), e.equipos.end()) },
        { "bombaAveriada", e.fallos[BombaAveriada] },
        { "hayAgua", !e.fallos[CorteAgua] }
    };
}

void SimuladorInvernadero::ordenar(int invernadero, int equipo, double valor)
{
    if (!valido(invernadero) || equipo < 0 || equipo >= NumEquipos)
        return;

    Estado &e = m_estados[invernadero - 1];

    // Una bomba averiada no obedece
    if (equipo == Bomba && e.fallos[BombaAveriada])
        return;

    const bool porcentual = equipo == Ventanas || equipo == Mallas;
    e.equipos[equipo] = std::clamp(valor, 0.0, porcentual ? 100.0 : 1.0);
}

void SimuladorInvernadero::provocarFallo(int invernadero, int fallo, bool activo)
{
    if (!valido(invernadero) || fallo < 0 || fallo >= NumFallos)
        return;

    Estado &e = m_estados[invernadero - 1];

    if (e.fallos[fallo] == activo)
        return;

    e.fallos[fallo] = activo;

    // Al averiarse, la bomba se para
    if (fallo == BombaAveriada && activo)
        e.equipos[Bomba] = 0;

    emit fallosChanged();
}

bool SimuladorInvernadero::falloActivo(int invernadero, int fallo) const
{
    if (!valido(invernadero) || fallo < 0 || fallo >= NumFallos)
        return false;

    return m_estados[invernadero - 1].fallos[fallo];
}

// Un paso de simulación por segundo
void SimuladorInvernadero::avanzar()
{
    const QTime t = QTime::currentTime();
    const double hora = t.hour() + t.minute() / 60.0;

    for (Estado &e : m_estados)
        avanzarInvernadero(e, hora);

    emit datosActualizados();
}

void SimuladorInvernadero::avanzarInvernadero(Estado &e, double hora)
{
    const bool helada = e.fallos[Helada];
    const double ventanas = e.equipos[Ventanas] / 100;
    const double mallas = e.equipos[Mallas] / 100;

    // EXTERIOR

    acercar(e.tempExterior, helada ? -8 : tempExteriorNormal(hora), 0.2);
    acercar(e.humExterior, helada ? 85 : 60, 0.05);
    acercar(e.radiacion, radiacionNormal(hora), 0.2);

    // TEMPERATURA INTERIOR
    // Con helada la calefacción ayuda, pero no es suficiente

    const double calor = e.equipos[Calefaccion] > 0 ? (helada ? 6 : 15) : 0;
    const double sol = e.radiacion * (1 - 0.7 * mallas) * 0.02;

    double equilibrio = e.tempExterior + 2 + sol + calor;
    equilibrio -= (equilibrio - e.tempExterior) * 0.7 * ventanas;

    acercar(e.tempInterior, equilibrio, helada ? 0.1 : 0.03);
    e.tempInterior += ruido(0.05);

    // HUMEDAD DEL SUELO

    const bool llegaAgua = e.equipos[Bomba] > 0
                           && !e.fallos[BombaAveriada]
                           && !e.fallos[CorteAgua];
    bool regando = false;

    for (int s = 0; s < 2; ++s) {
        const bool riega = llegaAgua && e.equipos[Valvula1 + s] > 0;
        regando = regando || riega;

        e.suelo[s] = std::clamp(e.suelo[s] + (riega ? 0.2 : -0.003),
                                15.0, 85.0);
    }

    // HUMEDAD INTERIOR

    acercar(e.humInterior,
            63 + (regando ? 12 : 0) - 10 * ventanas, 0.02);
    e.humInterior = std::clamp(e.humInterior + ruido(0.1), 0.0, 100.0);
}
