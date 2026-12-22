#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QUrl>

#include "AlarmAudio.h"
#include "GreenhouseController.h"
#include "GreenhouseSimulator.h"
#include "HistoryStorage.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QCoreApplication::setOrganizationName(QStringLiteral("UPV_IHM"));
    QCoreApplication::setApplicationName(QStringLiteral("InvernaderoAutomatizado"));
    QQuickStyle::setStyle(QStringLiteral("Basic"));

    GreenhouseSimulator simulator;
    HistoryStorage storage;
    AlarmAudio audio;
    GreenhouseController controller(&simulator, &storage, &audio);

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("simulator"), &simulator);
    engine.rootContext()->setContextProperty(QStringLiteral("backend"), &controller);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
#ifdef QMAKE_BUILD
    engine.load(QUrl(QStringLiteral("qrc:/qml/Main.qml")));
#else
    engine.loadFromModule("InvernaderoPrototipo", "Main");
#endif

    return app.exec();
}
