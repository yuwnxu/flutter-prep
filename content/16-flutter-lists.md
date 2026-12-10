---
id: flutter-lists
stage: 2
hours: 3
title: Flutter: списки, сетки и прокрутка
nav: ListView.builder, GridView, Sliver, обновление свайпом, пагинация
lead: Как показывать списки игр и игроков, сетку пазла и длинные экраны с прокруткой. Состояния «загрузка, пусто, ошибка» и подгрузка следующей страницы.
---

## Какой виджет выбрать

| Задача | Виджет |
|---|---|
| Длинная форма или экран, который может не поместиться | `SingleChildScrollView` + `Column` |
| Список из данных (игры, игроки) | `ListView.builder` |
| Список с разделителями | `ListView.separated` |
| Сетка одинаковых ячеек | `GridView.builder` / `GridView.count` |
| Горизонтальная лента карточек | `ListView` с `scrollDirection: Axis.horizontal` |
| Сложный экран: шапка + горизонтальная лента + вертикальный список | `CustomScrollView` со слайверами |
| Листание страниц (онбординг) | `PageView` |

## ListView.builder

`builder` создаёт только те элементы, которые видны на экране. Список из 1000 игр не будет тормозить.

```dart
ListView.builder(
  padding: const EdgeInsets.all(16),
  itemCount: games.length,
  itemBuilder: (context, index) {
    final game = games[index];
    return GameCard(key: ValueKey(game.id), game: game, onTap: () => openGame(game));
  },
)
```

С разделителями:

```dart
ListView.separated(
  itemCount: players.length,
  separatorBuilder: (_, __) => const SizedBox(height: 12),
  itemBuilder: (_, i) => PlayerTile(player: players[i]),
)
```

::: tip
Давайте элементам списка `key: ValueKey(id)`. Если список пересортируется или элемент удалится, Flutter не перепутает состояние соседних карточек.
:::

## Горизонтальная лента внутри вертикального экрана

Горизонтальному `ListView` нужна **фиксированная высота**, иначе он не знает, сколько места занять:

```dart
SizedBox(
  height: 140,
  child: ListView.separated(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    itemCount: popular.length,
    separatorBuilder: (_, __) => const SizedBox(width: 12),
    itemBuilder: (_, i) => PlayerCard(player: popular[i]),
  ),
)
```

## GridView

```dart
GridView.builder(
  physics: const NeverScrollableScrollPhysics(),  // поле игры не прокручивается
  shrinkWrap: true,
  itemCount: 9,
  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 3,       // 3 столбца
    mainAxisSpacing: 4,
    crossAxisSpacing: 4,
    childAspectRatio: 1,     // квадратные ячейки
  ),
  itemBuilder: (_, i) => PuzzleTile(piece: pieces[i]),
)
```

Для адаптивности есть `SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 180)`: на телефоне получится 2 столбца, на планшете — 4.

## Слайверы: CustomScrollView

Когда на одном экране должны прокручиваться **вместе** шапка, лента и список, используйте `CustomScrollView`. Его дети — **слайверы** (sliver — «ломтик» прокручиваемой области).

```dart
CustomScrollView(
  slivers: [
    const SliverAppBar(pinned: true, title: Text('Discover Combats')),    // шапка закреплена
    SliverToBoxAdapter(child: PopularPlayersRow(players: popular)),        // обычный виджет
    SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList.builder(
        itemCount: games.length,
        itemBuilder: (_, i) => GameCard(game: games[i]),
      ),
    ),
  ],
)
```

| Слайвер | Аналог |
|---|---|
| `SliverAppBar` | `AppBar`, может сворачиваться и закрепляться |
| `SliverToBoxAdapter` | Любой обычный виджет |
| `SliverList.builder` | `ListView.builder` |
| `SliverGrid` | `GridView` |
| `SliverFillRemaining` | Заполнить остаток (пустое состояние) |

## Загрузка, пусто, ошибка

Каждый экран со списком из сети имеет **четыре состояния**. Эксперты проверяют их все.

```dart
Widget build(BuildContext context) {
  return switch (state) {
    Loading() => const Center(child: CircularProgressIndicator()),
    Error(:final message) => ErrorView(message: message, onRetry: load),
    Loaded(:final games) when games.isEmpty => const EmptyView(text: 'Игр пока нет'),
    Loaded(:final games) => GamesList(games: games),
  };
}
```

Это `switch`-выражение Dart 3 по sealed-классу состояния (урок [ООП](#dart-oop)).

## Обновление свайпом вниз

```dart
RefreshIndicator(
  onRefresh: controller.reload,   // функция должна вернуть Future
  child: ListView.builder(
    physics: const AlwaysScrollableScrollPhysics(), // чтобы тянулся даже короткий список
    itemCount: games.length,
    itemBuilder: (_, i) => GameCard(game: games[i]),
  ),
)
```

## Подгрузка следующей страницы

```dart
final _scroll = ScrollController();

@override
void initState() {
  super.initState();
  _scroll.addListener(() {
    // за 200 px до конца просим следующую страницу
    if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 200) {
      controller.loadMore();
    }
  });
}

@override
void dispose() {
  _scroll.dispose();   // контроллер обязательно освобождаем
  super.dispose();
}
```

В `loadMore` защититесь от повторного вызова флагом `isLoadingMore` и проверкой `hasMore`.

Компонент **Pagination** из UIKit (точки или номера страниц) — это другое: он показывает, на какой странице онбординга вы находитесь. Его связывают с `PageView`.

## PageView для онбординга

```dart
final _page = PageController();
int _index = 0;

PageView(
  controller: _page,
  onPageChanged: (i) => setState(() => _index = i),
  children: const [OnboardingPage1(), OnboardingPage2(), OnboardingPage3()],
)

// кнопка «Далее»
_page.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
```

## Типичные ошибки

| Ошибка | Исправление |
|---|---|
| `Vertical viewport was given unbounded height` | `ListView` внутри `Column` обернуть в `Expanded` |
| Горизонтальный список не виден | Задать высоту через `SizedBox` |
| Список «прыгает» и путает состояния | `key: ValueKey(id)` |
| Двойная прокрутка, внутренний список не листается | Один `CustomScrollView` вместо вложенных списков |
| Утечка памяти | `dispose()` у `ScrollController` и `PageController` |

## Что нужно уметь

- [ ] Выбрать между `SingleChildScrollView`, `ListView`, `GridView` и `CustomScrollView`.
- [ ] Показать список из данных через `ListView.builder` с ключами.
- [ ] Сделать горизонтальную ленту внутри вертикального экрана.
- [ ] Собрать сетку для игрового поля.
- [ ] Показать все состояния: загрузка, пусто, ошибка, данные.
- [ ] Сделать онбординг на `PageView` с индикатором страниц.
