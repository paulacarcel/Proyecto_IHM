#ifndef GREENHOUSECONTROLLER_H
#define GREENHOUSECONTROLLER_H

#include <QHash>
#include <QObject>
#include <QVariantList>
#include <QVariantMap>

class GreenhouseSimulator;
class HistoryStorage;
class AlarmAudio;

class GreenhouseController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList greenhouses READ greenhouses NOTIFY greenhousesChanged)
    Q_PROPERTY(QVariantList alarms READ alarms NOTIFY alarmsChanged)
    Q_PROPERTY(QVariantList actionLog READ actionLog NOTIFY actionLogChanged)
    Q_PROPERTY(double extTemp READ extTemp NOTIFY environmentChanged)
    Q_PROPERTY(int extHum READ extHum NOTIFY environmentChanged)
    Q_PROPERTY(int critCount READ critCount NOTIFY alarmsChanged)
    Q_PROPERTY(int warnCount READ warnCount NOTIFY alarmsChanged)

    Q_PROPERTY(bool isSupervisor READ isSupervisor NOTIFY supervisorChanged)
    Q_PROPERTY(bool soundActive READ soundActive NOTIFY soundChanged)
    Q_PROPERTY(bool soundMuted READ soundMuted NOTIFY soundChanged)
    Q_PROPERTY(QString storagePath READ storagePath CONSTANT)

    // Flags de fallo reflejados desde el simulador
    Q_PROPERTY(bool faultFrost READ faultFrost NOTIFY faultsChanged)
    Q_PROPERTY(bool faultPump READ faultPump NOTIFY faultsChanged)
    Q_PROPERTY(bool faultSensor READ faultSensor NOTIFY faultsChanged)
    Q_PROPERTY(bool faultWater READ faultWater NOTIFY faultsChanged)

    // Vista de emergencia (Invernadero 2)
    Q_PROPERTY(int emergGhId READ emergGhId CONSTANT)
    Q_PROPERTY(double emergTemp READ emergTemp NOTIFY emergencyChanged)
    Q_PROPERTY(bool emergHeatingOn READ emergHeatingOn NOTIFY emergencyChanged)
    Q_PROPERTY(bool emergManual READ emergManual NOTIFY emergencyChanged)
    Q_PROPERTY(bool emergSending READ emergSending NOTIFY emergencyChanged)
    Q_PROPERTY(QVariantList emergHistory READ emergHistory NOTIFY emergencyChanged)

    // Programación del invernadero seleccionado
    Q_PROPERTY(int progGhId READ progGhId NOTIFY programChanged)
    Q_PROPERTY(bool progDirty READ progDirty NOTIFY programChanged)
    Q_PROPERTY(int progBaseTemp READ progBaseTemp NOTIFY programChanged)
    Q_PROPERTY(int progHumMin READ progHumMin NOTIFY programChanged)
    Q_PROPERTY(int progAguaMm READ progAguaMm NOTIFY programChanged)
    Q_PROPERTY(int progTempMinRiego READ progTempMinRiego NOTIFY programChanged)
    Q_PROPERTY(QString progTemporada READ progTemporada NOTIFY programChanged)
    Q_PROPERTY(QString progHorario READ progHorario NOTIFY programChanged)
    Q_PROPERTY(int progTempObj READ progTempObj NOTIFY programChanged)
    Q_PROPERTY(int progLuzMax READ progLuzMax NOTIFY programChanged)
    Q_PROPERTY(QString progCrop READ progCrop NOTIFY programChanged)
    Q_PROPERTY(QStringList availableCrops READ availableCrops CONSTANT)

public:
    explicit GreenhouseController(GreenhouseSimulator *sim,
                                  HistoryStorage *storage,
                                  AlarmAudio *audio,
                                  QObject *parent = nullptr);

    QVariantList greenhouses() const { return m_greenhouses; }
    QVariantList alarms() const { return m_alarms; }
    QVariantList actionLog() const { return m_actionLog; }
    double extTemp() const;
    int extHum() const;
    int critCount() const;
    int warnCount() const;

    bool isSupervisor() const { return m_isSupervisor; }
    bool soundActive() const;
    bool soundMuted() const;
    QString storagePath() const;

    bool faultFrost() const;
    bool faultPump() const;
    bool faultSensor() const;
    bool faultWater() const;

    int emergGhId() const { return m_emergGhId; }
    double emergTemp() const { return m_emergTemp; }
    bool emergHeatingOn() const { return m_emergHeatingOn; }
    bool emergManual() const { return m_emergManual; }
    bool emergSending() const { return m_emergSending; }
    QVariantList emergHistory() const { return m_emergHistory; }

    int progGhId() const { return m_progGhId; }
    bool progDirty() const { return m_progDirty; }
    int progBaseTemp() const { return m_progBaseTemp; }
    int progHumMin() const { return m_progHumMin; }
    int progAguaMm() const { return m_progAguaMm; }
    int progTempMinRiego() const { return m_progTempMinRiego; }
    QString progTemporada() const { return m_progTemporada; }
    QString progHorario() const { return m_progHorario; }
    int progTempObj() const { return m_progTempObj; }
    int progLuzMax() const { return m_progLuzMax; }
    QString progCrop() const { return m_progCrop; }
    QStringList availableCrops() const;

    // Autenticación
    Q_INVOKABLE bool verifySupervisorPin(const QString &pin);
    Q_INVOKABLE void logoutSupervisor();

    // Gestión de alarmas (ISA-18.2)
    Q_INVOKABLE void acknowledgeAlarm(int alarmId);

    // Control de actuadores
    Q_INVOKABLE void setActuatorMode(int ghId, const QString &key, const QString &mode);
    Q_INVOKABLE void commandActuatorBinary(int ghId, const QString &key, bool nextOn, bool switchToManual);
    Q_INVOKABLE void commandActuatorLevel(int ghId, const QString &key, int level, bool switchToManual);
    Q_INVOKABLE void requestExtraIrrigation(int ghId, int mm);

    // Emergencia calefacción (Invernadero 2) y acciones de reserva
    Q_INVOKABLE void toggleEmergencyHeating();
    Q_INVOKABLE void returnEmergencyToAuto();
    Q_INVOKABLE void closeEmergency();
    Q_INVOKABLE void simulateEmergencyRise();
    Q_INVOKABLE void replaceWaterPump(int alarmId);
    Q_INVOKABLE void activateBackupWaterTank(int alarmId);

    // Programación y consignas
    Q_INVOKABLE void selectProgGh(int ghId);
    Q_INVOKABLE void editProgField(const QString &field, int value);
    Q_INVOKABLE void setProgTemporada(const QString &temporada);
    Q_INVOKABLE void setProgHorario(const QString &horario);
    Q_INVOKABLE void setProgCrop(const QString &crop);
    Q_INVOKABLE void cancelProgChanges();
    Q_INVOKABLE QString saveProgChanges(bool forceBrusco = false);

    // Históricos CSV
    Q_INVOKABLE QString exportHistoryCsv(int ghId,
                                         const QString &ghName,
                                         const QString &campA,
                                         const QString &campB,
                                         const QString &range,
                                         const QVariantList &events);

    // Disparadores de fallos de demostración (reenvían a la interfaz pública del simulador)
    Q_INVOKABLE void toggleFrostFault();
    Q_INVOKABLE void togglePumpFault();
    Q_INVOKABLE void toggleSensorLostFault();
    Q_INVOKABLE void toggleWaterCutFault();
    Q_INVOKABLE void resetNormal();
    Q_INVOKABLE void toggleSoundMute();

signals:
    void greenhousesChanged();
    void alarmsChanged();
    void actionLogChanged();
    void environmentChanged();
    void supervisorChanged();
    void soundChanged();
    void faultsChanged();
    void emergencyChanged();
    void programChanged();
    void toastMessage(const QString &message);
    void criticalAlarmRaised(const QVariantMap &alarm);

private slots:
    void onSimulatorStateChanged();
    void onActuatorCommandConfirmed(int ghId, const QString &key, bool on, int level, bool accepted, const QString &reason);
    void onIrrigationBurstCompleted(int ghId, int mm, double prevSoil, double newSoil, bool accepted, const QString &reason);

private:
    QString actuatorKey(int ghId, const QString &key) const;
    QString actuatorMode(int ghId, const QString &key) const;
    bool isActuatorSending(int ghId, const QString &key) const;
    void setActuatorSending(int ghId, const QString &key, bool sending);
    void rebuildGreenhouseViewModels();
    void runAutomaticRegulation();
    void evaluateAlarms();
    void recordLiveSampleIfDue();
    void syncAudioState();

    int nextAlarmId() const;
    void raiseOrUpdateAlarm(const QString &faultKey,
                            const QString &level,
                            const QString &levelLabel,
                            const QString &title,
                            int ghId,
                            const QString &crop,
                            const QString &cause,
                            const QString &risk,
                            const QString &action);
    void resolveAlarmByFaultKey(const QString &faultKey, const QString &resolution);
    bool hasUnackedCriticalAlarm() const;

    void addActionLog(const QString &ghLabel, const QString &title, const QString &detail, const QString &source);
    void loadScheduleIntoEditor(int ghId);
    QVariantMap scheduleForGh(int ghId) const;
    static void cropTempRange(const QString &crop, double &minT, double &maxT);
    void persistState();
    static QString currentTimeLabel();
    static QString formatOneDecimal(double val);

    GreenhouseSimulator *m_sim = nullptr;
    HistoryStorage *m_storage = nullptr;
    AlarmAudio *m_audio = nullptr;

    QVariantList m_greenhouses;
    QVariantList m_alarms;
    QVariantList m_actionLog;
    QVariantMap m_schedules;
    QVariantList m_liveSamples;

    QHash<QString, QString> m_modes;
    QHash<QString, bool> m_sending;

    bool m_isSupervisor = false;
    int m_sampleTickCounter = 0;

    // Emergencia (Invernadero 2)
    int m_emergGhId = 2;
    double m_emergTemp = 19.5;
    bool m_emergHeatingOn = false;
    bool m_emergManual = false;
    bool m_emergSending = false;
    QVariantList m_emergHistory;

    // Editor de programación
    int m_progGhId = 1;
    bool m_progDirty = false;
    int m_progBaseTemp = 22;
    int m_progHumMin = 35;
    int m_progAguaMm = 4;
    int m_progTempMinRiego = 15;
    QString m_progTemporada = QStringLiteral("Invierno");
    QString m_progHorario = QStringLiteral("09:00 – 14:00");
    int m_progTempObj = 22;
    int m_progLuzMax = 600;
    QString m_progCrop = QStringLiteral("Tomate");
};

#endif // GREENHOUSECONTROLLER_H
