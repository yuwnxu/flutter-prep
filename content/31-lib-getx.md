---
id: lib-getx
stage: 3
hours: 4
title: GetX (get): состояние, DI и навигация
nav: GetxController, .obs, Obx, Bindings, Get.put/find, GetPage, snackbar
lead: Пакет, на котором в проекте держатся контроллеры экранов. Реактивные переменные, внедрение зависимостей, маршруты и уведомления, и как всё это разложить по слоям, чтобы не потерять баллы за архитектуру.
---

## Что умеет GetX

| Часть | Что даёт | Чем заменяет |
|---|---|---|
| Состояние | `GetxController`, `.obs`, `Obx` | `ChangeNotifier`, `setState` |
| DI | `Get.put`, `Get.lazyPut`, `Get.find`, `Bindings` | `provider`, `get_it` |
| Навигация | `Get.toNamed`, `Get.offAllNamed`, `GetPage` | `Navigator` |
| UI-утилиты | `Get.snackbar`, `Get.dialog`, `Get.bottomSheet` | `ScaffoldMessenger`, `showDialog` |

Подключение: `flutter pub add get`, затем `GetMaterialApp` вместо `MaterialApp`.

## Реактивное состояние: .obs и Obx

```dart
class TimerController extends GetxController {
  final seconds = 0.obs;              // RxInt
  final isRunning = false.obs;        // RxBool
  final name = ''.obs;                // RxString
  final games = <Game>[].obs;         // RxList<Game>
  final user = Rxn<User>();           // может быть null

  void tick() => seconds.value++;     // .value — чтение и запись
}
```

```dart
Obx(() => Text('${controller.seconds.value} с'))   // перерисуется при изменении seconds
```

- Внутри `Obx` должна читаться **хотя бы одна** `.obs`-переменная, иначе будет ошибка «improper use of GetX».
- Списки меняйте методами `RxList`: `games.assignAll(list)`, `games.add(g)` — `Obx` это увидит.
- `GetBuilder<C>` + `update()` — «нереактивный» вариант, похож на `notifyListeners`.

## Жизненный цикл контроллера

| Метод | Когда | Что делать |
|---|---|---|
| `onInit` | Контроллер создан | Запустить загрузку, создать таймер, лог INFO |
| `onReady` | После первого кадра экрана | Показать диалог, навигация |
| `onClose` | Контроллер удаляется | Отменить таймеры, подписки, `TextEditingController.dispose()`, лог INFO |

```dart
class GameController extends GetxController {
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    AppLog.info('GameController', 'Жизненный цикл', 'onInit');
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => seconds.value++);
  }

  @override
  void onClose() {
    _timer?.cancel();
    AppLog.info('GameController', 'Жизненный цикл', 'onClose');
    super.onClose();
  }
}
```

## Внедрение зависимостей

```dart
Get.put(AuthRepositoryImpl(api));             // создать сразу
Get.lazyPut(() => LoginUseCase(Get.find()));  // создать при первом Get.find
final useCase = Get.find<LoginUseCase>();     // получить
Get.put<AuthRepository>(AuthRepositoryImpl(api), permanent: true); // не удалять никогда
```

Регистрируйте по **интерфейсу** (`Get.put<AuthRepository>(...)`), а получайте тоже по интерфейсу — тогда Presentation не знает про реализацию (принцип D из SOLID).

### Bindings: зависимости для экрана

```dart
class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRepository>(() => AuthRepositoryImpl(Get.find<ApiClient>()));
    Get.lazyPut(() => LoginUseCase(Get.find<AuthRepository>()));
    Get.lazyPut(() => LoginController(Get.find<LoginUseCase>()));
  }
}
```

Когда экран закрывается, GetX сам удалит контроллер и вызовет `onClose`.

## Навигация в GetX

```dart
GetMaterialApp(
  initialRoute: Routes.splash,
  getPages: [
    GetPage(name: Routes.splash, page: () => const SplashScreen()),
    GetPage(name: Routes.login, page: () => const LoginScreen(), binding: LoginBinding()),
    GetPage(name: Routes.game, page: () => const GameScreen(), binding: GameBinding()),
  ],
  routingCallback: (routing) => lastRouteStorage.save(routing?.current), // последний экран
)
```

| GetX | Navigator |
|---|---|
| `Get.toNamed('/game', arguments: id)` | `pushNamed` |
| `Get.back(result: x)` | `pop` |
| `Get.offNamed('/login')` | `pushReplacementNamed` |
| `Get.offAllNamed('/landing')` | `pushNamedAndRemoveUntil(…, (_) => false)` |
| `Get.arguments` | `ModalRoute.of(context)!.settings.arguments` |

## Снекбары и диалоги

```dart
Get.snackbar('Ошибка', 'Нет подключения к интернету',
    duration: const Duration(seconds: 5),        // в задании — 5 секунд
    snackPosition: SnackPosition.BOTTOM);

final ok = await Get.dialog<bool>(AlertDialog(
  title: const Text('Выйти из игры?'),
  actions: [TextButton(onPressed: () => Get.back(result: true), child: const Text('Да'))],
));
```

## GetView: экран без Get.find

```dart
class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Obx(() => controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : LoginForm(onSubmit: controller.login)),
      );
}
```

## GetX и слои: правила, чтобы не потерять баллы

1. `Get.find` — **только** в `Bindings`/DI и в Presentation. Внутри UseCase и репозитория зависимости приходят через конструктор.
2. В Domain нет `import 'package:get/get.dart'` — Domain не зависит от пакетов UI.
3. `Get.snackbar` вызывается из контроллера или экрана, не из репозитория.
4. Один контроллер — один экран (или одна общая логика, как игра).

Подробно — урок [архитектура](#architecture).

## Типичные ошибки

| Ошибка | Причина | Решение |
|---|---|---|
| `"LoginController" not found. You need to call "Get.put"` | Не подключён Binding или `Get.put` | Добавить `binding:` в `GetPage` |
| `[Get] the improper use of a GetX has been detected` | В `Obx` нет `.obs`-переменной | Читать `.value` внутри `Obx` |
| Список не обновляется | Присвоили обычный список | `games.assignAll(newList)` или `games.value = newList` |
| Таймер работает после выхода | Нет `cancel` в `onClose` | Отменить в `onClose` |
| `Get.snackbar` не показывается | `MaterialApp` вместо `GetMaterialApp` | Заменить |

## Что нужно уметь

- [ ] Сделать контроллер с `.obs`-полями и показать их через `Obx`.
- [ ] Использовать `onInit` и `onClose` для логов и таймеров.
- [ ] Зарегистрировать зависимости в `Bindings` по интерфейсу.
- [ ] Описать маршруты `GetPage` и переходить с аргументами.
- [ ] Показать снекбар на 5 секунд и диалог с результатом.
- [ ] Объяснить, где в слоях можно, а где нельзя использовать GetX.
