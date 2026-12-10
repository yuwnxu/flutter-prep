---
id: flutter-layout
stage: 2
hours: 4
title: Flutter: раскладка и ограничения
nav: Container, Padding, Row, Column, Stack, Expanded, Wrap, constraints
lead: Как расставить элементы на экране. Все виджеты раскладки по порядку, правило «ограничения вниз, размеры вверх» и как читать ошибки переполнения.
---

## Главное правило раскладки

Во Flutter размеры считаются по одному правилу:

> **Ограничения идут вниз. Размеры идут вверх. Родитель решает, где стоит ребёнок.**

1. Родитель говорит ребёнку: «ты можешь быть шириной от 0 до 390 и высотой от 0 до 844» (это **constraints**, ограничения).
2. Ребёнок выбирает свой размер **в этих рамках** и сообщает его родителю.
3. Родитель ставит ребёнка в нужное место (слева, по центру, внизу).

Отсюда следствия, которые объясняют почти все «странности»:

- Ребёнок **не может** быть больше, чем ему разрешили. `Container(width: 500)` на экране 390 будет шириной 390.
- Ребёнок не знает, **где** он стоит, он знает только свои ограничения.
- Если ограничение «бесконечное» (внутри `Row` по горизонтали, внутри `ListView` по вертикали), а ребёнок хочет «всё доступное место», получается ошибка.

| Вид ограничения | Пример | Что значит |
|---|---|---|
| Жёсткое (tight) | `SizedBox(width: 100, height: 50)` | Размер ровно такой |
| Свободное (loose) | `Center`, `Align` | От 0 до максимума |
| Неограниченное | Главная ось `Row`, `Column`, `ListView` | Максимум = бесконечность |

## Container, SizedBox, Padding

`Container` — «коробка на все случаи»: размер, отступы, цвет, рамка, скругление.

```dart
Container(
  width: double.infinity,           // на всю доступную ширину
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // внутренний отступ
  margin: const EdgeInsets.only(bottom: 8),                          // внешний отступ
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: const Color(0xFFE0E0E0)),
    boxShadow: const [BoxShadow(blurRadius: 8, color: Color(0x14000000), offset: Offset(0, 2))],
  ),
  child: const Text('Карточка'),
)
```

::: warn
Нельзя одновременно указать `color:` и `decoration:` у `Container`: будет ошибка. Цвет переносите внутрь `BoxDecoration`.
:::

Когда нужен только один эффект, берите специализированный виджет — он легче и понятнее:

| Нужно | Виджет |
|---|---|
| Пустое место между элементами | `SizedBox(height: 16)` |
| Только отступы | `Padding` |
| Только фон | `ColoredBox` |
| Скругление картинки | `ClipRRect` |
| Фиксированный размер | `SizedBox(width:, height:)` |
| Выравнивание | `Align`, `Center` |

## Row и Column

`Row` раскладывает детей **по горизонтали**, `Column` — **по вертикали**. У обоих две оси:

- **главная** (main axis): у `Row` горизонталь, у `Column` вертикаль;
- **поперечная** (cross axis): перпендикулярная.

```dart
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween, // как распределить по главной оси
  crossAxisAlignment: CrossAxisAlignment.center,     // как выровнять по поперечной
  children: const [
    Text('Баланс'),
    Text('1 200 ₽', style: TextStyle(fontWeight: FontWeight.bold)),
  ],
)
```

| `MainAxisAlignment` | Результат |
|---|---|
| `start` | Прижать к началу |
| `center` | По центру |
| `end` | К концу |
| `spaceBetween` | Крайние к краям, между ними поровну |
| `spaceAround` | Поровну вокруг каждого |
| `spaceEvenly` | Все промежутки одинаковые |

Полезные параметры:

- `mainAxisSize: MainAxisSize.min` — `Column` займёт по высоте столько, сколько нужно детям (например, внутри `BottomSheet`).
- `spacing: 8` (Flutter 3.27+) — одинаковый промежуток между детьми без `SizedBox`.
- `crossAxisAlignment: CrossAxisAlignment.stretch` — растянуть детей по поперечной оси (кнопки во всю ширину).

## Expanded, Flexible, Spacer

Эти виджеты работают **только внутри `Row`, `Column` или `Flex`** и делят оставшееся место.

```dart
Row(
  children: [
    const Icon(Icons.person),
    const SizedBox(width: 8),
    Expanded(                       // текст займёт всё оставшееся место
      child: Text(player.name, overflow: TextOverflow.ellipsis),
    ),
    const Text('LVL 5'),
  ],
)
```

| Виджет | Поведение |
|---|---|
| `Expanded(flex: 2)` | Обязан занять свою долю целиком |
| `Flexible` | Может занять **до** своей доли, но меньше, если ребёнку хватает |
| `Spacer()` | Пустое `Expanded`: «распирает» соседей |

Две кнопки поровну:

```dart
Row(children: [
  Expanded(child: OutlinedButton(onPressed: onCancel, child: const Text('Отмена'))),
  const SizedBox(width: 12),
  Expanded(child: FilledButton(onPressed: onOk, child: const Text('Готово'))),
])
```

## Stack и Positioned

`Stack` кладёт детей **друг на друга**: первый ребёнок внизу, последний сверху. Нужен для бейджей, кнопки поверх картинки, игрового поля.

```dart
Stack(
  clipBehavior: Clip.none,          // разрешить вылезать за границы (бейдж)
  children: [
    const CircleAvatar(radius: 30, backgroundImage: AssetImage('assets/avatar.png')),
    Positioned(
      right: -2, top: -2,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
        child: const Text('3', style: TextStyle(color: Colors.white, fontSize: 10)),
      ),
    ),
  ],
)
```

- Дети без `Positioned` выравниваются по `alignment` стека (по умолчанию левый верхний угол).
- `Positioned.fill` растягивает ребёнка на весь стек (затемнение поверх картинки).
- Размер стека = размер самого большого непозиционированного ребёнка.

## Wrap, GridView и перенос строк

`Row` не переносит элементы — они вылезают за край. Если элементов может быть много (теги, чипы), используйте `Wrap`:

```dart
Wrap(
  spacing: 8,        // по горизонтали
  runSpacing: 8,     // между строками
  children: tags.map((t) => Chip(label: Text(t))).toList(),
)
```

Сетку одинаковых ячеек (кусочки пазла в игре Image) удобнее делать через `GridView` — см. урок [списки и сетки](#flutter-lists).

## Выравнивание и размеры: Center, Align, FractionallySizedBox, AspectRatio

```dart
Align(alignment: Alignment.bottomRight, child: fab)        // в правый нижний угол
FractionallySizedBox(widthFactor: 0.8, child: button)      // 80% ширины родителя
AspectRatio(aspectRatio: 16 / 9, child: Image.network(url, fit: BoxFit.cover)) // не искажать пропорции
ConstrainedBox(constraints: const BoxConstraints(maxWidth: 500), child: form) // не шире 500 на планшете
```

## SafeArea и клавиатура

- `SafeArea` убирает контент из-под «чёлки», статус-бара и системной полосы внизу.
- Когда открывается клавиатура, `Scaffold` уменьшает `body` (`resizeToAvoidBottomInset: true`). Если на экране форма, оберните её в `SingleChildScrollView`, иначе будет переполнение.

```dart
Scaffold(
  body: SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [/* поля формы */]),
    ),
  ),
)
```

## Ошибки раскладки и как их чинить

| Ошибка | Причина | Исправление |
|---|---|---|
| `A RenderFlex overflowed by 42 pixels on the right` | Дети `Row` не помещаются | `Expanded`/`Flexible` у текста, `overflow: TextOverflow.ellipsis`, `Wrap` |
| `... overflowed ... on the bottom` | Не помещается по высоте (часто из-за клавиатуры) | `SingleChildScrollView` или `ListView` |
| `Vertical viewport was given unbounded height` | `ListView` внутри `Column` | Обернуть `ListView` в `Expanded` или `shrinkWrap: true` для коротких списков |
| `RenderBox was not laid out` / `BoxConstraints forces an infinite width` | `TextField` или `double.infinity` внутри `Row` | Обернуть в `Expanded` |
| `Incorrect use of ParentDataWidget` | `Expanded` не внутри `Row`/`Column`, `Positioned` не внутри `Stack` | Переставить виджет |

::: tip
Включите в DevTools **Debug Paint** (или `debugPaintSizeEnabled = true`): вокруг каждого виджета появятся рамки, и сразу видно, кто сколько места занял.
:::

## Разбор: карточка игрока из макета

Задача: слева аватар 48×48, справа имя (может быть длинным) и рейтинг, справа кнопка «Вызвать».

```dart
class PlayerTile extends StatelessWidget {
  const PlayerTile({super.key, required this.name, required this.rating, required this.onCall});
  final String name;
  final int rating;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const SizedBox(width: 48, height: 48, child: CircleAvatar()),
          const SizedBox(width: 12),
          Expanded(                                   // имя не вылезет за экран
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('Рейтинг: $rating', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          TextButton(onPressed: onCall, child: const Text('Вызвать')),
        ],
      ),
    );
  }
}
```

Проверка: поставьте имя из 40 символов и запустите на маленьком эмуляторе — переполнения быть не должно.

## Что нужно уметь

- [ ] Объяснить правило «ограничения вниз, размеры вверх».
- [ ] Выбрать между `Container`, `SizedBox`, `Padding`, `DecoratedBox`.
- [ ] Расставить элементы через `Row`/`Column` и их выравнивания.
- [ ] Поделить место через `Expanded`, `Flexible`, `Spacer`.
- [ ] Наложить элементы через `Stack` и `Positioned`.
- [ ] Починить любую из пяти ошибок раскладки из таблицы.
