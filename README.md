# Фонк Шахматы — Godot 4

Автономный 2D-проект под Android в альбомной ориентации. Godot 4, Compatibility renderer, GDScript. Без сервера, аккаунтов, рекламы и разрешения INTERNET.

## Запуск
Откройте папку проекта в Godot 4.3+ Standard и запустите F6/F5. Главная сцена: res://scenes/main.tscn.

## Реализованная основа
- Тёмно-индиговый интерфейс и лаймовые акценты.
- Титульный экран, лобби, локальная доска 8×8, выбор бота, инвентарь и мастерства.
- Шахматное ядро с легальными ходами, шахом, матом, патом, рокировкой, en passant и превращением.
- Локальный бот трёх уровней.
- Восемь процедурных аудиопресетов на GDScript, без внешних аудиофайлов.
- Сохранение в user://save.json.
- 2D arena/piece shaders.

## Структура
```
project.godot
scenes/main.tscn
scripts/main.gd
scripts/core/chess_core.gd
scripts/audio/phonk_manager.gd
shaders/arena_flow.gdshader
shaders/piece_aura.gdshader
native/audio/...
```

## Android Debug APK
Установить export templates Godot, Android SDK, JDK 17 и NDK. В Editor Settings → Export → Android указать пути. Создать Android preset, включить ARM64-v8a, Debug, оставить все permissions выключенными. Экспортировать APK.

## C++ GDExtension
C++ аудиомодуль — дополнительный этап; проект запускается без него благодаря GDScript-синтезатору. Сборка требует godot-cpp той же версии Godot, CMake и Android NDK. См. native/audio/CMakeLists.txt.
