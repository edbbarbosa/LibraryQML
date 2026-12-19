#include "db.h"
#include <QSqlQuery>
#include <QSqlError>
#include <QDebug>

Db::Db(QObject *parent) : QObject(parent)
{}

Db::~Db() {
    delete model;
    model = nullptr;
    if (db.isOpen()) {
        db.close();
    }
}

QSqlTableModel* Db::tableModel() const {
    return model;
}

bool Db::connectToDatabase(const QString &hostname, const QString &database,
                           const QString &username, const QString &password) {
    if (QSqlDatabase::contains(QSqlDatabase::defaultConnection)) {
        db = QSqlDatabase::database(QSqlDatabase::defaultConnection);
        if (db.isOpen())
            db.close();
    } else {
        db = QSqlDatabase::addDatabase("QMYSQL");
    }

    db.setHostName(hostname);
    db.setDatabaseName(database);
    db.setUserName(username);
    db.setPassword(password);

    if (!db.open()) {
        const QString err = tr("Unable to connect to MySQL: ") + db.lastError().text();
        qWarning() << err;
        emit errorOccurred(err);
        return false;
    }

    refreshTable();
    return true;
}

void Db::refreshTable() {
    if (!db.isOpen())
        return;

    if (!model) {
        model = new QSqlTableModel(this, db);
        model->setEditStrategy(QSqlTableModel::OnFieldChange);
        emit tableModelChanged();
    }

    model->setTable("books");
    if (!model->select()) {
        qWarning() << tr("Select error:") << model->lastError().text();
        emit errorOccurred(tr("Select error: ") + model->lastError().text());
    }

    const struct {
        const char *field;
        QString label;
    } headers[] = {
        {"isbn", tr("ISBN")},
        {"title", tr("Title")},
        {"author", tr("Author")},
        {"publisher", tr("Publisher")},
        {"price", tr("Price")},
        {"year", tr("Year")},
        {"edition", tr("Edition")}
    };

    for (const auto &h : headers) {
        const int col = model->fieldIndex(h.field);
        if (col >= 0) {
            model->setHeaderData(col, Qt::Horizontal, h.label);
        }
    }
}

bool Db::addBook(const QString &isbn, const QString &title,
                 const QString &author, const QString &publisher,
                 const QString &price, const QString &year,
                 const QString &edition) {
    if (!db.isOpen()) {
        emit errorOccurred("Database is not open.");
        return false;
    }

    QSqlQuery query(db);
    query.prepare("INSERT INTO books (isbn, title, author, publisher, price, year, edition) "
                  "VALUES (:isbn, :title, :author, :publisher, :price, :year, :edition)");
    query.bindValue(":isbn", isbn);
    query.bindValue(":title", title);
    query.bindValue(":author", author);
    query.bindValue(":publisher", publisher);
    query.bindValue(":price", price);
    query.bindValue(":year", year);
    query.bindValue(":edition", edition);

    if (!query.exec()) {
        const QString err = tr("Insert failed: ") + query.lastError().text();
        qWarning() << err;
        emit errorOccurred(err);
        return false;
    }

    refreshTable();
    qDebug() << tr("Title:") << title << tr("| BOOK SUCCESSFULLY INSERTED");
    return true;
}

bool Db::removeRow(int row) {
    if (!model || row < 0 || row >= model->rowCount())
        return false;

    if (!model->removeRow(row)) {
        emit errorOccurred("Failed to remove row: " + model->lastError().text());
        return false;
    }
    refreshTable();
    return true;
}

bool Db::isOpen() {
    return db.isOpen();
}