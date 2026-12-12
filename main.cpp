#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "MySqlModel.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    qmlRegisterType<MySqlModel>("LibraryQML", 1, 0, "MySqlModel");

    QQmlApplicationEngine engine;

    QObject::connect(&engine, &QQmlApplicationEngine::warnings, &app, [](const QList<QQmlError> &warnings) {
        for (const QQmlError &warning : warnings)
            qDebug() << "QML Erro/Aviso:" << warning.toString();
    });

    const QUrl url(QStringLiteral("qrc:/qt/qml/LibraryQML/Main.qml"));

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreated,
        &app,
        [url](QObject *obj, const QUrl &objUrl) {
            if (!obj && url == objUrl){
                QCoreApplication::exit(-1);
            }
        }, Qt::QueuedConnection);
    engine.load(url);

    return QGuiApplication::exec();
}
