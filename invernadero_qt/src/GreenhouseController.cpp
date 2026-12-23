#include "GreenhouseController.h"

#include "AlarmAudio.h"
#include "GreenhouseSimulator.h"
#include "HistoryStorage.h"

#include <QDateTime>
#include <QFileInfo>
#include <QtMath>

namespace {
const QString kSupervisorPin = QStringLiteral("1234");
}

GreenhouseController::GreenhouseController(GreenhouseSimulator *sim,
                                           HistoryStorage *storage,
                                           AlarmAudio *audio,
                                           QObject *parent)
    : QObject(parent)
    , m_sim(sim)
    , m_storage(storage)
    , m_audio(audio)
{
    m_storage->load(m_alarms, m_actionLog, m_schedules, m_liveSamples);
    for (int ghId = 1; ghId <= 3; ++ghId) {
        const QString savedCrop = scheduleForGh(ghId).value(QStringLiteral("crop")).toString();
        if (!savedCrop.isEmpty()) {
            double minT = 15.0, maxT = 28.0;
            cropTempRange(savedCrop, minT, maxT);
            m_sim->setGreenhouseCrop(ghId, savedCrop, minT, maxT);
        }
    }
    loadScheduleIntoEditor(1);

    // Modos iniciales Auto en los 5 actuadores de cada invernadero
    for (int ghId = 1; ghId <= 3; ++ghId) {
        for (const QString &k : {QStringLiteral("bomba"), QStringLiteral("valvula"), QStringLiteral("ventana"), QStringLiteral("malla"), QStringLiteral("calef")}) {
            m_modes.insert(actuatorKey(ghId, k), QStringLiteral("Auto"));
            m_sending.insert(actuatorKey(ghId, k), false);
        }
    }

    connect(m_sim, &GreenhouseSimulator::stateChanged, this, &GreenhouseController::onSimulatorStateChanged);
    connect(m_sim, &GreenhouseSimulator::actuatorCommandConfirmed, this, &GreenhouseController::onActuatorCommandConfirmed);
    connect(m_sim, &GreenhouseSimulator::irrigationBurstCompleted, this, &GreenhouseController::onIrrigationBurstCompleted);
    connect(m_sim, &GreenhouseSimulator::faultChanged, this, [this](const QString &, int, bool) {
        emit faultsChanged();
    });
    if (m_audio)
        connect(m_audio, &AlarmAudio::stateChanged, this, &GreenhouseController::soundChanged);

    rebuildGreenhouseViewModels();
    evaluateAlarms();
    syncAudioState();
}

QString GreenhouseController::actuatorKey(int ghId, const QString &key) const
{
    return QStringLiteral("%1:%2").arg(ghId).arg(key);
}

QString GreenhouseController::actuatorMode(int ghId, const QString &key) const
{
    return m_modes.value(actuatorKey(ghId, key), QStringLiteral("Auto"));
}

bool GreenhouseController::isActuatorSending(int ghId, const QString &key) const
{
    return m_sending.value(actuatorKey(ghId, key), false);
}

void GreenhouseController::setActuatorSending(int ghId, const QString &key, bool sending)
{
    m_sending.insert(actuatorKey(ghId, key), sending);
}

double GreenhouseController::extTemp() const { return m_sim ? m_sim->extTemp() : 9.0; }
int GreenhouseController::extHum() const { return m_sim ? m_sim->extHum() : 70; }
bool GreenhouseController::soundActive() const { return m_audio ? m_audio->active() : false; }
bool GreenhouseController::soundMuted() const { return m_audio ? m_audio->muted() : false; }
QString GreenhouseController::storagePath() const { return m_storage ? m_storage->storageFilePath() : QString(); }

bool GreenhouseController::faultFrost() const { return m_sim ? m_sim->frostFault() : false; }
bool GreenhouseController::faultPump() const { return m_sim ? m_sim->pumpFault() : false; }
bool GreenhouseController::faultSensor() const { return m_sim ? m_sim->sensorLostFault() : false; }
bool GreenhouseController::faultWater() const { return m_sim ? m_sim->waterCutFault() : false; }

int GreenhouseController::critCount() const
{
    int c = 0;
    for (const QVariant &v : m_alarms) {
        const QVariantMap m = v.toMap();
        if (m.value(QStringLiteral("active")).toBool() && m.value(QStringLiteral("level")).toString() == QLatin1String("crit"))
            ++c;
    }
    return c;
}

int GreenhouseController::warnCount() const
{
    int c = 0;
    for (const QVariant &v : m_alarms) {
        const QVariantMap m = v.toMap();
        if (m.value(QStringLiteral("active")).toBool() && m.value(QStringLiteral("level")).toString() == QLatin1String("warn"))
            ++c;
    }
    return c;
}

QString GreenhouseController::currentTimeLabel()
{
    return QDateTime::currentDateTime().toString(QStringLiteral("HH:mm"));
}

QString GreenhouseController::formatOneDecimal(double val)
{
    return QString::number(val, 'f', 1).replace(QLatin1Char('.'), QLatin1Char(','));
}

QVariantMap GreenhouseController::scheduleForGh(int ghId) const
{
    const QString k = QString::number(ghId);
    if (m_schedules.contains(k))
        return m_schedules.value(k).toMap();
    return HistoryStorage::defaultSchedules().value(k).toMap();
}

QStringList GreenhouseController::availableCrops() const
{
    return {
        QStringLiteral("Tomate"),
        QStringLiteral("Lechuga"),
        QStringLiteral("Pimiento"),
        QStringLiteral("Berenjena"),
        QStringLiteral("Calabacín"),
        QStringLiteral("Fresa"),
        QStringLiteral("Pepino")
    };
}

void GreenhouseController::cropTempRange(const QString &crop, double &minT, double &maxT)
{
    if (crop == QLatin1String("Lechuga")) { minT = 12.0; maxT = 24.0; }
    else if (crop == QLatin1String("Pimiento")) { minT = 16.0; maxT = 30.0; }
    else if (crop == QLatin1String("Berenjena")) { minT = 18.0; maxT = 30.0; }
    else if (crop == QLatin1String("Calabacín")) { minT = 16.0; maxT = 28.0; }
    else if (crop == QLatin1String("Fresa")) { minT = 12.0; maxT = 24.0; }
    else if (crop == QLatin1String("Pepino")) { minT = 18.0; maxT = 29.0; }
    else { minT = 15.0; maxT = 28.0; } // Tomate por defecto
}

void GreenhouseController::loadScheduleIntoEditor(int ghId)
{
    const QVariantMap s = scheduleForGh(ghId);
    const QString fallbackCrop = (ghId == 2) ? QStringLiteral("Lechuga")
                               : (ghId == 3) ? QStringLiteral("Pimiento")
                                             : QStringLiteral("Tomate");
    m_progGhId = ghId;
    m_progCrop = s.value(QStringLiteral("crop"), fallbackCrop).toString();
    m_progHumMin = s.value(QStringLiteral("humMin"), 35).toInt();
    m_progAguaMm = s.value(QStringLiteral("aguaMm"), 4).toInt();
    m_progTempMinRiego = s.value(QStringLiteral("tempMinRiego"), 15).toInt();
    m_progTemporada = s.value(QStringLiteral("temporada"), QStringLiteral("Invierno")).toString();
    m_progHorario = s.value(QStringLiteral("horario"), QStringLiteral("09:00 – 14:00")).toString();
    m_progTempObj = s.value(QStringLiteral("tempObj"), 22).toInt();
    m_progBaseTemp = m_progTempObj;
    m_progLuzMax = s.value(QStringLiteral("luzMax"), 600).toInt();
    m_progDirty = false;
    emit programChanged();
}

void GreenhouseController::persistState()
{
    if (m_storage)
        m_storage->save(m_alarms, m_actionLog, m_schedules, m_liveSamples);
}

void GreenhouseController::addActionLog(const QString &ghLabel, const QString &title, const QString &detail, const QString &source)
{
    QVariantMap entry;
    entry.insert(QStringLiteral("id"), QDateTime::currentMSecsSinceEpoch());
    entry.insert(QStringLiteral("time"), currentTimeLabel());
    entry.insert(QStringLiteral("gh"), ghLabel);
    entry.insert(QStringLiteral("title"), title);
    entry.insert(QStringLiteral("detail"), detail);
    entry.insert(QStringLiteral("source"), source);
    m_actionLog.prepend(entry);
    while (m_actionLog.size() > 200)
        m_actionLog.removeLast();
    emit actionLogChanged();
}

void GreenhouseController::rebuildGreenhouseViewModels()
{
    if (!m_sim)
        return;

    const QVariantList rawList = m_sim->allGreenhouses();
    QVariantList out;

    for (const QVariant &v : rawList) {
        QVariantMap gh = v.toMap();
        const int id = gh.value(QStringLiteral("id")).toInt();
        const bool sensorLost = gh.value(QStringLiteral("sensorLost")).toBool();
        const double temp = gh.value(QStringLiteral("temp")).toDouble();
        const int soil = gh.value(QStringLiteral("soil")).toInt();
        const int humMin = scheduleForGh(id).value(QStringLiteral("humMin"), 40).toInt();

        QVariantList rawActs = gh.value(QStringLiteral("actuators")).toList();
        QVariantList vmActs;
        for (const QVariant &av : rawActs) {
            QVariantMap a = av.toMap();
            const QString key = a.value(QStringLiteral("key")).toString();
            a.insert(QStringLiteral("mode"), actuatorMode(id, key));
            a.insert(QStringLiteral("sending"), isActuatorSending(id, key));
            vmActs.append(a);

            if (id == m_emergGhId && key == QLatin1String("calef")) {
                m_emergHeatingOn = a.value(QStringLiteral("on")).toBool();
                m_emergManual = (actuatorMode(id, key) == QLatin1String("Manual"));
            }
        }
        gh.insert(QStringLiteral("actuators"), vmActs);

        // Estado visual coherente con las alarmas reales
        QString status = QStringLiteral("ok");
        QString statusLabel = QStringLiteral("Normal");
        if (m_sim->waterCutFault()) {
            status = QStringLiteral("crit");
            statusLabel = QStringLiteral("Corte agua");
        } else if (m_sim->pumpFault() && id == 1) {
            status = QStringLiteral("crit");
            statusLabel = QStringLiteral("Bomba aver.");
        } else if (!sensorLost && temp < 5.0) {
            status = QStringLiteral("crit");
            statusLabel = QStringLiteral("Helada");
        } else if (sensorLost) {
            status = QStringLiteral("warn");
            statusLabel = QStringLiteral("Sin datos");
        } else if (soil < humMin) {
            status = QStringLiteral("warn");
            statusLabel = QStringLiteral("Suelo seco");
        }

        gh.insert(QStringLiteral("status"), status);
        gh.insert(QStringLiteral("statusLabel"), statusLabel);
        out.append(gh);

        if (id == m_emergGhId) {
            m_emergTemp = temp;
            m_emergHistory = gh.value(QStringLiteral("spark")).toList();
        }
    }

    m_greenhouses = out;
    emit greenhousesChanged();
    emit environmentChanged();
    emit emergencyChanged();
}

void GreenhouseController::runAutomaticRegulation()
{
    if (!m_sim)
        return;

    const QVariantList rawList = m_sim->allGreenhouses();
    for (const QVariant &v : rawList) {
        const QVariantMap gh = v.toMap();
        const int id = gh.value(QStringLiteral("id")).toInt();
        const bool sensorLost = gh.value(QStringLiteral("sensorLost")).toBool();
        if (sensorLost)
            continue; // Por seguridad congelamos lazos automáticos si falta lectura

        const double temp = gh.value(QStringLiteral("temp")).toDouble();
        const int soil = gh.value(QStringLiteral("soil")).toInt();
        const int rad = gh.value(QStringLiteral("rad")).toInt();
        const QVariantMap sched = scheduleForGh(id);
        const int tempObj = sched.value(QStringLiteral("tempObj"), 22).toInt();
        const int luzMax = sched.value(QStringLiteral("luzMax"), 600).toInt();
        const int humMin = sched.value(QStringLiteral("humMin"), 40).toInt();
        const int tempMinRiego = sched.value(QStringLiteral("tempMinRiego"), 15).toInt();

        auto actState = [&](const QString &k) -> QVariantMap {
            for (const QVariant &av : gh.value(QStringLiteral("actuators")).toList()) {
                const QVariantMap a = av.toMap();
                if (a.value(QStringLiteral("key")).toString() == k)
                    return a;
            }
            return QVariantMap();
        };

        // Ventana cenital automática
        if (actuatorMode(id, QStringLiteral("ventana")) == QLatin1String("Auto") && !isActuatorSending(id, QStringLiteral("ventana"))) {
            const int curLvl = actState(QStringLiteral("ventana")).value(QStringLiteral("level")).toInt();
            int targetLvl = curLvl;
            if (temp < 5.0 || temp <= tempObj - 1.0)
                targetLvl = 0;
            else if (temp >= tempObj + 3.0)
                targetLvl = 100;
            else if (temp >= tempObj + 1.5)
                targetLvl = 50;
            if (targetLvl != curLvl)
                m_sim->commandActuatorLevel(id, QStringLiteral("ventana"), targetLvl);
        }

        // Malla de sombreo automática
        if (actuatorMode(id, QStringLiteral("malla")) == QLatin1String("Auto") && !isActuatorSending(id, QStringLiteral("malla"))) {
            const int curLvl = actState(QStringLiteral("malla")).value(QStringLiteral("level")).toInt();
            const int targetLvl = (rad >= luzMax + 40) ? 100 : ((rad >= luzMax) ? 50 : 0);
            if (targetLvl != curLvl)
                m_sim->commandActuatorLevel(id, QStringLiteral("malla"), targetLvl);
        }

        // Calefacción automática (solo si no está en Manual ni en fallo de helada provocado para prueba CU-04)
        if (actuatorMode(id, QStringLiteral("calef")) == QLatin1String("Auto") && !isActuatorSending(id, QStringLiteral("calef"))) {
            const bool curOn = actState(QStringLiteral("calef")).value(QStringLiteral("on")).toBool();
            if (temp < 5.0 && !curOn && !(m_sim->frostFault() && id == m_emergGhId)) {
                m_sim->commandActuatorBinary(id, QStringLiteral("calef"), true);
            } else if (temp >= tempObj && curOn) {
                m_sim->commandActuatorBinary(id, QStringLiteral("calef"), false);
            }
        }

        // Riego automático (solo si bomba/válvula en Auto y sin fallo hídrico)
        const bool canIrrigate = !m_sim->waterCutFault() && !(m_sim->pumpFault() && id == 1) && temp >= tempMinRiego;
        if (canIrrigate
            && actuatorMode(id, QStringLiteral("bomba")) == QLatin1String("Auto")
            && actuatorMode(id, QStringLiteral("valvula")) == QLatin1String("Auto")
            && !isActuatorSending(id, QStringLiteral("bomba"))) {
            const bool curPumpOn = actState(QStringLiteral("bomba")).value(QStringLiteral("on")).toBool();
            if (soil < humMin && !curPumpOn) {
                m_sim->commandActuatorBinary(id, QStringLiteral("bomba"), true);
                m_sim->commandActuatorBinary(id, QStringLiteral("valvula"), true);
            } else if (soil >= qMin(72, humMin + 15) && curPumpOn) {
                m_sim->commandActuatorBinary(id, QStringLiteral("bomba"), false);
                m_sim->commandActuatorBinary(id, QStringLiteral("valvula"), false);
            }
        }
    }
}

int GreenhouseController::nextAlarmId() const
{
    int maxId = 10;
    for (const QVariant &v : m_alarms)
        maxId = qMax(maxId, v.toMap().value(QStringLiteral("id")).toInt());
    return maxId + 1;
}

void GreenhouseController::raiseOrUpdateAlarm(const QString &faultKey,
                                              const QString &level,
                                              const QString &levelLabel,
                                              const QString &title,
                                              int ghId,
                                              const QString &crop,
                                              const QString &cause,
                                              const QString &risk,
                                              const QString &action)
{
    for (int i = 0; i < m_alarms.size(); ++i) {
        QVariantMap m = m_alarms[i].toMap();
        if (m.value(QStringLiteral("active")).toBool() && m.value(QStringLiteral("faultKey")).toString() == faultKey) {
            m.insert(QStringLiteral("cause"), cause);
            m_alarms[i] = m;
            emit alarmsChanged();
            return;
        }
    }

    QVariantMap al;
    al.insert(QStringLiteral("id"), nextAlarmId());
    al.insert(QStringLiteral("level"), level);
    al.insert(QStringLiteral("levelLabel"), levelLabel);
    al.insert(QStringLiteral("title"), title);
    al.insert(QStringLiteral("ghId"), ghId);
    al.insert(QStringLiteral("crop"), crop);
    al.insert(QStringLiteral("time"), currentTimeLabel());
    al.insert(QStringLiteral("ack"), false);
    al.insert(QStringLiteral("active"), true);
    al.insert(QStringLiteral("faultKey"), faultKey);
    al.insert(QStringLiteral("cause"), cause);
    al.insert(QStringLiteral("risk"), risk);
    al.insert(QStringLiteral("action"), action);
    al.insert(QStringLiteral("resolution"), QString());

    m_alarms.prepend(al);
    emit alarmsChanged();
    persistState();

    if (level == QLatin1String("crit"))
        emit criticalAlarmRaised(al);
}

void GreenhouseController::resolveAlarmByFaultKey(const QString &faultKey, const QString &resolution)
{
    bool changed = false;
    for (int i = 0; i < m_alarms.size(); ++i) {
        QVariantMap m = m_alarms[i].toMap();
        if (m.value(QStringLiteral("active")).toBool() && m.value(QStringLiteral("faultKey")).toString() == faultKey) {
            m.insert(QStringLiteral("active"), false);
            m.insert(QStringLiteral("ack"), true);
            m.insert(QStringLiteral("level"), QStringLiteral("info"));
            m.insert(QStringLiteral("levelLabel"), QStringLiteral("RESUELTA"));
            m.insert(QStringLiteral("resolution"), resolution);
            m_alarms[i] = m;
            changed = true;
        }
    }
    if (changed) {
        emit alarmsChanged();
        persistState();
    }
}

void GreenhouseController::evaluateAlarms()
{
    for (const QVariant &v : m_greenhouses) {
        const QVariantMap gh = v.toMap();
        const int id = gh.value(QStringLiteral("id")).toInt();
        const QString crop = gh.value(QStringLiteral("crop")).toString();
        const bool sensorLost = gh.value(QStringLiteral("sensorLost")).toBool();
        const double temp = gh.value(QStringLiteral("temp")).toDouble();
        const int soil = gh.value(QStringLiteral("soil")).toInt();
        const int humMin = scheduleForGh(id).value(QStringLiteral("humMin"), 40).toInt();

        // 1. Helada (< 5 °C)
        const QString frostKey = QStringLiteral("frost_%1").arg(id);
        if (!sensorLost && temp < 5.0) {
            raiseOrUpdateAlarm(
                frostKey, QStringLiteral("crit"), QStringLiteral("CRÍTICA"),
                QStringLiteral("Helada en Invernadero %1").arg(id),
                id, crop,
                QStringLiteral("La temperatura interior (%1 °C) ha caído por debajo del mínimo seguro (5,0 °C).").arg(formatOneDecimal(temp)),
                QStringLiteral("Pérdida de la cosecha de %1 por congelación.").arg(crop.toLower()),
                QStringLiteral("Activar la calefacción en modo emergencia y comprobar cierre de ventanas.")
            );
        } else if (!sensorLost && temp >= 5.5 && !m_sim->frostFault()) {
            resolveAlarmByFaultKey(
                frostKey,
                QStringLiteral("Temperatura recuperada a %1 °C y fuera de riesgo de helada.").arg(formatOneDecimal(temp))
            );
        }

        // 2. Sensor sin datos
        const QString sensorKey = QStringLiteral("sensor_%1").arg(id);
        if (sensorLost) {
            raiseOrUpdateAlarm(
                sensorKey, QStringLiteral("warn"), QStringLiteral("AVISO PREVIO"),
                QStringLiteral("Sensor de temperatura sin datos en Inv. %1").arg(id),
                id, crop,
                QStringLiteral("Pérdida de comunicación con la sonda térmica interior de Invernadero %1.").arg(id),
                QStringLiteral("Regulación automática de clima retenida hasta restablecer lectura."),
                QStringLiteral("Revisar cableado/sonda y no usar la última cifra congelada como válida.")
            );
        } else {
            resolveAlarmByFaultKey(
                sensorKey,
                QStringLiteral("Comunicación con la sonda térmica restablecida (%1 °C).").arg(formatOneDecimal(temp))
            );
        }

        // 3. Suelo seco
        const QString soilKey = QStringLiteral("soil_%1").arg(id);
        if (!sensorLost && soil < humMin) {
            raiseOrUpdateAlarm(
                soilKey, QStringLiteral("warn"), QStringLiteral("AVISO PREVIO"),
                QStringLiteral("Suelo seco en Invernadero %1").arg(id),
                id, crop,
                QStringLiteral("La humedad del suelo ha bajado al %1 % (mínimo programado: %2 %).").arg(soil).arg(humMin),
                QStringLiteral("Estrés hídrico antes del pico de radiación."),
                QStringLiteral("Lanzar riego manual en el momento o revisar programación.")
            );
        } else if (!sensorLost && soil >= humMin + 5) {
            resolveAlarmByFaultKey(
                soilKey,
                QStringLiteral("Humedad del suelo restablecida al %1 %.").arg(soil)
            );
        }
    }

    QString gh1Crop = QStringLiteral("Tomate");
    for (const QVariant &v : m_greenhouses) {
        const QVariantMap gh = v.toMap();
        if (gh.value(QStringLiteral("id")).toInt() == 1) {
            const QString c = gh.value(QStringLiteral("crop")).toString();
            if (!c.isEmpty()) gh1Crop = c;
            break;
        }
    }

    // 4. Bomba averiada (Invernadero 1)
    if (m_sim->pumpFault()) {
        raiseOrUpdateAlarm(
            QStringLiteral("pump_1"), QStringLiteral("crit"), QStringLiteral("CRÍTICA"),
            QStringLiteral("Bomba averiada en Invernadero 1"),
            1, gh1Crop,
            QStringLiteral("Fallo eléctrico/mecánico detectado en la bomba principal de Invernadero 1."),
            QStringLiteral("Interrupción del riego automático y manual hasta sustituir la bomba."),
            QStringLiteral("Cambiar la bomba de agua averiada en Invernadero 1 y comprobar el riego.")
        );
    } else {
        resolveAlarmByFaultKey(
            QStringLiteral("pump_1"),
            QStringLiteral("Bomba revisada y fallo despejado en el simulador.")
        );
    }

    // 5. Corte de agua (toda la finca)
    if (m_sim->waterCutFault()) {
        raiseOrUpdateAlarm(
            QStringLiteral("water_all"), QStringLiteral("crit"), QStringLiteral("CRÍTICA"),
            QStringLiteral("Corte de agua en la red principal"),
            1, gh1Crop,
            QStringLiteral("Pérdida total de caudal/presión en la acometida general de riego."),
            QStringLiteral("Todas las bombas y válvulas se han detenido para evitar trabajo en seco."),
            QStringLiteral("Activar el depósito de reserva para restablecer el suministro de agua en toda la finca.")
        );
    } else {
        resolveAlarmByFaultKey(
            QStringLiteral("water_all"),
            QStringLiteral("Suministro de agua restablecido y presión normalizada.")
        );
    }

    syncAudioState();
}

bool GreenhouseController::hasUnackedCriticalAlarm() const
{
    for (const QVariant &v : m_alarms) {
        const QVariantMap m = v.toMap();
        if (m.value(QStringLiteral("active")).toBool()
            && !m.value(QStringLiteral("ack")).toBool()
            && m.value(QStringLiteral("level")).toString() == QLatin1String("crit")) {
            return true;
        }
    }
    return false;
}

void GreenhouseController::syncAudioState()
{
    if (m_audio)
        m_audio->setActive(hasUnackedCriticalAlarm());
    emit soundChanged();
}

void GreenhouseController::recordLiveSampleIfDue()
{
    ++m_sampleTickCounter;
    if (m_sampleTickCounter % 8 != 0)
        return;

    const QString ts = QDateTime::currentDateTime().toString(Qt::ISODate);
    for (const QVariant &v : m_greenhouses) {
        const QVariantMap gh = v.toMap();
        if (gh.value(QStringLiteral("sensorLost")).toBool())
            continue;
        QVariantMap sample;
        sample.insert(QStringLiteral("ghId"), gh.value(QStringLiteral("id")));
        sample.insert(QStringLiteral("temp"), gh.value(QStringLiteral("temp")));
        sample.insert(QStringLiteral("soil"), gh.value(QStringLiteral("soil")));
        sample.insert(QStringLiteral("ts"), ts);
        m_liveSamples.append(sample);
    }
    while (m_liveSamples.size() > 500)
        m_liveSamples.removeFirst();
    persistState();
}

void GreenhouseController::onSimulatorStateChanged()
{
    runAutomaticRegulation();
    rebuildGreenhouseViewModels();
    evaluateAlarms();
    recordLiveSampleIfDue();
}

void GreenhouseController::onActuatorCommandConfirmed(int ghId, const QString &key, bool on, int level, bool accepted, const QString &reason)
{
    setActuatorSending(ghId, key, false);
    if (ghId == m_emergGhId && key == QLatin1String("calef"))
        m_emergSending = false;

    rebuildGreenhouseViewModels();

    if (!accepted) {
        emit toastMessage(reason.isEmpty() ? QStringLiteral("Orden rechazada por el sistema") : reason);
        return;
    }

    const QString name = (key == QLatin1String("bomba")) ? QStringLiteral("Bomba de riego")
                       : (key == QLatin1String("valvula")) ? QStringLiteral("Válvula de riego")
                       : (key == QLatin1String("ventana")) ? QStringLiteral("Ventana cenital")
                       : (key == QLatin1String("malla")) ? QStringLiteral("Malla sombreo")
                       : QStringLiteral("Calefacción");

    const QString stateTxt = (key == QLatin1String("ventana") || key == QLatin1String("malla"))
                           ? QStringLiteral("%1%").arg(level)
                           : (on ? QStringLiteral("Encendida / Abierta") : QStringLiteral("Apagada / Cerrada"));

    if (actuatorMode(ghId, key) == QLatin1String("Manual")) {
        addActionLog(QStringLiteral("Inv. %1").arg(ghId), name + QStringLiteral(" → ") + stateTxt, QStringLiteral("Estado real confirmado por simulador"), QStringLiteral("Manual"));
        persistState();
    }
}

void GreenhouseController::onIrrigationBurstCompleted(int ghId, int mm, double prevSoil, double newSoil, bool accepted, const QString &reason)
{
    setActuatorSending(ghId, QStringLiteral("bomba"), false);
    setActuatorSending(ghId, QStringLiteral("valvula"), false);
    rebuildGreenhouseViewModels();

    if (!accepted) {
        emit toastMessage(reason.isEmpty() ? QStringLiteral("No se pudo iniciar el riego") : reason);
        return;
    }

    m_modes.insert(actuatorKey(ghId, QStringLiteral("bomba")), QStringLiteral("Manual"));
    m_modes.insert(actuatorKey(ghId, QStringLiteral("valvula")), QStringLiteral("Manual"));
    addActionLog(
        QStringLiteral("Inv. %1").arg(ghId),
        QStringLiteral("Riego extraordinario (%1 mm)").arg(mm),
        QStringLiteral("Suelo de %1 % a %2 % · Bomba y válvula abiertas").arg(qRound(prevSoil)).arg(qRound(newSoil)),
        QStringLiteral("Manual")
    );
    evaluateAlarms();
    persistState();
    emit toastMessage(QStringLiteral("Riego de %1 mm confirmado en Inv. %2 (%3 %)").arg(mm).arg(ghId).arg(qRound(newSoil)));
}

bool GreenhouseController::verifySupervisorPin(const QString &pin)
{
    if (pin == kSupervisorPin) {
        m_isSupervisor = true;
        emit supervisorChanged();
        emit toastMessage(QStringLiteral("Acceso concedido: Rol Supervisor"));
        return true;
    }
    return false;
}

void GreenhouseController::logoutSupervisor()
{
    if (!m_isSupervisor)
        return;
    m_isSupervisor = false;
    emit supervisorChanged();
    emit toastMessage(QStringLiteral("Sesión cerrada (modo Operario)"));
}

void GreenhouseController::acknowledgeAlarm(int alarmId)
{
    bool changed = false;
    for (int i = 0; i < m_alarms.size(); ++i) {
        QVariantMap m = m_alarms[i].toMap();
        if (m.value(QStringLiteral("id")).toInt() == alarmId && !m.value(QStringLiteral("ack")).toBool()) {
            m.insert(QStringLiteral("ack"), true);
            m_alarms[i] = m;
            addActionLog(
                QStringLiteral("Inv. %1").arg(m.value(QStringLiteral("ghId")).toInt()),
                QStringLiteral("Alarma reconocida: %1").arg(m.value(QStringLiteral("title")).toString()),
                QStringLiteral("Aviso acústico silenciado por operario"),
                QStringLiteral("Alarma")
            );
            changed = true;
            break;
        }
    }
    if (changed) {
        emit alarmsChanged();
        syncAudioState();
        persistState();
        emit toastMessage(QStringLiteral("Alarma reconocida · Sonido silenciado"));
    }
}

void GreenhouseController::setActuatorMode(int ghId, const QString &key, const QString &mode)
{
    m_modes.insert(actuatorKey(ghId, key), mode);
    rebuildGreenhouseViewModels();
    addActionLog(
        QStringLiteral("Inv. %1").arg(ghId),
        QStringLiteral("%1 a %2").arg(key, mode),
        mode == QLatin1String("Manual") ? QStringLiteral("Control manual habilitado por operario") : QStringLiteral("Control automático restablecido"),
        mode
    );
    persistState();
    emit toastMessage(mode == QLatin1String("Manual") ? QStringLiteral("Actuador en modo Manual") : QStringLiteral("Actuador devuelto a Automático"));
}

void GreenhouseController::commandActuatorBinary(int ghId, const QString &key, bool nextOn, bool switchToManual)
{
    if (nextOn && key == QLatin1String("bomba") && m_sim->pumpFault() && ghId == 1) {
        emit toastMessage(QStringLiteral("Bomba averiada en Inv. 1: no se puede encender"));
        return;
    }
    if (nextOn && (key == QLatin1String("bomba") || key == QLatin1String("valvula")) && m_sim->waterCutFault()) {
        emit toastMessage(QStringLiteral("Corte de agua activo: riego bloqueado por seguridad"));
        return;
    }
    if (switchToManual)
        m_modes.insert(actuatorKey(ghId, key), QStringLiteral("Manual"));
    setActuatorSending(ghId, key, true);
    rebuildGreenhouseViewModels();
    m_sim->commandActuatorBinary(ghId, key, nextOn);
}

void GreenhouseController::commandActuatorLevel(int ghId, const QString &key, int level, bool switchToManual)
{
    if (switchToManual)
        m_modes.insert(actuatorKey(ghId, key), QStringLiteral("Manual"));
    setActuatorSending(ghId, key, true);
    rebuildGreenhouseViewModels();
    m_sim->commandActuatorLevel(ghId, key, level);
}

void GreenhouseController::requestExtraIrrigation(int ghId, int mm)
{
    if (m_sim->waterCutFault()) {
        emit toastMessage(QStringLiteral("Corte de agua activo: no se puede lanzar riego"));
        return;
    }
    if (m_sim->pumpFault() && ghId == 1) {
        emit toastMessage(QStringLiteral("Bomba averiada en Inv. 1: revisa el fallo antes de regar"));
        return;
    }
    setActuatorSending(ghId, QStringLiteral("bomba"), true);
    setActuatorSending(ghId, QStringLiteral("valvula"), true);
    rebuildGreenhouseViewModels();
    m_sim->commandIrrigationBurst(ghId, mm);
}

void GreenhouseController::toggleEmergencyHeating()
{
    m_modes.insert(actuatorKey(m_emergGhId, QStringLiteral("calef")), QStringLiteral("Manual"));
    m_emergSending = true;
    setActuatorSending(m_emergGhId, QStringLiteral("calef"), true);
    rebuildGreenhouseViewModels();
    m_sim->commandActuatorBinary(m_emergGhId, QStringLiteral("calef"), !m_emergHeatingOn);
}

void GreenhouseController::returnEmergencyToAuto()
{
    m_modes.insert(actuatorKey(m_emergGhId, QStringLiteral("calef")), QStringLiteral("Auto"));
    rebuildGreenhouseViewModels();
    addActionLog(QStringLiteral("Inv. 2"), QStringLiteral("Calefacción a Automático"), QStringLiteral("Temperatura estabilizada fuera de riesgo"), QStringLiteral("Emergencia"));
    persistState();
    emit toastMessage(QStringLiteral("Calefacción devuelta a modo automático"));
}

void GreenhouseController::closeEmergency()
{
    m_modes.insert(actuatorKey(m_emergGhId, QStringLiteral("calef")), QStringLiteral("Auto"));
    resolveAlarmByFaultKey(
        QStringLiteral("frost_%1").arg(m_emergGhId),
        QStringLiteral("Solucionado activando la calefacción de emergencia hasta recuperar %1 °C.").arg(formatOneDecimal(m_emergTemp))
    );
    if (m_emergTemp >= 5.0 && m_sim->frostFault())
        m_sim->setFrostFault(false, m_emergGhId);

    addActionLog(
        QStringLiteral("Inv. 2"),
        QStringLiteral("Alarma de helada cerrada"),
        QStringLiteral("Cierre verificado a %1 °C").arg(formatOneDecimal(m_emergTemp)),
        QStringLiteral("Emergencia")
    );
    syncAudioState();
    persistState();
    emit toastMessage(QStringLiteral("Emergencia cerrada y guardada en histórico"));
}

void GreenhouseController::simulateEmergencyRise()
{
    m_sim->boostEmergencyTemp(m_emergGhId);
}

void GreenhouseController::replaceWaterPump(int alarmId)
{
    Q_UNUSED(alarmId);
    // Resolver primero para que setPumpFault(false) no sobrescriba el texto detallado
    resolveAlarmByFaultKey(
        QStringLiteral("pump_1"),
        QStringLiteral("Solucionado cambiando la bomba de agua de Invernadero 1; riego operativo.")
    );
    if (m_sim && m_sim->pumpFault())
        m_sim->setPumpFault(false, 1);

    addActionLog(
        QStringLiteral("Inv. 1"),
        QStringLiteral("Cambio de bomba de agua"),
        QStringLiteral("Bomba de agua sustituida · Riego operativo"),
        QStringLiteral("Emergencia")
    );
    syncAudioState();
    persistState();
    emit toastMessage(QStringLiteral("Bomba de agua cambiada en Inv. 1 · Riego operativo"));
}

void GreenhouseController::activateBackupWaterTank(int alarmId)
{
    Q_UNUSED(alarmId);
    // Resolver primero para que setWaterCutFault(false) no sobrescriba el texto detallado
    resolveAlarmByFaultKey(
        QStringLiteral("water_all"),
        QStringLiteral("Solucionado activando el depósito de reserva; suministro de agua restablecido en toda la finca.")
    );
    if (m_sim && m_sim->waterCutFault())
        m_sim->setWaterCutFault(false);

    addActionLog(
        QStringLiteral("Finca"),
        QStringLiteral("Depósito de reserva activado"),
        QStringLiteral("Suministro conmutado al depósito de reserva"),
        QStringLiteral("Emergencia")
    );
    syncAudioState();
    persistState();
    emit toastMessage(QStringLiteral("Depósito de reserva activado · Suministro restablecido"));
}

void GreenhouseController::selectProgGh(int ghId)
{
    loadScheduleIntoEditor(ghId);
}

void GreenhouseController::editProgField(const QString &field, int value)
{
    if (field == QLatin1String("humMin")) m_progHumMin = qBound(20, value, 80);
    else if (field == QLatin1String("aguaMm")) m_progAguaMm = qBound(1, value, 20);
    else if (field == QLatin1String("tempMinRiego")) m_progTempMinRiego = qBound(5, value, 30);
    else if (field == QLatin1String("tempObj")) m_progTempObj = qBound(5, value, 35);
    else if (field == QLatin1String("luzMax")) m_progLuzMax = qBound(100, value, 1200);
    else return;
    m_progDirty = true;
    emit programChanged();
}

void GreenhouseController::setProgTemporada(const QString &temporada)
{
    m_progTemporada = temporada;
    m_progDirty = true;
    emit programChanged();
}

void GreenhouseController::setProgHorario(const QString &horario)
{
    m_progHorario = horario;
    m_progDirty = true;
    emit programChanged();
}

void GreenhouseController::setProgCrop(const QString &crop)
{
    if (crop.isEmpty() || crop == m_progCrop)
        return;
    m_progCrop = crop;
    m_progDirty = true;
    emit programChanged();
}

void GreenhouseController::cancelProgChanges()
{
    loadScheduleIntoEditor(m_progGhId);
    emit toastMessage(QStringLiteral("Cambios descartados"));
}

QString GreenhouseController::saveProgChanges(bool forceBrusco)
{
    if (!forceBrusco && qAbs(m_progTempObj - m_progBaseTemp) >= 10)
        return QStringLiteral("brusco");

    const QString prevCrop = scheduleForGh(m_progGhId).value(QStringLiteral("crop")).toString();
    const bool cropChanged = (!prevCrop.isEmpty() && prevCrop != m_progCrop)
                          || (prevCrop.isEmpty() && m_sim->greenhouseData(m_progGhId).value(QStringLiteral("crop")).toString() != m_progCrop);

    QVariantMap s;
    s.insert(QStringLiteral("crop"), m_progCrop);
    s.insert(QStringLiteral("humMin"), m_progHumMin);
    s.insert(QStringLiteral("aguaMm"), m_progAguaMm);
    s.insert(QStringLiteral("tempMinRiego"), m_progTempMinRiego);
    s.insert(QStringLiteral("temporada"), m_progTemporada);
    s.insert(QStringLiteral("horario"), m_progHorario);
    s.insert(QStringLiteral("tempObj"), m_progTempObj);
    s.insert(QStringLiteral("luzMax"), m_progLuzMax);
    m_schedules.insert(QString::number(m_progGhId), s);

    if (cropChanged) {
        double minT = 15.0, maxT = 28.0;
        cropTempRange(m_progCrop, minT, maxT);
        m_sim->setGreenhouseCrop(m_progGhId, m_progCrop, minT, maxT);
        addActionLog(
            QStringLiteral("Inv. %1").arg(m_progGhId),
            QStringLiteral("Cambio de cultivo → %1").arg(m_progCrop),
            QStringLiteral("Rango óptimo actualizado (%1–%2 °C)").arg(qRound(minT)).arg(qRound(maxT)),
            QStringLiteral("Manual")
        );
    }

    m_progBaseTemp = m_progTempObj;
    m_progDirty = false;
    emit programChanged();

    addActionLog(
        QStringLiteral("Inv. %1").arg(m_progGhId),
        forceBrusco ? QStringLiteral("Cambio brusco confirmado") : QStringLiteral("Consignas actualizadas"),
        QStringLiteral("Cultivo: %1 · Temp obj: %2 °C · Hum mín: %3 % · Agua: %4 mm").arg(m_progCrop).arg(m_progTempObj).arg(m_progHumMin).arg(m_progAguaMm),
        QStringLiteral("Manual")
    );
    rebuildGreenhouseViewModels();
    evaluateAlarms();
    persistState();
    emit toastMessage(forceBrusco ? QStringLiteral("Cambio brusco confirmado y guardado")
                    : (cropChanged ? QStringLiteral("Cultivo cambiado a %1 y guardado").arg(m_progCrop)
                                   : QStringLiteral("Consignas guardadas en JSON")));
    return QStringLiteral("saved");
}

QString GreenhouseController::exportHistoryCsv(int ghId,
                                               const QString &ghName,
                                               const QString &campA,
                                               const QString &campB,
                                               const QString &range,
                                               const QVariantList &events)
{
    const QString path = m_storage->exportCsv(ghId, ghName, campA, campB, range, events, m_actionLog);
    if (path.isEmpty()) {
        emit toastMessage(QStringLiteral("Error al exportar el fichero CSV"));
        return QString();
    }
    const QString name = QFileInfo(path).fileName();
    addActionLog(QStringLiteral("Inv. %1").arg(ghId), QStringLiteral("Exportación CSV"), name, QStringLiteral("Sistema"));
    persistState();
    emit toastMessage(QStringLiteral("CSV guardado: %1").arg(name));
    return path;
}

void GreenhouseController::toggleFrostFault()
{
    const bool next = !m_sim->frostFault();
    m_sim->setFrostFault(next, 2);
    if (next)
        emit toastMessage(QStringLiteral("Fallo provocado: helada en Invernadero 2"));
    else
        emit toastMessage(QStringLiteral("Helada despejada en Invernadero 2"));
}

void GreenhouseController::togglePumpFault()
{
    const bool next = !m_sim->pumpFault();
    m_sim->setPumpFault(next, 1);
    if (next)
        emit toastMessage(QStringLiteral("Fallo provocado: bomba averiada en Invernadero 1"));
    else
        emit toastMessage(QStringLiteral("Bomba de Invernadero 1 reparada"));
}

void GreenhouseController::toggleSensorLostFault()
{
    const bool next = !m_sim->sensorLostFault();
    m_sim->setSensorLostFault(next, 3);
    if (next)
        emit toastMessage(QStringLiteral("Fallo provocado: sensor sin datos en Invernadero 3"));
    else
        emit toastMessage(QStringLiteral("Sensor de Invernadero 3 restablecido"));
}

void GreenhouseController::toggleWaterCutFault()
{
    const bool next = !m_sim->waterCutFault();
    m_sim->setWaterCutFault(next);
    if (next)
        emit toastMessage(QStringLiteral("Fallo provocado: corte general de agua"));
    else
        emit toastMessage(QStringLiteral("Suministro de agua restablecido"));
}

void GreenhouseController::resetNormal()
{
    m_sim->resetAllFaults();
    for (int ghId = 1; ghId <= 3; ++ghId) {
        for (const QString &k : {QStringLiteral("bomba"), QStringLiteral("valvula"), QStringLiteral("ventana"), QStringLiteral("malla"), QStringLiteral("calef")}) {
            m_modes.insert(actuatorKey(ghId, k), QStringLiteral("Auto"));
            m_sending.insert(actuatorKey(ghId, k), false);
        }
    }
    rebuildGreenhouseViewModels();
    evaluateAlarms();
    emit toastMessage(QStringLiteral("Simulador restablecido a estado normal"));
}

void GreenhouseController::toggleSoundMute()
{
    if (!m_audio)
        return;
    m_audio->setMuted(!m_audio->muted());
    emit toastMessage(m_audio->muted() ? QStringLiteral("Audio de alarmas silenciado") : QStringLiteral("Audio de alarmas activado"));
}
