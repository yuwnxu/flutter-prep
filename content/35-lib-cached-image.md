---
id: lib-cached-image
stage: 3
hours: 1
title: cached_network_image: кэш картинок
nav: CachedNetworkImage, placeholder, ошибка, аватар, проверка офлайн
lead: Требование «все медиа ресурсы должны кэшироваться» закрывается этим пакетом. Как показывать картинки из сети с загрузкой и ошибкой, делать аватары и проверить, что кэш работает.
---

## Что делает пакет

::: idea
**Кэш** — сохранённая копия данных, чтобы не загружать их заново. По заданию все картинки из сети должны кэшироваться: второй раз они показываются мгновенно и даже без интернета.
:::

`Image.network` каждый раз скачивает картинку заново (есть только кэш в памяти до закрытия приложения). `CachedNetworkImage` **сохраняет файл на диск** и при следующем показе берёт его оттуда — даже без интернета.

```bash
flutter pub add cached_network_image
```

## Базовое использование

Виджет принимает адрес картинки и два «запасных» виджета: что показать, пока картинка грузится, и что показать, если загрузить не удалось.

```{.dart file="Картинка игры"}
CachedNetworkImage(
  imageUrl: game.coverUrl,
  width: double.infinity,
  height: 160,
  fit: BoxFit.cover,
  placeholder: (context, url) => const ColoredBox(color: AppColors.inputBg),  // пока грузится
  errorWidget: (context, url, error) => const Icon(Icons.image_not_supported), // если не удалось
)
```

С индикатором прогресса:

```dart
progressIndicatorBuilder: (context, url, p) =>
    Center(child: CircularProgressIndicator(value: p.progress)),
```

::: warn
`placeholder` и `progressIndicatorBuilder` одновременно указывать нельзя: выберите что-то одно.
:::

## Аватар

```dart
CircleAvatar(
  radius: 24,
  backgroundColor: AppColors.inputBg,
  backgroundImage: CachedNetworkImageProvider(player.avatarUrl),
)
```

Если адреса может не быть (`null` или пустая строка), проверьте до создания провайдера:

```dart
final url = player.avatarUrl;
CircleAvatar(
  radius: 24,
  backgroundImage: (url != null && url.isNotEmpty) ? CachedNetworkImageProvider(url) : null,
  child: (url == null || url.isEmpty) ? Text(player.name[0]) : null,
)
```

## Компонент для UIKit / common

Чтобы не повторять одинаковые `placeholder` и `errorWidget` на каждом экране (DRY), сделайте свой виджет. Экраны тогда пишут одну строку: `AppNetworkImage(url: game.coverUrl)`.

```{.dart file="uikit/lib/src/app_network_image.dart"}
/// Картинка из сети с кэшем, заглушкой и скруглением.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({super.key, required this.url, this.radius = 12, this.width, this.height});
  final String url;
  final double radius;
  final double? width, height;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CachedNetworkImage(
          imageUrl: url, width: width, height: height, fit: BoxFit.cover,
          placeholder: (_, __) => const ColoredBox(color: AppColors.inputBg),
          errorWidget: (_, __, ___) => const ColoredBox(
            color: AppColors.inputBg, child: Icon(Icons.broken_image_outlined)),
        ),
      );
}
```

## Заголовки и токен

Если сервер отдаёт картинки только с авторизацией:

```dart
CachedNetworkImage(imageUrl: url, httpHeaders: {'Authorization': 'Bearer $token'})
```

## Очистка кэша

```dart
await CachedNetworkImage.evictFromCache(url);           // одна картинка (например, новый аватар)
await DefaultCacheManager().emptyCache();               // весь кэш — import flutter_cache_manager
```

::: example
Пользователь загрузил **новое фото профиля**, а адрес остался прежним. Приложение покажет старую картинку из кэша. Решение: сбросить кэш этого адреса или добавлять к адресу `?v=<время>`.
:::

## Как доказать эксперту, что кэш работает

1. Откройте экран со списком игр и профиль соперника — картинки загрузились.
2. Включите **авиарежим** на эмуляторе.
3. Закройте приложение полностью и откройте снова, перейдите на те же экраны.
4. Картинки на месте — кэш работает. (Данные списка при этом могут не загрузиться, если они не кэшируются отдельно.)

## Что нужно уметь

- [ ] Показать картинку из сети с заглушкой и ошибкой.
- [ ] Сделать аватар через `CachedNetworkImageProvider` с запасным вариантом.
- [ ] Вынести общий виджет `AppNetworkImage`.
- [ ] Сбросить кэш при смене фото.
- [ ] Показать работу кэша в авиарежиме.
