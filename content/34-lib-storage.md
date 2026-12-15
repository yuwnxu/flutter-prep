---
id: lib-storage
stage: 3
hours: 2
title: shared_preferences и flutter_secure_storage: хранение
nav: Флаги онбординга, токен, последний экран, брошенная игра, обёртка-хранилище
lead: Как сохранить данные между запусками: «онбординг уже видел», токен сессии, последний экран, незавершённая игра. Обычное и зашифрованное хранилище, и как спрятать их за интерфейсом.
---

## Что где хранить

::: idea
Всё, что лежит в переменных, исчезает при закрытии приложения. Чтобы приложение «помнило» пользователя, данные записывают на устройство. Для маленьких настроек есть **shared_preferences** (простое хранилище «ключ — значение»), для секретов вроде токена — **flutter_secure_storage** (зашифрованное хранилище).
:::

::: example
shared_preferences похоже на стикеры на холодильнике: быстро записать «онбординг уже видел». flutter_secure_storage — сейф: туда кладут то, что нельзя показывать посторонним, например токен входа.
:::

| Данные | Хранилище | Почему |
|---|---|---|
| `seen_onboarding` (bool) | `shared_preferences` | Простой флаг |
| Последний экран и аргументы | `shared_preferences` | Строка/JSON |
| `active_game` (брошенная игра) | `shared_preferences` | Строка |
| Токен авторизации | `flutter_secure_storage` (или prefs, если разрешено) | Секрет: шифруется Keystore/Keychain |
| Пароль | **Нигде** | Храним только токен |
| Список игр для офлайна | Файл или БД (`sqflite`, `hive`) | Prefs не для больших данных |

## shared_preferences

```bash
flutter pub add shared_preferences
```

Классический API (работает во всех версиях):

```{.dart file="Пример записи и чтения"}
final prefs = await SharedPreferences.getInstance();
await prefs.setBool('seen_onboarding', true);
await prefs.setString('last_route', '/game');
await prefs.setInt('best_time', 42);
await prefs.setStringList('recent', ['a', 'b']);

final seen = prefs.getBool('seen_onboarding') ?? false;   // null, если ключа нет
await prefs.remove('last_route');
```

Новые API пакета (версии 2.3+): `SharedPreferencesAsync` — всегда читает с диска, и `SharedPreferencesWithCache` — с кэшем в памяти:

```dart
final prefs = SharedPreferencesAsync();
await prefs.setBool('seen_onboarding', true);
final seen = await prefs.getBool('seen_onboarding') ?? false;
```

::: tip
Для чемпионата подходит любой вариант. Главное — **не создавать** prefs в каждом виджете, а обращаться через свой класс (ниже).
:::

Типы: только `bool`, `int`, `double`, `String`, `List<String>`. Объект сохраняют как JSON-строку:

```dart
await prefs.setString('last_args', jsonEncode({'gameId': 15}));
final args = jsonDecode(prefs.getString('last_args') ?? '{}') as Map<String, dynamic>;
```

## flutter_secure_storage

```bash
flutter pub add flutter_secure_storage
```

```dart
const storage = FlutterSecureStorage();
await storage.write(key: 'token', value: token);
final token = await storage.read(key: 'token');   // String?
await storage.delete(key: 'token');
await storage.deleteAll();                          // выход из аккаунта
```

Методы `write`, `read`, `delete` асинхронные, поэтому перед каждым стоит `await`. На Android данные шифруются ключом из Keystore, на iOS лежат в Keychain. Если `minSdk` низкий, в README пакета есть требования к версии Android — при `minSdk = 34` проблем нет.

## Хранилище за интерфейсом (слои и тесты)

Экраны и контроллеры не должны знать, **какой** пакет хранит данные. В Domain описываем, что нужно приложению, а в Data — как это сделано. Так хранилище можно подменить в тестах и поменять пакет, не трогая экраны.

```{.dart file="domain + data: SessionStorage"}
// domain: что нужно приложению
abstract interface class SessionStorage {
  Future<String?> readToken();
  Future<void> saveToken(String token);
  Future<void> clear();
  Future<bool> isOnboardingSeen();
  Future<void> setOnboardingSeen();
}

// data: как это сделано
class SessionStorageImpl implements SessionStorage {
  SessionStorageImpl(this._prefs, this._secure);
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secure;

  static const _kToken = 'token';
  static const _kOnboarding = 'seen_onboarding';

  @override
  Future<String?> readToken() => _secure.read(key: _kToken);
  @override
  Future<void> saveToken(String token) => _secure.write(key: _kToken, value: token);
  @override
  Future<void> clear() async { await _secure.delete(key: _kToken); }
  @override
  Future<bool> isOnboardingSeen() async => _prefs.getBool(_kOnboarding) ?? false;
  @override
  Future<void> setOnboardingSeen() => _prefs.setBool(_kOnboarding, true);
}
```

::: warn
Ключи — **константы в одном месте** (DRY). Опечатка `seen_onbording` в одном из мест — классическая ошибка, которая «ломает» онбординг.
:::

## Сценарии из спринтов

| Сценарий | Когда писать | Когда читать |
|---|---|---|
| Онбординг только при первом запуске | Нажали «Пропустить» или прошли последний | Splash |
| Сессия | Успешный вход/регистрация | Splash: есть токен → не просить вход |
| Последний экран | `NavigatorObserver` при каждом переходе | Splash |
| Закрыл игру = проиграл | Вход в игру / завершение | Splash |
| Выход | — | Удалить токен и последний экран |

Код Splash с этими проверками — в [спринте 3](#sprint3). «Закрыл игру = проиграл»: при входе в игру сохраняем `active_game`, при нормальном завершении удаляем; если при запуске ключ найден, игра считается проигранной.

## Как проверить

- Удалить данные: удалите приложение с эмулятора или **Settings → Apps → Storage → Clear data**. После этого онбординг должен показаться снова.
- Убедитесь, что после выхода из аккаунта и перезапуска открывается вход, а не последний экран.

## Что нужно уметь

- [ ] Выбрать хранилище для каждого вида данных.
- [ ] Записать и прочитать значения в `shared_preferences`, включая JSON.
- [ ] Сохранить токен в `flutter_secure_storage`.
- [ ] Спрятать хранилище за интерфейсом с ключами-константами.
- [ ] Проверить онбординг, сессию и последний экран после очистки данных.
