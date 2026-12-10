---
id: flutter-theme
stage: 2
hours: 3
title: Flutter: тема и дизайн-система
nav: ThemeData, ColorScheme, TextTheme, ThemeExtension, стили кнопок и полей
lead: Как один раз описать цвета, шрифты и стили компонентов и потом использовать их везде. Это основа UIKit и баллов за «цвета» и «типографику» в спринте 1.
---

## Зачем тема

Тема — это **единое место**, где описаны цвета, текстовые стили и внешний вид стандартных компонентов. Если цвет кнопки нужно поменять, вы меняете его в одном месте, а не в 30 экранах.

В спринте 1 баллы дают отдельно за **цвета** (0,24) и **типографику** (0,32), и минус 0,02 за каждый отсутствующий цвет или стиль. Поэтому выпишите из Figma **все** цвета и **все** стили текста.

## Шаг 1. Палитра из Figma

```dart
/// Цвета дизайн-системы из макета (раздел Colors в Figma).
abstract final class AppColors {
  static const accent = Color(0xFF1A6FEE);
  static const accentInactive = Color(0xFFA0BDF7);
  static const black = Color(0xFF2E3A59);
  static const white = Color(0xFFFFFFFF);
  static const error = Color(0xFFFD3535);
  static const success = Color(0xFF00B412);
  static const inputBg = Color(0xFFF7F7FA);
  static const inputStroke = Color(0xFFEBEBEB);
  static const description = Color(0xFF8787A1);
}
```

Названия берите **как в Figma** — экспертам проще сверять, и вы не путаетесь.

## Шаг 2. Типографика

```dart
/// Текстовые стили из макета (раздел Typography в Figma).
abstract final class AppTextStyles {
  static const _f = 'Inter';
  static const title1 = TextStyle(fontFamily: _f, fontSize: 24, height: 28 / 24, fontWeight: FontWeight.w600);
  static const title2 = TextStyle(fontFamily: _f, fontSize: 20, height: 28 / 20, fontWeight: FontWeight.w600);
  static const headline = TextStyle(fontFamily: _f, fontSize: 17, height: 24 / 17, fontWeight: FontWeight.w600);
  static const text = TextStyle(fontFamily: _f, fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w400);
  static const caption = TextStyle(fontFamily: _f, fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w400);
}
```

## Шаг 3. ThemeData

```dart
ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.accent,
    primary: AppColors.accent,
    error: AppColors.error,
    surface: AppColors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: AppColors.white,
    textTheme: const TextTheme(
      headlineSmall: AppTextStyles.title1,
      titleLarge: AppTextStyles.title2,
      titleMedium: AppTextStyles.headline,
      bodyMedium: AppTextStyles.text,
      bodySmall: AppTextStyles.caption,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: AppTextStyles.headline,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputBg,
      border: _border(AppColors.inputStroke),
      enabledBorder: _border(AppColors.inputStroke),
      focusedBorder: _border(AppColors.accent),
      errorBorder: _border(AppColors.error),
      focusedErrorBorder: _border(AppColors.error),
    ),
  );
}

// Один метод вместо пяти одинаковых рамок (DRY)
OutlineInputBorder _border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: c),
    );
```

```dart
MaterialApp(theme: buildAppTheme(), home: const HomeScreen())
```

## Как читать тему в виджетах

```dart
final theme = Theme.of(context);
Text('Заголовок', style: theme.textTheme.titleLarge);
Container(color: theme.colorScheme.primary);
```

| Роль в `ColorScheme` | Для чего |
|---|---|
| `primary` / `onPrimary` | Основной цвет и текст на нём |
| `secondary` | Второстепенные акценты |
| `surface` / `onSurface` | Фон карточек и текст на нём |
| `error` / `onError` | Ошибки |
| `outline` | Рамки |

## ThemeExtension: свои цвета в теме

Если в макете цветов больше, чем ролей в `ColorScheme` (например, цвета игр Image и Circle), добавьте расширение:

```dart
@immutable
class GameColors extends ThemeExtension<GameColors> {
  const GameColors({required this.image, required this.circle});
  final Color image;
  final Color circle;

  @override
  GameColors copyWith({Color? image, Color? circle}) =>
      GameColors(image: image ?? this.image, circle: circle ?? this.circle);

  @override
  GameColors lerp(GameColors? other, double t) {
    if (other == null) return this;
    return GameColors(image: Color.lerp(image, other.image, t)!, circle: Color.lerp(circle, other.circle, t)!);
  }
}

// подключение
ThemeData(extensions: const [GameColors(image: Color(0xFFFD3535), circle: Color(0xFF1A6FEE))]);
// использование
final colors = Theme.of(context).extension<GameColors>()!;
```

Это аккуратнее, чем `AppColors.xxx` в экранах, но на чемпионате допустимы оба варианта. Главное — **не писать `Color(0xFF...)` в экранах**.

## Тема в пакете UIKit

Тема и цвета лежат **в пакете** `uikit`, приложение их только подключает:

```dart
// uikit/lib/uikit.dart — публичный «вход» в пакет
library uikit;
export 'src/theme/app_colors.dart';
export 'src/theme/app_text_styles.dart';
export 'src/theme/app_theme.dart';
export 'src/components/app_button.dart';
```

```dart
// приложение
import 'package:uikit/uikit.dart';
MaterialApp(theme: buildAppTheme());
```

## Состояния компонентов через WidgetStateProperty

У кнопки бывают состояния: обычное, нажато, неактивно. Цвет для каждого задаётся так:

```dart
FilledButton.styleFrom().copyWith(
  backgroundColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) return AppColors.accentInactive;
    if (states.contains(WidgetState.pressed)) return AppColors.accent.withValues(alpha: 0.8);
    return AppColors.accent;
  }),
)
```

`WidgetState` раньше назывался `MaterialState` — в старых примерах вы встретите старое имя.

## Что нужно уметь

- [ ] Выписать из Figma все цвета и стили в `AppColors` и `AppTextStyles`.
- [ ] Собрать `ThemeData` с `ColorScheme`, `TextTheme`, стилями кнопок и полей.
- [ ] Читать цвета и стили через `Theme.of(context)`.
- [ ] Добавить свои цвета через `ThemeExtension`.
- [ ] Экспортировать тему из пакета UIKit.
- [ ] Задать разные цвета для состояний через `WidgetStateProperty`.
