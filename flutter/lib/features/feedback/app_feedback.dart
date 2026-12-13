import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_locale.dart';
import '../../l10n/app_zh.dart';
import '../app_update/app_update_service.dart';

/// What the player is sending. The wire values match the website's feedback
/// form so both end up under the same GitHub issue labels.
enum AppFeedbackCategory {
  bug('bug'),
  idea('idea'),
  other('other');

  const AppFeedbackCategory(this.wireValue);
  final String wireValue;

  String get label => switch (this) {
    AppFeedbackCategory.bug => AppZh.feedbackCategoryBug,
    AppFeedbackCategory.idea => AppZh.feedbackCategoryIdea,
    AppFeedbackCategory.other => AppZh.feedbackCategoryOther,
  };
}

/// Manufacturer, model and Android release of the device the App runs on.
class AppFeedbackDevice {
  const AppFeedbackDevice({
    this.device = '',
    this.androidVersion = '',
    this.sdkInt,
  });

  final String device;
  final String androidVersion;
  final int? sdkInt;

  /// Tolerates a number where a string was expected: the host side is Kotlin,
  /// and losing a row must never break the form.
  static AppFeedbackDevice? fromMap(Object? map) {
    if (map is! Map) return null;
    String? text(String key) {
      final value = map[key];
      return value is String
          ? value
          : value is num
          ? '$value'
          : null;
    }

    final sdk = map['sdkInt'];
    return AppFeedbackDevice(
      device: text('device') ?? '',
      androidVersion: text('androidVersion') ?? '',
      sdkInt: sdk is num ? sdk.toInt() : null,
    );
  }
}

/// Reads the device class through the host's update channel. Nothing here
/// identifies the player: no serial, Android ID or account.
class AppFeedbackPlatform {
  const AppFeedbackPlatform();

  static const channel = MethodChannel('com.tito.titodex/app_update');

  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<AppFeedbackDevice?> device() async {
    if (!supported) return null;
    try {
      return AppFeedbackDevice.fromMap(
        await channel.invokeMapMethod<String, dynamic>('device'),
      );
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}

/// Everything the feedback form attaches on its own. It is build identity
/// and device class only; saves, party, trainer name and identifiers never
/// leave the device through this path.
class AppFeedbackInfo {
  const AppFeedbackInfo({
    this.version = '',
    this.channel,
    this.device = '',
    this.androidVersion = '',
    this.sdkInt,
    this.language = 'zh',
  });

  /// `<versionName>+<versionCode>`, for example `0.9.27-offline+227`.
  final String version;

  /// `lite` or `offline`; null when the installed build is unknown.
  final String? channel;
  final String device;
  final String androidVersion;
  final int? sdkInt;
  final String language;

  /// `<versionName>` without the build number, as the Worker expects it.
  String get versionName => version.split('+').first;

  String get channelLabel => channel == 'offline'
      ? AppZh.feedbackChannelOffline
      : AppZh.feedbackChannelLite;

  String get languageLabel =>
      language == 'en' ? 'English' : AppZh.feedbackLanguageZh;

  /// What the Worker receives: ASCII regardless of the UI language.
  String get systemData => androidVersion.isEmpty
      ? ''
      : 'Android $androidVersion${sdkInt == null ? '' : ' (API $sdkInt)'}';

  String get system => androidVersion.isEmpty
      ? ''
      : 'Android $androidVersion${sdkInt == null ? '' : AppZh.feedbackParen('API $sdkInt')}';

  /// Localized `label：value` rows, shown to the player before sending.
  List<String> get lines => [
    if (version.isNotEmpty)
      '${AppZh.feedbackVersion}${AppZh.feedbackColon}$version'
          '${AppZh.feedbackParen(channelLabel)}',
    if (device.isNotEmpty)
      '${AppZh.feedbackDevice}${AppZh.feedbackColon}$device',
    if (system.isNotEmpty)
      '${AppZh.feedbackSystem}${AppZh.feedbackColon}$system',
    '${AppZh.feedbackLanguage}${AppZh.feedbackColon}$languageLabel',
  ];

  /// The `app` object of the feedback request. Empty values are omitted so
  /// the Worker never stores a placeholder.
  Map<String, String> toJson() => {
    if (version.isNotEmpty) 'version': version,
    if (channel != null) 'channel': channel!,
    if (device.isNotEmpty) 'device': device,
    if (systemData.isNotEmpty) 'system': systemData,
    'language': language,
  };
}

Future<AppFeedbackInfo> collectAppFeedbackInfo({
  AppFeedbackPlatform? platform,
}) async {
  AppFeedbackDevice? device;
  try {
    await appUpdateService.load();
    device = await (platform ?? const AppFeedbackPlatform()).device();
  } catch (_) {
    // A missing value only shortens the attached rows; sending still works.
  }
  final installed = appUpdateService.installed;
  return AppFeedbackInfo(
    version: installed == null
        ? ''
        : '${installed.version}+${installed.buildNumber}',
    channel: installed == null
        ? null
        : (installed.offline ? 'offline' : 'lite'),
    device: device?.device ?? '',
    androidVersion: device?.androidVersion ?? '',
    sdkInt: device?.sdkInt,
    language: AppLocale.instance.isEnglish ? 'en' : 'zh',
  );
}

/// Random UUID v4. The Worker treats it as the idempotency key, so retrying
/// the same message must reuse it.
String newAppFeedbackId() {
  final random = Random.secure();
  final bytes = Uint8List.fromList([
    for (var i = 0; i < 16; i++) random.nextInt(256),
  ]);
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0'));
  final value = hex.join();
  return '${value.substring(0, 8)}-${value.substring(8, 12)}-'
      '${value.substring(12, 16)}-${value.substring(16, 20)}-'
      '${value.substring(20)}';
}

/// One message plus the context the App adds by itself.
class AppFeedbackSubmission {
  AppFeedbackSubmission({
    required this.category,
    required this.message,
    required this.info,
    this.nickname = '',
    String? id,
  }) : id = id ?? newAppFeedbackId();

  final String id;
  final AppFeedbackCategory category;
  final String nickname;
  final String message;
  final AppFeedbackInfo info;

  Map<String, Object?> toJson() => {
    'id': id,
    'path': '/app',
    'category': category.wireValue,
    'nickname': nickname,
    'message': message,
    'app': info.toJson(),
  };
}

enum AppFeedbackOutcome { sent, rateLimited, invalid, unavailable }

/// Posts to the same endpoint as the website. The Worker stores the message
/// first and mirrors it into a public GitHub issue from its own outbox, so
/// `sent` only means the message was accepted, not that the issue exists yet.
class AppFeedbackClient {
  AppFeedbackClient({http.Client Function()? clientFactory})
    : _clientFactory = clientFactory ?? http.Client.new;

  static final endpoint = Uri.https('feedback.tito.cafe', '/api/feedback');

  final http.Client Function() _clientFactory;

  Future<AppFeedbackOutcome> send(AppFeedbackSubmission submission) async {
    final client = _clientFactory();
    try {
      final response = await client
          .post(
            endpoint,
            headers: {
              'Content-Type': 'application/json',
              // Marks the request as coming from the App: it has no browser
              // Origin the Worker could check instead.
              'X-TitoDex-App': submission.info.versionName,
            },
            body: jsonEncode(submission.toJson()),
          )
          .timeout(const Duration(seconds: 20));
      return switch (response.statusCode) {
        >= 200 && < 300 => AppFeedbackOutcome.sent,
        429 => AppFeedbackOutcome.rateLimited,
        >= 400 && < 500 => AppFeedbackOutcome.invalid,
        _ => AppFeedbackOutcome.unavailable,
      };
    } catch (_) {
      return AppFeedbackOutcome.unavailable;
    } finally {
      client.close();
    }
  }
}

/// The prefilled new-issue page, for players who prefer GitHub directly.
Uri githubIssueUri({
  required AppFeedbackCategory category,
  required String message,
  required AppFeedbackInfo info,
}) => Uri.https('github.com', 'Tito-XD/tito-dex/issues/new', {
  'title': AppZh.feedbackGithubTitle(category.label),
  'body': [
    if (message.trim().isNotEmpty) message.trim(),
    '---',
    ...info.lines,
  ].join('\n'),
});

Future<bool> openUriExternally(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);
