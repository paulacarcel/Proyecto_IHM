# Invernadero Automatizado – Prototipo Navegable (Entrega 4)

Prototipo navegable en **Qt Quick (QML)** sin lógica de negocio ni conexión al simulador, desarrollado para la **Entrega 4** de la asignatura *Interfaz Humano-Máquina (IHM)* – Tema A. Incorpora el rediseño visual **Sinóptico Botánico + Rangos de Precisión (Dieter Rams)** validado tras la evaluación con usuarios.

## Estructura del proyecto

```text
qt_prototipo/
├── CMakeLists.txt
├── README.md
├── src/
│   └── main.cpp
└── qml/
    ├── Main.qml
    ├── components/
    │   ├── Theme.qml
    │   ├── BotanicalIcon.qml
    │   ├── PrecisionRangeBar.qml
    │   ├── NavigationRail.qml
    │   ├── GreenhouseCard.qml
    │   └── ChartCanvas.qml
    ├── views/
    │   ├── SupervisionView.qml
    │   ├── AlarmasView.qml
    │   ├── ControlCalefaccionView.qml
    │   ├── ProgramacionView.qml
    │   └── HistoricosView.qml
    └── dialogs/
        ├── AlarmaCriticaDialog.qml
        ├── AccesoSupervisorDialog.qml
        ├── CambioBruscoDialog.qml
        ├── ConfirmActionDialog.qml
        ├── KeypadDialog.qml
        └── HelpDialog.qml
```

## Requisitos previos

- **Qt 6** (`Qt6::Quick` y `Qt6::QuickControls2`, compatible con Qt 6.5–6.12).
- **CMake** (≥ 3.16), **Ninja** (o Make) y compilador **C++17** (MinGW/MSVC en Windows o Clang en macOS), o bien **Qt Creator**.

## Cómo compilar y ejecutar

### Opción 1: Desde Qt Creator (recomendada en laboratorio)
1. Abrir **Qt Creator**.
2. Seleccionar **Archivo → Abrir archivo o proyecto...** y elegir `qt_prototipo/CMakeLists.txt`.
3. Elegir el kit **Desktop Qt 6.x** y pulsar **Configurar proyecto**.
4. Pulsar **Ejecutar** (`Ctrl + R`).

### Opción 2: Desde terminal (Windows PowerShell)
```powershell
$env:PATH = "C:\Qt\6.12.0\mingw_64\bin;C:\Qt\Tools\mingw1310_64\bin;C:\Qt\Tools\Ninja;C:\Qt\Tools\CMake_64\bin;" + $env:PATH

qt-cmake -S . -B build -G Ninja
cmake --build build
.\build\appInvernaderoPrototipo.exe
```

### Opción 3: Desde terminal en macOS (con Qt 6 instalado vía Homebrew)
```bash
qt-cmake -S . -B build
cmake --build build
open ./build/appInvernaderoPrototipo.app
```
También se puede previsualizar directamente sin compilar con:
```bash
QT_QUICK_CONTROLS_STYLE=Basic qml qml/Main.qml
```

## Cómo probar la navegación del prototipo (Entrega 4)

- **Barra de pruebas superior:** alterna entre **Panel 1024×600** (caseta táctil) y **Escritorio 1920×1080** (escalado 16:9 proporcional en oficina), y entre los escenarios simulados **Normal**, **Incidencias** y **Sensor sin datos**, además de **Simular helada**.
- **Barra lateral izquierda (88 px):** arriba muestra el **Rol activo (`Operario` / `Supervisor`)**; en el centro las 4 vistas (**Supervisión**, **Alarmas**, **Ajustes** e **Históricos**); abajo el botón **Ayuda (`?`)** con la guía visual de colores y permisos.
- **Supervisión (Nivel 1 y Nivel 2):** tarjetas sinópticas con dibujo botánico del cultivo, esquemático de ventana/malla (`Ventana X% abierta`), temperatura y humedad del suelo en formato grande con barras graduadas de rango óptimo. Al tocar un invernadero se accede al **Nivel 2** con accionamiento inmediato de los 5 actuadores (confirmación al pasar a **Manual** en color púrpura pizarra) y pestaña **Registro de acciones**.
- **Alarmas y emergencia:** al pulsar **Simular helada** se abre `AlarmaCriticaDialog` (exige **Reconocer** antes de ir a calefacción). En `ControlCalefaccionView` la temperatura sube progresivamente al activar la calefacción hasta superar los `5,0 °C` y habilitar **Cerrar emergencia**. En alarmas resueltas se muestra la tarjeta **Cómo se solucionó**.
- **Ajustes y acceso Supervisor:** al entrar como **Operario** se solicita PIN (`AccesoSupervisorDialog`; `0000` simula error, cualquier otro PIN de 4 dígitos desbloquea **Supervisor**). Permite configurar riego condicional, clima/sombreo, lanzar **Riego manual extraordinario**, cambiar la **Temporada** (verde pino traslúcido) y probar **Cambio brusco (`Δ ≥ 10 °C`)** (`CambioBruscoDialog`). En modo **Panel** las cifras abren `KeypadDialog`; en **Escritorio** se editan directamente con teclado físico.
- **Históricos (10 años vista):** comparativa de cualquier par de campañas (`2025/26`–`2015/16`) por invernadero, granularidad **Diaria / Mensual / Anual**, conmutadores de **Temperatura**, **Suelo** y **Averías**, más tabla comparativa y exportación simulada.
