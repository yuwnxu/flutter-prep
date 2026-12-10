---
id: lib-testing
stage: 3
hours: 3
title: Тесты: flutter_test, MockClient, mocktail
nav: test, expect, group, setUp, MockClient для http, mocktail, тесты ошибок
lead: Модуль Е: 11 тестов сетевого слоя по 0,45 балла. Как устроен тест, как подменить сервер, как проверить успех, ошибку сервера и отсутствие интернета.
---

## Как устроен тест

```dart
import 'package:test/test.dart';          // в Flutter-пакете: package:flutter_test/flutter_test.dart

void main() {
  group('Калькулятор', () {               // группа тестов
    test('складывает два числа', () {     // один тест-кейс
      // Arrange — подготовка
      const a = 2, b = 3;
      // Act — действие
      final result = a + b;
      // Assert — проверка
      expect(result, 5);
    });
  });
}
```

Запуск:

```bash
flutter test                         # все тесты в test/
flutter test test/auth_api_test.dart # один файл
dart test                            # для чистого Dart-пакета (network_layer)
```

Файлы тестов называются `*_test.dart` и лежат в папке `test/` **пакета**, который тестируете.

## Матчеры expect

| Проверка | Код |
|---|---|
| Равно | `expect(x, 5)` / `equals(5)` |
| Тип | `expect(user, isA<UserDto>())` |
| null / не null | `isNull`, `isNotNull` |
| Список | `hasLength(3)`, `contains('a')`, `isEmpty` |
| Строка | `startsWith('Bearer')`, `contains('@')` |
| Исключение (синхронно) | `expect(() => f(), throwsA(isA<ServerException>()))` |
| Исключение (async) | `await expectLater(api.login(...), throwsA(isA<NoInternetException>()))` |
| Поля объекта | `isA<ServerException>().having((e) => e.code, 'code', 500)` |

## setUp и tearDown

```dart
late MockClient client;
late AuthApi api;

setUp(() {           // перед КАЖДЫМ тестом — чистое окружение
  client = MockClient((req) async => http.Response('{}', 200));
  api = AuthApi(HttpApiClient(testConfig, client: client));
});

tearDown(() { /* закрыть ресурсы, если нужно */ });
```

## MockClient: подмена сервера для http

Пакет `http` содержит `package:http/testing.dart` с `MockClient`. Он перехватывает запрос и возвращает ответ, который вы задали, — без настоящего сервера.

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:network_layer/network_layer.dart';
import 'package:test/test.dart';

void main() {
  const config = ApiConfig(baseUrl: 'https://test.local', timeout: Duration(seconds: 2));

  test('login: успешный ответ превращается в модель и идёт на правильный адрес', () async {
    late http.Request sent;                                 // запомним, что отправили
    final client = MockClient((req) async {
      sent = req;
      return http.Response(
        jsonEncode({'token': 'abc', 'user': {'id': 1, 'name': 'Аня'}}), 200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final api = AuthApi(HttpApiClient(config, client: client));

    final result = await api.login('a@a.ru', '123456');

    expect(sent.method, 'POST');
    expect(sent.url.path, '/auth/login');
    expect(jsonDecode(sent.body), {'email': 'a@a.ru', 'password': '123456'});
    expect(result.token, 'abc');
    expect(result.user.name, 'Аня');
  });
}
```

::: tip
В тесте с кириллицей в теле ответа передайте заголовок `charset=utf-8` или используйте `http.Response.bytes(utf8.encode(json), 200)`. Иначе `http.Response` с русскими буквами выбросит ошибку.
:::

## Тест ошибки сервера и отсутствия интернета

```dart
test('ошибка сервера → ServerException с кодом', () async {
  final client = MockClient((_) async => http.Response('{"message":"Неверный пароль"}', 401,
      headers: {'content-type': 'application/json; charset=utf-8'}));
  final api = AuthApi(HttpApiClient(config, client: client));

  await expectLater(
    api.login('a@a.ru', 'bad'),
    throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 401)),
  );
});

test('нет интернета → NoInternetException', () async {
  final client = MockClient((_) async => throw const SocketException('offline')); // import 'dart:io'
  final api = AuthApi(HttpApiClient(config, client: client));

  await expectLater(api.login('a@a.ru', '1'), throwsA(isA<NoInternetException>()));
});
```

## mocktail: подмена любых классов

Когда нужно подменить не HTTP, а свой класс (репозиторий, хранилище), используйте `mocktail` (без генерации кода):

```bash
flutter pub add dev:mocktail
```

```dart
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

test('LoginUseCase сохраняет токен после входа', () async {
  final repo = MockAuthRepository();
  final storage = MockSessionStorage();
  when(() => repo.login(any(), any())).thenAnswer((_) async => const Session(token: 't'));
  when(() => storage.saveToken(any())).thenAnswer((_) async {});

  await LoginUseCase(repo, storage)('a@a.ru', '123456');

  verify(() => storage.saveToken('t')).called(1);   // проверить, что метод вызван
});
```

| mocktail | Что делает |
|---|---|
| `when(() => m.f()).thenReturn(x)` | Синхронный результат |
| `.thenAnswer((_) async => x)` | Future-результат |
| `.thenThrow(Exception())` | Бросить исключение |
| `verify(() => m.f()).called(1)` | Проверить вызов |
| `verifyNever(() => m.f())` | Проверить, что не вызывался |
| `registerFallbackValue(Fake())` | Нужен для `any()` со своими типами |

## Тест виджета (для кругозора)

```dart
testWidgets('кнопка неактивна без текста', (tester) async {
  await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
  final button = tester.widget<FilledButton>(find.byType(FilledButton));
  expect(button.onPressed, isNull);

  await tester.enterText(find.byType(TextField).first, 'a@a.ru');
  await tester.pump();                     // перерисовать
  expect(find.text('a@a.ru'), findsOneWidget);
});
```

## Что считается «тест на запрос» в задании

Для каждого из 11 запросов минимум: **успешный ответ** (статус, модель, адрес и метод). Хорошо добавить ошибку сервера и отсутствие интернета хотя бы для одного запроса — это показывает, что обработка ошибок работает. Список кейсов и шаблон — в [спринте 2](#sprint2).

## Что нужно уметь

- [ ] Написать тест по схеме Arrange — Act — Assert.
- [ ] Использовать `group`, `setUp` и матчеры.
- [ ] Подменить сервер через `MockClient` и проверить метод, адрес, тело.
- [ ] Протестировать ошибку сервера и отсутствие интернета.
- [ ] Подменить свой класс через `mocktail` и проверить вызов.
- [ ] Запустить тесты пакета командой.
