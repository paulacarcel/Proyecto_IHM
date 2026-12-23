#include "HistoryStorage.h"

#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSaveFile>
#include <QStandardPaths>
#include <QTextStream>

HistoryStorage::HistoryStorage(QObject *parent)
    : QObject(parent)
{
    const QString appData = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    m_storageFilePath = QDir(appData).filePath(QStringLiteral("invernadero_state.json"));
}

void HistoryStorage::setStorageFilePath(const QString &path)
{
    if (m_storageFilePath != path) {
        m_storageFilePath = path;
        emit storagePathChanged();
    }
}

QVariantList HistoryStorage::defaultResolvedAlarms()
{
    return {
        QVariantMap{
            {QStringLiteral("id"), 5},
            {QStringLiteral("level"), QStringLiteral("info")},
            {QStringLiteral("levelLabel"), QStringLiteral("RESUELTA")},
            {QStringLiteral("title"), QStringLiteral("Riego nocturno por bajada de humedad")},
            {QStringLiteral("ghId"), 1},
            {QStringLiteral("crop"), QStringLiteral("Tomate")},
            {QStringLiteral("time"), QStringLiteral("02:35")},
            {QStringLiteral("ack"), true},
            {QStringLiteral("active"), false},
            {QStringLiteral("faultKey"), QStringLiteral("seed_irr")},
            {QStringLiteral("cause"), QStringLiteral("Descenso puntual de humedad del suelo al 37 % antes del horario programado.")},
            {QStringLiteral("risk"), QStringLiteral("Posible deshidratación ligera si la radiación sube al amanecer.")},
            {QStringLiteral("action"), QStringLiteral("Lanzar ciclo breve de riego extraordinario y verificar sensor.")},
            {QStringLiteral("resolution"), QStringLiteral("Solucionado mediante riego manual extraordinario de 4 mm; humedad restablecida al 62 %.")}
        },
        QVariantMap{
            {QStringLiteral("id"), 4},
            {QStringLiteral("level"), QStringLiteral("info")},
            {QStringLiteral("levelLabel"), QStringLiteral("RESUELTA")},
            {QStringLiteral("title"), QStringLiteral("Ajuste menor de ventana aplicado")},
            {QStringLiteral("ghId"), 1},
            {QStringLiteral("crop"), QStringLiteral("Tomate")},
            {QStringLiteral("time"), QStringLiteral("01:50")},
            {QStringLiteral("ack"), true},
            {QStringLiteral("active"), false},
            {QStringLiteral("faultKey"), QStringLiteral("seed_vent")},
            {QStringLiteral("cause"), QStringLiteral("Exceso puntual de humedad ambiental nocturna (79 % HR).")},
            {QStringLiteral("risk"), QStringLiteral("Sin riesgo inmediato. Riesgo menor de condensación.")},
            {QStringLiteral("action"), QStringLiteral("Ventilación breve automática hasta estabilizar humedad.")},
            {QStringLiteral("resolution"), QStringLiteral("Solucionado con apertura de ventana cenital al 50 % durante 20 min hasta estabilizar en 55 % HR.")}
        }
    };
}

QVariantList HistoryStorage::defaultActionLog()
{
    return {
        QVariantMap{
            {QStringLiteral("id"), 1},
            {QStringLiteral("time"), QStringLiteral("02:35")},
            {QStringLiteral("gh"), QStringLiteral("Inv. 1")},
            {QStringLiteral("title"), QStringLiteral("Riego extraordinario (4 mm)")},
            {QStringLiteral("detail"), QStringLiteral("Humedad suelo restablecida al 62 %")},
            {QStringLiteral("source"), QStringLiteral("Manual")}
        },
        QVariantMap{
            {QStringLiteral("id"), 2},
            {QStringLiteral("time"), QStringLiteral("01:50")},
            {QStringLiteral("gh"), QStringLiteral("Inv. 1")},
            {QStringLiteral("title"), QStringLiteral("Ventana cenital al 50 %")},
            {QStringLiteral("detail"), QStringLiteral("Ventilación puntual por humedad nocturna")},
            {QStringLiteral("source"), QStringLiteral("Auto")}
        }
    };
}

QVariantMap HistoryStorage::defaultSchedules()
{
    return {
        {QStringLiteral("1"), QVariantMap{
            {QStringLiteral("crop"), QStringLiteral("Tomate")},
            {QStringLiteral("humMin"), 35},
            {QStringLiteral("aguaMm"), 4},
            {QStringLiteral("tempMinRiego"), 15},
            {QStringLiteral("temporada"), QStringLiteral("Invierno")},
            {QStringLiteral("horario"), QStringLiteral("09:00 – 14:00")},
            {QStringLiteral("tempObj"), 22},
            {QStringLiteral("luzMax"), 600}
        }},
        {QStringLiteral("2"), QVariantMap{
            {QStringLiteral("crop"), QStringLiteral("Lechuga")},
            {QStringLiteral("humMin"), 40},
            {QStringLiteral("aguaMm"), 3},
            {QStringLiteral("tempMinRiego"), 12},
            {QStringLiteral("temporada"), QStringLiteral("Invierno")},
            {QStringLiteral("horario"), QStringLiteral("08:00 – 13:00")},
            {QStringLiteral("tempObj"), 19},
            {QStringLiteral("luzMax"), 550}
        }},
        {QStringLiteral("3"), QVariantMap{
            {QStringLiteral("crop"), QStringLiteral("Pimiento")},
            {QStringLiteral("humMin"), 40},
            {QStringLiteral("aguaMm"), 5},
            {QStringLiteral("tempMinRiego"), 16},
            {QStringLiteral("temporada"), QStringLiteral("Invierno")},
            {QStringLiteral("horario"), QStringLiteral("09:00 – 14:00")},
            {QStringLiteral("tempObj"), 24},
            {QStringLiteral("luzMax"), 650}
        }}
    };
}

bool HistoryStorage::load(QVariantList &alarms,
                          QVariantList &actionLog,
                          QVariantMap &schedules,
                          QVariantList &liveSamples) const
{
    QFile f(m_storageFilePath);
    if (!f.exists() || !f.open(QIODevice::ReadOnly)) {
        alarms = defaultResolvedAlarms();
        actionLog = defaultActionLog();
        schedules = defaultSchedules();
        liveSamples.clear();
        return false;
    }

    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(f.readAll(), &err);
    f.close();
    if (err.error != QJsonParseError::NoError || !doc.isObject()) {
        alarms = defaultResolvedAlarms();
        actionLog = defaultActionLog();
        schedules = defaultSchedules();
        liveSamples.clear();
        return false;
    }

    const QJsonObject root = doc.object();
    alarms = root.value(QStringLiteral("alarms")).toArray().toVariantList();
    if (alarms.isEmpty())
        alarms = defaultResolvedAlarms();

    actionLog = root.value(QStringLiteral("actionLog")).toArray().toVariantList();
    if (actionLog.isEmpty())
        actionLog = defaultActionLog();

    schedules = root.value(QStringLiteral("schedules")).toObject().toVariantMap();
    if (schedules.isEmpty())
        schedules = defaultSchedules();

    liveSamples = root.value(QStringLiteral("liveSamples")).toArray().toVariantList();
    return true;
}

bool HistoryStorage::save(const QVariantList &alarms,
                          const QVariantList &actionLog,
                          const QVariantMap &schedules,
                          const QVariantList &liveSamples) const
{
    const QFileInfo fi(m_storageFilePath);
    QDir().mkpath(fi.absolutePath());

    QVariantList trimmedActions = actionLog;
    while (trimmedActions.size() > 200)
        trimmedActions.removeLast();

    QVariantList trimmedSamples = liveSamples;
    while (trimmedSamples.size() > 500)
        trimmedSamples.removeFirst();

    QJsonObject root;
    root.insert(QStringLiteral("version"), 1);
    root.insert(QStringLiteral("savedAt"), QDateTime::currentDateTime().toString(Qt::ISODate));
    root.insert(QStringLiteral("alarms"), QJsonArray::fromVariantList(alarms));
    root.insert(QStringLiteral("actionLog"), QJsonArray::fromVariantList(trimmedActions));
    root.insert(QStringLiteral("schedules"), QJsonObject::fromVariantMap(schedules));
    root.insert(QStringLiteral("liveSamples"), QJsonArray::fromVariantList(trimmedSamples));

    QSaveFile out(m_storageFilePath);
    if (!out.open(QIODevice::WriteOnly | QIODevice::Truncate))
        return false;

    out.write(QJsonDocument(root).toJson(QJsonDocument::Indented));
    return out.commit();
}

static QString csvEscape(const QString &s)
{
    QString out = s;
    out.replace(QLatin1Char('"'), QStringLiteral("\"\""));
    if (out.contains(QLatin1Char(';')) || out.contains(QLatin1Char(',')) || out.contains(QLatin1Char('"')) || out.contains(QLatin1Char('\n')))
        return QStringLiteral("\"") + out + QStringLiteral("\"");
    return out;
}

QString HistoryStorage::exportCsv(int ghId,
                                  const QString &ghName,
                                  const QString &campA,
                                  const QString &campB,
                                  const QString &range,
                                  const QVariantList &events,
                                  const QVariantList &actions,
                                  const QString &customDir) const
{
    QString targetDir = customDir;
    if (targetDir.isEmpty())
        targetDir = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    if (targetDir.isEmpty())
        targetDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);

    QDir().mkpath(targetDir);
    const QString stamp = QDateTime::currentDateTime().toString(QStringLiteral("yyyyMMdd_HHmmss"));
    const QString fullPath = QDir(targetDir).filePath(QStringLiteral("historico_inv%1_%2.csv").arg(ghId).arg(stamp));

    QFile file(fullPath);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Truncate))
        return QString();

    // BOM UTF-8 para que Excel abra acentos y °C correctamente
    file.write("\xEF\xBB\xBF");
    QTextStream ts(&file);
    ts.setEncoding(QStringConverter::Utf8);

    ts << "Invernadero;" << csvEscape(ghName) << ";Campana_A;" << csvEscape(campA)
       << ";Campana_B;" << csvEscape(campB) << ";Granularidad;" << csvEscape(range) << "\n";
    ts << "Tipo;Fecha_Hora;Origen;Evento_o_Accion;Detalle_o_Valor\n";

    for (const QVariant &evVar : events) {
        const QVariantMap ev = evVar.toMap();
        const QString fecha = ev.contains(QStringLiteral("fecha")) ? ev.value(QStringLiteral("fecha")).toString() : ev.value(QStringLiteral("date")).toString();
        const QString evento = ev.contains(QStringLiteral("evento")) ? ev.value(QStringLiteral("evento")).toString() : ev.value(QStringLiteral("event")).toString();
        const QString valor = ev.contains(QStringLiteral("valor")) ? ev.value(QStringLiteral("valor")).toString() : ev.value(QStringLiteral("val")).toString();
        ts << "Campana;"
           << csvEscape(fecha) << ";"
           << csvEscape(campA) << ";"
           << csvEscape(evento) << ";"
           << csvEscape(valor) << "\n";
    }

    for (const QVariant &actVar : actions) {
        const QVariantMap act = actVar.toMap();
        ts << "Accion;"
           << csvEscape(act.value(QStringLiteral("time")).toString()) << ";"
           << csvEscape(act.value(QStringLiteral("source")).toString()) << ";"
           << csvEscape(act.value(QStringLiteral("title")).toString()) << ";"
           << csvEscape(act.value(QStringLiteral("detail")).toString()) << "\n";
    }

    file.close();
    return fullPath;
}
