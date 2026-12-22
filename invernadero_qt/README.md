# Invernadero Automatizado – Aplicación Qt Quick + C++ (Entrega 5)

Aplicación completa de supervisión y control para el proyecto de **IHM (Tema A)** en **Qt 6 Quick (QML)** con lógica real en **C++**, simulador autónomo, persistencia en **JSON**, exportación real a **CSV**, autenticación de supervisor por PIN (**`1234`**) y aviso sonoro en alarmas críticas.

## Estructura del proyecto

```text
invernadero_qt/
├── CMakeLists.txt
├── README.md
├── src/
│   ├── main.cpp                   # Arranque QGuiApplication, estilo Basic y enlace C++/QML
│   ├── GreenhouseSimulator.h/.cpp # Simulador independiente (física y 4 fallos provocables)
│   ├── HistoryStorage.h/.cpp      # Persistencia JSON y exportación real a CSV (UTF-8)
│   ├── AlarmAudio.h/.cpp          # Aviso sonoro sintetizado (Qt6::Multimedia + fallback)
│   └── GreenhouseController.h/.cpp# Controlador expuesto a QML como `backend` (ISA-18.2)
└── qml/
    ├── Main.qml
    ├── components/                # 10 componentes reutilizables (sinóptico, barras, Canvas)
    ├── views/                     # 6 vistas (Supervisión N1/N2, Alarmas, Emergencia, Ajustes, Históricos)
    └── dialogs/                   # 7 diálogos modales (Helada/crítica, PIN, actuadores, ayuda, etc.)
```

## Requisitos previos

- **Qt 6** (`Qt6::Quick`, `Qt6::QuickControls2`; opcionales `Qt6::Svg` y `Qt6::Multimedia`). Probado con Qt 6.12.1.
- **CMake** (≥ 3.16), **Ninja** (o Make) y compilador **C++17**, o **Qt Creator**.

## Cómo compilar y ejecutar

### Desde Qt Creator (recomendado en laboratorio)
1. Abrir **Qt Creator**.
2. Seleccionar **Archivo → Abrir archivo o proyecto...** y elegir `CMakeLists.txt`.
3. Seleccionar el kit **Desktop Qt 6.x** y pulsar **Configurar proyecto**.
4. Pulsar **Ejecutar** (`Ctrl + R` / `Cmd + R`).

### Desde terminal (Windows PowerShell)
```powershell
qt-cmake.bat -S . -B build -G Ninja
cmake --build build
.\build\appInvernaderoPrototipo.exe
```

### Desde terminal en macOS (con `qmake`, sin instalar CMake)
```bash
mkdir -p build && cd build
/opt/homebrew/bin/qmake ../InvernaderoPrototipo.pro
make -j4
./appInvernaderoPrototipo.app/Contents/MacOS/appInvernaderoPrototipo
```

### Desde terminal en macOS (con CMake y Homebrew)
```bash
cmake -S . -B build -G Ninja -DCMAKE_PREFIX_PATH="$(brew --prefix qt)"
cmake --build build
./build/appInvernaderoPrototipo
```

## Funcionalidades implementadas (Entrega 5)

- **PIN de Supervisor:** **`1234`** (cualquier otro PIN muestra error sin desbloquear *Ajustes*).
- **Persistencia en JSON:** se guarda automáticamente al cerrar alarmas, registrar acciones, modificar consignas o tomar muestras en `invernadero_state.json` dentro del directorio `AppDataLocation` de la aplicación (`UPV_IHM/InvernaderoAutomatizado`). Al reabrir la app se recupera todo el estado.
- **Exportación real a CSV:** el botón **Exportar CSV** de *Históricos* genera un fichero UTF-8 con BOM (`historico_inv<N>_<fecha>.csv`) en la carpeta `Documentos` del usuario.
- **Aviso sonoro en alarmas críticas:** se reproduce un tono doble repetitivo al saltar una alarma crítica no reconocida y se silencia automáticamente al pulsar **Reconocer** (o con el botón `Audio ON / Silencio` de la barra superior).
- **Simulador de los 4 fallos (barra superior `Entrega 5`):**
  - **Normal:** restablece el simulador y devuelve todos los actuadores a *Automático*.
  - **Helada:** baja Invernadero 2 a `1,8 °C`, dispara alarma crítica bloqueante y habilita *Calefacción de emergencia* (no permite cerrar la emergencia hasta superar `5,0 °C`).
  - **Bomba:** provoca avería en la bomba de Invernadero 1, detiene el bombeo y bloquea el riego manual hasta despejar el fallo.
  - **Sin datos:** desconecta la sonda térmica de Invernadero 3 (`--,-°`) y congela sus lazos automáticos por seguridad.
  - **Corte agua:** corta el suministro general de la finca y apaga bombas y válvulas para evitar trabajo en seco.
