# Desarrollo

Esta guía cubre cómo abrir Sinaloa Rush, ejecutar las pruebas y exportar el APK de Android o el ejecutable de Windows. Para jugar no hace falta nada de esto: descarga los archivos publicados en GitHub Releases.

## Requisitos

- Godot 4.7.2 con las plantillas de exportación de Android y Windows 4.7.2.
- Para exportar a Android: Android SDK actualizado (platform-tools, build-tools y platform 36), JDK 17 y un keystore de liberación configurado en Godot.
- Para exportar a Windows no hace falta SDK adicional, solo la plantilla de Windows de Godot 4.7.2.
- Para ejecutar las pruebas no hace falta Android SDK, solo Godot.

El proyecto usa el renderizador Mobile, Jolt Physics y una ventana base de 1080×1920 con escalado `canvas_items`.

## Abrir y ejecutar

Desde la raíz del repositorio:

```bash
godot --path . --editor
```

Para probar el juego en escritorio:

```bash
godot --path .
```

La escena inicial es `scenes/ui/intro.tscn`; el flujo sigue con la cinemática, el menú principal, la pantalla de carga y `scenes/main.tscn`.

## Pruebas

Las pruebas cubren patrones de pista, tema Ruta 15, estado de la partida, reinicio, protección de gestos tras `game over`, carga de audio, escenas y recursos. `verify_backend` prueba el núcleo puro (`RunState`, `PowerUps`, `SaveStore`, `ZoneSchedule`, `TrackDirector`), `AnimationLoader`, `PoolSet`, la fachada de `GameManager`, `GameFlow` y los guardas de datos inválidos.

```bash
godot --headless --path . --import
godot --headless --path . res://tests/verify_project.tscn
godot --headless --path . res://tests/verify_backend.tscn
```

Las salidas esperadas son `74 passed, 0 failed` y `97 passed, 0 failed`, ambas con código de salida 0. El flujo de GitHub Actions `.github/workflows/tests.yml` descarga Godot 4.7.2, verifica su SHA-512, importa los recursos y ejecuta las dos suites. Las pruebas de guardas desconocidos generan avisos esperados con `push_warning`; en headless también pueden aparecer avisos de recursos de audio al salir mientras suenan, pero no cuentan como fallo.

## Exportar el APK de Android

1. Instala Godot 4.7.2 y sus plantillas de exportación de Android 4.7.2.
2. Configura la ruta del Android SDK y del JDK en Godot (`Editor > Editor Settings > Export > Android`).
3. Abre el proyecto y crea o configura una clave de liberación en `Proyecto > Exportar > Sinaloa Rush`. No guardes el keystore ni sus contraseñas dentro del repositorio.
4. Exporta con el preset `Sinaloa Rush`. El preset usa el paquete `com.rosados.sinaloarush`, versión `1.1.0`, arquitectura `arm64-v8a` y Android 7.0 o posterior.

También se puede exportar desde la terminal:

```bash
godot --headless --path . --export-release "Sinaloa Rush" ../SinaloaRush-v1.1.0.apk
```

El archivo de salida debe quedar fuera de Git; `.gitignore` excluye `*.apk`, `*.aab`, `*.idsig`, `*.exe`, `*.pck`, `/build/` y `/export/`.

## Exportar el ejecutable de Windows

1. Instala Godot 4.7.2 y sus plantillas de exportación de Windows 4.7.2.
2. El preset `Windows Desktop` usa arquitectura `x86_64`, incrusta el PCK en el ejecutable y excluye `tests/*`.
3. Exporta desde la terminal:

```bash
godot --headless --path . --export-release "Windows Desktop" ../SinaloaRush-v1.1.0.exe
```

El resultado es un único `.exe` para Windows de 64 bits. Se recomienda probarlo en Windows 10 u 11 antes de publicarlo; no se sube al repositorio, solo como archivo adjunto en GitHub Releases.

## Verificación de los archivos publicados

Antes de publicar una versión conviene revisar el paquete Android y el ejecutable de Windows:

```bash
aapt dump badging SinaloaRush-v1.1.0.apk
apksigner verify --verbose --print-certs SinaloaRush-v1.1.0.apk
unzip -l SinaloaRush-v1.1.0.apk | grep -E 'godot_mcp|tests/|\.idsig'
file SinaloaRush-v1.1.0.exe
sha256sum SinaloaRush-v1.1.0.exe SinaloaRush-v1.1.0.apk
```

Las dos primeras órdenes de `unzip` no deben devolver resultados. Los binarios se publican como archivos adjuntos en GitHub Releases, no dentro del repositorio.
