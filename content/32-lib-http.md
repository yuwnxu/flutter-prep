---
id: lib-http
stage: 3
hours: 3
title: http и dio: запросы к REST API
nav: GET, POST, заголовки, токен, JSON, кириллица, таймаут, ошибки
lead: Как отправить запрос на сервер и разобрать ответ. Пакет http по шагам, отличия dio, работа с токеном, кодировкой и ошибками. Основа сетевого слоя спринта 2.
---

## REST за 2 минуты

| Метод | Смысл | Пример в проекте |
|---|---|---|
| `GET` | Получить | Список игр, профиль, статистика |
| `POST` | Создать или выполнить действие | Регистрация, вход, создание игры, результат |
| `PUT` / `PATCH` | Изменить | Изменить профиль |
| `DELETE` | Удалить | Выход (иногда) |

Ответ сервера: **код** (`200` ок, `201` создано, `400` ошибка данных, `401` нет авторизации, `404` не найдено, `500` ошибка сервера) и **тело** (обычно JSON).

Документацию API (Swagger) дают организаторы: там адреса, поля запросов и примеры ответов. Читайте её до написания кода.

## Первый запрос

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<List<dynamic>> fetchGames() async {
  final uri = Uri.parse('https://api.example.ru/games');
  final response = await http.get(uri, headers: {'Accept': 'application/json'});
  if (response.statusCode != 200) {
    throw Exception('Ошибка ${response.statusCode}');
  }
  final body = utf8.decode(response.bodyBytes);  // кириллица без «кракозябр»
  return jsonDecode(body) as List<dynamic>;
}
```

::: warn
`response.body` декодирует текст по заголовку `charset`. Если сервер его не прислал, русские буквы превратятся в `Ð¿Ñ€Ð¸...`. Всегда используйте `utf8.decode(response.bodyBytes)`.
:::

## POST с JSON

```dart
final response = await http.post(
  Uri.parse('$baseUrl/auth/login'),
  headers: {'Content-Type': 'application/json'},   // без этого сервер может не понять тело
  body: jsonEncode({'email': email, 'password': password}),
);
final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
final token = json['token'] as String;
```

## Параметры в адресе

```dart
final uri = Uri.parse('$baseUrl/games').replace(queryParameters: {
  'page': '1',            // значения — строки
  'status': 'scheduled',
});
// https://api.example.ru/games?page=1&status=scheduled
```

## Токен авторизации

После входа сервер выдаёт токен. Его отправляют в каждом запросе в заголовке:

```dart
headers: {
  'Content-Type': 'application/json',
  'Authorization': 'Bearer $token',
}
```

Токен хранится в `flutter_secure_storage` или `shared_preferences` (урок [хранение](#lib-storage)), а в сетевом клиенте — в поле, которое устанавливается методом `setToken`.

## Один Client на всё приложение

```dart
final client = http.Client();
await client.get(uri);
await client.post(uri, body: ...);
client.close();   // когда больше не нужен
```

Переиспользование соединения быстрее, а главное — `Client` можно **подменить в тестах** на `MockClient` (урок [тесты](#lib-testing)). Поэтому сетевой класс принимает `http.Client` в конструкторе.

## Таймаут и ошибки

```dart
try {
  final r = await client.get(uri).timeout(const Duration(seconds: 15));
  ...
} on SocketException {                  // import 'dart:io' — нет интернета
  throw const NoInternetException();
} on http.ClientException {             // соединение не установлено
  throw const NoInternetException();
} on TimeoutException {                 // import 'dart:async'
  throw const TimeoutApiException();
} on FormatException {                  // сервер вернул не JSON
  throw const ParseException();
}
```

Задание требует: нет интернета → **вернуть ошибку**, ошибка сервера → **вернуть ошибку**, а интерфейс показывает её 5 секунд. Полная реализация единого обработчика `_send` — в [спринте 2](#sprint2).

## Загрузка файла (фото профиля)

```dart
final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/profile/photo'))
  ..headers['Authorization'] = 'Bearer $token'
  ..files.add(await http.MultipartFile.fromPath('photo', file.path));
final streamed = await client.send(request);
final response = await http.Response.fromStream(streamed);
```

Имя поля (`photo`) берите из документации API.

## dio: когда и чем отличается

```dart
final dio = Dio(BaseOptions(
  baseUrl: 'https://api.example.ru',
  connectTimeout: const Duration(seconds: 10),
  receiveTimeout: const Duration(seconds: 15),
  headers: {'Accept': 'application/json'},
));

dio.interceptors.add(InterceptorsWrapper(
  onRequest: (o, h) { o.headers['Authorization'] = 'Bearer $token'; h.next(o); },
  onError: (e, h) { AppLog.error('Dio', 'Ошибка', '${e.requestOptions.path}: ${e.message}'); h.next(e); },
));

final r = await dio.get('/games', queryParameters: {'page': 1});
final data = r.data;            // уже разобранный JSON
```

| | `http` | `dio` |
|---|---|---|
| Размер и простота | Минимальный | Больше возможностей |
| JSON | Вручную `jsonDecode` | Автоматически |
| Перехватчики (токен, логи) | Пишете обёртку | Встроены |
| Ошибки | Исключения Dart | `DioException` с типом |
| Тесты | `MockClient` из коробки | Нужен мок адаптера или `mocktail` |

На чемпионате берите тот, который знаете. Главное — **спрятать** пакет за своей абстракцией `ApiClient`, чтобы остальной код не зависел от выбора.

## Модель из JSON

```dart
class GameDto {
  GameDto({required this.id, required this.title, required this.startAt});
  final int id;
  final String title;
  final DateTime startAt;

  factory GameDto.fromJson(Map<String, dynamic> j) => GameDto(
        id: j['id'] as int,
        title: j['title'] as String? ?? '',
        startAt: DateTime.parse(j['start_at'] as String),
      );
}

final games = (jsonDecode(body) as List).map((e) => GameDto.fromJson(e as Map<String, dynamic>)).toList();
```

Подробно JSON разобран в уроке [асинхронность и JSON](#dart-async).

## Что нужно уметь

- [ ] Отправить GET и POST с JSON, заголовками и токеном.
- [ ] Правильно декодировать кириллицу.
- [ ] Обработать нет интернета, таймаут, ошибку сервера и битый JSON.
- [ ] Принимать `http.Client` в конструкторе, чтобы тестировать.
- [ ] Отправить файл через `MultipartRequest`.
- [ ] Объяснить разницу между `http` и `dio`.
