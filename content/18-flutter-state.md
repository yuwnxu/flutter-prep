---
id: flutter-state
stage: 2
hours: 4
title: Flutter: управление состоянием
nav: setState, контроллеры, ChangeNotifier, InheritedWidget, Provider, GetX, BLoC
lead: Где хранить данные экрана, как сообщать интерфейсу об изменениях и как выбрать подход. От setState до контроллера, который живёт отдельно от виджета.
---

## Что такое состояние

**Состояние** — это данные, от которых зависит, что нарисовано на экране сейчас: текст в поле, идёт ли загрузка, список игр, ошибка, время на таймере.

Формула Flutter: **UI = f(состояние)**. Вы не «меняете кнопку», вы меняете данные и просите перерисовать экран.

| Вид состояния | Пример | Где хранить |
|---|---|---|
| Локальное (эфемерное) | Показан ли пароль, выбранная вкладка | `State` виджета, `setState` |
| Экрана | Загрузка списка, ошибка, данные | Контроллер экрана |
| Приложения | Текущий пользователь, токен | Сервис/репозиторий + DI |
| Постоянное | Видел ли онбординг, последний экран | `shared_preferences` (урок [хранение](#lib-storage)) |

## setState: локальное состояние

```dart
class PasswordField extends StatefulWidget {
  const PasswordField({super.key, required this.controller});
  final TextEditingController controller;
  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;     // локальное состояние: скрыт ли пароль

  @override
  Widget build(BuildContext context) => TextField(
        controller: widget.controller,
        obscureText: _obscure,
        decoration: InputDecoration(
          suffixIcon: IconButton(
            icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
      );
}
```

Правила `setState`:

- внутри только **изменение полей**, без запросов и `await`;
- не вызывайте после `dispose` — проверяйте `if (!mounted) return;` после `await`;
- перерисовывается **весь** `build` этого виджета, поэтому большой экран лучше разбить на мелкие виджеты.

## Почему setState мало для экрана с сетью

Если загрузку списка игр написать прямо в `State` экрана, то в одном классе смешаются запрос, обработка ошибок, логи и верстка. Это нарушает разделение слоёв, и эксперты снимают баллы за архитектуру. Поэтому логику выносят в **контроллер** (ViewModel), а виджет только рисует.

## ChangeNotifier и ListenableBuilder: без пакетов

```dart
/// Контроллер экрана списка игр: загружает игры и хранит состояние.
class GamesController extends ChangeNotifier {
  GamesController(this._getGames);
  final GetGamesUseCase _getGames;

  bool isLoading = false;
  String? error;
  List<Game> games = [];

  Future<void> load() async {
    isLoading = true; error = null;
    notifyListeners();                 // сообщить подписчикам: перерисуйтесь
    try {
      games = await _getGames();
    } catch (e) {
      error = 'Не удалось загрузить игры';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
```

```dart
ListenableBuilder(
  listenable: controller,
  builder: (context, _) {
    if (controller.isLoading) return const Center(child: CircularProgressIndicator());
    if (controller.error != null) return ErrorView(text: controller.error!, onRetry: controller.load);
    return GamesList(games: controller.games);
  },
)
```

Для одного значения есть `ValueNotifier<int>` + `ValueListenableBuilder` — удобно для таймера.

## InheritedWidget: как данные «спускаются» по дереву

`Theme.of(context)`, `MediaQuery.of(context)`, `Navigator.of(context)` работают через `InheritedWidget`: виджет выше по дереву хранит данные, а любой потомок получает их через `context`. Пакеты `provider` и `GetX` (по-своему) решают ту же задачу — дать доступ к объекту без передачи через десять конструкторов.

## Provider

```dart
ChangeNotifierProvider(
  create: (_) => GamesController(getGames)..load(),
  child: const GamesScreen(),
);

// в экране
final c = context.watch<GamesController>();   // перерисуется при notifyListeners
context.read<GamesController>().load();        // просто вызвать метод
```

## GetX (используется в проекте)

```dart
class GamesController extends GetxController {
  GamesController(this._getGames);
  final GetGamesUseCase _getGames;

  final isLoading = false.obs;            // реактивные поля
  final games = <Game>[].obs;
  final error = RxnString();

  @override
  void onInit() { super.onInit(); load(); }

  Future<void> load() async { ... games.assignAll(await _getGames()); ... }
}

// в экране
Obx(() => controller.isLoading.value
    ? const CircularProgressIndicator()
    : GamesList(games: controller.games));
```

Подробно о GetX, Binding и DI — в уроке [GetX](#lib-getx).

## BLoC / Cubit (для общего кругозора)

```dart
class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);
  void inc() => emit(state + 1);
}
BlocBuilder<CounterCubit, int>(builder: (_, n) => Text('$n'));
```

Строгий, но многословный подход. На чемпионате при дефиците времени обычно выбирают GetX или ChangeNotifier.

## Как выбрать

| Подход | Плюсы | Минусы |
|---|---|---|
| `setState` | Ничего не нужно | Только для локального |
| `ChangeNotifier` | Встроен во Flutter, понятен | Нужно не забыть `notifyListeners` |
| `provider` | Официально рекомендован, простой | Ещё один пакет |
| GetX | Состояние, DI, навигация, снекбары в одном | Легко смешать слои |
| BLoC | Строгая архитектура, удобно тестировать | Много кода |

Главное для баллов не выбор пакета, а **разделение**: виджет → контроллер → UseCase → репозиторий (урок [архитектура](#architecture)).

## Состояние как sealed-класс

Вместо трёх полей (`isLoading`, `error`, `games`) можно описать **одно** состояние:

```dart
sealed class GamesState {}
final class GamesLoading extends GamesState {}
final class GamesError extends GamesState { GamesError(this.message); final String message; }
final class GamesLoaded extends GamesState { GamesLoaded(this.games); final List<Game> games; }
```

Тогда невозможна ситуация «и загрузка, и ошибка одновременно», а `switch` в `build` заставит обработать все варианты.

## Что нужно уметь

- [ ] Различать локальное состояние, состояние экрана и приложения.
- [ ] Правильно использовать `setState` и `mounted`.
- [ ] Вынести логику экрана в контроллер на `ChangeNotifier` и связать с UI.
- [ ] Написать тот же контроллер на GetX (`obs`, `Obx`).
- [ ] Описать состояние экрана sealed-классом.
- [ ] Объяснить комиссии, почему выбран этот подход.
