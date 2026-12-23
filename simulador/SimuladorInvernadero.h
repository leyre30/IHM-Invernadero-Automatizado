#pragma once

#include <QObject>
#include <QTimer>
#include <QVariantMap>
#include <array>

// SIMULADOR PROVISIONAL
//
// Hecho por el grupo mientras no se dispone del simulador de la
// asignatura. Imita tres invernaderos: genera las medidas de los
// sensores, obedece las órdenes a los actuadores y permite provocar
// los cuatro fallos del enunciado.
//
// La aplicación solo usa su parte pública (propiedades, señales y
// funciones públicas). No sabe nada de alarmas ni de la interfaz.

class SimuladorInvernadero : public QObject
{
    Q_OBJECT

    // false = el simulador deja de enviar datos
    Q_PROPERTY(bool activo READ activo WRITE setActivo NOTIFY activoChanged)

public:
    enum Equipo { Bomba, Valvula1, Valvula2, Ventanas, Calefaccion, Mallas };
    Q_ENUM(Equipo)

    enum Fallo { Helada, BombaAveriada, SensorSinDatos, CorteAgua };
    Q_ENUM(Fallo)

    static constexpr int NumInvernaderos = 3;
    static constexpr int NumEquipos = 6;
    static constexpr int NumFallos = 4;

    explicit SimuladorInvernadero(QObject *parent = nullptr);

    bool activo() const { return m_activo; }
    void setActivo(bool activo);

    // Medidas y estados de un invernadero (1 a 3).
    // Una medida sin datos se devuelve como QVariant no válido.
    Q_INVOKABLE QVariantMap lecturas(int invernadero) const;

    // Orden a un actuador: 0/1 en bomba, válvulas y calefacción;
    // de 0 a 100 en ventanas y mallas.
    Q_INVOKABLE void ordenar(int invernadero, int equipo, double valor);

    // Provocar (true) o resolver (false) un fallo
    Q_INVOKABLE void provocarFallo(int invernadero, int fallo, bool activo);
    Q_INVOKABLE bool falloActivo(int invernadero, int fallo) const;

signals:
    void datosActualizados();
    void activoChanged();
    void fallosChanged();

private:
    struct Estado {
        double tempInterior;
        double tempExterior;
        double humInterior;
        double humExterior;
        double radiacion;
        std::array<double, 2> suelo;
        std::array<double, NumEquipos> equipos{};
        std::array<bool, NumFallos> fallos{};
    };

    static bool valido(int invernadero);
    void avanzar();
    void avanzarInvernadero(Estado &e, double hora);

    std::array<Estado, NumInvernaderos> m_estados;
    QTimer m_reloj;
    bool m_activo = true;
};
