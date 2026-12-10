---
id: lib-image-picker
stage: 3
hours: 2
title: image_picker: камера и галерея
nav: pickImage, камера и галерея, сжатие, отказ в доступе, загрузка на сервер
lead: Фото профиля в спринте 3 стоит 4 балла. Как выбрать фото из галереи или снять камерой, уменьшить его, обработать отказ и отправить на сервер.
---

## Подключение

```bash
flutter pub add image_picker
```

**iOS** — в `ios/Runner/Info.plist` обязательно (иначе приложение упадёт при открытии камеры):

```xml
<key>NSCameraUsageDescription</key>
<string>Камера нужна, чтобы сделать фото профиля</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Галерея нужна, чтобы выбрать фото профиля</string>
```

**Android** — дополнительных прав обычно не нужно: пакет использует системный выбор фото и системное приложение камеры. Если в манифесте уже объявлено `CAMERA` (например, другим пакетом), разрешение придётся запрашивать во время работы.

## Выбор фото

```dart
final picker = ImagePicker();

Future<File?> pickPhoto(ImageSource source) async {
  final XFile? x = await picker.pickImage(
    source: source,             // ImageSource.camera или ImageSource.gallery
    maxWidth: 1024,             // уменьшить: быстрее загрузка и меньше памяти
    maxHeight: 1024,
    imageQuality: 85,           // сжатие JPEG 0–100
    preferredCameraDevice: CameraDevice.front,
  );
  if (x == null) return null;   // пользователь отменил — это не ошибка
  return File(x.path);          // import 'dart:io'
}
```

## Выбор источника: BottomSheet

```dart
Future<void> _changePhoto() async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (c) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(leading: const Icon(Icons.photo_camera), title: const Text('Сделать фото'),
            onTap: () => Navigator.pop(c, ImageSource.camera)),
        ListTile(leading: const Icon(Icons.photo_library), title: const Text('Выбрать из галереи'),
            onTap: () => Navigator.pop(c, ImageSource.gallery)),
      ]),
    ),
  );
  if (source == null) return;
  AppLog.info('ProfileScreen', 'Нажатие', 'Выбор фото: ${source.name}');
  await controller.changePhoto(source);
}
```

## Обработка ошибок и отказа

```dart
Future<void> changePhoto(ImageSource source) async {
  try {
    final file = await _picker.pickPhoto(source);
    if (file == null) return;                         // отмена
    photo.value = file;                               // сразу показать локально
    await _uploadPhoto(file);                         // отправить на сервер
  } on PlatformException catch (e, st) {              // import 'package:flutter/services.dart'
    AppLog.error('ProfileController', 'Ошибка', 'Нет доступа: ${e.code}', e, st);
    Get.snackbar('Нет доступа', 'Разрешите доступ к камере в настройках',
        duration: const Duration(seconds: 5));
  } catch (e, st) {
    AppLog.error('ProfileController', 'Ошибка', 'Фото не загружено', e, st);
  }
}
```

Если нужно **заранее** спросить разрешение и предложить открыть настройки:

```dart
final status = await Permission.camera.request();        // permission_handler
if (status.isPermanentlyDenied) await openAppSettings();
```

Подробно — урок [уведомления и разрешения](#lib-notifications).

## Потеря данных на Android

Если Android выгрузил приложение из памяти, пока была открыта камера, результат можно получить при следующем запуске:

```dart
final LostDataResponse r = await picker.retrieveLostData();
if (!r.isEmpty && r.file != null) { /* восстановить фото */ }
```

Для чемпионата это необязательно, но про это могут спросить.

## Показ и отправка

```dart
Obx(() {
  final local = controller.photo.value;
  return CircleAvatar(
    radius: 48,
    backgroundImage: local != null
        ? FileImage(local)                                       // только что выбранное
        : CachedNetworkImageProvider(controller.user.value!.avatarUrl) as ImageProvider,
  );
});
```

Отправка через `MultipartRequest` — в уроке [http](#lib-http). После загрузки сбросьте кэш старого аватара (урок [кэш картинок](#lib-cached-image)).

## Как это проверяют

- Фото из галереи появилось на экране и **сохранилось** (после перезапуска на месте).
- Фото с камеры работает (на эмуляторе камера показывает виртуальную сцену — этого достаточно).
- Отказ в доступе не роняет приложение и показывает понятное сообщение.
- Отмена выбора ничего не ломает.

## Что нужно уметь

- [ ] Подключить `image_picker` и прописать описания в `Info.plist`.
- [ ] Выбрать фото из галереи и снять камерой с уменьшением размера.
- [ ] Показать выбор источника в `BottomSheet`.
- [ ] Обработать отмену, отказ и ошибку без падения.
- [ ] Показать выбранное фото и отправить его на сервер.
