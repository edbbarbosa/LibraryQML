#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QTranslator>
#include <QLocale>
#include "config.h"
#include "db.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    Config config;
    Db db;

    const QLocale systemLocale = QLocale::system();
    QLocale::setDefault(systemLocale);

    QTranslator translator;
    const bool loaded = translator.load(
        systemLocale,
        QStringLiteral("LibraryQML"),
        QStringLiteral("_"),
        QStringLiteral(":/i18n")
        );
    if (loaded) {
        app.installTranslator(&translator);
    }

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
