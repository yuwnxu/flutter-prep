---
id: flutter-text-images
stage: 2
hours: 3
title: Flutter: текст, шрифты, картинки и иконки
nav: Text, TextStyle, RichText, свои шрифты, Image, SVG, иконки, ассеты
lead: Всё, что видно на экране кроме раскладки: тексты по макету, подключение шрифтов, картинки из ассетов и сети, SVG и иконки, а также ресурсы внутри пакета.
---

## Text и TextStyle

```dart
Text(
  'Добро пожаловать',
  textAlign: TextAlign.center,
  maxLines: 2,
  overflow: TextOverflow.ellipsis,           // «…» если не помещается
  style: const TextStyle(
    fontFamily: 'Roboto',
    fontSize: 24,
    fontWeight: FontWeight.w700,             // Bold
    height: 32 / 24,                         // межстрочный интервал из Figma: line-height / font-size
    letterSpacing: 0.2,
    color: Color(0xFF1A1A1A),
  ),
)
```

| Figma | Flutter |
|---|---|
| Font size 24 | `fontSize: 24` |
| Weight Regular / Medium / SemiBold / Bold | `FontWeight.w400 / w500 / w600 / w700` |
| Line height 32 | `height: 32 / 24` |
| Letter spacing 2% | `letterSpacing: 24 * 0.02` |
| Text align | `textAlign` |
| Uppercase | Строка `.toUpperCase()` |

::: tip
Не пишите `TextStyle` прямо в экранах. Один раз опишите стили в теме или в классе `AppTypography` в UIKit и используйте `Theme.of(context).textTheme.titleLarge`. Это и DRY, и баллы за «типографику в теме» в спринте 1. Подробно — в уроке [тема и дизайн-система](#flutter-theme).
:::

## Текст из нескольких стилей: Text.rich

«Нет аккаунта? **Зарегистрируйтесь**», где вторая часть — ссылка:

```dart
Text.rich(
  TextSpan(
    text: 'Нет аккаунта? ',
    style: theme.textTheme.bodyMedium,
    children: [
      TextSpan(
        text: 'Зарегистрируйтесь',
        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary),
        recognizer: TapGestureRecognizer()..onTap = () => Navigator.pushNamed(context, '/register'),
      ),
    ],
  ),
)
```

`TapGestureRecognizer` находится в `package:flutter/gestures.dart`. В `StatefulWidget` его создают в `initState` и уничтожают в `dispose` (`_recognizer.dispose()`).

## Свои шрифты

1. Положите файлы в `assets/fonts/`: `Inter-Regular.ttf`, `Inter-Medium.ttf`, `Inter-Bold.ttf`.
2. Опишите их в `pubspec.yaml`:

```yaml
flutter:
  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
          weight: 400
        - asset: assets/fonts/Inter-Medium.ttf
          weight: 500
        - asset: assets/fonts/Inter-Bold.ttf
          weight: 700
```

3. Подключите шрифт для всего приложения: `ThemeData(fontFamily: 'Inter')`.
4. Сделайте **полный перезапуск** (`q` и `flutter run`): hot reload шрифты не подхватывает.

Если шрифты лежат в **пакете** UIKit, в пакете путь пишется так же, а в коде указывается пакет:

```dart
const TextStyle(fontFamily: 'Inter', package: 'uikit')
```

Подробнее о ресурсах в пакете — в уроке [свои пакеты](#flutter-packages).

## Картинки: Image.asset, Image.network, Image.file

```yaml
flutter:
  assets:
    - assets/images/          # вся папка (без вложенных папок!)
    - assets/images/onboarding/
```

```dart
Image.asset('assets/images/logo.png', width: 120)
Image.network(user.avatarUrl, fit: BoxFit.cover)
Image.file(File(pickedPath))              // фото с камеры, import 'dart:io'
```

| `BoxFit` | Что делает | Когда |
|---|---|---|
| `cover` | Заполнить, обрезав лишнее | Аватары, обложки |
| `contain` | Показать целиком, могут быть поля | Логотипы |
| `fill` | Растянуть с искажением | Почти никогда |
| `fitWidth` | По ширине | Баннеры |

Скругление и круг:

```dart
ClipRRect(
  borderRadius: BorderRadius.circular(16),
  child: Image.asset('assets/images/game.png', width: 160, height: 100, fit: BoxFit.cover),
)
const CircleAvatar(radius: 24, backgroundImage: AssetImage('assets/images/avatar.png'))
```

Для картинки из сети всегда предусмотрите загрузку и ошибку:

```dart
Image.network(
  url,
  loadingBuilder: (c, child, progress) => progress == null ? child : const Center(child: CircularProgressIndicator()),
  errorBuilder: (c, e, s) => const Icon(Icons.broken_image),
)
```

В проекте сетевые картинки должны **кэшироваться**, поэтому вместо `Image.network` используется `CachedNetworkImage` — см. урок [cached_network_image](#lib-cached-image).

## Разные плотности экрана: 2.0x и 3.0x

Чтобы PNG-иконка была чёткой на любом экране, кладите версии в подпапки:

```
assets/images/logo.png        ← 1x
assets/images/2.0x/logo.png   ← 2x
assets/images/3.0x/logo.png   ← 3x
```

В коде пишется только `assets/images/logo.png`: Flutter сам выберет нужный файл. Проще всего экспортировать из Figma сразу **SVG** или PNG в 3x.

## SVG

Flutter «из коробки» SVG не показывает. Нужен пакет `flutter_svg` (урок [flutter_svg и intl](#lib-svg-intl)):

```dart
SvgPicture.asset(
  'assets/icons/home.svg',
  width: 24, height: 24,
  colorFilter: const ColorFilter.mode(Colors.green, BlendMode.srcIn), // перекрасить иконку
)
```

## Иконки

- Встроенные Material: `Icon(Icons.home, size: 24, color: ...)`, полный список на сайте Material Icons.
- Иконки из макета: SVG через `flutter_svg` или PNG через `Image.asset`.
- Кнопка-иконка: `IconButton(icon: const Icon(Icons.close), onPressed: ...)`. У неё есть минимальная область нажатия 48×48 — это нормально, так требует доступность.

## Иконка приложения и название

- Название: `android:label="Game App"` в `AndroidManifest.xml`.
- Иконка: картинки в `android/app/src/main/res/mipmap-*`. Быстрее всего через пакет `flutter_launcher_icons` (dev-зависимость): указать путь к PNG 1024×1024 и выполнить `dart run flutter_launcher_icons`.

Это пригодится в [спринте 6](#sprint6) для публикации.

## Типичные ошибки

| Симптом | Причина | Что сделать |
|---|---|---|
| `Unable to load asset: assets/images/x.png` | Нет в `pubspec.yaml`, опечатка, нет полного перезапуска | Проверить путь и отступы, `flutter pub get`, перезапуск |
| Картинка из пакета не грузится | Не указан `package: 'uikit'` | `Image.asset('assets/x.png', package: 'uikit')` |
| Шрифт не применился | Неверный `family` или `weight`, hot reload | Сверить имя, полный перезапуск |
| Вложенная папка не видна | `assets/images/` не включает подпапки | Перечислить каждую подпапку |
| Текст обрезается без «…» | Нет `maxLines` и `overflow` | Добавить оба параметра |

## Что нужно уметь

- [ ] Перенести текстовый стиль из Figma в `TextStyle`, включая `height`.
- [ ] Сделать текст с кликабельной частью через `Text.rich`.
- [ ] Подключить свой шрифт в приложении и в пакете.
- [ ] Показать картинку из ассетов, сети и файла и выбрать правильный `BoxFit`.
- [ ] Показать SVG-иконку и перекрасить её.
- [ ] Исправить ошибку `Unable to load asset`.
