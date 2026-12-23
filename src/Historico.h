#pragma once

#include <QDateTime>
#include <QSqlDatabase>
#include <QVariantList>
#include <QVariantMap>

// Guarda en SQLite las incidencias, los eventos, las medidas y los
// ajustes, para que no se pierdan al cerrar la aplicación.
// El enunciado pide histórico en fichero o SQLite (RF-08).
// Práctica S6: datos tabulares persistentes consultables desde QML.
// Qt Sql (QSqlDatabase) — visto en requisitos técnicos del proyecto.

class Historico
{
public:
    Historico();
    ~Historico();

    // INCIDENCIAS Y EVENTOS

    int nuevaIncidencia(const QString &tipo, int invernadero,
                        const QString &equipo, const QString &categoria);
    void finalizarIncidencia(int id);
    void reconocerIncidencia(int id);
    void nuevoEvento(const QString &descripcion, int invernadero,
                     const QString &equipo, const QString &categoria);

    QVariantList incidencias() const;

    // MEDIDAS

    void guardarMedidas(int invernadero, const QVariantList &valores);
    QVariantList medidas(int invernadero, int variable,
                         qint64 desde, qint64 hasta) const;

    // AJUSTES (programación de riego y consignas)

    void guardarAjuste(const QString &clave, const QVariant &valor);
    QVariant ajuste(const QString &clave, const QVariant &porDefecto) const;

private:
    void crearTablas();
    int insertar(const QString &descripcion, int invernadero,
                 const QString &equipo, const QString &categoria,
                 const QString &estado);

    QSqlDatabase m_bd;
};
