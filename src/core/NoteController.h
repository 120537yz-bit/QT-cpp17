#ifndef NOTECONTROLLER_H
#define NOTECONTROLLER_H

#include <QObject>
#include <QVariantList>
#include <QSqlDatabase>
#include <QString>

class NoteController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList notes READ notes NOTIFY notesChanged)
    Q_PROPERTY(QString statusText READ statusText NOTIFY statusTextChanged)

public:
    explicit NoteController(QObject *parent = nullptr);
    ~NoteController();

    QVariantList notes() const;
    QString statusText() const;

    Q_INVOKABLE void addNote(const QString &title, const QString &content);
    Q_INVOKABLE void updateNote(qint64 id, const QString &title,
                                const QString &content);
    Q_INVOKABLE void deleteNote(qint64 id);
    Q_INVOKABLE void refresh();

signals:
    void notesChanged();
    void statusTextChanged();

private:
    bool openDatabase();
    void setStatus(const QString &text);

    QSqlDatabase m_db;
    QVariantList m_notes;
    QString m_statusText;
    QString m_connectionName = QStringLiteral("DailyKitNotepadConnection");
};

#endif // NOTECONTROLLER_H
