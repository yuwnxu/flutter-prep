---
id: lib-pdf-url
stage: 3
hours: 1
title: pdfx и url_launcher: документы и ссылки
nav: PDF политики и соглашения из assets, PdfViewPinch, открыть ссылку и почту
lead: В спринте 3 нужно показать политику конфиденциальности и пользовательское соглашение. Как открыть PDF внутри приложения и как открыть ссылку в браузере.
---

## Варианты показа документа

::: idea
В задании есть два документа: политика конфиденциальности и пользовательское соглашение. Пользователь должен иметь возможность их прочитать и согласиться с ними при регистрации. Документ можно показать внутри приложения или открыть ссылкой в браузере.
:::

| Способ | Пакет | Плюсы | Минусы |
|---|---|---|---|
| PDF внутри приложения | `pdfx` | Работает без интернета, не уходим из приложения | Нужно положить PDF в assets |
| PDF через другой просмотрщик | `flutter_pdfview` | Похож на системный | Нативный, иногда проблемы со сборкой |
| Открыть ссылку в браузере | `url_launcher` | Одна строка | Нужен интернет, уходим из приложения |
| Текст на экране | без пакетов | Просто | Если в задании PDF — может не засчитаться |

Читайте формулировку задания: если дан **PDF-файл**, показывайте именно его.

## pdfx: PDF из assets

```bash
flutter pub add pdfx
```

```yaml
flutter:
  assets:
    - assets/docs/
```

Один экран принимает заголовок и путь к файлу. Контроллер документа создаётся в `initState` и освобождается в `dispose`.

```{.dart file="presentation/docs/pdf_screen.dart"}
import 'package:pdfx/pdfx.dart';

/// Экран просмотра PDF-документа из ресурсов приложения.
class PdfScreen extends StatefulWidget {
  const PdfScreen({super.key, required this.title, required this.asset});
  final String title;
  final String asset;            // 'assets/docs/privacy.pdf'
  @override
  State<PdfScreen> createState() => _PdfScreenState();
}

class _PdfScreenState extends State<PdfScreen> {
  late final PdfControllerPinch _controller;

  @override
  void initState() {
    super.initState();
    AppLog.info('PdfScreen', 'Жизненный цикл', 'initState: ${widget.asset}');
    _controller = PdfControllerPinch(document: PdfDocument.openAsset(widget.asset));
  }

  @override
  void dispose() {
    _controller.dispose();
    AppLog.info('PdfScreen', 'Жизненный цикл', 'dispose');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: PdfViewPinch(
          controller: _controller,
          builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
            options: const DefaultBuilderOptions(),
            documentLoaderBuilder: (_) => const Center(child: CircularProgressIndicator()),
            errorBuilder: (_, error) => Center(child: Text('Не удалось открыть документ: $error')),
          ),
        ),
      );
}
```

- `PdfViewPinch` — с масштабированием пальцами; `PdfView` + `PdfController` — постраничное листание.
- Один экран для обоих документов: передаём `title` и путь (DRY).

## Хранение: «прочитал и согласился»

В критериях спринта 3 хранение включает политику и соглашение. Обычно это значит: пользователь ставит галочку «Согласен» на регистрации, ссылки открывают PDF, а факт согласия сохраняется или отправляется на сервер. Уточните у экспертов точную трактовку.

```dart
CheckboxListTile(
  value: agreed,
  onChanged: (v) => setState(() => agreed = v ?? false),
  title: Text.rich(TextSpan(text: 'Я согласен с ', children: [
    TextSpan(
      text: 'политикой конфиденциальности',
      style: const TextStyle(color: AppColors.accent),
      recognizer: _privacyTap,   // TapGestureRecognizer → открыть PdfScreen
    ),
  ])),
)
```

::: tip
Кнопка «Зарегистрироваться» неактивна, пока галочка не стоит: `onPressed: agreed ? _register : null`.
:::

## url_launcher: ссылки, почта, телефон

```bash
flutter pub add url_launcher
```

```dart
import 'package:url_launcher/url_launcher.dart';

Future<void> openLink(String link) async {
  final uri = Uri.parse(link);
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);   // в браузере
  if (!ok) AppLog.error('Links', 'Ошибка', 'Не удалось открыть $link');
}

launchUrl(Uri(scheme: 'mailto', path: 'support@example.ru', query: 'subject=Вопрос'));
launchUrl(Uri(scheme: 'tel', path: '+79990000000'));
```

На Android 11+ для `canLaunchUrl` нужны `<queries>` в манифесте (см. README). Если просто вызываете `launchUrl` и проверяете результат, это не требуется.

## Что нужно уметь

- [ ] Положить PDF в assets и открыть его через `pdfx` с загрузкой и ошибкой.
- [ ] Сделать один экран для политики и соглашения.
- [ ] Связать галочку согласия с кнопкой регистрации.
- [ ] Открыть ссылку, почту и телефон через `url_launcher`.
