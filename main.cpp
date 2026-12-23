// main.cpp — arranque de la aplicación.
// Práctica S1: QGuiApplication y QQmlApplicationEngine.
// Práctica S3: setContextProperty para exponer el Supervisor a QML.
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>

#include "SimuladorInvernadero.h"
#include "Supervisor.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setOrganizationName("IHM-Grupo1.6");
    app.setApplicationName("InvernaderoAutomatizado");

    // Estilo que permite personalizar todos los controles
    QQuickStyle::setStyle("Basic");

    // LÓGICA EN C++

    SimuladorInvernadero simulador;
    Supervisor supervisor(&simulador);

    // INTERFAZ EN QML

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("supervisor", &supervisor);
    engine.rootContext()->setContextProperty("simulador", &simulador);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("INVERNADERO", "Main");

    return QGuiApplication::exec();
}
