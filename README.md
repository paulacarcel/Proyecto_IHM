# Invernadero Automatizado – Prototipo Navegable (Entrega 4)

Prototipo navegable en **Qt Quick (QML)** sin lógica de negocio ni conexión al simulador, desarrollado para la **Entrega 4** de la asignatura *Interfaz Humano-Máquina (IHM)* – Tema A.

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
    │   ├── TopBar.qml
    │   ├── BottomNav.qml
    │   └── GreenhouseCard.qml
    ├── views/
    │   ├── SupervisionView.qml
    │   ├── AlarmasView.qml
    │   ├── ControlCalefaccionView.qml
    │   ├── ProgramacionView.qml
    │   └── HistoricosView.qml
    └── dialogs/
        ├── AlarmaCriticaDialog.qml
        ├── AccesoSupervisorDialog.qml
        └── CambioBruscoDialog.qml
```

## Requisitos previos

- **Qt 6** (módulo `Qt6::Quick`, probado con Qt 6.12.0 MinGW 64-bit).
- **CMake** (≥ 3.16), **Ninja** y compilador C++17 (MinGW o MSVC), o bien **Qt Creator**.

## Cómo compilar y ejecutar

### Opción 1: Desde Qt Creator (recomendada en laboratorio)
1. Abrir **Qt Creator**.
2. Seleccionar **Archivo → Abrir archivo o proyecto...** y elegir `qt_prototipo/CMakeLists.txt`.
3. Elegir el kit **Desktop Qt 6.x (MinGW 64-bit)** y pulsar **Configurar proyecto**.
4. Pulsar **Ejecutar** (`Ctrl + R`).

### Opción 2: Desde terminal (Windows PowerShell)
```powershell
$env:PATH = "C:\Qt\6.12.0\mingw_64\bin;C:\Qt\Tools\mingw1310_64\bin;C:\Qt\Tools\Ninja;C:\Qt\Tools\CMake_64\bin;" + $env:PATH

C:\Qt\6.12.0\mingw_64\bin\qt-cmake.bat -S . -B build -G Ninja
cmake --build build
.\build\appInvernaderoPrototipo.exe
```

## Cómo probar la navegación del prototipo (Entrega 4)

- **Cambio de resolución:** botón `1024×600` / `1920×1080` en la barra superior para comprobar la adaptación entre panel táctil de caseta y escritorio de oficina.
- **Supervisión general:** tarjetas de los 3 invernaderos con datos de ejemplo y conmutación visual `Auto` / `Manual` por actuador.
- **Alarmas y emergencia:** pestaña **Alarmas** → botón **Simular alarma crítica** para abrir el modal bloqueante (`AlarmaCriticaDialog`), pulsar **Reconocer** para habilitar **Ir a calefacción**, y probar `ControlCalefaccionView`.
- **Acceso supervisor y cambio brusco:** pestaña **Programación** → introducir cualquier PIN en `AccesoSupervisorDialog` y pulsar **Entrar**; al cambiar la temperatura objetivo en `≥ 10 °C` (p. ej. de `22` a `12`) y pulsar **Guardar**, se abre `CambioBruscoDialog`.
- **Históricos y tendencias:** pestaña **Históricos** con gráfica comparativa y tabla de eventos.

