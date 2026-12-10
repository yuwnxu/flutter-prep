---
id: lib-logger
stage: 3
hours: 1
title: logger: логи по уровням
nav: Logger, уровни d/i/w/e, принтеры, фильтр для release, обёртка AppLog
lead: Пакет для логов, которые требует модуль А во всех спринтах. Уровни, настройка вывода, отключение в release и единая обёртка для всего проекта.
---

## Зачем пакет, если есть print

- `print` не имеет **уровней**: нельзя отличить ошибку от отладочного сообщения.
- В задании явно названы уровни DEBUG, INFO, ERROR (и WARNING).
- `logger` раскрашивает вывод, показывает время, стек ошибки и умеет отключаться в release.

```bash
flutter pub add logger
```

## Уровни

| Метод | Уровень | Когда в задании |
|---|---|---|
| `log.t()` | trace | Очень подробная отладка (обычно не нужно) |
| `log.d()` | debug | Успешный ответ сервера, значения переменных |
| `log.i()` | info | Жизненный цикл экрана, действия пользователя, начало запроса |
| `log.w()` | warning | Необычная, но не ошибочная ситуация (нет кэша, пустой ответ) |
| `log.e()` | error | Любой `catch`, ошибка сети, ошибка разбора |
| `log.f()` | fatal | Приложение не может работать |

## Настройка

```dart
final log = Logger(
  printer: PrettyPrinter(
    methodCount: 0,          // без стека для обычных сообщений
    errorMethodCount: 5,     // 5 строк стека для ошибок
    lineLength: 80,
    colors: true,
    printEmojis: false,
    dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart, // время в каждой строке
  ),
  level: Level.debug,        // всё, что ниже debug, не выводится
);
```

| Принтер | Вид |
|---|---|
| `PrettyPrinter` | Рамки, цвета, стек — удобно читать |
| `SimplePrinter` | Одна строка `[I] сообщение` — удобно для формата задания |
| `LogfmtPrinter` | `level=info msg=...` |

## Ошибка со стеком

```dart
try {
  await repository.saveResult(result);
} catch (e, st) {
  log.e('[GameRepository]: Ошибка — Результат не отправлен', error: e, stackTrace: st);
  rethrow;    // или вернуть ошибку наверх в своём типе
}
```

Параметры `error:` и `stackTrace:` — именованные (в версиях 2.x). В старых примерах встречается `log.e('msg', e, st)` — это API версии 1.x.

## Release: не печатать отладку

По умолчанию `logger` использует `DevelopmentFilter`: в release-сборке **ничего не выводится**. Если логи нужны и в release (например, ERROR), задайте свой фильтр:

```dart
class ReleaseFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) =>
      kReleaseMode ? event.level.index >= Level.warning.index : true;   // import 'package:flutter/foundation.dart'
}

final log = Logger(filter: ReleaseFilter(), printer: SimplePrinter());
```

## Единая обёртка для проекта

Чтобы формат сообщения был одинаковый во всём коде (и чтобы не дублировать его — DRY), сделайте один класс. Он может лежать в пакете `uikit` или в `common` приложения; сетевой пакет обычно имеет свой `NetLog`, чтобы не зависеть от приложения.

```dart
/// Единая точка логирования.
/// Формат сообщения: [Тег]: Событие — Детали
abstract final class AppLog {
  static final Logger _log = Logger(printer: SimplePrinter(printTime: true));

  static String _f(String tag, String event, String details) => '[$tag]: $event — $details';

  static void debug(String tag, String event, String details) => _log.d(_f(tag, event, details));
  static void info(String tag, String event, String details) => _log.i(_f(tag, event, details));
  static void warning(String tag, String event, String details) => _log.w(_f(tag, event, details));
  static void error(String tag, String event, String details, [Object? e, StackTrace? st]) =>
      _log.e(_f(tag, event, details), error: e, stackTrace: st);
}
```

Обязательные точки логирования (жизненный цикл экранов, действия пользователя, сеть, `catch`) и формат сообщения разобраны в уроке [комментарии и логи](#docs-logging).

## Как показать логи эксперту

- Запустите `flutter run` и выполните сценарий: в консоли видны строки с уровнями.
- В Android Studio — вкладка **Logcat**, фильтр по `flutter`.
- Для release: `flutter run --release` + Logcat (только если фильтр пропускает).

## Что нужно уметь

- [ ] Выбрать уровень для каждого события задания.
- [ ] Настроить `Logger` с нужным принтером и уровнем.
- [ ] Залогировать ошибку со стеком в `catch`.
- [ ] Объяснить, почему в release по умолчанию логов нет.
- [ ] Написать обёртку `AppLog` с единым форматом.
