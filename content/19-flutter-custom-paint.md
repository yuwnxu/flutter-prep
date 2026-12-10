---
id: flutter-custom-paint
stage: 2
hours: 3
title: Flutter: рисование на Canvas
nav: CustomPaint, CustomPainter, Paint, Path, дуги — диаграммы и круги для игр
lead: Как нарисовать то, чего нет среди готовых виджетов: кольцевую диаграмму статистики, круги игры Circle, рамки и линии. Система координат, кисть, фигуры и перерисовка.
---

## Когда нужен CustomPaint

Большинство элементов собирается из `Container`, `Row`, `Stack`. Но иногда проще нарисовать самому:

- кольцевая диаграмма Played Games в [спринте 4](#sprint4), если `fl_chart` не разрешён;
- круги разного размера в игре Circle ([спринт 5](#sprint5));
- прогресс-кольцо вокруг таймера;
- пунктирная рамка, волны, нестандартные фигуры из макета.

## Как устроено

```dart
CustomPaint(
  size: const Size(200, 200),          // если нет ребёнка, укажите размер
  painter: MyPainter(),                // рисует ПОД ребёнком
  // foregroundPainter: ...            // рисует ПОВЕРХ ребёнка
  child: const Center(child: Text('75%')),
)
```

```dart
class MyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // здесь рисуем; size — сколько места выделил родитель
  }

  @override
  bool shouldRepaint(covariant MyPainter oldDelegate) => false; // перерисовывать ли при новом painter
}
```

**Система координат:** точка `(0, 0)` в левом верхнем углу, `x` растёт вправо, `y` — **вниз**. Углы в радианах: `0` — «на 3 часа», `-π/2` — «на 12 часов», полный круг `2π`.

## Кисть Paint

```dart
final fill = Paint()
  ..color = const Color(0xFF1A6FEE)
  ..style = PaintingStyle.fill;          // залить

final stroke = Paint()
  ..color = Colors.black
  ..style = PaintingStyle.stroke          // только контур
  ..strokeWidth = 4
  ..strokeCap = StrokeCap.round           // скруглённые концы линий и дуг
  ..isAntiAlias = true;
```

## Фигуры

```dart
canvas.drawLine(const Offset(0, 0), Offset(size.width, size.height), stroke);
canvas.drawRect(Rect.fromLTWH(10, 10, 100, 50), fill);
canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)), stroke);
canvas.drawCircle(size.center(Offset.zero), size.shortestSide / 2, fill);
canvas.drawArc(rect, startAngle, sweepAngle, false, stroke);   // дуга (false — без «спиц» к центру)
canvas.drawPath(path, fill);                                   // произвольная фигура
```

Произвольная фигура через `Path`:

```dart
final path = Path()
  ..moveTo(0, size.height)                 // поставить перо
  ..lineTo(size.width / 2, 0)              // линия
  ..lineTo(size.width, size.height)
  ..close();                               // замкнуть — получится треугольник
canvas.drawPath(path, fill);
```

Текст на холсте рисуют через `TextPainter`, но проще положить `Text` ребёнком `CustomPaint` в `Center`.

## Разбор: кольцевая диаграмма

```dart
import 'dart:math' as math;

/// Кольцевая диаграмма: доли значений разными цветами.
class DonutPainter extends CustomPainter {
  const DonutPainter({required this.values, required this.colors, this.track = const Color(0xFFEBEBEB)});
  final List<double> values;
  final List<Color> colors;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * 0.16;
    final rect = (Offset.zero & size).deflate(stroke / 2);   // чтобы толстая линия не вылезла
    final base = Paint()..style = PaintingStyle.stroke..strokeWidth = stroke;

    canvas.drawArc(rect, 0, 2 * math.pi, false, base..color = track);   // серая подложка

    final total = values.fold<double>(0, (a, b) => a + b);
    if (total == 0) return;                                             // нет игр — только подложка
    var start = -math.pi / 2;                                           // начинаем сверху
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * 2 * math.pi;
      canvas.drawArc(rect, start, sweep, false, base..color = colors[i]);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(DonutPainter old) => old.values != values || old.colors != colors;
}
```

```dart
SizedBox.square(
  dimension: 120,
  child: CustomPaint(
    painter: DonutPainter(values: [circleWins.toDouble(), imageWins.toDouble()], colors: [Colors.blue, Colors.red]),
    child: Center(child: Text('${circleWins + imageWins}')),
  ),
)
```

Проверьте крайние случаи: 0 игр, все игры одного типа, очень большие числа.

## Разбор: круги для игры Circle

Круг можно сделать и без `CustomPaint`:

```dart
Container(
  width: d, height: d,
  decoration: BoxDecoration(shape: BoxShape.circle, color: color, border: Border.all(width: 2)),
)
```

Но если круги **вложены** друг в друга (мишень) и важны точные отступы, удобнее рисовать:

```dart
class RingsPainter extends CustomPainter {
  RingsPainter(this.radii, this.colors);
  final List<double> radii;   // радиусы от большего к меньшему
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (var i = 0; i < radii.length; i++) {
      canvas.drawCircle(c, radii[i], Paint()..color = colors[i % colors.length]);
    }
  }

  @override
  bool shouldRepaint(RingsPainter old) => old.radii != radii;
}
```

Для перетаскивания кругов рисование не подходит: там нужны отдельные виджеты и `Draggable` — урок [анимации и жесты](#flutter-animations).

## Когда вызывается перерисовка

- `paint` вызывается, когда меняется размер или `shouldRepaint` вернул `true`.
- Если painter получает новые данные через конструктор, сравнивайте их в `shouldRepaint`.
- Для анимации передайте `Listenable` в `super(repaint: animation)` — тогда painter перерисуется на каждом кадре без `setState`.

::: warn
Сравнение `old.values != values` для списков сравнивает **ссылки**. Если вы меняете список «на месте» (`values[0] = 5`), перерисовки не будет. Передавайте новый список: `values: [...newValues]`.
:::

## Что нужно уметь

- [ ] Объяснить систему координат и углы в радианах.
- [ ] Настроить `Paint`: заливка, контур, толщина, скругление.
- [ ] Нарисовать линию, прямоугольник, круг, дугу, `Path`.
- [ ] Написать кольцевую диаграмму с подложкой и пустым состоянием.
- [ ] Правильно написать `shouldRepaint`.
