---
id: sprint1
stage: 6
title: Спринт 1: UIKit и StoryBook
nav: UIKit как библиотека, все состояния, StoryBook
lead: По документу 1 ч 30 мин, на симуляции в колледже 6 часов с перерывами. Отдельная библиотека компонентов и приложение со всеми состояниями. Максимум 10,96 балла.
---

## Что нужно сделать

::: idea
**UIKit** — отдельная библиотека готовых компонентов интерфейса: кнопки, поля ввода, карточки, цвета и шрифты. Приложение потом собирается из этих деталей, как из конструктора. **StoryBook** — витрина, где каждый компонент показан во всех состояниях, чтобы эксперт мог всё проверить, не проходя по экранам.
:::

| Часть | Баллы | Что проверяют |
|---|---:|---|
| Цвета как на макете | 0,24 | −0,02 за каждый отсутствующий цвет |
| Типографика (тема) | 0,32 | −0,02 за каждый отсутствующий стиль |
| Поле ввода и все состояния | 1,20 | −0,15 за отсутствующий элемент; нет в StoryBook — половина |
| Select + BottomSheet | 0,90 + 0,30 | Тап по селекту открывает BottomSheet |
| Кнопка со всеми состояниями | 1,50 | −0,1 за каждый отсутствующий вариант |
| Pagination | 0,30 | Все состояния |
| Карточка со всеми состояниями | 1,50 | −0,3 за отсутствующий вариант |
| Bottom Bar | 0,80 | |
| Timer | 0,60 | |
| Checkbox | 0,80 | |
| Все компоненты адаптивны | 1,20 | −0,15 за каждый неадаптивный |
| Архитектура: DRY, отдельная библиотека | 0,50 + 0,50 | Половина, если нет комментариев и логов |
| Git: ветка, проект в ветке, merge | 0,30 | |

::: warn
Три общих правила в критериях: **нет библиотеки — ничего не проверяется**; **нет компонента в StoryBook — половина баллов**; **нет комментариев и логов — половина баллов**.
:::

## Уроки, которые нужны для спринта 1

| Задача спринта | Урок |
|---|---|
| Создать библиотеку UIKit, подключить по тегу | [Свои пакеты](#flutter-packages), [Git](#git) |
| Цвета и типографика в теме | [Адаптив, шрифты и Figma](#adaptive), раздел «Цвета и типографика» ниже |
| Шрифты и иконки внутри пакета | [Адаптив, шрифты и ресурсы](#adaptive), [flutter_svg](#lib-svg-intl) |
| Кнопка, поле, чекбокс, карточка со всеми состояниями | [Вёрстка и состояние](#flutter-basics), [Формы](#flutter-ui) |
| Select + BottomSheet | [Формы, диалоги и пикеры](#flutter-ui) |
| Pagination, Bottom Bar | [Вёрстка](#flutter-basics), [Навигация](#flutter-ui) |
| Timer | [Асинхронность](#dart-async), [Состояние и жизненный цикл](#flutter-basics) |
| Адаптивность компонентов | [Адаптив и Figma](#adaptive) |
| Комментарии и логи | [Комментарии и логи](#docs-logging), [logger](#lib-logger) |

## Симуляция в колледже: 6 часов в пять сессий

Расписание дня:

| Время | Что | Работа |
|---|---|---:|
| 8:30 | Приходите в колледж | |
| 9:00–10:10 | Сессия 1 | 70 мин |
| 10:10–10:20 | Перерыв | |
| 10:20–11:30 | Сессия 2 | 70 мин |
| 11:30–11:40 | Перерыв | |
| 11:40–12:50 | Сессия 3 | 70 мин |
| 12:50–13:30 | Большой перерыв (обед) | |
| 13:30–14:45 | Сессия 4 | 75 мин |
| 14:45–14:55 | Перерыв | |
| 14:55–16:10 | Сессия 5 | 75 мин |

Итого **360 минут чистой работы** (6 часов) и 70 минут перерывов.

::: warn
**Главное правило сессий.** В задании сказано: если работа разбита на сессии, для проверки берётся версия, сохранённая в Git **только во время соответствующей сессии**. Поэтому за 5 минут до конца **каждой** сессии делайте коммит и `git push`, и только потом уходите на перерыв. Код, написанный в сессию 2 и не отправленный до перерыва, может не засчитаться. Уточните у организаторов, как именно это применяется на вашей симуляции.
:::

### План по сессиям

| Сессия | Что делаем | Что должно быть в Git к её концу |
|---|---|---|
| **До старта (8:30–9:00)** | Проверить Flutter и эмуляторы разных размеров, открыть макет, открыть шпаргалки, записать вопросы на заметки | |
| **1** (70 мин) | Репозиторий и ветка `sprint-1`, `pubspec.yaml`, шрифты и ресурсы, **все цвета и текстовые стили** из макета, логгер `UiLog`, `uikit.dart`, каркас StoryBook, страницы «Цвета» и «Типографика», кнопка | Каркас пакета, тема, кнопка |
| **2** (70 мин) | Поле ввода со всеми состояниями, Checkbox, Select + BottomSheet, страницы StoryBook для них | + поле, чекбокс, select |
| **3** (70 мин) | Карточка, Bottom Bar, Pagination, Timer, страницы StoryBook | Все 10 компонентов |
| **4** (75 мин) | Сверка с макетом: **все состояния**, цвета, отступы; адаптивность на узком и широком эмуляторах; устранение дублирования (DRY) | Исправления верстки |
| **5** (75 мин) | Скрипт-проверка шапок и логов, README и CHANGELOG, тег `v1.0.0`, pull request и merge в `main`, чистая сборка из репозитория, карточки с хэшами | Всё, `main` и тег |

### Правила дня

- **Перерывы — это отдых.** Но 2–3 минуты перед концом перерыва запишите в заметки, с чего начнёте следующую сессию.
- **Обед (12:50–13:30)**: поешьте, это 40 минут, они нужны для двух последних сессий.
- **Не оставляйте «красивости» на конец.** Все компоненты и состояния должны быть к концу сессии 3, сессии 4–5 для проверки и исправлений.
- **Сверяйтесь с макетом по списку.** Выпишите состояния каждого компонента из Figma в заметки и ставьте галочки.
- **Проверка чистой сборки (сессия 5):** склонируйте свой репозиторий в новую папку и выполните `flutter pub get` и `flutter run`. Если не собирается, работа не оценивается.

## Порядок работы, если спринт идёт 1 ч 30 мин (по документу)

| Минуты | Действие |
|---|---|
| 0–5 | Создать репозиторий и ветку `sprint-1`, создать Flutter-пакет, переместить карточки в «В работе» (не более 2) |
| 5–20 | Цвета, типографика, шрифты, логгер, `uikit.dart` с экспортами |
| 20–55 | Поле, кнопка, чекбокс, карточка, bottom bar — самые дорогие |
| 55–70 | Select + BottomSheet, Pagination, Timer |
| 70–85 | StoryBook: все компоненты и все состояния |
| 85–90 | Тег `v1.0.0`, push, PR, merge, перенос карточек с коммитами |

## Создание библиотеки

```bash
flutter create --template=package uikit
cd uikit && git init
```

Структура с настоящей инкапсуляцией:

```{.text file="Структура пакета uikit"}
uikit/
  lib/
    uikit.dart                 # единственный публичный файл, только export
    src/
      theme/
        colors.dart
        typography.dart
      components/
        ui_button.dart
        ui_text_field.dart
        ui_select.dart
        ...
      core/
        logger.dart
        scale.dart
  assets/ icons...
  fonts/ Manrope-*.ttf
  pubspec.yaml
  CHANGELOG.md  README.md
```

```{.dart file="lib/uikit.dart"}
library;

export 'src/theme/colors.dart';
export 'src/theme/typography.dart';
export 'src/components/ui_button.dart';
export 'src/components/ui_text_field.dart';
export 'src/components/ui_select.dart';
export 'src/components/ui_checkbox.dart';
// ... всё, что должно быть доступно приложению
```

Приложение подключает `import 'package:uikit/uikit.dart';` и больше ничего. Это и есть **инкапсуляция**: «внутренняя реализация скрыта, наружу доступен только чётко определённый API».

## Шрифты и ресурсы внутри пакета

```{.yaml file="uikit/pubspec.yaml"}
flutter:
  assets:
    - assets/
  fonts:
    - family: Manrope
      fonts:
        - asset: fonts/Manrope-Regular.ttf
          weight: 400
        - asset: fonts/Manrope-SemiBold.ttf
          weight: 600
        - asset: fonts/Manrope-Bold.ttf
          weight: 700
        - asset: fonts/Manrope-ExtraBold.ttf
          weight: 800
```

В стиле указывайте пакет, тогда приложению не нужно дублировать шрифты в своём `pubspec.yaml`:

```dart
const TextStyle screenHeader = TextStyle(
  fontFamily: 'Manrope',
  package: 'uikit',
  fontWeight: FontWeight.w700,
  fontSize: 24,
  height: 32 / 24,
  letterSpacing: -0.48,
);
```

Иконки из пакета: `Image.asset('assets/eye.png', package: 'uikit')`.

## Цвета и типографика

Единый источник истины (DRY): цвета и стили определены один раз. Если в макете поменяется зелёный, правим одну строку, и он изменится во всех компонентах.

```{.dart file="lib/src/theme/colors.dart"}
import 'package:flutter/painting.dart';

abstract final class UiColors {
  static const primary = Color(0xFF00C853);
  static const onPrimary = Color(0xFFFFFFFF);
  static const error = Color(0xFFBA1A1A);
  static const border = Color(0xFFC3C6D7);
  static const surface = Color(0xFFFAF8FF);
  static const text = Color(0xFF191B23);
}
```

Проверьте: в StoryBook должна быть страница «Цвета» (квадраты с названиями **всех** цветов макета) и «Типографика» (каждый стиль с подписью размера и начертания).

## Кнопка: варианты и состояния

::: idea
**Состояние компонента** — его вид в разных ситуациях: обычная, нажатая, отключённая кнопка, кнопка с загрузкой. Эксперты проверяют каждое состояние из макета, и за каждое отсутствующее снимают баллы.
:::

Один класс, варианты через enum (O из SOLID и DRY). Как читать код:

- `kind` выбирает цвета: основная, второстепенная или «опасная» кнопка;
- `onPressed: null` означает «кнопка отключена» — так принято во Flutter;
- `isLoading` вместо текста показывает индикатор загрузки;
- `switch` по `kind` возвращает три цвета сразу: фон, текст, рамку.

```{.dart file="lib/src/components/ui_button.dart"}
// Универсальная кнопка библиотеки. Отвечает только за отображение и нажатие.
// Дата создания: 11-11-2026
// Автор создания: 7
enum UiButtonKind { primary, secondary, destructive }

class UiButton extends StatelessWidget {
  final String text;
  final UiButtonKind kind;
  final bool isLoading;
  final VoidCallback? onPressed; // null = кнопка отключена

  const UiButton({
    super.key,
    required this.text,
    this.kind = UiButtonKind.primary,
    this.isLoading = false,
    this.onPressed,
  });

  const UiButton.secondary({super.key, required this.text, this.isLoading = false, this.onPressed})
      : kind = UiButtonKind.secondary;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (kind) {
      UiButtonKind.primary => (UiColors.primary, UiColors.onPrimary, UiColors.primary),
      UiButtonKind.secondary => (UiColors.onPrimary, UiColors.primary, UiColors.primary),
      UiButtonKind.destructive => (UiColors.error, UiColors.onPrimary, UiColors.error),
    };
    return Opacity(
      opacity: _enabled ? 1 : 0.4, // состояние disabled
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: border, width: 2),
        ),
        child: InkWell( // состояние pressed: ripple-эффект
          borderRadius: BorderRadius.circular(8),
          onTap: _enabled
              ? () {
                  UiLog.info('UiButton', 'Нажатие', text);
                  onPressed!();
                }
              : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: double.infinity),
            child: Center(
              child: isLoading
                  ? SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: fg))
                  : Text(text, style: bodyMedium.copyWith(color: fg)),
            ),
          ),
        ),
      ),
    );
  }
}
```

Кнопка тянется на ширину родителя (`minWidth: double.infinity`), поэтому на разных экранах не «плавает». Нужна половина ширины — оберните в `Expanded` или `SizedBox`.

::: tip
В StoryBook кнопку показывают во всех вариантах сразу: основная, отключённая (`onPressed` не передан), второстепенная, «опасная», с загрузкой.
:::

## Поле ввода

Варианты: обычное, в фокусе, с ошибкой, отключённое, пароль (с глазом), поиск (с иконкой). Поле хранит своё состояние (фокус и «пароль скрыт»), поэтому это `StatefulWidget`.

```{.dart file="lib/src/components/ui_text_field.dart"}
class UiTextField extends StatefulWidget {
  final String label, hint;
  final String? errorText;
  final bool enabled;
  final UiTextFieldType type;           // normal | password | search
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  const UiTextField({super.key, required this.label, required this.hint,
    this.errorText, this.enabled = true, this.type = UiTextFieldType.normal,
    this.controller, this.onChanged});
  @override
  State<UiTextField> createState() => _UiTextFieldState();
}

class _UiTextFieldState extends State<UiTextField> {
  final _focus = FocusNode();
  bool _hidden = true;

  @override
  void initState() { super.initState(); _focus.addListener(() => setState(() {})); }
  @override
  void dispose() { _focus.dispose(); super.dispose(); }

  // Один метод создаёт рамку для любого состояния (DRY: вместо пяти копий)
  OutlineInputBorder _border(Color c) => OutlineInputBorder(
        borderSide: BorderSide(color: c, width: 1),
        borderRadius: BorderRadius.circular(8),
      );

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    final color = hasError ? UiColors.error : _focus.hasFocus ? UiColors.primary : UiColors.border;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: fieldLabel.copyWith(color: color)),
        const SizedBox(height: 4),
        TextField(
          focusNode: _focus,
          enabled: widget.enabled,
          controller: widget.controller,
          onChanged: widget.onChanged,
          obscureText: widget.type == UiTextFieldType.password && _hidden,
          decoration: InputDecoration(
            filled: true, fillColor: UiColors.surface,
            hintText: widget.hint,
            errorText: widget.errorText,
            enabledBorder: _border(color), focusedBorder: _border(color),
            disabledBorder: _border(UiColors.border),
            errorBorder: _border(UiColors.error), focusedErrorBorder: _border(UiColors.error),
            suffixIcon: widget.type == UiTextFieldType.password
                ? IconButton(
                    icon: Icon(_hidden ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _hidden = !_hidden))
                : null,
          ),
        ),
      ],
    );
  }
}
```

В StoryBook показывайте **настоящее** состояние фокуса (поле с `autofocus` или принудительный `FocusNode.requestFocus()`), а не раскрашенную имитацию.

## Select и BottomSheet

Select выглядит как поле ввода, но по нажатию открывает панель снизу со списком вариантов. Выбранный вариант возвращается через `Navigator.pop` и передаётся наружу в `onChanged`. Буква `T` позволяет использовать один компонент для любых значений: категорий, дат, игроков.

```{.dart file="lib/src/components/ui_select.dart"}
class UiSelect<T> extends StatelessWidget {
  final String label, hint;
  final T? value;
  final List<T> options;
  final String Function(T) titleOf;
  final ValueChanged<T> onChanged;
  const UiSelect({super.key, required this.label, required this.hint, required this.value,
    required this.options, required this.titleOf, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        final picked = await showModalBottomSheet<T>(
          context: context,
          builder: (_) => UiBottomSheet<T>(options: options, titleOf: titleOf, selected: value),
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.keyboard_arrow_down)),
        child: Text(value == null ? hint : titleOf(value as T)),
      ),
    );
  }
}
```

`UiBottomSheet` — отдельный публичный компонент (в таблице он отдельная строка 0,3 балла): заголовок, список вариантов, отметка выбранного.

## Pagination, Timer, Card, Bottom Bar

**Pagination** — точки приветственных экранов. Активная шире остальных, а `AnimatedContainer` плавно меняет ширину:

```{.dart file="lib/src/components/ui_pagination.dart"}
class UiPagination extends StatelessWidget {
  final int count, current;
  const UiPagination({super.key, required this.count, required this.current});
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(count, (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == current ? 24 : 8, height: 8,
              decoration: BoxDecoration(
                color: i == current ? UiColors.primary : UiColors.border,
                borderRadius: BorderRadius.circular(4)),
            )),
      );
}
```

**Timer** — компонент *отображает* время, а считает его тот, кто его использует (SRP). Принимает `Duration` и форматирует `мм:сс`:

```dart
String formatDuration(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$m:$s';
}
```

**Card** — состояния: обычная, выбранная, неактивная; контент передаётся параметрами (`title`, `subtitle`, `leading`, `trailing`, `onTap`).

**Bottom Bar** — список данных, а не три копии кода; центральная кнопка выделена (по ней открывается Schedule Game):

```dart
class UiBottomBarItem {
  final String label;
  final String iconAsset;
  const UiBottomBarItem(this.label, this.iconAsset);
}
// в виджете: items.asMap().entries.map((e) => _Tab(...)).toList()
```

**Checkbox** — состояния: выкл, вкл, отключён (с отметкой и без).

## StoryBook

Приложение подключает библиотеку из Git по тегу и содержит **одну страницу на компонент** (или один длинный экран с заголовками), где видны **все** состояния.

```{.yaml file="storybook/pubspec.yaml"}
dependencies:
  uikit:
    git:
      url: https://github.com/<логин>/uikit.git
      ref: v1.0.0
```

```{.dart file="storybook/lib/pages/buttons_page.dart"}
import 'package:uikit/uikit.dart';   // только один импорт

class ButtonsPage extends StatelessWidget {
  const ButtonsPage({super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(spacing: 16, children: [
          UiButton(text: 'Primary', onPressed: () {}),
          const UiButton(text: 'Primary disabled'),
          UiButton.secondary(text: 'Secondary', onPressed: () {}),
          UiButton(text: 'Destructive', kind: UiButtonKind.destructive, onPressed: () {}),
          UiButton(text: 'Loading', isLoading: true, onPressed: () {}),
        ]),
      );
}
```

## Разбор прошлой симуляции (6,39 из 10,51)

Ниже **вероятные** причины потерь, найденные в коде репозиториев симуляции. Точные баллы по пунктам указаны в протоколе экспертов.

| # | Что вижу в коде | Вероятный эффект | Что делать |
|---|---|---|---|
| 1 | `lib/uikit.dart` экспортирует только цвета, типографику и логи. Компоненты **не экспортируются**; StoryBook импортирует `package:uikit/components/custom_button.dart` напрямую | Нарушена инкапсуляция («наружу — чётко определённый API») | Папка `src/`, все публичные классы в `uikit.dart`, в приложении один импорт |
| 2 | Иконки подключены как `Image.asset('assets/eye.png')` без `package: 'uikit'`. В `storybook/assets` лежит только `ava.jpg` | Иконки не найдутся (ошибка ассета), компоненты ломаются | Всегда `package: 'uikit'` |
| 3 | В `pubspec.yaml` вес `800` указывает на `Manrope-ExtraLight.ttf` (файл `ExtraBold` лежит рядом, но не подключён) | Неверное начертание, минус за типографику | Исправить на `ExtraBold` |
| 4 | Даты в шапках `15.10.2026` | Формат по заданию `ДД-ММ-ГГГГ` | `15-10-2026` |
| 5 | Размеры вида `width: 350.fw`, `SizedBox(height: 109.fh)` в самих компонентах и в StoryBook | Критерий «Все компоненты адаптивны» (1,2 балла) | Ширина от родителя; числа Figma — для отступов и радиусов |
| 6 | Кнопка получает `fillColor`, `borderColor`, `textColor` снаружи; в StoryBook цвета перечислены вручную в каждой кнопке | DRY / OCP, «кнопка со всеми состояниями» не инкапсулирована | Enum вариантов (`primary / secondary / destructive`) |
| 7 | В `CustomTextField` пять одинаковых `OutlineInputBorder`; в `CustomBottomBar` три копии пункта | DRY (0,5 балла) | Метод `_border(color)`, список пунктов |
| 8 | Состояние поля («focused», «error») передаётся параметром, а не берётся из фокуса | «Все состояния» могут считаться имитацией | `FocusNode` и `errorText` |
| 9 | Нет Select/BottomSheet, Pagination, карточки, Timer; в зависимостях есть `modal_bottom_sheet`, но не используется | В реальном КЗ это около 4 баллов (0,9+0,3+0,3+1,5+0,6) | Тренировать эти компоненты |
| 10 | Один коммит в каждом репозитории, одна ветка `main`; тегов нет | Критерии Г (ветка спринта, merge) и «независимое версионирование» | Ветка `sprint-1`, PR, тег `v1.0.0` |
| 11 | `README.md` и `CHANGELOG.md` — шаблонные `TODO` | Мелкие потери по документации | Пара строк о компонентах и версии |
| 12 | Лог в каждом `initState` и `dispose` для кнопки: в UIKit это допустимо, но `Logging()` создаётся заново каждый раз; ошибка `error()` не используется нигде | Минор | Один синглтон, лог ERROR в `catch` |

::: tip
Если в вашей симуляции был другой набор компонентов (HR Design System: appbar, avatar, textarea, progress bar), это нормально. Важно, что в реальном КЗ набор другой: Select, BottomSheet, Pagination, Card, Timer, Bottom Bar, Checkbox, Input, Button.
:::

## Чек-лист перед сдачей спринта 1

- [ ] Репозиторий `uikit` отдельный, ветка `sprint-1`, смёржена в `main`, тег `v1.0.0`.
- [ ] `lib/uikit.dart` экспортирует все компоненты, `src/` приватен.
- [ ] Ресурсы с `package: 'uikit'`, шрифты подключены правильными файлами.
- [ ] Цвета и типографика: **все** из макета, с именами.
- [ ] В StoryBook: каждый компонент во всех состояниях.
- [ ] На узком (360 dp) и широком (430 dp) экране нет переполнений.
- [ ] Шапка у каждого класса, описания публичных методов, логи с форматом `[Тег]: Событие — Детали`.
- [ ] Карточки перенесены в «Готово к тестированию» с хэшами коммитов.

## Максимальный балл: критерий за критерием

Это таблица «что смотрит эксперт → что вам сделать → как проверить себя». Идите по ней сверху вниз.

| Критерий (макс.) | Что сделать точно | Проверка перед сдачей |
|---|---|---|
| Библиотека UIKit в отдельном проекте (0,5) | Отдельный репозиторий, `pubspec.yaml` с именем `uikit` | Репозиторий открывается сам по себе, не внутри приложения |
| DRY (0,5) | Цвета, стили, рамки, пункты меню — в одном месте | Нет двух одинаковых кусков кода |
| Цвета (0,24) | Все цвета макета как константы с именами, **ни одного пропущенного** (−0,02 за каждый) | Сравнить палитру Figma с `colors.dart` по списку |
| Типографика (0,32) | Все текстовые стили макета (размер, начертание, высота строки, межбуквенный интервал) | Каждый стиль есть в StoryBook с подписью |
| Поле ввода (1,2) | Состояния: default, focused, filled, error, disabled; типы: обычное, пароль, поиск; всё как в макете | −0,15 за каждый отсутствующий элемент; нет в StoryBook — половина |
| Select (0,9) + BottomSheet (0,3) | Тап по полю открывает панель снизу с вариантами, выбранное значение отображается | Работает кликом в StoryBook |
| Кнопка (1,5) | Все варианты и состояния макета (primary, secondary, destructive; default, pressed, disabled, loading) | −0,1 за каждый отсутствующий |
| Pagination (0,3) | Точки с активной, все состояния | Видно в StoryBook |
| Карточка (1,5) | Все варианты и состояния макета | −0,3 за каждый отсутствующий |
| Bottom Bar (0,8) | Все пункты, активный пункт, центральная кнопка | Видно в StoryBook |
| Timer (0,6) | Отображение времени по макету, формат `мм:сс` | Показан в разных значениях |
| Checkbox (0,8) | Выкл, вкл, отключён (с отметкой и без) | Нажимается |
| Все компоненты адаптивны (1,2) | Ширина от родителя, нет жёстких размеров экрана | Открыть StoryBook на узком и широком эмуляторе |
| Комментарии и логи | Шапка у каждого класса, описания методов, логи `[Тег]: Событие — Детали` | Скрипт из раздела «Комментарии и логи» |
| Git (0,3) | Ветка `sprint-1`, проект сохранён, PR смёржен | Ветка и PR видны в репозитории |

::: warn
**Три «множителя» ×0,5:** нет компонента в StoryBook, нет комментариев и логов, нет библиотеки. Проверьте их в первую очередь.
:::

## Подробно: как организовать StoryBook

Эксперт открывает StoryBook на телефоне и должен быстро найти каждый компонент.

1. **Главная страница** — список разделов: «Цвета», «Типографика», «Кнопки», «Поля», «Select», «Checkbox», «Pagination», «Карточки», «Bottom Bar», «Timer».
2. **Страница раздела** — заголовок и все состояния друг под другом, у каждого подпись («Primary / Disabled»).
3. Интерактивность: Select открывает BottomSheet, Checkbox переключается, Timer запускается, Pagination листается кнопками.
4. Один импорт `package:uikit/uikit.dart`.

```dart
class StoryBookHome extends StatelessWidget {
  const StoryBookHome({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = <(String, Widget)>[
      ('Цвета', const ColorsPage()),
      ('Типографика', const TypographyPage()),
      ('Кнопки', const ButtonsPage()),
      ('Поля ввода', const InputsPage()),
      ('Select', const SelectPage()),
      ('Checkbox', const CheckboxPage()),
      ('Pagination', const PaginationPage()),
      ('Карточки', const CardsPage()),
      ('Bottom Bar', const BottomBarPage()),
      ('Timer', const TimerPage()),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('StoryBook')),
      body: ListView(
        children: [
          for (final (title, page) in sections)
            ListTile(
              title: Text(title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
            ),
        ],
      ),
    );
  }
}
```

Для обёртки раздела сделайте один общий виджет `StorySection(title, children)`, чтобы не дублировать оформление (DRY).

## Подробно: Timer как компонент

В задании Timer — компонент интерфейса: плашка с временем. Продумайте: что он **отображает**, а что **считает**.

```{.dart file="lib/src/components/ui_timer.dart"}
// Отображение таймера (без собственной логики отсчёта: SRP)
class UiTimer extends StatelessWidget {
  final Duration time;
  const UiTimer({super.key, required this.time});

  @override
  Widget build(BuildContext context) {
    final m = time.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = time.inSeconds.remainder(60).toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: UiColors.surface, borderRadius: BorderRadius.circular(8)),
      child: Text('$m:$s', style: subheader.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
    );
  }
}
```

В StoryBook покажите его с живым отсчётом (`Timer.periodic` в `StatefulWidget` страницы) и с разными значениями (00:00, 01:30, 59:59).

## Подробно: как не потерять баллы на мелочах

- **Названия** цветов и стилей совпадают с макетом: `primary`, `secondary`, `screenHeader`.
- **Состояние disabled** должно быть видно визуально (прозрачность) и не реагировать на нажатие.
- **Нажатие** в StoryBook логируется (`UiLog.info`): так эксперт увидит логи в консоли.
- **Пакеты**: в `pubspec.yaml` UIKit только то, что реально нужно.
- **README** библиотеки: 5–7 строк про компоненты и пример подключения.
- **CHANGELOG**: `## 1.0.0` и список компонентов.
- **Тег** `v1.0.0` после merge.

## Разбор по задачам: как делать каждую карточку

Ниже каждая задача спринта 1 разобрана одинаково: **что требуется**, **как сделать быстрее всего**, **как проверяют**, **где теряют баллы**. Идите сверху вниз: порядок выбран по соотношению «баллы / время».

### Задача 1. Библиотека и Git (условие проверки всего спринта)

- **Требуется:** отдельный пакет `uikit`, ветка `sprint-1`, merge в `main`, тег версии.
- **Как:** `flutter create --template=package uikit`, сразу `git init`, первый коммит, ветка `sprint-1`. Внутри — `lib/uikit.dart` с `export` и папка `lib/src/`. В `example/` — StoryBook с зависимостью `path: ../`.
- **Проверяют:** есть ли репозиторий библиотеки, подключается ли она в приложение.
- **Теряют:** делают компоненты прямо в приложении — тогда **весь спринт не проверяется**.

### Задача 2. Цвета (0,24) и типографика (0,32)

- **Требуется:** все цвета и все стили текста из раздела дизайн-системы Figma.
- **Как:** выпишите цвета в `UiColors` с именами как в Figma, стили — в `typography.dart`, соберите `ThemeData`. Покажите в StoryBook страницы «Цвета» (квадраты с подписями) и «Типографика» (строка на каждый стиль).
- **Проверяют:** сверяют количество цветов и стилей с макетом. −0,02 за каждый отсутствующий.
- **Теряют:** пропускают «служебные» цвета (обводка поля, фон неактивной кнопки), путают `height`.

### Задача 3. Кнопка со всеми состояниями (1,5)

- **Требуется:** все варианты из макета: основная, вторичная, неактивная, маленькая, с иконкой и т.д.
- **Как:** **один** класс `UiButton` с параметрами `variant`, `size`, `enabled`, `onPressed`. Неактивность — это `onPressed: null`. Цвета состояний через `WidgetStateProperty`.
- **Проверяют:** каждый вариант в StoryBook. −0,1 за отсутствующий.
- **Теряют:** делают 5 разных классов кнопок (минус DRY), забывают состояние «нажата».

### Задача 4. Поле ввода и все состояния (1,2)

- **Требуется:** обычное, в фокусе, с ошибкой и текстом ошибки, неактивное, с подсказкой, пароль с глазом.
- **Как:** `UiTextField` на `TextField` с `InputDecoration` из темы; рамки через один метод `_border(Color)`; режим пароля — внутренний `setState` для `obscureText`.
- **Проверяют:** каждое состояние в StoryBook, ошибку показывают текстом под полем.
- **Теряют:** нет компонента в StoryBook — половина баллов.

### Задача 5. Select + BottomSheet (0,9 + 0,3)

- **Требуется:** поле-«селект», по тапу открывается BottomSheet со списком, выбранное значение появляется в поле.
- **Как:** `UiSelect<T>` с `items`, `value`, `onChanged`; внутри `showModalBottomSheet<T>` и `Navigator.pop(context, item)`.
- **Проверяют:** тап открывает шторку, выбор меняет значение.
- **Теряют:** шторка открывается, но значение не возвращается в поле.

### Задача 6. Карточка со всеми состояниями (1,5)

- **Требуется:** все варианты карточки игры/игрока из макета.
- **Как:** один `UiCard` с параметрами; картинку передавайте как `Widget` или `ImageProvider`, чтобы UIKit не зависел от сети.
- **Проверяют:** все варианты. −0,3 за отсутствующий — самый дорогой «минус» в спринте.
- **Теряют:** длинный текст переполняет карточку — нет `maxLines` и `Expanded`.

### Задача 7. Checkbox (0,8), Pagination (0,3), Bottom Bar (0,8), Timer (0,6)

- **Checkbox:** свой виджет по макету (`GestureDetector` + `AnimatedContainer`), состояния вкл/выкл/неактивен.
- **Pagination:** точки по количеству страниц, активная другого цвета или длиннее; параметры `count`, `current`.
- **Bottom Bar:** иконки + подписи, активная вкладка выделена, центральная кнопка если есть в макете; параметры `current`, `onTap`.
- **Timer:** компонент только показывает мм:сс. Отсчёт ведёт тот, кто его использует (страница StoryBook, экран игры) через `Timer.periodic` в `State` с отменой в `dispose`.
- **Теряют:** забывают отменить `Timer.periodic` в `dispose` (утечка и ошибка `setState() called after dispose`).

### Задача 8. Адаптивность всех компонентов (1,2)

- **Требуется:** компоненты тянутся по ширине и не ломаются на маленьком экране.
- **Как:** ширина — от родителя (`double.infinity`/`Expanded`), а не числом; проверить StoryBook на трёх эмуляторах.
- **Проверяют:** −0,15 за каждый неадаптивный компонент.

### Задача 9. Архитектура: DRY и отдельная библиотека (0,5 + 0,5)

- **Как:** общие стили — в теме, общие рамки и отступы — константы; ни одного `Color(0xFF...)` вне `UiColors`.
- **Проверяют:** дубли кода, наличие комментариев и логов (иначе — половина).

### Финальная проверка за 10 минут до конца

1. `flutter analyze` в пакете — без ошибок.
2. StoryBook запускается, все компоненты на месте.
3. У каждого файла шапка, у каждого публичного метода — комментарий.
4. Коммит, push, merge `sprint-1` → `main`, тег `v1.0.0`, push тега.
5. Карточки в трекере перенесены в «Готово к тестированию» с хэшем коммита.

## Вопросы для самопроверки по спринту 1

1. Что будет, если UIKit сделан внутри приложения? — *Критерии верстки не проверяются вообще.*
2. Как сделать кнопку неактивной? — *Передать `onPressed: null`; цвет неактивного состояния задать в стиле.*
3. Почему иконка видна в StoryBook, но не в приложении? — *Нет `package: 'uikit'` в `Image.asset`/`SvgPicture.asset`.*
4. Сколько теряется за отсутствие компонента в StoryBook? — *Половина баллов этого компонента.*
5. Где хранить цвета? — *В `UiColors` пакета, в экранах только через тему или эти константы.*
6. Как поставить тег версии? — *`git tag v1.0.0` и `git push origin v1.0.0`.*

## Репетиция спринта 1

Выполните за 90 минут с секундомером во вкладке «Симуляция». Для каждого компонента заведите заметку, если что-то не получилось, и в конце оцените результат по таблице выше.
