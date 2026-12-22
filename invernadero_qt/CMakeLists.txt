cmake_minimum_required(VERSION 3.16)

project(InvernaderoPrototipo VERSION 0.5 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2)
find_package(Qt6 QUIET COMPONENTS Svg Multimedia)

qt_standard_project_setup(REQUIRES 6.5)
qt_policy(SET QTP0001 NEW)
qt_policy(SET QTP0004 NEW)

qt_add_executable(appInvernaderoPrototipo
    src/main.cpp
    src/GreenhouseSimulator.h
    src/GreenhouseSimulator.cpp
    src/HistoryStorage.h
    src/HistoryStorage.cpp
    src/AlarmAudio.h
    src/AlarmAudio.cpp
    src/GreenhouseController.h
    src/GreenhouseController.cpp
)

qt_add_qml_module(appInvernaderoPrototipo
    URI InvernaderoPrototipo
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/components/Theme.qml
        qml/components/SvgIcon.qml
        qml/components/RoofSchematic.qml
        qml/components/PrecisionRangeBar.qml
        qml/components/StyledComboBox.qml
        qml/components/StepperControl.qml
        qml/components/NavigationRail.qml
        qml/components/TopBar.qml
        qml/components/GreenhouseCard.qml
        qml/components/ChartCanvas.qml
        qml/views/SupervisionView.qml
        qml/views/DetalleView.qml
        qml/views/AlarmasView.qml
        qml/views/ControlCalefaccionView.qml
        qml/views/ProgramacionView.qml
        qml/views/HistoricosView.qml
        qml/dialogs/AlarmaCriticaDialog.qml
        qml/dialogs/AccesoSupervisorDialog.qml
        qml/dialogs/ActuatorControlDialog.qml
        qml/dialogs/CambioBruscoDialog.qml
        qml/dialogs/ConfirmActionDialog.qml
        qml/dialogs/KeypadDialog.qml
        qml/dialogs/HelpDialog.qml
)

target_link_libraries(appInvernaderoPrototipo
    PRIVATE Qt6::Quick Qt6::QuickControls2
)

if (TARGET Qt6::Svg)
    target_link_libraries(appInvernaderoPrototipo PRIVATE Qt6::Svg)
endif()

if (TARGET Qt6::Multimedia)
    target_link_libraries(appInvernaderoPrototipo PRIVATE Qt6::Multimedia)
    target_compile_definitions(appInvernaderoPrototipo PRIVATE HAVE_QT_MULTIMEDIA)
endif()

include(GNUInstallDirs)
install(TARGETS appInvernaderoPrototipo
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
