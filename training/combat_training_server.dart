// Local HTTP training server for Combat. Dart SDK only.
// Run: dart run combat_training_server.dart [port]
// Loopback only; fake accounts, in-memory state, not production authentication.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

final users = <String, Map<String, dynamic>>{
  '123': {'id': '123', 'name': 'Анна', 'email': 'anna@example.com'},
};
final passwords = <String, String>{'123': 'test-password'};
final sessions = <String, String>{};
final games = <String, Map<String, dynamic>>{
  '42': {'id': '42', 'title': 'Training Combat', 'category': 'Image',
    'startAt': '2027-01-15T12:00:00.000Z'},
};
final owners = <String, String>{'42': 'demo-host'};
final opponents = <String, String>{};
final statistics = <String, Map<String, int>>{};
var nextUser = 124;
var nextGame = 43;
final random = Random.secure();

Map<String, int> stats(String id) => statistics.putIfAbsent(
    id, () => {'earnings': 0, 'imageWins': 0, 'circleWins': 0, 'scheduledGames': 0});

String issueToken(String id) {
  final token = base64UrlEncode(List<int>.generate(24, (_) => random.nextInt(256)));
  sessions[token] = id;
  return token;
}

class TrainingError implements Exception {
  final int code;
  final String message;
  TrainingError(this.code, this.message);
}

Future<Map<String, dynamic>> readBody(HttpRequest request) async {
  final value = jsonDecode(await utf8.decoder.bind(request).join());
  if (value is! Map<String, dynamic>) {
    throw TrainingError(400, 'Ожидается JSON-объект');
  }
  return value;
}

String field(Map<String, dynamic> body, String key) {
  final value = body[key];
  if (value is! String || value.trim().isEmpty) {
    throw TrainingError(400, 'Необходимо строковое поле $key');
  }
  return value;
}

int intField(Map<String, dynamic> body, String key) {
  final value = body[key];
  if (value is! int || value < 0) {
    throw TrainingError(400, 'Необходимо целое неотрицательное поле $key');
  }
  return value;
}

Future<void> reply(HttpResponse response, int code, [Object? data]) async {
  response.statusCode = code;
  if (code != 204) {
    response.headers.contentType = ContentType.json;
    response.add(utf8.encode(jsonEncode(data ?? <String, dynamic>{})));
  }
  await response.close();
}

Future<void> handle(HttpRequest req) async {
  final method = req.method;
  final path = req.uri.pathSegments;
  final res = req.response;
  if (method == 'GET' && req.uri.path == '/health') {
    return reply(res, 200, {'ok': true, 'api': 'Combat training'});
  }
  if (method == 'POST' && path.length == 2 && path[0] == 'auth' &&
      (path[1] == 'login' || path[1] == 'register')) {
    final body = await readBody(req);
    final email = field(body, 'email').trim().toLowerCase();
    final password = field(body, 'password');
    String? id;
    for (final entry in users.entries) {
      if (entry.value['email'] == email) {
        id = entry.key;
        break;
      }
    }
    if (path[1] == 'register') {
      if (id != null) throw TrainingError(409, 'Пользователь уже существует');
      final name = field(body, 'name');
      final newId = (nextUser++).toString();
      users[newId] = {'id': newId, 'name': name, 'email': email};
      passwords[newId] = password;
      return reply(res, 201, {'token': issueToken(newId), 'user': users[newId]});
    }
    if (id == null || passwords[id] != password) {
      throw TrainingError(401, 'Неверный email или пароль');
    }
    return reply(res, 200, {'token': issueToken(id), 'user': users[id]});
  }
  final header = req.headers.value(HttpHeaders.authorizationHeader) ?? '';
  final token = header.startsWith('Bearer ') ? header.substring(7) : '';
  final currentUser = sessions[token];
  if (currentUser == null) throw TrainingError(401, 'Требуется действующий Bearer-токен');
  if (method == 'POST' && req.uri.path == '/auth/logout') {
    sessions.remove(token);
    return reply(res, 204);
  }
  if (method == 'GET' && req.uri.path == '/training/error') {
    throw TrainingError(500, 'Учебная ошибка сервера');
  }
  if (path.length >= 2 && path[0] == 'users') {
    final id = path[1];
    final user = users[id];
    if (user == null) throw TrainingError(404, 'Пользователь не найден');
    if (path.length == 2 && method == 'GET') return reply(res, 200, user);
    if (path.length == 2 && method == 'PUT') {
      if (currentUser != id) throw TrainingError(403, 'Можно изменять только свой профиль');
      final body = await readBody(req);
      final name = field(body, 'name');
      final email = field(body, 'email').trim().toLowerCase();
      if (users.entries.any((e) => e.key != id && e.value['email'] == email)) {
        throw TrainingError(409, 'Этот email уже используется');
      }
      user['name'] = name;
      user['email'] = email;
      return reply(res, 200, user);
    }
    if (path.length == 3 && path[2] == 'statistics' && method == 'GET') {
      return reply(res, 200, stats(id));
    }
  }
  if (path.length == 1 && path[0] == 'games') {
    if (method == 'GET') return reply(res, 200, games.values.toList());
    if (method == 'POST') {
      final body = await readBody(req);
      final title = field(body, 'title');
      final category = field(body, 'category');
      if (category != 'Image' && category != 'Circle') {
        throw TrainingError(400, 'Категория: Image или Circle');
      }
      final startAt = DateTime.tryParse(field(body, 'startAt'));
      if (startAt == null) throw TrainingError(400, 'Некорректная ISO-дата');
      final id = (nextGame++).toString();
      final game = <String, dynamic>{
        'id': id, 'title': title, 'category': category,
        'startAt': startAt.toUtc().toIso8601String(),
      };
      games[id] = game;
      owners[id] = currentUser;
      final s = stats(currentUser);
      s['scheduledGames'] = s['scheduledGames']! + 1;
      return reply(res, 201, game);
    }
  }
  if (path.length >= 2 && path[0] == 'games') {
    final id = path[1];
    final game = games[id];
    if (game == null) throw TrainingError(404, 'Игра не найдена');
    if (path.length == 2 && method == 'GET') return reply(res, 200, game);
    if (path.length == 3 && path[2] == 'join' && method == 'POST') {
      if (owners[id] == currentUser) throw TrainingError(409, 'Нельзя присоединиться к своей игре');
      if (opponents.containsKey(id) && opponents[id] != currentUser) {
        throw TrainingError(409, 'Место соперника занято');
      }
      opponents[id] = currentUser;
      return reply(res, 200, game);
    }
    if (path.length == 3 && path[2] == 'result' && method == 'POST') {
      if (owners[id] != currentUser && opponents[id] != currentUser) {
        throw TrainingError(403, 'Сначала присоединитесь к игре');
      }
      final body = await readBody(req);
      final score = intField(body, 'score');
      intField(body, 'seconds');
      final s = stats(currentUser);
      s['earnings'] = s['earnings']! + score;
      // Training simplification: positive score counts as one category win.
      if (score > 0) {
        final key = game['category'] == 'Circle' ? 'circleWins' : 'imageWins';
        s[key] = s[key]! + 1;
      }
      return reply(res, 204);
    }
  }
  throw TrainingError(404, 'Маршрут не найден');
}

Future<void> main(List<String> args) async {
  final port = args.isEmpty ? 8080 : int.tryParse(args.first);
  if (port == null || port < 1 || port > 65535) {
    stderr.writeln('Укажите порт от 1 до 65535');
    exitCode = 1;
    return;
  }
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  print('Combat training API: http://127.0.0.1:$port');
  print('Только учебные данные. Остановка: Ctrl+C.');
  await for (final req in server) {
    try {
      await handle(req);
      print('[TrainingServer]: Ответ — ${req.method} ${req.uri.path}');
    } on TrainingError catch (e) {
      stderr.writeln('[TrainingServer]: Ошибка — HTTP ${e.code}');
      await reply(req.response, e.code, {'message': e.message});
    } on FormatException catch (e) {
      stderr.writeln('[TrainingServer]: Ошибка — ${e.runtimeType}');
      await reply(req.response, 400, {'message': 'Некорректный JSON'});
    } catch (e) {
      stderr.writeln('[TrainingServer]: Ошибка — ${e.runtimeType}');
      await reply(req.response, 500, {'message': 'Ошибка учебного сервера'});
    }
  }
}
