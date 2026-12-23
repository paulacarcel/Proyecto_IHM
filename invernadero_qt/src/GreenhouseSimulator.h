#ifndef GREENHOUSESIMULATOR_H
#define GREENHOUSESIMULATOR_H

#include <QObject>
#include <QTimer>
#include <QVariantList>
#include <QVariantMap>
#include <QVector>

class GreenhouseSimulator : public QObject
{
    Q_OBJECT
    Q_PROPERTY(double extTemp READ extTemp NOTIFY stateChanged)
    Q_PROPERTY(int extHum READ extHum NOTIFY stateChanged)
    Q_PROPERTY(bool frostFault READ frostFault NOTIFY stateChanged)
    Q_PROPERTY(bool pumpFault READ pumpFault NOTIFY stateChanged)
    Q_PROPERTY(bool sensorLostFault READ sensorLostFault NOTIFY stateChanged)
    Q_PROPERTY(bool waterCutFault READ waterCutFault NOTIFY stateChanged)

public:
    explicit GreenhouseSimulator(QObject *parent = nullptr);

    double extTemp() const { return m_extTemp; }
    int extHum() const { return m_extHum; }
    bool frostFault() const { return m_frostFault; }
    bool pumpFault() const { return m_pumpFault; }
    bool sensorLostFault() const { return m_sensorLostFault; }
    bool waterCutFault() const { return m_waterCutFault; }

    Q_INVOKABLE QVariantMap greenhouseData(int ghId) const;
    Q_INVOKABLE QVariantList allGreenhouses() const;

    // Control de fallos provocados (demostración y pruebas)
    Q_INVOKABLE void setFrostFault(bool active, int ghId = 2);
    Q_INVOKABLE void setPumpFault(bool active, int ghId = 1);
    Q_INVOKABLE void setSensorLostFault(bool active, int ghId = 3);
    Q_INVOKABLE void setWaterCutFault(bool active);
    Q_INVOKABLE void resetAllFaults();
    Q_INVOKABLE void setGreenhouseCrop(int ghId, const QString &crop, double tempMin, double tempMax);

    // Órdenes a actuadores físicos simulados (latencia de confirmación 450 ms)
    Q_INVOKABLE void commandActuatorBinary(int ghId, const QString &key, bool nextOn);
    Q_INVOKABLE void commandActuatorLevel(int ghId, const QString &key, int level);
    Q_INVOKABLE void commandIrrigationBurst(int ghId, int mm);
    Q_INVOKABLE void boostEmergencyTemp(int ghId = 2);

    // Permite acelerar o detener el tick en pruebas automatizadas
    void setTickIntervalMs(int ms);
    void setCommandLatencyMs(int ms);
    void stepSimulation();

signals:
    void stateChanged();
    void faultChanged(const QString &faultType, int ghId, bool active);
    void actuatorCommandConfirmed(int ghId, const QString &key, bool on, int level, bool accepted, const QString &reason);
    void irrigationBurstCompleted(int ghId, int mm, double prevSoil, double newSoil, bool accepted, const QString &reason);

private:
    struct SimActuator {
        QString key;
        QString icon;
        QString name;
        bool on = false;
        int level = 0; // 0, 50, 100
        QString labelOn;
        QString labelOff;
    };

    struct SimGreenhouse {
        int id = 1;
        QString name;
        QString crop;
        double temp = 22.0;
        double tempMin = 15.0;
        double tempMax = 28.0;
        double soil = 60.0;
        double soilMin = 40.0;
        double soilMax = 75.0;
        double airHum = 55.0;
        int rad = 400;
        QString radPhase = QStringLiteral("Subida");
        bool sensorLost = false;
        QVector<double> spark;
        QVector<SimActuator> actuators;
    };

    void initBaseline();
    SimGreenhouse *findGh(int ghId);
    const SimGreenhouse *findGhConst(int ghId) const;
    SimActuator *findActuator(SimGreenhouse &gh, const QString &key);
    QVariantMap toVariantMap(const SimGreenhouse &gh) const;
    void pushSpark(SimGreenhouse &gh, double value);

    QVector<SimGreenhouse> m_greenhouses;
    double m_extTemp = 9.0;
    int m_extHum = 70;
    bool m_frostFault = false;
    int m_frostGhId = 2;
    bool m_pumpFault = false;
    int m_pumpGhId = 1;
    bool m_sensorLostFault = false;
    int m_sensorGhId = 3;
    bool m_waterCutFault = false;
    int m_tickCount = 0;
    int m_commandLatencyMs = 450;
    QTimer m_tickTimer;
};

#endif // GREENHOUSESIMULATOR_H
