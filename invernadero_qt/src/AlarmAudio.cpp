#include "AlarmAudio.h"

#include <QDataStream>
#include <QDir>
#include <QFile>
#include <QGuiApplication>
#include <QStandardPaths>
#include <QUrl>
#include <QtMath>
#include <cstdio>

#ifdef HAVE_QT_MULTIMEDIA
#include <QSoundEffect>
#endif

AlarmAudio::AlarmAudio(QObject *parent)
    : QObject(parent)
{
    ensureBeepWav();

#ifdef HAVE_QT_MULTIMEDIA
    if (!m_wavPath.isEmpty() && QFile::exists(m_wavPath)) {
        m_effect = new QSoundEffect(this);
        m_effect->setLoopCount(QSoundEffect::Infinite);
        m_effect->setVolume(0.85f);
        connect(m_effect, &QSoundEffect::statusChanged, this, [this]() {
            if (m_active && !m_muted && m_effect->status() == QSoundEffect::Ready && !m_effect->isPlaying()) {
                m_effect->play();
            }
        });
        m_effect->setSource(QUrl::fromLocalFile(m_wavPath));
    }
#endif

    m_repeatTimer.setInterval(1300);
    connect(&m_repeatTimer, &QTimer::timeout, this, &AlarmAudio::playOnce);
}

AlarmAudio::~AlarmAudio() = default;

void AlarmAudio::ensureBeepWav()
{
    const QString tmpDir = QStandardPaths::writableLocation(QStandardPaths::TempLocation);
    QDir().mkpath(tmpDir);
    m_wavPath = QDir(tmpDir).filePath(QStringLiteral("invernadero_alarm_loop_v2.wav"));

    if (QFile::exists(m_wavPath) && QFile(m_wavPath).size() > 1024)
        return;

    const int sampleRate = 22050;
    const int tone1Samples = (sampleRate * 180) / 1000;
    const int gapSamples = (sampleRate * 70) / 1000;
    const int tone2Samples = (sampleRate * 220) / 1000;
    const int silenceSamples = (sampleRate * 780) / 1000;
    const int totalSamples = tone1Samples + gapSamples + tone2Samples + silenceSamples;
    const int dataBytes = totalSamples * 2;

    QFile f(m_wavPath);
    if (!f.open(QIODevice::WriteOnly | QIODevice::Truncate))
        return;

    QDataStream ds(&f);
    ds.setByteOrder(QDataStream::LittleEndian);

    // Cabecera WAV PCM mono 16-bit
    f.write("RIFF", 4);
    ds << quint32(36 + dataBytes);
    f.write("WAVE", 4);
    f.write("fmt ", 4);
    ds << quint32(16);
    ds << quint16(1); // PCM
    ds << quint16(1); // Mono
    ds << quint32(sampleRate);
    ds << quint32(sampleRate * 2);
    ds << quint16(2);
    ds << quint16(16);
    f.write("data", 4);
    ds << quint32(dataBytes);

    auto writeTone = [&](int count, double freqHz) {
        const int fade = qMax(1, sampleRate / 100);
        for (int i = 0; i < count; ++i) {
            double env = 1.0;
            if (i < fade) env = double(i) / double(fade);
            else if (i > count - fade) env = double(count - i) / double(fade);
            const double val = std::sin(2.0 * M_PI * freqHz * double(i) / double(sampleRate));
            ds << qint16(val * env * 24000.0);
        }
    };

    writeTone(tone1Samples, 880.0);
    for (int i = 0; i < gapSamples; ++i)
        ds << qint16(0);
    writeTone(tone2Samples, 660.0);
    for (int i = 0; i < silenceSamples; ++i)
        ds << qint16(0);

    f.close();
}

void AlarmAudio::playOnce()
{
    if (m_muted)
        return;

#ifdef HAVE_QT_MULTIMEDIA
    if (m_effect) {
        if (m_effect->status() == QSoundEffect::Ready) {
            if (!m_effect->isPlaying())
                m_effect->play();
            return;
        }
        if (m_effect->status() == QSoundEffect::Loading)
            return;
    }
#endif
    std::fputc('\a', stderr);
    std::fflush(stderr);
}

void AlarmAudio::setActive(bool active)
{
    if (m_active == active)
        return;
    m_active = active;
    if (m_active) {
        if (!m_muted) {
            playOnce();
            m_repeatTimer.start();
        }
    } else {
        m_repeatTimer.stop();
#ifdef HAVE_QT_MULTIMEDIA
        if (m_effect)
            m_effect->stop();
#endif
    }
    emit stateChanged();
}

void AlarmAudio::setMuted(bool muted)
{
    if (m_muted == muted)
        return;
    m_muted = muted;
    if (m_muted) {
        m_repeatTimer.stop();
#ifdef HAVE_QT_MULTIMEDIA
        if (m_effect)
            m_effect->stop();
#endif
    } else if (m_active) {
        playOnce();
        m_repeatTimer.start();
    }
    emit stateChanged();
}

void AlarmAudio::playTestBeep()
{
    playOnce();
}
