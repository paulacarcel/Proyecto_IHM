QT += quick quickcontrols2
qtHaveModule(svg): QT += svg
qtHaveModule(multimedia) {
    QT += multimedia
    DEFINES += HAVE_QT_MULTIMEDIA
}

CONFIG += c++17
DEFINES += QMAKE_BUILD
TARGET = appInvernaderoPrototipo

INCLUDEPATH += $$PWD/src

HEADERS += \
    src/GreenhouseSimulator.h \
    src/HistoryStorage.h \
    src/AlarmAudio.h \
    src/GreenhouseController.h

SOURCES += \
    src/main.cpp \
    src/GreenhouseSimulator.cpp \
    src/HistoryStorage.cpp \
    src/AlarmAudio.cpp \
    src/GreenhouseController.cpp

RESOURCES += qml.qrc
