#pragma once

#include "Historico.h"
#include "SimuladorInvernadero.h"

#include <QDateTime>
#include <QObject>
#include <QSet>
#include <QTimer>
#include <QVariantList>
#include <array>

// LÓGICA DE LA APLICACIÓN
// Práctica S3: Q_PROPERTY, Q_INVOKABLE y señales para hablar con QML.
// Práctica S1: la lógica vive en C++; QML solo presenta.
//
// Está entre el simulador y las pantallas:
//   1. Lee las medidas del simulador cada vez que se actualizan.
//   2. Aplica el control automático (riego programado y consignas).
//   3. Detecta las alarmas y las guarda en el histórico.
//   4. Ofrece a QML los datos ya preparados, incluidos los nutrientes
//      del suelo (no los da el simulador oficial: se mantienen aquí
//      para no modificar su interfaz pública, RNF-07).

class Supervisor : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool conectado READ conectado NOTIFY conectadoChanged)
    Q_PROPERTY(QVariantList invernaderos READ invernaderos NOTIFY datosChanged)
    Q_PROPERTY(QVariantList alarmas READ alarmas NOTIFY alarmasChanged)
    Q_PROPERTY(QVariantList avisos READ avisos NOTIFY datosChanged)
    Q_PROPERTY(QVariantList historialAvisos READ historialAvisos NOTIFY avisosHistorialChanged)
    Q_PROPERTY(QVariantList incidencias READ incidencias NOTIFY incidenciasChanged)
    Q_PROPERTY(QVariantList programaciones READ programaciones NOTIFY ajustesChanged)
    Q_PROPERTY(QVariantList consignas READ consignas NOTIFY ajustesChanged)
    Q_PROPERTY(QVariantList variablesClima READ variablesClima CONSTANT)
    Q_PROPERTY(QVariantMap umbrales READ umbrales NOTIFY ajustesChanged)
    Q_PROPERTY(QString fechaHora READ fechaHora NOTIFY relojChanged)
    Q_PROPERTY(int alarmasPendientes READ alarmasPendientes NOTIFY alarmasChanged)
    Q_PROPERTY(int numInvernaderos READ numInvernaderos NOTIFY datosChanged)
    Q_PROPERTY(QVariantList variablesDisponibles READ variablesDisponibles CONSTANT)

public:
    explicit Supervisor(SimuladorInvernadero *simulador,
                        QObject *parent = nullptr);

    bool conectado() const { return m_conectado; }
    QVariantList invernaderos() const { return m_invernaderos; }
    QVariantList alarmas() const;
    QVariantList avisos() const { return m_avisos; }
    QVariantList historialAvisos() const { return m_historialAvisos; }
    QVariantList incidencias() const { return m_incidencias; }
    QVariantList programaciones() const;
    QVariantList consignas() const;
    QVariantList variablesClima() const;
    QVariantList variablesDisponibles() const;
    QVariantMap umbrales() const;
    QString fechaHora() const;
    int alarmasPendientes() const;
    int numInvernaderos() const { return m_numInv; }

    Q_INVOKABLE bool cambiarModo(int invernadero, int equipo, bool manual);
    Q_INVOKABLE bool controlar(int invernadero, int equipo, double valor);
    Q_INVOKABLE bool guardarRiego(int invernadero, int sector,
                                  const QString &hora, int duracion);
    Q_INVOKABLE bool guardarConsigna(int invernadero, int variable,
                                     double valor);
    Q_INVOKABLE bool guardarUmbral(const QString &clave, double valor);
    Q_INVOKABLE bool anadirInvernadero(const QString &cultivo,
                                       const QVariantList &variables);
    Q_INVOKABLE void reconocerAlarma(int id);
    Q_INVOKABLE void reconocerTodas();
    Q_INVOKABLE QVariantList historicoVariable(int invernadero, int variable,
                                               double desde,
                                               double hasta) const;

signals:
    void conectadoChanged();
    void datosChanged();
    void alarmasChanged();
    void avisosHistorialChanged();
    void incidenciasChanged();
    void ajustesChanged();
    void relojChanged();

private:
    static constexpr int MaxInv = 6;
    static constexpr int NSim = SimuladorInvernadero::NumInvernaderos;
    static constexpr int NumEquipos = SimuladorInvernadero::NumEquipos;
    static constexpr int NumConsignas = 3;
    static constexpr int NumNutrientes = 12;

    enum TipoAlarma { AlarmaHelada, AlarmaCorteAgua, AlarmaBomba, AlarmaSensor };

    struct Programacion {
        QString hora;
        int duracion;
    };

    struct Alarma {
        int id;
        TipoAlarma tipo;
        int invernadero;
        QString equipo;
        qint64 desde;
        bool reconocida;
    };

    struct SectorSuelo {
        QString textura;
        double ph;
        double ce;
        std::array<double, NumNutrientes> nutrientes{};
    };

    struct Invernadero {
        QVariantMap lecturas;
        std::array<bool, NumEquipos> manual{};
        std::array<Programacion, 2> riego;
        std::array<double, NumConsignas> consignas;
        std::array<SectorSuelo, 2> sectores;
        QString cultivo;
        QStringList variables; // claves visibles en la interfaz
        bool extra = false;    // no viene del simulador oficial
    };

    void actualizar();
    void perderConexion();
    void leerDatos();
    void controlAutomatico(int numero);
    void comprobarAlarmas(int numero);
    void comprobarAlarma(TipoAlarma tipo, int numero, const QString &equipo,
                         bool activa);
    void prepararDatos();
    void guardarMedidas();
    void actualizarIncidencias();
    void iniciarSuelo();
    void avanzarSuelo();
    void actualizarAvisos();
    QVariantMap mapaSector(int invernadero, int sector) const;
    QVariantList listaNutrientes(int invernadero, int sector, bool macros) const;

    Alarma *buscarAlarma(TipoAlarma tipo, int numero, const QString &equipo);
    bool horaDeRiego(const Programacion &programacion) const;
    double valorEquipo(int numero, int equipo) const;
    void ordenar(int numero, int equipo, double valor);
    QString textoEstado(int numero, int equipo) const;

    SimuladorInvernadero *m_simulador;
    Historico m_historico;

    std::array<Invernadero, MaxInv> m_estado;
    int m_numInv = NSim;
    QList<Alarma> m_alarmas;
    QVariantList m_invernaderos;
    QVariantList m_avisos;
    QVariantList m_historialAvisos;
    QVariantList m_incidencias;
    QSet<QString> m_avisosVistos;

    QTimer m_vigilancia;
    QTimer m_reloj;
    bool m_conectado = false;
    qint64 m_ultimaMedida = 0;

    double m_umbralHelada = 2.0;
    double m_umbralHeladaFin = 4.0;
    double m_humedadSueloMin = 30.0;
};
