#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QCoreApplication>
#include <QUrl>
#include "core/NoteController.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QCoreApplication::setOrganizationName(QStringLiteral("DailyKit"));
    QCoreApplication::setApplicationName(QStringLiteral("DailyKitNotepad"));
    QCoreApplication::setApplicationVersion(QStringLiteral("1.0.0"));

    NoteController controller;
    QQmlApplicationEngine engine;

    engine.rootContext()->setContextProperty(
        QStringLiteral("noteController"), &controller);

    // engine.loadFromModule(QStringLiteral("DailyKit"),
    //                       QStringLiteral("Main"));
    engine.load(QUrl(QStringLiteral("qrc:/DailyKit/qml/Main.qml")));

    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
