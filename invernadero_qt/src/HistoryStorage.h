#ifndef HISTORYSTORAGE_H
#define HISTORYSTORAGE_H

#include <QObject>
#include <QVariantList>
#include <QVariantMap>

class HistoryStorage : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString storageFilePath READ storageFilePath NOTIFY storagePathChanged)

public:
    explicit HistoryStorage(QObject *parent = nullptr);

    QString storageFilePath() const { return m_storageFilePath; }
    void setStorageFilePath(const QString &path);

    bool load(QVariantList &alarms,
              QVariantList &actionLog,
              QVariantMap &schedules,
              QVariantList &liveSamples) const;

    bool save(const QVariantList &alarms,
              const QVariantList &actionLog,
              const QVariantMap &schedules,
              const QVariantList &liveSamples) const;

    static QVariantList defaultResolvedAlarms();
    static QVariantList defaultActionLog();
    static QVariantMap defaultSchedules();

    Q_INVOKABLE QString exportCsv(int ghId,
                                  const QString &ghName,
                                  const QString &campA,
                                  const QString &campB,
                                  const QString &range,
                                  const QVariantList &events,
                                  const QVariantList &actions,
                                  const QString &customDir = QString()) const;

signals:
    void storagePathChanged();

private:
    QString m_storageFilePath;
};

#endif // HISTORYSTORAGE_H
