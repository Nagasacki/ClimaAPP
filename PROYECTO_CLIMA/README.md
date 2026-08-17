# PROYECTO_CLIMA

Proyecto iOS UIKit organizado por **capas + funcionalidades**.

## Login implementado

- API: ReqRes
- Endpoint: `POST /api/login`
- Usuario de prueba:
  - Correo: `eve.holt@reqres.in`
  - Contraseña: `cityslicka`
- El botón **Usar cuenta demo** completa los campos automáticamente.

## Paso necesario antes de probar ReqRes

ReqRes requiere actualmente el header `x-api-key`.

Abre:

`Helpers/Constants/AppConfig.swift`

y reemplaza:

`TU_API_KEY_REQRES`

por tu API Key de ReqRes.

## Arquitectura

- `Networking/Core`: cliente HTTP reutilizable.
- `Networking/Login`: Request y Response del login.
- `Views/Login`: `LoginViewController` + `LoginViewModel`.
- `DesignSystem`: componentes reutilizables.
- `Helpers`: constantes y extensiones.
- `Views/Home`, `Cities`, `WeatherDetail`, `Forecast`, `Profile`: carpetas y clases preparadas para las siguientes pantallas.
- `Networking/Weather`: carpeta preparada para Open-Meteo.

## Cómo abrir

1. Descomprime `PROYECTO_CLIMA_XCODE.zip`.
2. Abre `PROYECTO_CLIMA.xcodeproj`.
3. Selecciona un simulador de iPhone.
4. Configura tu API Key en `AppConfig.swift`.
5. Ejecuta con `Cmd + R`.

La interfaz del Login está creada con UIKit por código para que el proyecto quede limpio y fácil de reutilizar.
