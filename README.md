# Invernadero Automatizado – Proyecto IHM (Tema A)

Repositorio del grupo (**Paula Cárcel, Daniel González, Pau Renau y Ángela Sal**) para la asignatura *Interfaz Humano-Máquina (IHM)* – DSIC, UPV.

## Contenido del repositorio

- **`invernadero_qt/`**: aplicación completa en **Qt 6 Quick (QML) + C++** con simulador autónomo, lógica de control y alarmas (ISA-18.2), persistencia en **JSON**, exportación real a **CSV**, autenticación de supervisor (**PIN `1234`**) y aviso sonoro en alarmas críticas. *(La versión de la Entrega 4 se conserva congelada en la etiqueta Git `entrega-4`.)*
- **`prototipoFinal.html`**: maqueta interactiva HTML/CSS/JS del rediseño visual validado tras la evaluación con usuarios.

## Estructura de `invernadero_qt/`

```text
invernadero_qt/
├── CMakeLists.txt                 # Proyecto CMake (Qt Creator / laboratorio)
├── InvernaderoPrototipo.pro       # Proyecto qmake (compilación rápida en macOS)
├── qml.qrc                        # Recursos QML para compilación con qmake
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
    └── dialogs/                   # 7 diálogos modales (Crítica, PIN, actuadores, ayuda, etc.)
```

## Requisitos previos

- **Qt 6** (`Qt6::Quick`, `Qt6::QuickControls2`; opcionales `Qt6::Svg` y `Qt6::Multimedia`). Probado con Qt 6.12.0 / 6.12.1.
- **CMake** (≥ 3.16) + **Ninja** o **Qt Creator** (o bien **`qmake`** en macOS).

## Cómo compilar y ejecutar

### Opción 1: Desde Qt Creator (recomendada en laboratorio)
1. Abrir **Qt Creator**.
2. Seleccionar **Archivo → Abrir archivo o proyecto...** y elegir `invernadero_qt/CMakeLists.txt`.
3. Elegir el kit **Desktop Qt 6.x** y pulsar **Configurar proyecto**.
4. Pulsar **Ejecutar** (`Ctrl + R` / `Cmd + R`).

### Opción 2: Desde terminal en Windows (PowerShell)
```powershell
qt-cmake.bat -S invernadero_qt -B build -G Ninja
cmake --build build
.\build\appInvernaderoPrototipo.exe
```

### Opción 3: Desde terminal en macOS (con `qmake`, sin instalar CMake)
```bash
cd invernadero_qt
mkdir -p build && cd build
/opt/homebrew/bin/qmake ../InvernaderoPrototipo.pro
make -j4
./appInvernaderoPrototipo.app/Contents/MacOS/appInvernaderoPrototipo
```

### Opción 4: Desde terminal en macOS (con CMake y Homebrew)
```bash
cmake -S invernadero_qt -B build -G Ninja -DCMAKE_PREFIX_PATH="$(brew --prefix qt)"
cmake --build build
./build/appInvernaderoPrototipo
```

## Cómo probar las funciones principales (Entrega 5)

- **PIN de Supervisor:** **`1234`** (cualquier otro PIN muestra error sin desbloquear *Ajustes*).
- **Persistencia JSON:** se guarda automáticamente en `invernadero_state.json` (`AppDataLocation`: `UPV_IHM/InvernaderoAutomatizado`). Al reabrir la app se recuperan alarmas, acciones, consignas y muestras.
- **Exportación real a CSV:** el botón **Exportar CSV** de *Históricos* crea un archivo UTF-8 con BOM (`historico_inv<N>_<fecha>.csv`) en la carpeta `Documentos`.
- **Aviso sonoro:** tono doble en bucle al saltar una alarma crítica sin reconocer; se silencia al pulsar **Reconocer** o con **Audio ON / Silencio**.
- **Barra de fallos (`Entrega 5`):** `Normal` (restablece todo), `Helada` (Inv. 2 a `1,8 °C`), `Bomba` (avería en Inv. 1 y bloqueo de riego), `Sin datos` (Inv. 3 muestra `--,-°` y congela lazo automático) y `Corte agua` (detiene suministro en toda la finca).
