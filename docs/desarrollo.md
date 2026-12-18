# Desarrollo

Esta guía cubre cómo abrir Sinaloa Rush, ejecutar las pruebas y exportar el APK. Para jugar en un teléfono no hace falta nada de esto: descarga el APK desde GitHub Releases.

## Requisitos

- Godot 4.7.2 con las plantillas de exportación de Android 4.7.2.
- Para exportar a Android: Android SDK actualizado (platform-tools, build-tools y platform 36), JDK 17 y un keystore de liberación configurado en Godot.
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

Las pruebas cubren patrones de pista, tema de interfaz, estado de la partida, reinicio, protección de gestos tras `game over`, carga de audio y existencia de escenas y recursos.

```bash
godot --headless --path . --import
godot --headless --path . res://tests/verify_project.tscn
```

La salida esperada es `56 passed, 0 failed` y código de salida 0. El flujo de GitHub Actions `.github/workflows/tests.yml` descarga Godot 4.7.2, verifica su SHA-512 y ejecuta estos mismos pasos.

## Exportar el APK

1. Instala Godot 4.7.2 y sus plantillas de exportación de Android 4.7.2.
2. Configura la ruta del Android SDK y del JDK en Godot (`Editor > Editor Settings > Export > Android`).
3. Abre el proyecto y crea o configura una clave de liberación en `Proyecto > Exportar > Sinaloa Rush`. No guardes el keystore ni sus contraseñas dentro del repositorio.
4. Exporta con el preset `Sinaloa Rush`. El preset usa el paquete `com.rosados.sinaloarush`, versión `1.0.0`, arquitectura `arm64-v8a` y Android 7.0 o posterior.

También se puede exportar desde la terminal:

```bash
godot --headless --path . --export-release "Sinaloa Rush" ../SinaloaRush-v1.0.0.apk
```

El archivo de salida debe quedar fuera de Git; `.gitignore` excluye `*.apk`, `*.aab`, `*.idsig`, `/build/` y `/export/`.

## Herramientas de verificación del APK

Antes de publicar una versión, conviene revisar el paquete, la firma y el contenido:

```bash
aapt dump badging SinaloaRush-v1.0.0.apk
apksigner verify --verbose --print-certs SinaloaRush-v1.0.0.apk
unzip -l SinaloaRush-v1.0.0.apk | grep -E 'godot_mcp|tests/|\.idsig'
```

La última orden no debe devolver resultados. El APK se publica como archivo adjunto en GitHub Releases, no dentro del repositorio.
