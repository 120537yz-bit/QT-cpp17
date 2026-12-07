#include "NoteController.h"

#include <QDir>
#include <QStandardPaths>
#include <QSqlQuery>
#include <QSqlError>
#include <QDateTime>
#include <QDebug>

NoteController::NoteController(QObject *parent)
    : QObject(parent)
{
    if (openDatabase()) {
        refresh();
        setStatus(QStringLiteral("已连接本地数据库"));
    } else {
        setStatus(QStringLiteral("数据库初始化失败，请查看应用输出"));
    }
}

NoteController::~NoteController()
{
    if (m_db.isValid()) {
        m_db.close();
        m_db = QSqlDatabase();
        QSqlDatabase::removeDatabase(m_connectionName);
    }
}

QVariantList NoteController::notes() const
{
    return m_notes;
}

QString NoteController::statusText() const
{
    return m_statusText;
}

void NoteController::setStatus(const QString &text)
{
    if (m_statusText == text)
        return;

    m_statusText = text;
    emit statusTextChanged();
}

bool NoteController::openDatabase()
{
    const QString dataDir =
        QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);

    if (!QDir().mkpath(dataDir)) {
        qWarning() << "Cannot create app data directory:" << dataDir;
        return false;
    }

    m_db = QSqlDatabase::addDatabase(QStringLiteral("QSQLITE"),
                                     m_connectionName);
    m_db.setDatabaseName(dataDir + QStringLiteral("/notes.db"));

    if (!m_db.open()) {
        qWarning() << "Database open failed:" << m_db.lastError().text();
        return false;
    }

    QSqlQuery query(m_db);
    if (!query.exec(
            "CREATE TABLE IF NOT EXISTS notes ("
            "id INTEGER PRIMARY KEY AUTOINCREMENT,"
            "title TEXT NOT NULL,"
            "content TEXT NOT NULL,"
            "updated_at TEXT NOT NULL"
            ")")) {
        qWarning() << "Create table failed:" << query.lastError().text();
        return false;
    }

    return true;
}

void NoteController::refresh()
{
    if (!m_db.isOpen()) {
        setStatus(QStringLiteral("数据库不可用"));
        return;
    }

    QVariantList result;
    QSqlQuery query(m_db);
    query.prepare("SELECT id, title, content, updated_at "
                  "FROM notes ORDER BY updated_at DESC, id DESC");

    if (!query.exec()) {
        qWarning() << "Load notes failed:" << query.lastError().text();
        setStatus(QStringLiteral("读取笔记失败"));
        return;
    }

    while (query.next()) {
        QVariantMap item;
        item.insert(QStringLiteral("id"), query.value(0));
        item.insert(QStringLiteral("title"), query.value(1));
        item.insert(QStringLiteral("content"), query.value(2));
        item.insert(QStringLiteral("updatedAt"), query.value(3));
        result.append(item);
    }

    m_notes = result;
    emit notesChanged();
    setStatus(QStringLiteral("共 %1 条笔记").arg(m_notes.size()));
}

void NoteController::addNote(const QString &title, const QString &content)
{
    if (!m_db.isOpen())
        return;

    const QString cleanTitle = title.trimmed().isEmpty()
        ? QStringLiteral("无标题笔记") : title.trimmed();

    QSqlQuery query(m_db);
    query.prepare("INSERT INTO notes(title, content, updated_at) "
                  "VALUES(:title, :content, :updated)");
    query.bindValue(QStringLiteral(":title"), cleanTitle);
    query.bindValue(QStringLiteral(":content"), content);
    query.bindValue(QStringLiteral(":updated"),
                    QDateTime::currentDateTime().toString(Qt::ISODate));

    if (!query.exec()) {
        qWarning() << "Add note failed:" << query.lastError().text();
        setStatus(QStringLiteral("新增笔记失败"));
        return;
    }

    refresh();
    setStatus(QStringLiteral("笔记已保存"));
}

void NoteController::updateNote(qint64 id, const QString &title,
                                const QString &content)
{
    if (!m_db.isOpen() || id <= 0)
        return;

    const QString cleanTitle = title.trimmed().isEmpty()
        ? QStringLiteral("无标题笔记") : title.trimmed();

    QSqlQuery query(m_db);
    query.prepare("UPDATE notes SET title=:title, content=:content, "
                  "updated_at=:updated WHERE id=:id");
    query.bindValue(QStringLiteral(":title"), cleanTitle);
    query.bindValue(QStringLiteral(":content"), content);
    query.bindValue(QStringLiteral(":updated"),
                    QDateTime::currentDateTime().toString(Qt::ISODate));
    query.bindValue(QStringLiteral(":id"), id);

    if (!query.exec()) {
        qWarning() << "Update note failed:" << query.lastError().text();
        setStatus(QStringLiteral("更新笔记失败"));
        return;
    }

    refresh();
    setStatus(QStringLiteral("修改已保存"));
}

void NoteController::deleteNote(qint64 id)
{
    if (!m_db.isOpen() || id <= 0)
        return;

    QSqlQuery query(m_db);
    query.prepare("DELETE FROM notes WHERE id=:id");
    query.bindValue(QStringLiteral(":id"), id);

    if (!query.exec()) {
        qWarning() << "Delete note failed:" << query.lastError().text();
        setStatus(QStringLiteral("删除笔记失败"));
        return;
    }

    refresh();
    setStatus(QStringLiteral("笔记已删除"));
}
