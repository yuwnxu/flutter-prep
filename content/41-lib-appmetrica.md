---
id: lib-appmetrica
stage: 3
hours: 1
title: appmetrica_plugin: аналитика событий
nav: Ключ, activate, reportEvent, события игры Image, отчёт для презентации
lead: В спринте 6 за Яндекс-метрику дают 1 балл за инициализацию и 1,2 балла за сценарий активности в игре Image. Как подключить AppMetrica, отправлять события и получить диаграмму для презентации.
---

## Что такое AppMetrica

AppMetrica — сервис Яндекса для аналитики мобильных приложений: сколько пользователей, сколько сессий, какие **события** произошли (например, «сделан ход в игре»). Данные отправляются с телефона в облако и видны в веб-кабинете.

::: example
Счётчик посетителей в музее: он не знает, кто вы, но фиксирует «вошёл человек», «посмотрел зал 3», «вышел через 40 минут». По этим отметкам строят отчёты. События AppMetrica работают так же: приложение отмечает действия, а кабинет строит графики.
:::

Для работы нужен **API-ключ** приложения: его создают в кабинете appmetrica.yandex.ru (или выдают организаторы).

```bash
flutter pub add appmetrica_plugin
```

## Инициализация

SDK включается один раз при запуске, до `runApp`.

```{.dart file="lib/main.dart"}
import 'package:appmetrica_plugin/appmetrica_plugin.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppMetrica.activate(const AppMetricaConfig(
    'ВАШ_API_KEY',
    logs: true,            // в консоли видно, что SDK работает (только для отладки)
  ));
  AppLog.info('main', 'Метрика', 'AppMetrica активирована');
  runApp(const App());
}
```

::: warn
Ключ — не секрет уровня пароля, но в репозиторий его лучше класть в отдельный файл конфигурации. Не путайте **API key** (для SDK) с ключами доступа к Logs API или Post API — для приложения нужен именно API key.
:::

## События

```dart
AppMetrica.reportEvent('image_game_started');

AppMetrica.reportEventWithMap('image_move', {
  'game_id': gameId,
  'move': moves,
});

AppMetrica.reportEventWithJson('image_submit', jsonEncode({'seconds': 54, 'moves': 31}));
```

Сделайте один класс-обёртку, чтобы названия событий были в одном месте (DRY) и чтобы контроллер игры не зависел от пакета напрямую:

```{.dart file="domain/analytics.dart + data/appmetrica_analytics.dart"}
/// Аналитика приложения: имена событий и параметры в одном месте.
abstract interface class Analytics {
  void imageMove(int gameId, int move);
  void imageSubmit(int gameId, int seconds, int moves);
}

class AppMetricaAnalytics implements Analytics {
  @override
  void imageMove(int gameId, int move) =>
      AppMetrica.reportEventWithMap('image_move', {'game_id': gameId, 'move': move});

  @override
  void imageSubmit(int gameId, int seconds, int moves) =>
      AppMetrica.reportEventWithMap('image_submit', {'game_id': gameId, 'seconds': seconds, 'moves': moves});
}
```

В тестах вместо `AppMetricaAnalytics` подставляется пустая реализация.

## Сценарий активности для игры Image

Что обычно просят: «каждое движение» и «отправка результата». Контроллер игры вызывает методы обёртки в двух местах: после каждой перестановки и при завершении.

```{.dart file="presentation/image_game/image_game_controller.dart (фрагмент)"}
void swap(int a, int b) {
  // ... логика перестановки
  moves++;
  _analytics.imageMove(gameId, moves);         // каждое движение
  if (isSolved) _finish();
}

Future<void> _finish() async {
  _analytics.imageSubmit(gameId, seconds, moves);  // отправка результата
  await _saveResult();
}
```

## Отправка сразу

SDK копит события и отправляет пачками. Чтобы данные быстрее появились в кабинете перед презентацией:

```dart
await AppMetrica.sendEventsBuffer();
```

::: warn
Данные в отчётах появляются **с задержкой** (от минут до часа). Прогоните сценарий игры **в начале** спринта 6, а не за 10 минут до доклада.
:::

## Отчёт и диаграмма для презентации

1. Кабинет AppMetrica → ваше приложение → **События**.
2. Найдите `image_move` и `image_submit`, при необходимости раскройте параметры.
3. Выберите период «Сегодня», сделайте скриншот диаграммы.
4. Вставьте в слайд «Аналитика»: что отслеживаем, зачем, что видно на графике.

Подробный план презентации — в [спринте 6](#sprint6).

## Если ничего не приходит

| Причина | Проверка |
|---|---|
| Нет интернета на устройстве | Открыть сайт в браузере эмулятора |
| Неверный ключ | В логах SDK (`logs: true`) будет ошибка |
| Не вызван `activate` до событий | Проверить порядок в `main` |
| Задержка обработки | Подождать, проверить раздел «Сессии» |

## Что нужно уметь

- [ ] Подключить пакет и активировать SDK с ключом.
- [ ] Отправить событие с параметрами.
- [ ] Спрятать аналитику за интерфейсом.
- [ ] Отправлять события на каждый ход и на результат игры Image.
- [ ] Найти события в кабинете и сделать скриншот для презентации.
