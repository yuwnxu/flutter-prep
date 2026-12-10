---
id: flutter-lifecycle
stage: 2
hours: 2
title: Flutter: жизненный цикл приложения и устройство
nav: AppLifecycleState, сворачивание и закрытие, разрешения, манифест, плагины
lead: Что происходит, когда приложение сворачивают, разворачивают и закрывают. Как засчитать поражение при закрытии игры, как работают плагины и разрешения Android и iOS.
---

## Жизненный цикл экрана и приложения: в чём разница

| | Экран (`State`) | Приложение |
|---|---|---|
| Что отслеживаем | Виджет создан или удалён | Приложение на экране, свёрнуто, закрывается |
| Как | `initState`, `dispose` | `WidgetsBindingObserver` или `AppLifecycleListener` |
| Пример в задании | Логировать INFO при открытии экрана | «Закрыл игру — проиграл», пауза таймера |

Жизненный цикл `State` подробно разобран в уроке [виджеты и состояние](#flutter-basics).

## Состояния приложения

| `AppLifecycleState` | Когда | Что делать |
|---|---|---|
| `resumed` | Приложение на экране, активно | Возобновить таймер, обновить данные |
| `inactive` | Временно неактивно: звонок, шторка, переключатель задач | Ничего тяжёлого |
| `hidden` | Не видно (переходное состояние) | — |
| `paused` | Свёрнуто, в фоне | Сохранить данные, остановить таймер |
| `detached` | Движок отсоединяется (закрытие) | Срабатывает не всегда! |

::: warn
Когда пользователь **смахивает приложение** из списка задач, Android может просто убить процесс, и никакой код не выполнится. Поэтому «закрыл игру = проиграл» нельзя делать только в `detached`.
:::

## AppLifecycleListener

```dart
class _GameScreenState extends State<GameScreen> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onPause: () {
        AppLog.info('GameScreen', 'Жизненный цикл', 'paused');
        controller.markLeft();          // сохранить «игра не завершена»
      },
      onResume: () => AppLog.info('GameScreen', 'Жизненный цикл', 'resumed'),
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }
}
```

Старый способ — `with WidgetsBindingObserver` и метод `didChangeAppLifecycleState(state)`; работает так же.

## Разбор: «закрыл игру = проиграл» надёжно

Идея: **флаг в постоянном хранилище**, который ставится при входе в игру и снимается при честном завершении.

1. Вход в игру → `prefs.setString('active_game', gameId)`.
2. Игра завершена (победа, поражение по времени, сдача) → `prefs.remove('active_game')`.
3. При следующем запуске (Splash) → если `active_game` есть, отправить на сервер поражение по этой игре и удалить флаг.
4. Дополнительно в `onPause` можно сразу отправить поражение, если правила это требуют — но шаг 3 всё равно нужен на случай убитого процесса.

```dart
// Splash: досчитать брошенную игру
final abandoned = prefs.getString('active_game');
if (abandoned != null) {
  AppLog.warning('Splash', 'Игра', 'Найдена брошенная игра $abandoned, засчитываем поражение');
  await gameRepository.saveResult(abandoned, GameResult.lose);
  await prefs.remove('active_game');
}
```

## Плагины: как Dart общается с телефоном

Пакеты вроде `image_picker`, `shared_preferences`, `flutter_local_notifications` состоят из Dart-кода и «родного» кода. Поэтому:

- после добавления плагина нужен **полный перезапуск** (иначе `MissingPluginException`);
- плагину часто нужны **права** в `AndroidManifest.xml` и описания в `ios/Runner/Info.plist`;
- если плагин вызывается до `runApp`, сначала `WidgetsFlutterBinding.ensureInitialized()`.

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();   // обязательно перед плагинами в main
  await initNotifications();
  runApp(const App());
}
```

## Разрешения Android и iOS

| Возможность | Android (`AndroidManifest.xml`) | iOS (`Info.plist`) |
|---|---|---|
| Интернет | `android.permission.INTERNET` | не нужно |
| Камера | `android.permission.CAMERA` (для `image_picker` обычно не обязательно) | `NSCameraUsageDescription` |
| Галерея | не нужно на Android 13+ (системный выбор фото) | `NSPhotoLibraryUsageDescription` |
| Уведомления | `android.permission.POST_NOTIFICATIONS` (Android 13+) | запрос в коде |
| Точные будильники | `SCHEDULE_EXACT_ALARM` или `USE_EXACT_ALARM` | — |

Разрешения бывают **в манифесте** (объявить) и **во время работы** (спросить у пользователя). Опасные (камера, уведомления) нужно спрашивать во время работы — для этого есть `permission_handler` (урок [уведомления и разрешения](#lib-notifications)).

::: tip
Пользователь может **отказать**. Приложение не должно падать: покажите объяснение и кнопку «Открыть настройки». За корректную обработку отказа в спринте 3 отдельно смотрят.
:::

## Версия Android и minSdk

Задание говорит «минимальная версия ОС Android 14». В `android/app/build.gradle(.kts)`:

```kotlin
defaultConfig {
    minSdk = 34      // Android 14
    targetSdk = 35
}
```

Уточните у экспертов, нужно ли именно поднимать `minSdk`, или достаточно, чтобы приложение работало на Android 14.

## Что нужно уметь

- [ ] Различать жизненный цикл экрана и приложения.
- [ ] Назвать состояния `AppLifecycleState` и что делать в каждом.
- [ ] Подписаться на сворачивание через `AppLifecycleListener` и отписаться.
- [ ] Реализовать «закрыл игру = проиграл» с флагом в хранилище.
- [ ] Добавить нужные права в манифест и `Info.plist`.
- [ ] Объяснить, зачем `WidgetsFlutterBinding.ensureInitialized()`.
