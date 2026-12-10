---
id: flutter-navigation
stage: 2
hours: 3
title: Flutter: навигация между экранами
nav: Navigator, именованные маршруты, аргументы, результат, PopScope, NavigatorObserver
lead: Как переходить между экранами, передавать данные туда и обратно, очищать стек после входа, перехватывать «назад» и запоминать последний открытый экран.
---

## Стек экранов

`Navigator` хранит экраны **стопкой** (стеком). Новый экран кладётся сверху (`push`), кнопка «назад» снимает верхний (`pop`).

```
[Splash] → replace → [Login] → pushAndRemoveUntil → [Landing] → push → [Game]
стек:      Login            Landing                  Landing, Game
```

| Метод | Что делает | Пример |
|---|---|---|
| `push` | Открыть поверх | Карточка игры → детали |
| `pop` | Закрыть верхний | Кнопка «назад», «Отмена» |
| `pushReplacement` | Заменить текущий | Splash → Login |
| `pushAndRemoveUntil(…, (r) => false)` | Открыть и очистить весь стек | Вход → главная (назад на вход нельзя) |
| `popUntil(ModalRoute.withName('/landing'))` | Вернуться до нужного | Success → Landing |
| `maybePop` | Закрыть, если есть куда | Своя кнопка «назад» |

## Простая навигация через MaterialPageRoute

```dart
Navigator.of(context).push(
  MaterialPageRoute(builder: (_) => GameDetailsScreen(gameId: game.id)),
);
Navigator.of(context).pop();
```

Данные передаются **через конструктор** экрана — это самый надёжный способ.

## Именованные маршруты

Все маршруты описаны в одном месте — удобно для «последнего экрана», ведь имя маршрута легко сохранить строкой.

```dart
abstract final class Routes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const landing = '/landing';
  static const schedule = '/schedule';
  static const game = '/game';
}

MaterialApp(
  initialRoute: Routes.splash,
  onGenerateRoute: (settings) {
    switch (settings.name) {
      case Routes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen(), settings: settings);
      case Routes.game:
        final id = settings.arguments as String;          // аргумент маршрута
        return MaterialPageRoute(builder: (_) => GameScreen(id: id), settings: settings);
      // ...
    }
    return MaterialPageRoute(builder: (_) => const NotFoundScreen());
  },
)

// переход
Navigator.pushNamed(context, Routes.game, arguments: game.id);
```

::: tip
Передавайте `settings: settings` в `MaterialPageRoute`. Без этого `NavigatorObserver` не узнает имя маршрута, и «последний экран» сохранить не получится.
:::

## Вернуть результат с экрана

`push` возвращает `Future`, который завершится значением из `pop`:

```dart
// экран выбора
Navigator.pop(context, selectedCategory);

// вызывающий экран
final category = await Navigator.push<String>(
  context,
  MaterialPageRoute(builder: (_) => const CategoryScreen()),
);
if (!mounted) return;            // экран мог закрыться, пока ждали
if (category != null) setState(() => _category = category);
```

## Перехват кнопки «назад»: PopScope

В игре «закрыл игру = проиграл»: при попытке выйти нужно спросить и засчитать поражение.

```dart
PopScope(
  canPop: false,                                  // сами решаем, выходить ли
  onPopInvokedWithResult: (didPop, result) async {
    if (didPop) return;
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Выйти из игры?'),
        content: const Text('Игра будет засчитана как поражение.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Остаться')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Выйти')),
        ],
      ),
    );
    if (leave == true && context.mounted) {
      await controller.surrender();               // отправить поражение
      if (context.mounted) Navigator.pop(context);
    }
  },
  child: const GameBoard(),
)
```

`PopScope` заменил устаревший `WillPopScope`. Что делать, если приложение просто **свернули или убили**, — в уроке [жизненный цикл приложения](#flutter-lifecycle).

## Последний открытый экран: NavigatorObserver

Задание: при следующем запуске открыть экран, на котором пользователь был.

```dart
class LastRouteObserver extends NavigatorObserver {
  LastRouteObserver(this._storage);
  final LastRouteStorage _storage;

  // Сохраняет имя экрана, который стал верхним
  void _save(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (name == null || name == Routes.splash) return;   // Splash не запоминаем
    _storage.save(name, route!.settings.arguments);
  }

  @override
  void didPush(Route route, Route? previousRoute) => _save(route);
  @override
  void didPop(Route route, Route? previousRoute) => _save(previousRoute);
  @override
  void didReplace({Route? newRoute, Route? oldRoute}) => _save(newRoute);
}

MaterialApp(navigatorObservers: [LastRouteObserver(storage)], ...)
```

Полный сценарий со Splash — в [спринте 3](#sprint3).

## Навигация без context: глобальный ключ

Иногда переход нужен из контроллера (например, токен истёк → на вход):

```dart
final navigatorKey = GlobalKey<NavigatorState>();
MaterialApp(navigatorKey: navigatorKey, ...);

navigatorKey.currentState?.pushNamedAndRemoveUntil(Routes.login, (_) => false);
```

С GetX то же делается через `Get.offAllNamed(Routes.login)` — урок [GetX](#lib-getx).

## Нижнее меню и вкладки

Нижнее меню обычно **не** меняет маршрут, а переключает вкладки внутри одного экрана:

```dart
class LandingScreen extends StatefulWidget { ... }

class _LandingScreenState extends State<LandingScreen> {
  int _tab = 0;
  static const _pages = [HomeTab(), StatsTab(), ProfileTab()];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: _tab, children: _pages),   // вкладки не теряют состояние
        bottomNavigationBar: AppBottomBar(current: _tab, onTap: (i) => setState(() => _tab = i)),
      );
}
```

Центральная кнопка меню, которая открывает Schedule Game, — это уже `push` нового маршрута.

## Типичные ошибки

| Ошибка | Причина | Исправление |
|---|---|---|
| После входа «назад» возвращает на экран входа | Использован `push` | `pushAndRemoveUntil` или `pushReplacement` |
| `Navigator operation requested with a context that does not include a Navigator` | `context` от `MaterialApp`, а не от экрана | Вызывать из экрана или через `navigatorKey` |
| `Use of BuildContext across async gaps` | Переход после `await` | Проверить `if (!mounted) return;` |
| Аргумент `null` | Не передали `arguments` | Проверять тип: `settings.arguments as String?` |
| Observer не видит имени | Нет `settings` у маршрута | Передать `settings: settings` |

## Что нужно уметь

- [ ] Объяснить стек экранов и выбрать между `push`, `pushReplacement`, `pushAndRemoveUntil`.
- [ ] Описать именованные маршруты и передать аргументы.
- [ ] Вернуть результат с экрана через `pop`.
- [ ] Перехватить «назад» через `PopScope` с диалогом.
- [ ] Сохранять последний экран через `NavigatorObserver`.
- [ ] Сделать нижнее меню на `IndexedStack`.
