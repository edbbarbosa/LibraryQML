#ifndef MYSQLMODEL_H
#define MYSQLMODEL_H
#include <QSqlQueryModel>
#include <QSqlDatabase>
#include <QSqlQuery>
#include <QSqlError>
#include <QDebug>

class MySqlModel: public QSqlQueryModel{
    Q_OBJECT
public:
    MySqlModel(QObject *parent = nullptr): QSqlQueryModel(parent){}
    Q_INVOKABLE void connect(const QString &host, const QString &dbName,
                            const QString &user, const QString &password,
                            const QString &queryStr){
        QSqlDatabase db = QSqlDatabase::contains("mysql_connection")
            ? QSqlDatabase::database("mysql_connection")
            : QSqlDatabase::addDatabase("QMYSQL", "mysql_connection");

        db.setHostName(host);
        db.setDatabaseName(dbName);
        db.setUserName(user);
        db.setPassword(password);

        if(!db.open()){
            qDebug() << "Error" << db.lastError().text();
            return;
        }

        setQuery(queryStr, db);
        if(lastError().isValid()){
            qDebug() << "Error:" << lastError().text();
        }
    }

    QHash<int, QByteArray> roleNames() const override {
        QHash<int, QByteArray> roles = QSqlQueryModel::roleNames();
        roles[Qt::DisplayRole] = "display";
        for (int i = 0; i < columnCount(); ++i){
            roles[Qt::UserRole + 1 + i] = headerData(i, Qt::Horizontal).toString().toUtf8();
        }
        return roles;
    }

    QVariant data(const QModelIndex &index, int role) const override {
        if (role < Qt::UserRole){
            return QSqlQueryModel::data(index, role);
        }
        int columnIdx = role - Qt::UserRole - 1;
        QModelIndex modelIndex = this->index(index.row(), columnIdx);
        return QSqlQueryModel::data(modelIndex, Qt::DisplayRole);
    }
};

#endif // MYSQLMODEL_H
