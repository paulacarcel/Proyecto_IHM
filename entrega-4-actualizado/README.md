# Invernadero Automatizado – Prototipo Navegable (Entrega 4)

Prototipo navegable en **Qt Quick (QML)** sin lógica de negocio ni conexión al simulador, desarrollado para la **Entrega 4** de la asignatura *Interfaz Humano-Máquina (IHM)* – Tema A. Replica el rediseño visual **Sinóptico Botánico + Rangos de Precisión (Dieter Rams)** validado tras la evaluación con usuarios.

## Estructura del proyecto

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

- **Qt 6** (`Qt6::Quick`, `Qt6::QuickControls2` y `Qt6::Svg` si está instalado, compatible con Qt 6.5–6.12).
- **CMake** (≥ 3.16), **Ninja** (o Make) y compilador **C++17** (MinGW/MSVC en Windows o Clang en macOS), o bien **Qt Creator**.

## Cómo compilar y ejecutar

### Opción 1: Desde Qt Creator (recomendada en laboratorio)
1. Abrir **Qt Creator**.
2. Seleccionar **Archivo → Abrir archivo o proyecto...** y elegir `entrega-4-actualizado/CMakeLists.txt`.
3. Elegir el kit **Desktop Qt 6.x** y pulsar **Configurar proyecto**.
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
QT_QUICK_CONTROLS_STYLE=Basic qml qml/Main.qml
```

## Cómo probar la navegación del prototipo (Entrega 4)

- **Barra de pruebas superior:** alterna entre **Panel 1024×600** (caseta táctil) y **Escritorio 1920×1080** (escalado 16:9 proporcional en oficina), entre los escenarios simulados **Normal**, **Incidencias** y **Sensor sin datos**, y el botón **Simular Helada**.
- **Barra lateral izquierda (88 px):** arriba muestra el **ROL (`Operario` / `Supervisor`)**; en el centro las 4 vistas (**Supervisión**, **Alarmas**, **Ajustes** e **Históricos**); abajo el botón **Ayuda (`?`)** con la guía visual de colores y protocolo de helada.
- **Supervisión (Nivel 1 y Nivel 2):** tarjetas sinópticas con cubierta arquitectónica (`Techo cerrado`, `Alerta térmica`, `Ventana 100% abierta`), SVG botánico del cultivo y barras graduadas Dieter Rams de temperatura y humedad del suelo. Al tocar una tarjeta se abre `DetalleView` con pestañas **Sensores** (2×2 pastel) y **Actuadores** (3×2 tarjetas clicables que abren `ActuatorControlDialog` con confirmación al pasar a Manual en morado).
- **Alarmas y emergencia:** listado con franja lateral de prioridad (`Todas`, `Críticas`, `Avisos previos`, `Normales`), detalle con `CAUSA`, `RIESGO`, `ACCIÓN` y `CÓMO SE SOLUCIONÓ`, más `ControlCalefaccionView` con gráfica verde/rosado y umbral `5 °C`.
- **Programación (Ajustes):** protegida por PIN (`0000` simula error, cualquier otro PIN de 4 dígitos accede). Pestañas **Riego** y **Clima y sombreo**, `− / +` con teclado numérico táctil (`KeypadDialog`) en Panel y edición directa con teclado físico en Escritorio, temporada en verde pino traslúcido y confirmación ante cambio brusco `Δ ≥ 10 °C`.
- **Históricos (10 años vista):** comparativa de dos campañas (`2025/26`–`2015/16`) por invernadero, granularidad **Diaria / Mensual / Anual**, conmutadores planos `Temp (°C)`, `Suelo (%)`, `Averías`, y tabla **Registro** con pestañas `Campaña | Acciones`.
