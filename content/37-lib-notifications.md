---
id: lib-notifications
stage: 3
hours: 3
title: Уведомления и разрешения
nav: flutter_local_notifications, timezone, zonedSchedule, permission_handler
lead: Локальное уведомление за час до игры (1 балл в спринте 4) и запрос разрешений. Настройка Android, часовые пояса, планирование, отмена и проверка.
---

## Какие пакеты и зачем

::: idea
**Локальное уведомление** создаёт само приложение, без сервера: «через час начнётся игра». Приложение заранее говорит системе телефона «покажи это сообщение в 17:00», и система покажет его, даже если приложение закрыто.
:::

::: example
Будильник: вы ставите его вечером и ложитесь спать. Утром звонит система, а не вы. Так же и здесь: приложение «заводит будильник» на время за час до игры.
:::

| Пакет | Роль |
|---|---|
| `flutter_local_notifications` | Показать и запланировать уведомление на устройстве (без сервера) |
| `timezone` | Время с часовым поясом для `zonedSchedule` |
| `flutter_timezone` | Узнать часовой пояс телефона (необязательно) |
| `permission_handler` | Запросить любое разрешение и узнать его статус |

```bash
flutter pub add flutter_local_notifications timezone permission_handler
```

::: warn
API `flutter_local_notifications` менялся. С **версии 20** все параметры `initialize`, `show`, `zonedSchedule`, `cancel` стали **именованными** (`id:`, `title:`, `body:`...). Код из старых статей с позиционными параметрами не скомпилируется. Ниже — современный вариант; сверяйте с example к согласованной версии.
:::

## Настройка Android

`android/app/src/main/AndroidManifest.xml` (внутри `<manifest>`):

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```

Внутри `<application>` — ресиверы из README пакета (`ScheduledNotificationReceiver`, `ScheduledNotificationBootReceiver`). Также README требует включить **desugaring** в `android/app/build.gradle(.kts)`: `isCoreLibraryDesugaringEnabled = true` и зависимость `coreLibraryDesugaring`. Скопируйте эти блоки из README заранее — на чемпионате без интернета их не вспомнить.

## Инициализация

Плагин нужно один раз настроить при запуске приложения: указать часовой пояс, иконку уведомления и попросить разрешение.

```{.dart file="data/services/notification_service.dart"}
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Сервис локальных уведомлений приложения.
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Moscow'));   // или из flutter_timezone

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (r) => AppLog.info('Notifications', 'Нажатие', 'payload=${r.payload}'),
    );

    // Android 13+: разрешение на показ уведомлений
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }
}
```

В `main`: `WidgetsFlutterBinding.ensureInitialized(); await notifications.init();`.

## Мгновенное уведомление (для проверки)

```dart
static const _details = NotificationDetails(
  android: AndroidNotificationDetails('games', 'Игры',
      channelDescription: 'Напоминания об играх', importance: Importance.high, priority: Priority.high),
  iOS: DarwinNotificationDetails(),
);

Future<void> showNow(String title, String body) =>
    _plugin.show(id: 0, title: title, body: body, notificationDetails: _details);
```

## Уведомление за час до игры

Вычисляем время «начало минус час». Если оно уже прошло, ничего не планируем. Номер уведомления делаем равным номеру игры: тогда его легко отменить.

```{.dart file="notification_service.dart (продолжение)"}
Future<void> scheduleReminder({required int gameId, required String title, required DateTime startAt}) async {
  final when = startAt.subtract(const Duration(hours: 1));
  if (when.isBefore(DateTime.now())) {
    AppLog.warning('Notifications', 'Планирование', 'Игра $gameId: до начала меньше часа');
    return;
  }
  await _plugin.zonedSchedule(
    id: gameId,                                   // id = id игры: легко отменить
    title: 'Скоро игра',
    body: 'Через час начнётся «$title»',
    scheduledDate: tz.TZDateTime.from(when, tz.local),
    notificationDetails: _details,
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle, // exact требует разрешения на будильники
    payload: '$gameId',
  );
  AppLog.info('Notifications', 'Планирование', 'Игра $gameId в $when');
}

Future<void> cancel(int gameId) => _plugin.cancel(id: gameId);
```

| `AndroidScheduleMode` | Точность | Что нужно |
|---|---|---|
| `inexactAllowWhileIdle` | ± несколько минут | Ничего дополнительно |
| `exactAllowWhileIdle` | Точно | `SCHEDULE_EXACT_ALARM` и разрешение пользователя на Android 14 |

Для «за час до игры» неточный режим обычно достаточен. Если эксперты требуют точности — используйте `exact` и запросите `requestExactAlarmsPermission()`.

## Где вызывать в проекте

- Schedule Game: при **Publish**, если включён переключатель «напомнить», — `scheduleReminder`.
- При загрузке списка своих игр (например, после переустановки) — запланировать заново для будущих.
- Игра отменена или закончилась — `cancel(gameId)`.

Вызов идёт из UseCase/контроллера через интерфейс `ReminderService`, а не прямо из виджета.

## permission_handler

```dart
import 'package:permission_handler/permission_handler.dart';

Future<bool> ensurePermission(Permission p) async {
  var status = await p.status;
  if (status.isGranted) return true;
  status = await p.request();                     // системный диалог
  if (status.isPermanentlyDenied) {
    // пользователь запретил навсегда — только через настройки
    await openAppSettings();
  }
  return status.isGranted;
}

await ensurePermission(Permission.notification);
await ensurePermission(Permission.camera);
```

| Статус | Значение |
|---|---|
| `granted` | Разрешено |
| `denied` | Отказано, можно спросить снова |
| `permanentlyDenied` | «Больше не спрашивать» — только настройки |
| `limited` | iOS: доступ к части фото |
| `restricted` | Запрещено политикой устройства |

## Как проверить

1. Временно поставьте `Duration(minutes: 1)` вместо часа и игру через 2 минуты.
2. Сверните приложение — уведомление должно прийти.
3. Проверьте, что при отказе в разрешении приложение не падает.
4. Верните `hours: 1` перед коммитом!

::: warn
Забытая тестовая минута вместо часа — частая потеря балла.
:::

## Что нужно уметь

- [ ] Настроить манифест, ресиверы и desugaring по README.
- [ ] Инициализировать плагин и часовые пояса.
- [ ] Запросить разрешение на уведомления на Android 13+.
- [ ] Запланировать уведомление за час и отменить его.
- [ ] Запросить любое разрешение через `permission_handler` и обработать «навсегда запрещено».
