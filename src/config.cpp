#include "config.h"
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QDebug>

Config::Config(QObject *parent) : QObject(parent)
{}

Config::Config(const QString &hostname, const QString &database, const QString &username, const QString &password, QObject *parent)
    : QObject(parent), hostname(hostname), database(database),
    username(username), password(password) {}

QString Config::getHostname() const {
    return hostname;
}

QString Config::getDatabase() const {
    return database;
}

QString Config::getUsername() const {
    return username;
}

QString Config::getPassword() const {
    return password;
}

void Config::setHostname(const QString &val) {
    if (hostname != val){
        hostname = val;
        emit configChanged();
    }
}

void Config::setDatabase(const QString &val) {
    if (database != val){
        database = val;
        emit configChanged();
    }
}

void Config::setUsername(const QString&val) {
    if (username != val){
        username = val;
        emit configChanged();
    }
}

void Config::setPassword(const QString &val) {
    if (password != val){
        password = val;
        emit configChanged();
    }
}

bool Config::readJson() {
    QFile file("config.json");
    if (!file.open(QIODevice::ReadOnly))
        return false;

    QJsonDocument doc = QJsonDocument::fromJson(file.readAll());
    if (!doc.isObject()) {
        qWarning() << "Invalid config.json format";
        return false;
    }

    QJsonObject json = doc.object();
    hostname = json["hostname"].toString();
    database = json["database"].toString();
    username = json["username"].toString();
    password = json["password"].toString();
    emit configChanged();
    return true;
}

bool Config::saveJson() {
    QJsonObject json;
    json["hostname"] = hostname;
    json["database"] = database;
    json["username"] = username;
    json["password"] = password;

    QJsonDocument doc(json);
    QFile file("config.json");
    if (file.open(QIODevice::WriteOnly)){
        file.write(doc.toJson(QJsonDocument::Indented));
        file.close();
        qDebug() << "JSON successfully saved";
        return true;
    }
    return false;
}