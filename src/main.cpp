#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "config.h"
#include "db.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    Config config;
    Db db;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("appConfig", &config);
    engine.rootContext()->setContextProperty("appDb", &db);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("LibraryQML", "Main");

    return QGuiApplication::exec();
}
