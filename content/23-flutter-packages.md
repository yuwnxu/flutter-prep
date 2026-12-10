---
id: flutter-packages
stage: 2
hours: 3
title: Flutter: свои пакеты (библиотеки)
nav: Пакет UIKit и сетевой слой, lib/src, export, ассеты и шрифты в пакете, path и git
lead: Как сделать отдельную библиотеку, которую требует задание в спринтах 1 и 2: структура пакета, публичный API, ресурсы, подключение по пути и из Git по тегу.
---

## Зачем отдельный пакет

В задании: «UIKit — отдельная библиотека» и «сетевой слой — отдельная библиотека». Если библиотеки нет, **критерии не проверяются вообще**. Пакет — это отдельный проект со своим `pubspec.yaml`, который приложение подключает как зависимость.

Плюсы, о которых стоит сказать комиссии:

- компоненты и сеть можно переиспользовать в других приложениях;
- у библиотеки свои версии (теги), приложение подключает стабильную;
- код приложения не может случайно залезть во внутренности библиотеки.

## Создание

```bash
flutter create --template=package uikit          # есть виджеты → нужен Flutter
dart create --template=package network_layer     # чистый Dart, без Flutter
```

Обычно на чемпионате три репозитория (или три папки в одном): `uikit`, `network_layer`, `app`. Уточните у экспертов, как именно оформить.

## Структура пакета

```
uikit/
├── pubspec.yaml
├── lib/
│   ├── uikit.dart              ← публичный вход: только export
│   └── src/                    ← реализация (снаружи «приватная»)
│       ├── theme/app_colors.dart
│       ├── theme/app_text_styles.dart
│       ├── theme/app_theme.dart
│       └── components/
│           ├── app_button.dart
│           ├── app_input.dart
│           └── app_card.dart
├── assets/
│   ├── fonts/
│   └── icons/
├── example/                    ← StoryBook-приложение для показа компонентов
└── test/
```

```dart
// lib/uikit.dart
/// UIKit: дизайн-система приложения (цвета, шрифты, компоненты).
library;

export 'src/theme/app_colors.dart';
export 'src/theme/app_text_styles.dart';
export 'src/theme/app_theme.dart';
export 'src/components/app_button.dart';
export 'src/components/app_input.dart';
export 'src/components/app_card.dart';
```

Всё в `lib/src/` снаружи импортировать «не принято»: приложение пишет только `import 'package:uikit/uikit.dart';`. Если что-то нужно скрыть — просто не экспортируйте.

## Ассеты и шрифты в пакете

`pubspec.yaml` пакета:

```yaml
name: uikit
description: Дизайн-система приложения
version: 1.0.0
publish_to: none

environment:
  sdk: ^3.5.0
  flutter: ">=3.24.0"

dependencies:
  flutter:
    sdk: flutter

flutter:
  assets:
    - assets/icons/
  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
        - asset: assets/fonts/Inter-Bold.ttf
          weight: 700
```

В коде **внутри пакета** ресурсы указывают с именем пакета:

```dart
Image.asset('assets/icons/close.png', package: 'uikit');
SvgPicture.asset('assets/icons/home.svg', package: 'uikit');
const TextStyle(fontFamily: 'Inter', package: 'uikit');
```

::: warn
Без `package: 'uikit'` иконка видна в StoryBook (`example/`), но **не видна в приложении**, или наоборот. Проверяйте оба места.
:::

## StoryBook: приложение-витрина

StoryBook — это отдельное приложение, где показаны **все компоненты во всех состояниях**. Нет компонента в StoryBook — половина баллов за него. Обычно его делают в `uikit/example/`:

```yaml
# uikit/example/pubspec.yaml
dependencies:
  uikit:
    path: ../
```

Подробная организация StoryBook разобрана в [спринте 1](#sprint1).

## Подключение пакета к приложению

Пока разрабатываете на одном компьютере — **по пути**:

```yaml
dependencies:
  uikit:
    path: ../uikit
```

Для сдачи — **из Git по тегу** (так требуют эксперты):

```yaml
dependencies:
  uikit:
    git:
      url: https://gitflic.ru/project/user/uikit.git
      ref: v1.0.0            # тег, ветка или хэш коммита
  network_layer:
    git:
      url: https://gitflic.ru/project/user/network_layer.git
      ref: v1.0.0
      path: .                # если пакет лежит в подпапке репозитория — путь к ней
```

После изменения пакета: закоммитить, поставить новый тег `v1.0.1`, запушить тег, поменять `ref` в приложении, выполнить `flutter pub upgrade uikit` (или `flutter pub get`). Подробно — урок [Git](#git).

## Сетевой пакет: что в нём

```
network_layer/lib/
├── network_layer.dart          ← export
└── src/
    ├── api_config.dart         ← baseUrl, таймауты
    ├── api_client.dart         ← абстракция клиента
    ├── http_api_client.dart    ← реализация на http
    ├── exceptions.dart         ← NoInternetException, ServerException
    ├── models/                 ← DTO: UserDto, GameDto ...
    └── api/                    ← AuthApi, GamesApi, ProfileApi
```

Полная реализация — в уроках [http](#lib-http) и [спринт 2](#sprint2).

## Версии зависимостей в пакете

- В **пакете** пишите диапазоны (`http: ^1.2.0`), а `pubspec.lock` можно не коммитить.
- В **приложении** `pubspec.lock` коммитят — у экспертов соберутся те же версии.
- Если пакет и приложение требуют несовместимые версии одного пакета, `pub get` выдаст `version solving failed`. Решение — выровнять ограничения.

## Что нужно уметь

- [ ] Создать Flutter-пакет и Dart-пакет.
- [ ] Разложить код по `lib/src` и экспортировать публичное через один файл.
- [ ] Подключить шрифты и иконки внутри пакета с `package:`.
- [ ] Сделать StoryBook в `example/` с зависимостью по пути.
- [ ] Подключить пакет к приложению по пути и из Git по тегу.
- [ ] Выпустить новую версию пакета и обновить её в приложении.
