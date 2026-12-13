import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:titodex/features/feedback/app_feedback.dart';
import 'package:titodex/l10n/app_locale.dart';
import 'package:titodex/l10n/app_zh.dart';
import 'package:titodex/theme/app_visual_style.dart';
import 'package:titodex/theme/tito_buttons.dart';
import 'package:titodex/theme/tito_theme.dart';
import 'package:titodex/widgets/app_feedback_card.dart';

const offline = AppFeedbackInfo(
  version: '0.9.27-offline+227',
  channel: 'offline',
  device: 'anbernic RG40XXH',
  androidVersion: '13',
  sdkInt: 33,
);

/// Replies with a fixed status and keeps every request for assertions.
class RecordingClient extends http.BaseClient {
  RecordingClient([this.status = 201]);

  int status;
  final requests = <http.Request>[];
  Object? failure;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request as http.Request);
    if (failure != null) throw failure!;
    return http.StreamedResponse(const Stream.empty(), status);
  }
}

Map<String, Object?> bodyOf(http.Request request) =>
    jsonDecode(request.body) as Map<String, Object?>;

Future<void> pumpCard(
  WidgetTester tester, {
  required RecordingClient client,
  Future<bool> Function(Uri uri)? launcher,
  AppUiLanguage language = AppUiLanguage.zh,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTitoTheme(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: AppFeedbackCard(
            infoLoader: () async => offline,
            client: AppFeedbackClient(clientFactory: () => client),
            launcher: launcher,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

TitoPrimaryButton sendButton(WidgetTester tester) =>
    tester.widget<TitoPrimaryButton>(find.byKey(const Key('feedback-send')));

/// The card is taller than the test surface; scroll a control into view
/// before tapping it.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

/// Lets the "sent" toast finish its timer so no timer outlives the test.
Future<void> drainToast(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // appVisualStyle.setStyle persists through SharedPreferences.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('feedback ids are distinct UUID v4 values the Worker can key on', () {
    final pattern = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );
    final ids = {for (var i = 0; i < 50; i++) newAppFeedbackId()};
    expect(ids, hasLength(50));
    for (final id in ids) {
      expect(id, matches(pattern));
    }
  });

  test('submission carries the app marker, category and diagnostics', () async {
    final client = RecordingClient();
    final submission = AppFeedbackSubmission(
      id: '6f1c2f80-9f3a-4c6b-9a3d-2b6f5d0c1111',
      category: AppFeedbackCategory.bug,
      nickname: '小智',
      message: '离线包第一次解包卡在 90%。',
      info: offline,
    );
    expect(
      await AppFeedbackClient(clientFactory: () => client).send(submission),
      AppFeedbackOutcome.sent,
    );
    final request = client.requests.single;
    expect(request.url.host, 'feedback.tito.cafe');
    expect(request.url.path, '/api/feedback');
    expect(request.headers['X-TitoDex-App'], '0.9.27-offline');
    expect(bodyOf(request), {
      'id': '6f1c2f80-9f3a-4c6b-9a3d-2b6f5d0c1111',
      'path': '/app',
      'category': 'bug',
      'nickname': '小智',
      'message': '离线包第一次解包卡在 90%。',
      'app': {
        'version': '0.9.27-offline+227',
        'channel': 'offline',
        'device': 'anbernic RG40XXH',
        'system': 'Android 13 (API 33)',
        'language': 'zh',
      },
    });
  });

  test('unknown diagnostics are omitted instead of sent as placeholders', () {
    expect(const AppFeedbackInfo().toJson(), {'language': 'zh'});
    expect(AppFeedbackDevice.fromMap('not a map'), isNull);
    final partial = AppFeedbackDevice.fromMap({
      'device': 'Pixel 8',
      'androidVersion': 15,
    })!;
    expect(partial.device, 'Pixel 8');
    expect(partial.androidVersion, '15');
    expect(partial.sdkInt, isNull);
  });

  test('service responses map to the four player-facing outcomes', () async {
    const cases = <int, AppFeedbackOutcome>{
      201: AppFeedbackOutcome.sent,
      200: AppFeedbackOutcome.sent,
      429: AppFeedbackOutcome.rateLimited,
      400: AppFeedbackOutcome.invalid,
      403: AppFeedbackOutcome.invalid,
      503: AppFeedbackOutcome.unavailable,
    };
    for (final entry in cases.entries) {
      final client = RecordingClient(entry.key);
      final outcome = await AppFeedbackClient(clientFactory: () => client).send(
        AppFeedbackSubmission(
          category: AppFeedbackCategory.other,
          message: '谢谢！',
          info: offline,
        ),
      );
      expect(outcome, entry.value, reason: 'HTTP ${entry.key}');
    }
    final failing = RecordingClient()..failure = http.ClientException('down');
    expect(
      await AppFeedbackClient(clientFactory: () => failing).send(
        AppFeedbackSubmission(
          category: AppFeedbackCategory.other,
          message: '谢谢！',
          info: offline,
        ),
      ),
      AppFeedbackOutcome.unavailable,
    );
  });

  test('the GitHub page is prefilled with the category and diagnostics', () {
    final uri = githubIssueUri(
      category: AppFeedbackCategory.idea,
      message: '希望支持珍珠钻石复刻。',
      info: offline,
    );
    expect(uri.host, 'github.com');
    expect(uri.path, '/Tito-XD/tito-dex/issues/new');
    expect(uri.queryParameters['title'], AppZh.feedbackGithubTitle('一个想法'));
    final body = uri.queryParameters['body']!;
    expect(body, contains('希望支持珍珠钻石复刻。'));
    expect(body, contains('版本：0.9.27-offline+227（Offline）'));
    expect(body, contains('设备：anbernic RG40XXH'));
  });

  testWidgets('the card shows what will be public and what is attached', (
    tester,
  ) async {
    await pumpCard(tester, client: RecordingClient());
    expect(find.text(AppZh.feedbackPublicNotice), findsOneWidget);
    expect(find.text('版本：0.9.27-offline+227（Offline）'), findsOneWidget);
    expect(find.text('设备：anbernic RG40XXH'), findsOneWidget);
    expect(find.text('系统：Android 13（API 33）'), findsOneWidget);
    expect(find.text('语言：简体中文'), findsOneWidget);
    expect(sendButton(tester).onPressed, isNull);
  });

  testWidgets('a valid message is sent once and the form clears', (
    tester,
  ) async {
    final client = RecordingClient();
    await pumpCard(tester, client: client);
    await tester.enterText(find.byKey(const Key('feedback-nickname')), '小智');
    await tester.enterText(
      find.byKey(const Key('feedback-message')),
      '离线包第一次解包卡在 90%。',
    );
    await tester.pump();
    expect(sendButton(tester).onPressed, isNotNull);

    await tapVisible(tester, find.byKey(const Key('feedback-send')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(client.requests, hasLength(1));
    final body = bodyOf(client.requests.single);
    expect(body['category'], 'bug');
    expect(body['nickname'], '小智');
    expect(body['message'], '离线包第一次解包卡在 90%。');
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('feedback-message')))
          .controller!
          .text,
      isEmpty,
    );
    expect(find.text(AppZh.feedbackSent), findsOneWidget);
    expect(find.byKey(const ValueKey('tito-error-retry')), findsNothing);
    await drainToast(tester);
  });

  testWidgets('a rejected send keeps the text and retries under the same id', (
    tester,
  ) async {
    final client = RecordingClient(429);
    await pumpCard(tester, client: client);
    await tester.enterText(
      find.byKey(const Key('feedback-message')),
      '提交测试留言。',
    );
    await tester.pump();

    await tapVisible(tester, find.byKey(const Key('feedback-send')));
    await tester.pumpAndSettle();

    expect(find.text(AppZh.feedbackFailedTitle), findsOneWidget);
    expect(find.text(AppZh.feedbackFailedBusy), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('feedback-message')))
          .controller!
          .text,
      '提交测试留言。',
    );
    expect(find.text(AppZh.feedbackSent), findsNothing);

    client.status = 201;
    await tapVisible(tester, find.byKey(const ValueKey('tito-error-retry')));
    await tester.pumpAndSettle();

    expect(client.requests, hasLength(2));
    expect(
      bodyOf(client.requests.last)['id'],
      bodyOf(client.requests.first)['id'],
    );
    expect(find.text(AppZh.feedbackSent), findsOneWidget);
    await drainToast(tester);
  });

  testWidgets('an offline device is told the service was unreachable', (
    tester,
  ) async {
    final client = RecordingClient()
      ..failure = http.ClientException('airplane mode');
    await pumpCard(tester, client: client);
    await tester.enterText(
      find.byKey(const Key('feedback-message')),
      '没有网络时发送。',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('feedback-send')));
    await tester.pumpAndSettle();
    expect(find.text(AppZh.feedbackFailedNetwork), findsOneWidget);
  });

  testWidgets('the GitHub entry opens a prefilled issue page', (tester) async {
    Uri? opened;
    await pumpCard(
      tester,
      client: RecordingClient(),
      launcher: (uri) async {
        opened = uri;
        return true;
      },
    );
    await tester.enterText(
      find.byKey(const Key('feedback-message')),
      '想直接在 GitHub 提交。',
    );
    await tester.pump();
    await tapVisible(tester, find.byKey(const Key('feedback-github')));
    await tester.pumpAndSettle();
    expect(opened!.path, '/Tito-XD/tito-dex/issues/new');
    expect(opened!.queryParameters['body'], contains('想直接在 GitHub 提交。'));
    expect(find.text(AppZh.feedbackGithubFailed), findsNothing);
  });

  for (final style in AppVisualStyle.values) {
    testWidgets(
      '${style.name}: feedback controls fit a narrow handheld with English text',
      (tester) async {
        await appVisualStyle.setStyle(style);
        AppLocale.instance.debugOverride(AppUiLanguage.en);
        addTearDown(() => appVisualStyle.setStyle(AppVisualStyle.classic));
        addTearDown(() => AppLocale.instance.debugOverride(AppUiLanguage.zh));
        tester.view.physicalSize = const Size(480, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final client = RecordingClient();
        await tester.pumpWidget(
          MaterialApp(
            theme: buildTitoTheme(style),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.8)),
              child: Scaffold(
                body: SingleChildScrollView(
                  child: AppFeedbackCard(
                    infoLoader: () async => offline,
                    client: AppFeedbackClient(clientFactory: () => client),
                    launcher: (_) async => true,
                  ),
                ),
              ),
            ),
          ),
        );
        // Solid Plastic keeps a slow surface animation alive, so this uses
        // timed pumps instead of pumpAndSettle, which would never settle.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        expect(find.text(AppZh.feedbackPublicNotice), findsOneWidget);
        expect(find.textContaining('Device: anbernic RG40XXH'), findsOneWidget);
      },
    );
  }
}
