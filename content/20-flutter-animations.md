---
id: flutter-animations
stage: 2
hours: 4
title: Flutter: анимации и жесты
nav: AnimatedContainer, AnimationController, Hero, GestureDetector, Draggable, свайп
lead: Плавные переходы, выезжающее меню, перетаскивание частей пазла и кругов. Неявные и явные анимации, жесты и Draggable.
---

## Два вида анимаций

| | Неявные (implicit) | Явные (explicit) |
|---|---|---|
| Как работают | Меняете значение — виджет сам плавно переходит | Сами управляете `AnimationController` |
| Виджеты | `AnimatedContainer`, `AnimatedOpacity`, `AnimatedSwitcher`, `AnimatedAlign` | `SlideTransition`, `FadeTransition`, `AnimatedBuilder` |
| Когда | Смена цвета, размера, появление | Повторяющиеся, по команде, связанные с жестом |
| Сложность | Одна строка | Нужен `State` с `TickerProvider` и `dispose` |

Начинайте с неявных — их хватает в 80% случаев.

## Неявные анимации

```dart
AnimatedContainer(
  duration: const Duration(milliseconds: 250),
  curve: Curves.easeOut,
  height: selected ? 64 : 48,
  decoration: BoxDecoration(
    color: selected ? AppColors.accent : AppColors.inputBg,
    borderRadius: BorderRadius.circular(selected ? 16 : 10),
  ),
)
```

```dart
AnimatedOpacity(opacity: visible ? 1 : 0, duration: const Duration(milliseconds: 200), child: hint)

AnimatedSwitcher(                        // плавная смена одного виджета другим
  duration: const Duration(milliseconds: 300),
  child: isLoading
      ? const CircularProgressIndicator(key: ValueKey('l'))
      : Text('Готово', key: const ValueKey('t')),   // разные ключи — обязательно
)
```

## Явные анимации: AnimationController

```dart
class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,                                   // синхронизация с кадрами экрана
    duration: const Duration(milliseconds: 800),
  )..repeat(reverse: true);                       // туда-обратно бесконечно

  late final Animation<double> _scale = Tween(begin: 1.0, end: 1.1)
      .animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));

  @override
  void dispose() {
    _c.dispose();                                 // обязательно!
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(scale: _scale, child: widget.child);
}
```

Управление: `_c.forward()`, `_c.reverse()`, `_c.stop()`, `_c.value = 0.5`.

## Разбор: боковое меню с анимацией

В [спринте 3](#sprint3) меню слева должно выезжать с анимацией и закрываться **свайпом и крестиком**. Стандартный `Drawer` это умеет:

```dart
Scaffold(
  drawer: const AppMenu(),                               // свайп от края и тап по фону закрывают
  drawerEnableOpenDragGesture: true,
  appBar: AppBar(leading: Builder(builder: (c) => IconButton(
    icon: const Icon(Icons.menu),
    onPressed: () => Scaffold.of(c).openDrawer(),
  ))),
)
// крестик внутри меню
IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context));
```

Если макет не похож на `Drawer` (меню сдвигает экран), делайте `Stack` + `SlideTransition` и свайп через `GestureDetector`:

```dart
GestureDetector(
  onHorizontalDragEnd: (d) {
    if ((d.primaryVelocity ?? 0) < -300) _c.reverse();   // быстрый свайп влево — закрыть
  },
  child: SlideTransition(
    position: Tween(begin: const Offset(-1, 0), end: Offset.zero).animate(_c),
    child: const AppMenu(),
  ),
)
```

## Hero: «перелёт» картинки между экранами

```dart
// список
Hero(tag: 'game-${game.id}', child: Image.asset(game.cover))
// экран деталей
Hero(tag: 'game-${game.id}', child: Image.asset(game.cover))
```

Теги на двух экранах должны совпадать и быть уникальными на одном экране.

## Жесты: GestureDetector и InkWell

```dart
GestureDetector(
  onTap: () {},
  onDoubleTap: () {},
  onLongPress: () {},
  onPanUpdate: (d) => setState(() => _offset += d.delta),   // перетаскивание пальцем
  child: box,
)

InkWell(                           // то же, но с «волной» Material
  borderRadius: BorderRadius.circular(12),
  onTap: onTap,
  child: card,
)
```

`InkWell` должен находиться внутри `Material` (или `Card`, `Ink`), иначе волны не видно.

## Перетаскивание: Draggable и DragTarget

Нужно для игры Image (поменять части местами) и Circle (поставить круг на место).

```dart
Widget tile(int pos) {
  final piece = controller.tiles[pos];
  return DragTarget<int>(
    onAcceptWithDetails: (details) => controller.swap(details.data, pos), // data — откуда тащили
    builder: (context, candidate, rejected) => Draggable<int>(
      data: pos,                                         // что «несём»
      feedback: SizedBox.square(dimension: 100, child: PieceView(piece)),  // под пальцем
      childWhenDragging: const ColoredBox(color: Color(0x11000000)),       // на месте
      child: PieceView(piece, highlighted: candidate.isNotEmpty),
    ),
  );
}
```

- `feedback` рисуется в отдельном слое и **не знает размеров** родителя — задайте размер явно.
- Для простой перестановки в линию быстрее `ReorderableListView`.
- Вариант «тапни две части, они поменяются» тоже допустим, если так в прототипе.

## Переходы между экранами

```dart
Navigator.push(context, PageRouteBuilder(
  transitionDuration: const Duration(milliseconds: 300),
  pageBuilder: (_, __, ___) => const SuccessScreen(),
  transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
));
```

## Производительность анимаций

- Анимируйте **маленький** виджет, а не весь экран: `AnimatedBuilder(animation: _c, child: тяжёлыйВиджет, builder: (_, child) => Transform.rotate(angle: _c.value, child: child))` — тяжёлый ребёнок не перестраивается.
- `Opacity` с анимацией дороже, чем `FadeTransition`/`AnimatedOpacity`.
- Проверяйте в профиле: `flutter run --profile`, DevTools → Performance.

## Что нужно уметь

- [ ] Сделать плавное изменение через `AnimatedContainer` и `AnimatedSwitcher`.
- [ ] Написать `AnimationController` с `dispose`.
- [ ] Сделать боковое меню, которое закрывается свайпом и крестиком.
- [ ] Обработать тап, свайп и перетаскивание пальцем.
- [ ] Поменять местами две части через `Draggable` и `DragTarget`.
