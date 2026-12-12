#ifndef CONFIG_H
#define CONFIG_H

#include <QObject>
#include <QString>
#include <qqmlintegration.h>

class Config : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString hostname READ getHostname WRITE setHostname NOTIFY configChanged)
    Q_PROPERTY(QString database READ getDatabase WRITE setDatabase NOTIFY configChanged)
    Q_PROPERTY(QString username READ getUsername WRITE setUsername NOTIFY configChanged)
    Q_PROPERTY(QString password READ getPassword WRITE setPassword NOTIFY configChanged)
public:
    explicit Config(QObject *parent = nullptr);
    Config(const QString &hostname, const QString &database,
           const QString &username, const QString &password, QObject *parent = nullptr);
    Q_INVOKABLE bool readJson();
    Q_INVOKABLE bool saveJson();
    QString getHostname() const;
    QString getDatabase() const;
    QString getUsername() const;
    QString getPassword() const;
    void setHostname(const QString &val);
    void setDatabase(const QString &val);
    void setUsername(const QString &val);
    void setPassword(const QString &val);
signals:
    void configChanged();
private:
    QString hostname, database, username, password;
};

#endif // CONFIG_H
