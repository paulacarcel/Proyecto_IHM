# Invernadero Automatizado – Proyecto IHM (Tema A)

Repositorio del grupo (**Paula Cárcel, Daniel González, Pau Renau y Ángela Sal**) para la asignatura *Interfaz Humano-Máquina (IHM)* – DSIC, UPV.

## Contenido del repositorio (Entrega 4)

- **`entrega-4-actualizado/`**: prototipo navegable definitivo en **Qt 6 Quick (QML)** sin lógica de negocio ni conexión al simulador (28 ficheros, 24 de ellos `.qml`). Replica fielmente el rediseño **Sinóptico Botánico + Rangos de Precisión** validado tras la evaluación con usuarios.
- **`prototipoFinal.html`**: maqueta interactiva HTML/CSS/JS del rediseño final utilizada como referencia visual antes del traslado a Qt Quick.
- **`entrega-4.zip`**: primera versión del prototipo navegable en Qt Quick previa a la incorporación completa del rediseño.

## Estructura de `entrega-4-actualizado/`

```text
entrega-4-actualizado/
├── CMakeLists.txt
├── README.md
├── src/
│   └── main.cpp
└── qml/
    ├── Main.qml
    ├── components/
    │   ├── Theme.qml
    │   ├── SvgIcon.qml
    │   ├── RoofSchematic.qml
    │   ├── PrecisionRangeBar.qml
    │   ├── StyledComboBox.qml
    │   ├── StepperControl.qml
    │   ├── NavigationRail.qml
    │   ├── TopBar.qml
    │   ├── GreenhouseCard.qml
    │   └── ChartCanvas.qml
    ├── views/
    │   ├── SupervisionView.qml
    │   ├── DetalleView.qml
    │   ├── AlarmasView.qml
    │   ├── ControlCalefaccionView.qml
    │   ├── ProgramacionView.qml
    │   └── HistoricosView.qml
    └── dialogs/
        ├── AlarmaCriticaDialog.qml
        ├── AccesoSupervisorDialog.qml
        ├── ActuatorControlDialog.qml
        ├── CambioBruscoDialog.qml
        ├── ConfirmActionDialog.qml
        ├── KeypadDialog.qml
        └── HelpDialog.qml
```

## Requisitos previos

- **Qt 6** (`Qt6::Quick`, `Qt6::QuickControls2` y `Qt6::Svg` si está disponible; probado con Qt 6.12.0 MinGW 64-bit y Qt 6.12.1).
- **CMake** (≥ 3.16), **Ninja** (o Make) y compilador **C++17** (MinGW/MSVC en Windows o Clang en macOS), o bien **Qt Creator**.

## Cómo compilar y ejecutar en el laboratorio

### Opción 1: Desde Qt Creator (recomendada en laboratorio)
1. Abrir **Qt Creator**.
2. Seleccionar **Archivo → Abrir archivo o proyecto...** y elegir `entrega-4-actualizado/CMakeLists.txt`.
3. Elegir el kit **Desktop Qt 6.x (MinGW 64-bit)** y pulsar **Configurar proyecto**.
4. Pulsar **Ejecutar** (`Ctrl + R` / `Cmd + R`).

### Opción 2: Desde terminal (Windows PowerShell)
```powershell
$env:PATH = "C:\Qt\6.12.0\mingw_64\bin;C:\Qt\Tools\mingw1310_64\bin;C:\Qt\Tools\Ninja;C:\Qt\Tools\CMake_64\bin;" + $env:PATH

qt-cmake.bat -S entrega-4-actualizado -B build -G Ninja
cmake --build build
.\build\appInvernaderoPrototipo.exe
```

### Opción 3: Desde terminal en macOS (con Qt 6 vía Homebrew)
```bash
QT_QUICK_CONTROLS_STYLE=Basic qml entrega-4-actualizado/qml/Main.qml
```

## Cómo probar la navegación del prototipo (Entrega 4)

- **Barra superior de pruebas (`Entrega 4`):** alterna entre **Panel 1024×600** (caseta táctil) y **Escritorio 1920×1080** (escalado proporcional 16:9), cambia entre escenarios (**Normal**, **Incidencias** y **Sensor sin datos**) y permite abrir el modal bloqueante con **Simular Helada**.
- **Supervisión (Nivel 1 y Nivel 2):** tarjetas sinópticas con cubierta arquitectónica, icono botánico del cultivo y barras graduadas de rango óptimo. Al pulsar una tarjeta se abre `DetalleView` (pestañas **Sensores** y **Actuadores**, con diálogo de control manual y riego extraordinario).
- **Alarmas y calefacción de emergencia:** listado priorizado con filtros, detalle con tarjeta *Cómo se solucionó* en incidencias cerradas y acceso a `ControlCalefaccionView` sin contraseña cuando hay alarma crítica activa.
- **Programación (Ajustes):** acceso protegido por PIN (`0000` muestra error; cualquier otro PIN de 4 dígitos entra como *Supervisor*), controles `− / +` con `KeypadDialog` en Panel y edición directa en Escritorio, temporada en verde traslúcido, riego manual extraordinario y `CambioBruscoDialog` ante variaciones `≥ 10 °C`.
- **Históricos y tendencias (10 años vista):** doble selector de campañas (`2025/26`–`2015/16`), granularidad **Diaria / Mensual / Anual**, comparativa de temperatura y humedad del suelo, y tabla de registro con pestañas `Campaña | Acciones`.
