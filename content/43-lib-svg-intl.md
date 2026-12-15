---
id: lib-svg-intl
stage: 3
hours: 1
title: flutter_svg и intl: иконки и форматирование
nav: SvgPicture.asset, перекраска, DateFormat, NumberFormat, русская локаль
lead: Два небольших, но постоянно нужных пакета. SVG-иконки из Figma и форматирование дат, времени, денег и чисел по-русски.
---

## flutter_svg

::: idea
**SVG** — векторный формат: картинка хранится как набор линий и фигур, а не как пиксели. Поэтому иконка одинаково чёткая на любом экране и её легко перекрасить в нужный цвет. Иконки из Figma экспортируют именно в SVG.
:::

```bash
flutter pub add flutter_svg
```

Экспорт из Figma: выделите иконку → Export → **SVG**. Положите в `assets/icons/` и пропишите папку в `pubspec.yaml`.

```dart
import 'package:flutter_svg/flutter_svg.dart';

SvgPicture.asset('assets/icons/home.svg', width: 24, height: 24)

// перекрасить в цвет активной вкладки
SvgPicture.asset(
  'assets/icons/home.svg',
  width: 24, height: 24,
  colorFilter: ColorFilter.mode(active ? AppColors.accent : AppColors.description, BlendMode.srcIn),
)

// из пакета UIKit
SvgPicture.asset('assets/icons/home.svg', package: 'uikit')

// из сети
SvgPicture.network(url, placeholderBuilder: (_) => const SizedBox.square(dimension: 24))
```

::: warn
Параметр `color:` в новых версиях убран — используйте `colorFilter`.
:::

::: tip
Сделайте в UIKit свой виджет `AppIcon(AppIcons.home, color: ...)` с константами путей. Тогда путь к файлу пишется один раз, а в экранах — только имя иконки.
:::

Если SVG не отображается: в файле может быть `<style>`/CSS-классы или встроенный растр, которые пакет поддерживает плохо. Экспортируйте заново с опцией **Outline text** и без лишних эффектов или используйте PNG.

## intl: даты

::: idea
Сервер присылает дату в «машинном» виде, например `2026-12-10T18:30:00Z`. Пользователю нужно показать «10 декабря, 18:30». Пакет **intl** превращает дату и числа в привычный для человека текст по правилам нужного языка.
:::

```bash
flutter pub add intl
```

```dart
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru');        // названия месяцев и дней по-русски
  Intl.defaultLocale = 'ru';
  runApp(const App());
}
```

```dart
final d = DateTime(2026, 12, 10, 18, 30);
DateFormat('dd.MM.yyyy').format(d);         // 10.12.2026
DateFormat('dd-MM-yyyy').format(d);         // 10-12-2026 (формат шапок в задании)
DateFormat('HH:mm').format(d);              // 18:30
DateFormat('d MMMM, HH:mm').format(d);      // 10 декабря, 18:30
DateFormat('EEEE', 'ru').format(d);         // четверг
DateFormat.yMMMd('ru').format(d);           // 10 дек. 2026 г.
```

| Шаблон | Значение |
|---|---|
| `d` / `dd` | День 1 / 01 |
| `M` / `MM` / `MMM` / `MMMM` | 12 / 12 / дек. / декабря |
| `yyyy` | 2026 |
| `H` / `HH` | Час 0–23 |
| `mm` / `ss` | Минуты / секунды |
| `E` / `EEEE` | чт / четверг |

Разбор строки с сервера: `DateTime.parse('2026-12-10T18:30:00Z').toLocal()` (ISO 8601) или `DateFormat('dd.MM.yyyy').parse('10.12.2026')`.

## intl: числа и деньги

```dart
NumberFormat.decimalPattern('ru').format(1234567.5);                 // 1 234 567,5
NumberFormat.currency(locale: 'ru', symbol: '₽', decimalDigits: 0).format(1200); // 1 200 ₽
NumberFormat.compact(locale: 'ru').format(15300);                    // 15 тыс.
NumberFormat.percentPattern('ru').format(0.73);                      // 73 %
```

Пригодится для Earnings в статистике ([спринт 4](#sprint4)).

## Таймер в формате мм:сс без intl

```dart
String formatTimer(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return d.inHours > 0 ? '${d.inHours}:$m:$s' : '$m:$s';
}
```

## Где форматировать

::: tip
Форматирование — это **Presentation**.
:::

Почему: Entity хранит `DateTime` и `int`, а строку делает экран или контроллер. Тогда в Domain нет зависимости от `intl`, а формат можно поменять в одном месте.

## Что нужно уметь

- [ ] Показать SVG-иконку из приложения и из пакета и перекрасить её.
- [ ] Включить русскую локаль для дат.
- [ ] Форматировать даты по шаблону и разбирать дату с сервера.
- [ ] Форматировать деньги, большие числа и проценты.
- [ ] Показать таймер в формате мм:сс.
