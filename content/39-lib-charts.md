---
id: lib-charts
stage: 3
hours: 2
title: fl_chart: графики статистики
nav: PieChart (кольцо), BarChart, LineChart, данные из API, вариант без пакета
lead: Статистика в спринте 4: Earnings, Played Games, Scheduled Games. Как нарисовать кольцевую, столбчатую и линейную диаграммы через fl_chart и откуда взять числа.
---

## Пакет или свой CustomPainter

::: idea
Диаграмма — это просто картинка, построенная по числам. Числа приходят с сервера (статистика игрока), а виджет диаграммы только рисует их. Считать данные внутри виджета не нужно.
:::

| | `fl_chart` | Свой `CustomPainter` |
|---|---|---|
| Скорость написания | Быстро, если знаете API | 30–40 строк на диаграмму |
| Внешний вид по макету | Нужна настройка | Полный контроль |
| Риск | Пакет не согласовали | Ошибки в расчётах углов |

Подготовьте **оба** варианта. Рисование на Canvas через `CustomPainter` разобрано в [спринте 5](#sprint5): кольцо рисуется тем же способом, методом `canvas.drawArc`.

```bash
flutter pub add fl_chart
```

## Кольцевая диаграмма: PieChart

Played Games: синий — Circle, красный — Image. Каждая секция — это `PieChartSectionData` со значением и цветом, а отверстие в центре делает из круга кольцо.

```{.dart file="uikit/lib/src/played_games_chart.dart"}
import 'package:fl_chart/fl_chart.dart';

/// Кольцевая диаграмма выигранных игр по типам.
class PlayedGamesChart extends StatelessWidget {
  const PlayedGamesChart({super.key, required this.circleWins, required this.imageWins});
  final int circleWins;
  final int imageWins;

  @override
  Widget build(BuildContext context) {
    final total = circleWins + imageWins;
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(alignment: Alignment.center, children: [
        PieChart(PieChartData(
          centerSpaceRadius: 40,      // дырка в центре = «кольцо»
          sectionsSpace: 2,
          startDegreeOffset: -90,     // начинать сверху
          sections: total == 0
              ? [PieChartSectionData(value: 1, color: const Color(0xFFEBEBEB), title: '', radius: 16)]
              : [
                  PieChartSectionData(value: circleWins.toDouble(), color: Colors.blue, title: '', radius: 16),
                  PieChartSectionData(value: imageWins.toDouble(), color: Colors.red, title: '', radius: 16),
                ],
        )),
        Text('$total', style: Theme.of(context).textTheme.titleLarge),
      ]),
    );
  }
}
```

::: warn
Если все значения равны нулю, `PieChart` ничего не нарисует или поведёт себя странно. Всегда делайте отдельную «серую» секцию для пустого состояния.
:::

## Столбцы: BarChart (заработок по дням)

```dart
BarChart(BarChartData(
  borderData: FlBorderData(show: false),
  gridData: const FlGridData(show: false),
  titlesData: FlTitlesData(
    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    bottomTitles: AxisTitles(sideTitles: SideTitles(
      showTitles: true,
      getTitlesWidget: (value, meta) => Text(days[value.toInt()]),   // 'Пн', 'Вт'...
    )),
  ),
  barGroups: [
    for (var i = 0; i < earnings.length; i++)
      BarChartGroupData(x: i, barRods: [
        BarChartRodData(toY: earnings[i], color: AppColors.accent, width: 12,
            borderRadius: BorderRadius.circular(4)),
      ]),
  ],
))
```

## Линия: LineChart

```dart
LineChart(LineChartData(
  lineBarsData: [
    LineChartBarData(
      spots: [for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i])],
      isCurved: true,
      color: AppColors.accent,
      barWidth: 3,
      dotData: const FlDotData(show: false),
    ),
  ],
))
```

## Откуда берутся числа

Числа приходят из запроса «статистика игрока» (спринт 2) или считаются из списка игр. Расчёт — в UseCase или контроллере, **не** в виджете диаграммы:

```dart
/// Считает выигрыши по типам игр для диаграммы Played Games.
({int circle, int image}) winsByType(List<GameResult> results, int myId) {
  var circle = 0, image = 0;
  for (final r in results.where((r) => r.winnerId == myId)) {
    if (r.type == GameType.circle) circle++; else image++;
  }
  return (circle: circle, image: image);
}
```

Подробная таблица «показатель → как считать» — в [спринте 4](#sprint4).

## Что нужно уметь

- [ ] Нарисовать кольцо через `PieChart` с пустым состоянием.
- [ ] Нарисовать столбцы и линию с подписями оси X.
- [ ] Посчитать данные для диаграммы вне виджета.
- [ ] Заменить пакет своим `CustomPainter`, если пакет не разрешён.
