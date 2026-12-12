#ifndef DB_H
#define DB_H

#include <QObject>
#include <QSqlDatabase>
#include <QSqlTableModel>
#include <QString>
#include <qqmlintegration.h>

class Db : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QSqlTableModel* tableModel READ tableModel NOTIFY tableModelChanged)
public:
    explicit Db(QObject *parent = nullptr);
    ~Db() override;
    QSqlTableModel* tableModel() const;
    Q_INVOKABLE bool connectToDatabase(const QString &hostname, const QString &database,
                                       const QString &username, const QString &password);
    Q_INVOKABLE void refreshTable();
    Q_INVOKABLE bool addBook(const QString &isbn, const QString &title,
                             const QString &author, const QString &publisher,
                             const QString &price, const QString &year,
                             const QString &edition);
    Q_INVOKABLE bool removeRow(int row);
    Q_INVOKABLE bool isOpen();
signals:
    void tableModelChanged();
    void errorOccurred(const QString &message);
private:
    QSqlDatabase db;
    QSqlTableModel *model = nullptr;
};

#endif // DB_H
