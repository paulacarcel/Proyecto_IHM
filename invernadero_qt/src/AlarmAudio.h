#ifndef ALARMAUDIO_H
#define ALARMAUDIO_H

#include <QObject>
#include <QTimer>

#ifdef HAVE_QT_MULTIMEDIA
class QSoundEffect;
#endif

class AlarmAudio : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool active READ active NOTIFY stateChanged)
    Q_PROPERTY(bool muted READ muted NOTIFY stateChanged)

public:
    explicit AlarmAudio(QObject *parent = nullptr);
    ~AlarmAudio() override;

    bool active() const { return m_active; }
    bool muted() const { return m_muted; }

    Q_INVOKABLE void setActive(bool active);
    Q_INVOKABLE void setMuted(bool muted);
    Q_INVOKABLE void playTestBeep();

signals:
    void stateChanged();

private:
    void ensureBeepWav();
    void playOnce();

    bool m_active = false;
    bool m_muted = false;
    QString m_wavPath;
    QTimer m_repeatTimer;
#ifdef HAVE_QT_MULTIMEDIA
    QSoundEffect *m_effect = nullptr;
#endif
};

#endif // ALARMAUDIO_H
