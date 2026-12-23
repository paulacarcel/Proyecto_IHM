#include "GreenhouseSimulator.h"

#include <QtMath>
#include <algorithm>

GreenhouseSimulator::GreenhouseSimulator(QObject *parent)
    : QObject(parent)
{
    initBaseline();
    m_tickTimer.setInterval(1500);
    connect(&m_tickTimer, &QTimer::timeout, this, &GreenhouseSimulator::stepSimulation);
    m_tickTimer.start();
}

void GreenhouseSimulator::initBaseline()
{
    m_extTemp = 9.0;
    m_extHum = 70;
    m_frostFault = false;
    m_pumpFault = false;
    m_sensorLostFault = false;
    m_waterCutFault = false;
    m_tickCount = 0;

    auto makeActuators = [](bool irrOn, int ventLevel) {
        return QVector<SimActuator>{
            {QStringLiteral("bomba"), QStringLiteral("water"), QStringLiteral("Bomba de riego"), irrOn, 0, QStringLiteral("Encendida"), QStringLiteral("Apagada")},
            {QStringLiteral("valvula"), QStringLiteral("valve"), QStringLiteral("Válvula de riego"), irrOn, 0, QStringLiteral("Abierta"), QStringLiteral("Cerrada")},
            {QStringLiteral("ventana"), QStringLiteral("vent"), QStringLiteral("Ventana cenital"), ventLevel > 0, ventLevel, QStringLiteral("Abierta"), QStringLiteral("Cerrada")},
            {QStringLiteral("malla"), QStringLiteral("shade"), QStringLiteral("Malla sombreo"), false, 0, QStringLiteral("Desplegada"), QStringLiteral("Recogida")},
            {QStringLiteral("calef"), QStringLiteral("heat"), QStringLiteral("Calefacción"), false, 0, QStringLiteral("Encendida"), QStringLiteral("Apagada")}
        };
    };

    m_greenhouses = {
        {
            1, QStringLiteral("Invernadero 1"), QStringLiteral("Tomate"),
            23.0, 15.0, 28.0, 62.0, 40.0, 75.0, 55.0, 410, QStringLiteral("Subida"),
            false, {21.2, 21.6, 22.0, 22.4, 22.7, 23.0}, makeActuators(false, 0)
        },
        {
            2, QStringLiteral("Invernadero 2"), QStringLiteral("Lechuga"),
            19.5, 12.0, 24.0, 58.0, 40.0, 75.0, 60.0, 395, QStringLiteral("Subida"),
            false, {18.2, 18.5, 18.8, 19.0, 19.3, 19.5}, makeActuators(false, 0)
        },
        {
            3, QStringLiteral("Invernadero 3"), QStringLiteral("Pimiento"),
            24.2, 16.0, 30.0, 64.0, 40.0, 75.0, 52.0, 420, QStringLiteral("Pico"),
            false, {22.1, 22.6, 23.0, 23.5, 23.9, 24.2}, makeActuators(false, 50)
        }
    };
}

GreenhouseSimulator::SimGreenhouse *GreenhouseSimulator::findGh(int ghId)
{
    for (auto &gh : m_greenhouses) {
        if (gh.id == ghId)
            return &gh;
    }
    return nullptr;
}

const GreenhouseSimulator::SimGreenhouse *GreenhouseSimulator::findGhConst(int ghId) const
{
    for (const auto &gh : m_greenhouses) {
        if (gh.id == ghId)
            return &gh;
    }
    return nullptr;
}

GreenhouseSimulator::SimActuator *GreenhouseSimulator::findActuator(SimGreenhouse &gh, const QString &key)
{
    for (auto &a : gh.actuators) {
        if (a.key == key)
            return &a;
    }
    return nullptr;
}

void GreenhouseSimulator::pushSpark(SimGreenhouse &gh, double value)
{
    gh.spark.append(std::round(value * 10.0) / 10.0);
    while (gh.spark.size() > 6)
        gh.spark.removeFirst();
}

QVariantMap GreenhouseSimulator::toVariantMap(const SimGreenhouse &gh) const
{
    QVariantMap m;
    m[QStringLiteral("id")] = gh.id;
    m[QStringLiteral("name")] = gh.name;
    m[QStringLiteral("crop")] = gh.crop;
    m[QStringLiteral("sensorLost")] = gh.sensorLost;
    m[QStringLiteral("temp")] = std::round(gh.temp * 10.0) / 10.0;
    m[QStringLiteral("tempMin")] = gh.tempMin;
    m[QStringLiteral("tempMax")] = gh.tempMax;
    m[QStringLiteral("soil")] = qRound(gh.soil);
    m[QStringLiteral("soilMin")] = gh.soilMin;
    m[QStringLiteral("soilMax")] = gh.soilMax;
    m[QStringLiteral("airHum")] = qRound(gh.airHum);
    m[QStringLiteral("rad")] = gh.rad;
    m[QStringLiteral("radPhase")] = gh.radPhase;

    QVariantList sparkList;
    if (!gh.sensorLost) {
        for (double v : gh.spark)
            sparkList.append(v);
    }
    m[QStringLiteral("spark")] = sparkList;

    QVariantList acts;
    for (const auto &a : gh.actuators) {
        QVariantMap am;
        am[QStringLiteral("key")] = a.key;
        am[QStringLiteral("icon")] = a.icon;
        am[QStringLiteral("name")] = a.name;
        am[QStringLiteral("on")] = a.on;
        am[QStringLiteral("level")] = a.level;
        am[QStringLiteral("labelOn")] = a.labelOn;
        am[QStringLiteral("labelOff")] = a.labelOff;
        acts.append(am);
    }
    m[QStringLiteral("actuators")] = acts;
    return m;
}

QVariantMap GreenhouseSimulator::greenhouseData(int ghId) const
{
    const SimGreenhouse *gh = findGhConst(ghId);
    return gh ? toVariantMap(*gh) : QVariantMap();
}

QVariantList GreenhouseSimulator::allGreenhouses() const
{
    QVariantList list;
    for (const auto &gh : m_greenhouses)
        list.append(toVariantMap(gh));
    return list;
}

void GreenhouseSimulator::setTickIntervalMs(int ms)
{
    if (ms <= 0)
        m_tickTimer.stop();
    else
        m_tickTimer.start(ms);
}

void GreenhouseSimulator::setCommandLatencyMs(int ms)
{
    m_commandLatencyMs = qMax(0, ms);
}

void GreenhouseSimulator::setFrostFault(bool active, int ghId)
{
    if (m_frostFault == active && m_frostGhId == ghId)
        return;

    m_frostFault = active;
    m_frostGhId = ghId;
    if (SimGreenhouse *gh = findGh(ghId)) {
        if (active) {
            gh->temp = 1.8;
            gh->airHum = 78.0;
            gh->spark = {6.2, 4.8, 3.6, 2.7, 2.1, 1.8};
            if (SimActuator *heat = findActuator(*gh, QStringLiteral("calef")))
                heat->on = false;
            if (SimActuator *vent = findActuator(*gh, QStringLiteral("ventana"))) {
                vent->on = false;
                vent->level = 0;
            }
        } else {
            gh->temp = qMax(gh->temp, 16.5);
            gh->airHum = 60.0;
            gh->spark = {13.8, 14.4, 15.0, 15.6, 16.0, gh->temp};
        }
    }
    emit faultChanged(QStringLiteral("frost"), ghId, active);
    emit stateChanged();
}

void GreenhouseSimulator::setPumpFault(bool active, int ghId)
{
    if (m_pumpFault == active && m_pumpGhId == ghId)
        return;

    m_pumpFault = active;
    m_pumpGhId = ghId;
    if (active) {
        if (SimGreenhouse *gh = findGh(ghId)) {
            if (SimActuator *pump = findActuator(*gh, QStringLiteral("bomba")))
                pump->on = false;
            if (SimActuator *valve = findActuator(*gh, QStringLiteral("valvula")))
                valve->on = false;
        }
    }
    emit faultChanged(QStringLiteral("pump"), ghId, active);
    emit stateChanged();
}

void GreenhouseSimulator::setSensorLostFault(bool active, int ghId)
{
    if (m_sensorLostFault == active && m_sensorGhId == ghId)
        return;

    m_sensorLostFault = active;
    m_sensorGhId = ghId;
    if (SimGreenhouse *gh = findGh(ghId)) {
        gh->sensorLost = active;
        if (!active && gh->spark.isEmpty())
            gh->spark = {22.1, 22.6, 23.0, 23.5, 23.9, gh->temp};
    }
    emit faultChanged(QStringLiteral("sensor"), ghId, active);
    emit stateChanged();
}

void GreenhouseSimulator::setWaterCutFault(bool active)
{
    if (m_waterCutFault == active)
        return;

    m_waterCutFault = active;
    if (active) {
        for (auto &gh : m_greenhouses) {
            if (SimActuator *pump = findActuator(gh, QStringLiteral("bomba")))
                pump->on = false;
            if (SimActuator *valve = findActuator(gh, QStringLiteral("valvula")))
                valve->on = false;
        }
    }
    emit faultChanged(QStringLiteral("water"), 0, active);
    emit stateChanged();
}

void GreenhouseSimulator::resetAllFaults()
{
    const bool hadFrost = m_frostFault;
    const bool hadPump = m_pumpFault;
    const bool hadSensor = m_sensorLostFault;
    const bool hadWater = m_waterCutFault;

    initBaseline();

    if (hadFrost) emit faultChanged(QStringLiteral("frost"), m_frostGhId, false);
    if (hadPump) emit faultChanged(QStringLiteral("pump"), m_pumpGhId, false);
    if (hadSensor) emit faultChanged(QStringLiteral("sensor"), m_sensorGhId, false);
    if (hadWater) emit faultChanged(QStringLiteral("water"), 0, false);
    emit stateChanged();
}

void GreenhouseSimulator::setGreenhouseCrop(int ghId, const QString &crop, double tempMin, double tempMax)
{
    SimGreenhouse *gh = findGh(ghId);
    if (!gh)
        return;
    gh->crop = crop;
    gh->tempMin = tempMin;
    gh->tempMax = tempMax;
    emit stateChanged();
}

void GreenhouseSimulator::commandActuatorBinary(int ghId, const QString &key, bool nextOn)
{
    auto exec = [this, ghId, key, nextOn]() {
        SimGreenhouse *gh = findGh(ghId);
        if (!gh) {
            emit actuatorCommandConfirmed(ghId, key, false, 0, false, QStringLiteral("Invernadero no encontrado"));
            return;
        }
        SimActuator *act = findActuator(*gh, key);
        if (!act) {
            emit actuatorCommandConfirmed(ghId, key, false, 0, false, QStringLiteral("Actuador no encontrado"));
            return;
        }
        if (nextOn && key == QLatin1String("bomba") && m_pumpFault && ghId == m_pumpGhId) {
            act->on = false;
            emit stateChanged();
            emit actuatorCommandConfirmed(ghId, key, false, act->level, false, QStringLiteral("Bomba averiada: no se puede encender"));
            return;
        }
        if (nextOn && (key == QLatin1String("bomba") || key == QLatin1String("valvula")) && m_waterCutFault) {
            act->on = false;
            emit stateChanged();
            emit actuatorCommandConfirmed(ghId, key, false, act->level, false, QStringLiteral("Corte de agua activo: suministro detenido por seguridad"));
            return;
        }

        act->on = nextOn;
        if (key == QLatin1String("ventana") || key == QLatin1String("malla"))
            act->level = nextOn ? 100 : 0;

        emit stateChanged();
        emit actuatorCommandConfirmed(ghId, key, act->on, act->level, true, QString());
    };

    if (m_commandLatencyMs <= 0)
        exec();
    else
        QTimer::singleShot(m_commandLatencyMs, this, exec);
}

void GreenhouseSimulator::commandActuatorLevel(int ghId, const QString &key, int level)
{
    const int clamped = qBound(0, level, 100);
    auto exec = [this, ghId, key, clamped]() {
        SimGreenhouse *gh = findGh(ghId);
        if (!gh) {
            emit actuatorCommandConfirmed(ghId, key, false, 0, false, QStringLiteral("Invernadero no encontrado"));
            return;
        }
        SimActuator *act = findActuator(*gh, key);
        if (!act) {
            emit actuatorCommandConfirmed(ghId, key, false, 0, false, QStringLiteral("Actuador no encontrado"));
            return;
        }
        act->level = clamped;
        act->on = (clamped > 0);
        emit stateChanged();
        emit actuatorCommandConfirmed(ghId, key, act->on, act->level, true, QString());
    };

    if (m_commandLatencyMs <= 0)
        exec();
    else
        QTimer::singleShot(m_commandLatencyMs, this, exec);
}

void GreenhouseSimulator::commandIrrigationBurst(int ghId, int mm)
{
    const int clampedMm = qBound(1, mm, 20);
    auto exec = [this, ghId, clampedMm]() {
        SimGreenhouse *gh = findGh(ghId);
        if (!gh) {
            emit irrigationBurstCompleted(ghId, clampedMm, 0, 0, false, QStringLiteral("Invernadero no encontrado"));
            return;
        }
        if (m_waterCutFault) {
            emit irrigationBurstCompleted(ghId, clampedMm, gh->soil, gh->soil, false, QStringLiteral("Corte de agua activo en la red principal"));
            return;
        }
        if (m_pumpFault && ghId == m_pumpGhId) {
            emit irrigationBurstCompleted(ghId, clampedMm, gh->soil, gh->soil, false, QStringLiteral("Bomba averiada en Invernadero %1").arg(ghId));
            return;
        }

        const double prevSoil = gh->soil;
        const double gain = qMin(28.0, clampedMm * 3.5);
        gh->soil = std::min(92.0, gh->soil + gain);
        if (SimActuator *pump = findActuator(*gh, QStringLiteral("bomba")))
            pump->on = true;
        if (SimActuator *valve = findActuator(*gh, QStringLiteral("valvula")))
            valve->on = true;

        emit stateChanged();
        emit irrigationBurstCompleted(ghId, clampedMm, prevSoil, gh->soil, true, QString());
    };

    if (m_commandLatencyMs <= 0)
        exec();
    else
        QTimer::singleShot(m_commandLatencyMs, this, exec);
}

void GreenhouseSimulator::boostEmergencyTemp(int ghId)
{
    SimGreenhouse *gh = findGh(ghId);
    if (!gh)
        return;
    gh->temp = std::min(12.0, std::round((gh->temp + 2.0) * 10.0) / 10.0);
    pushSpark(*gh, gh->temp);
    emit stateChanged();
}

void GreenhouseSimulator::stepSimulation()
{
    ++m_tickCount;

    // Suave oscilación solar/exterior para que el panel se sienta vivo
    const double wave = std::sin(m_tickCount * 0.25);
    m_extTemp = std::round((9.0 + wave * 0.8) * 10.0) / 10.0;
    m_extHum = qBound(55, qRound(70.0 - wave * 3.0), 85);

    for (auto &gh : m_greenhouses) {
        SimActuator *pump = findActuator(gh, QStringLiteral("bomba"));
        SimActuator *valve = findActuator(gh, QStringLiteral("valvula"));
        SimActuator *vent = findActuator(gh, QStringLiteral("ventana"));
        SimActuator *shade = findActuator(gh, QStringLiteral("malla"));
        SimActuator *heat = findActuator(gh, QStringLiteral("calef"));

        const bool irrigating = (pump && pump->on) && (valve && valve->on)
                                && !m_waterCutFault
                                && !(m_pumpFault && gh.id == m_pumpGhId);
        const int ventLvl = vent ? vent->level : 0;
        const int shadeLvl = shade ? shade->level : 0;
        const bool heating = heat && heat->on;

        // Radiación solar modulada por malla de sombreo
        const int baseRad = (gh.id == 1) ? 410 : ((gh.id == 2) ? 395 : 420);
        const double solarFactor = 1.0 - (shadeLvl * 0.0055);
        gh.rad = qBound(80, qRound((baseRad + wave * 28.0) * solarFactor), 950);
        gh.radPhase = (gh.rad > 500) ? QStringLiteral("Pico") : (wave >= 0 ? QStringLiteral("Subida") : QStringLiteral("Bajada"));

        // Dinámica térmica
        double dTemp = 0.0;
        if (m_frostFault && gh.id == m_frostGhId && !heating) {
            dTemp += (1.2 - gh.temp) * 0.08;
        } else {
            const double ambientTarget = (gh.id == 1 ? 23.0 : (gh.id == 2 ? 19.5 : 24.2)) + wave * 0.5;
            dTemp += (ambientTarget - gh.temp) * 0.04;
        }
        if (heating)
            dTemp += (m_frostFault && gh.id == m_frostGhId) ? 0.65 : 0.45;
        if (ventLvl > 0)
            dTemp += (m_extTemp - gh.temp) * (ventLvl / 100.0) * 0.035;
        if (shadeLvl > 0)
            dTemp -= (shadeLvl / 100.0) * 0.18;

        gh.temp = std::clamp(std::round((gh.temp + dTemp) * 10.0) / 10.0, 0.2, 35.8);

        // Dinámica de humedad del suelo
        double dSoil = irrigating ? 2.6 : -0.18;
        if (gh.rad > 480 && !irrigating)
            dSoil -= 0.08;
        gh.soil = std::clamp(gh.soil + dSoil, 18.0, 92.0);

        // Dinámica de humedad ambiental
        double dHum = 0.0;
        if (ventLvl > 0)
            dHum += (m_extHum - gh.airHum) * (ventLvl / 100.0) * 0.05;
        else
            dHum += (irrigating ? 0.6 : -0.15);
        gh.airHum = std::clamp(gh.airHum + dHum, 32.0, 92.0);

        if (!gh.sensorLost)
            pushSpark(gh, gh.temp);
    }

    emit stateChanged();
}
