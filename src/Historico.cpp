#include "Historico.h"

#include <QDebug>
#include <QDir>
#include <QSqlError>
#include <QSqlQuery>
#include <QStandardPaths>

namespace {

const QStringList columnas = {
    "temp_interior", "temp_exterior", "hum_interior", "hum_exterior",
    "radiacion", "suelo1", "suelo2"
};

qint64 ahora()
{
    return QDateTime::currentMSecsSinceEpoch();
}

bool ejecutar(QSqlQuery &consulta)
{
    if (consulta.exec())
        return true;

    qWarning() << "Error en el histórico:" << consulta.lastError().text();
    return false;
}

} // namespace

Historico::Historico()
{
    const QString carpeta =
        QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(carpeta);

    m_bd = QSqlDatabase::addDatabase("QSQLITE", "historico");
    m_bd.setDatabaseName(carpeta + "/historico.sqlite");

    if (!m_bd.open()) {
        qWarning() << "No se puede abrir el histórico:"
                   << m_bd.lastError().text();
        return;
    }

    qInfo().noquote() << "Histórico guardado en" << m_bd.databaseName();
    crearTablas();
}

Historico::~Historico()
{
    m_bd.close();
}

void Historico::crearTablas()
{
    QSqlQuery q(m_bd);

    q.exec("CREATE TABLE IF NOT EXISTS incidencias ("
           "id INTEGER PRIMARY KEY AUTOINCREMENT,"
           "descripcion TEXT, invernadero INTEGER, equipo TEXT,"
           "categoria TEXT, activacion INTEGER, finalizacion INTEGER,"
           "estado TEXT, reconocida INTEGER DEFAULT 0)");

    q.exec("CREATE TABLE IF NOT EXISTS medidas ("
           "instante INTEGER, invernadero INTEGER,"
           "temp_interior REAL, temp_exterior REAL,"
           "hum_interior REAL, hum_exterior REAL,"
           "radiacion REAL, suelo1 REAL, suelo2 REAL)");

    q.exec("CREATE INDEX IF NOT EXISTS indice_medidas "
           "ON medidas (invernadero, instante)");

    q.exec("CREATE TABLE IF NOT EXISTS ajustes ("
           "clave TEXT PRIMARY KEY, valor)");

    // Las medidas de más de 30 días se borran
    q.prepare("DELETE FROM medidas WHERE instante < ?");
    q.addBindValue(ahora() - 30LL * 24 * 3600 * 1000);
    ejecutar(q);
}

// INCIDENCIAS Y EVENTOS

int Historico::insertar(const QString &descripcion, int invernadero,
                        const QString &equipo, const QString &categoria,
                        const QString &estado)
{
    QSqlQuery q(m_bd);
    q.prepare("INSERT INTO incidencias "
              "(descripcion, invernadero, equipo, categoria,"
              " activacion, estado) VALUES (?, ?, ?, ?, ?, ?)");
    q.addBindValue(descripcion);
    q.addBindValue(invernadero);
    q.addBindValue(equipo);
    q.addBindValue(categoria);
    q.addBindValue(ahora());
    q.addBindValue(estado);

    return ejecutar(q) ? q.lastInsertId().toInt() : -1;
}

int Historico::nuevaIncidencia(const QString &tipo, int invernadero,
                               const QString &equipo,
                               const QString &categoria)
{
    return insertar(tipo, invernadero, equipo, categoria, "ACTIVA");
}

void Historico::nuevoEvento(const QString &descripcion, int invernadero,
                            const QString &equipo, const QString &categoria)
{
    insertar(descripcion, invernadero, equipo, categoria, "Evento");
}

void Historico::finalizarIncidencia(int id)
{
    QSqlQuery q(m_bd);
    q.prepare("UPDATE incidencias SET estado = 'Finalizada',"
              " finalizacion = ? WHERE id = ?");
    q.addBindValue(ahora());
    q.addBindValue(id);
    ejecutar(q);
}

void Historico::reconocerIncidencia(int id)
{
    QSqlQuery q(m_bd);
    q.prepare("UPDATE incidencias SET reconocida = 1 WHERE id = ?");
    q.addBindValue(id);
    ejecutar(q);
}

QVariantList Historico::incidencias() const
{
    QVariantList lista;
    QSqlQuery q(m_bd);

    // Primero las activas y después las más recientes
    q.prepare("SELECT id, descripcion, invernadero, equipo, categoria,"
              " activacion, finalizacion, estado, reconocida "
              "FROM incidencias "
              "ORDER BY estado = 'ACTIVA' DESC, activacion DESC, id DESC "
              "LIMIT 300");

    if (!ejecutar(q))
        return lista;

    while (q.next()) {
        const auto fecha = [&q](int columna) {
            return q.value(columna).isNull()
                       ? QString("—")
                       : QDateTime::fromMSecsSinceEpoch(
                             q.value(columna).toLongLong())
                             .toString("dd/MM · HH:mm");
        };

        lista.append(QVariantMap {
            { "id", q.value(0) },
            { "incidencia", q.value(1) },
            { "invernadero", q.value(2) },
            { "equipo", q.value(3) },
            { "categoria", q.value(4) },
            { "instante", q.value(5) },
            { "activacion", fecha(5) },
            { "finalizacion", fecha(6) },
            { "estado", q.value(7) },
            { "reconocida", q.value(8).toBool() }
        });
    }

    return lista;
}

// MEDIDAS

void Historico::guardarMedidas(int invernadero, const QVariantList &valores)
{
    QSqlQuery q(m_bd);
    q.prepare("INSERT INTO medidas VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
    q.addBindValue(ahora());
    q.addBindValue(invernadero);

    // Una medida sin datos se guarda vacía, nunca con un valor inventado
    for (const QVariant &valor : valores)
        q.addBindValue(valor);

    ejecutar(q);
}

// Devuelve una lista de puntos { instante, valor }. Para que la gráfica
// sea legible se agrupan en unos 40 puntos como máximo (media de cada
// grupo). Un punto sin valor indica que en ese momento no había datos.
QVariantList Historico::medidas(int invernadero, int variable,
                                qint64 desde, qint64 hasta) const
{
    QVariantList puntos;

    if (variable < 0 || variable >= columnas.size() || hasta <= desde)
        return puntos;

    const qint64 grupo = qMax<qint64>(5000, (hasta - desde) / 40);

    QSqlQuery q(m_bd);
    q.prepare(QString("SELECT AVG(instante), AVG(%1) FROM medidas "
                      "WHERE invernadero = ? AND instante BETWEEN ? AND ? "
                      "GROUP BY (instante - ?) / ? ORDER BY 1")
                  .arg(columnas[variable]));
    q.addBindValue(invernadero);
    q.addBindValue(desde);
    q.addBindValue(hasta);
    q.addBindValue(desde);
    q.addBindValue(grupo);

    if (!ejecutar(q))
        return puntos;

    qint64 anterior = -1;

    while (q.next()) {
        const qint64 instante = qint64(q.value(0).toDouble());

        // Hueco: la aplicación estuvo cerrada o sin conexión
        if (anterior >= 0 && instante - anterior > grupo * 5 / 2)
            puntos.append(QVariantMap {
                { "instante", (anterior + instante) / 2 },
                { "valor", QVariant() } });

        puntos.append(QVariantMap {
            { "instante", instante },
            { "valor", q.value(1).isNull() ? QVariant() : q.value(1) } });

        anterior = instante;
    }

    return puntos;
}

// AJUSTES

void Historico::guardarAjuste(const QString &clave, const QVariant &valor)
{
    QSqlQuery q(m_bd);
    q.prepare("INSERT OR REPLACE INTO ajustes (clave, valor) VALUES (?, ?)");
    q.addBindValue(clave);
    q.addBindValue(valor);
    ejecutar(q);
}

QVariant Historico::ajuste(const QString &clave,
                           const QVariant &porDefecto) const
{
    QSqlQuery q(m_bd);
    q.prepare("SELECT valor FROM ajustes WHERE clave = ?");
    q.addBindValue(clave);

    return ejecutar(q) && q.next() ? q.value(0) : porDefecto;
}
