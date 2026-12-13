import 'package:flutter/material.dart';

import '../features/feedback/app_feedback.dart';
import '../l10n/app_zh.dart';
import '../theme/secondary_typography.dart';
import '../theme/tito_buttons.dart';
import '../theme/tito_colors.dart';
import '../theme/tito_typography.dart';
import '../widgets/sticker_card.dart';
import '../widgets/tito_loading_panel.dart';
import '../widgets/tito_snack_bar.dart';
import '../widgets/tito_state_panel.dart';

/// Settings → About: a message form that needs no account. The message goes
/// to the same endpoint as the website and is mirrored into a public GitHub
/// issue; a prefilled issue page is kept for players who prefer GitHub.
class AppFeedbackCard extends StatefulWidget {
  const AppFeedbackCard({
    super.key,
    this.infoLoader,
    this.client,
    this.launcher,
  });

  final Future<AppFeedbackInfo> Function()? infoLoader;
  final AppFeedbackClient? client;
  final Future<bool> Function(Uri uri)? launcher;

  @override
  State<AppFeedbackCard> createState() => _AppFeedbackCardState();
}

class _AppFeedbackCardState extends State<AppFeedbackCard> {
  final _nickname = TextEditingController();
  final _message = TextEditingController();
  late final AppFeedbackClient _client = widget.client ?? AppFeedbackClient();

  AppFeedbackCategory _category = AppFeedbackCategory.bug;
  AppFeedbackInfo? _info;
  AppFeedbackOutcome? _failure;
  bool _sending = false;

  /// Reused while the content stays the same, so a retry after a lost
  /// response is deduplicated by the Worker instead of stored twice.
  String _id = newAppFeedbackId();
  bool _idDirty = false;

  bool get _canSend =>
      !_sending && _info != null && _message.text.trim().length >= 3;

  @override
  void initState() {
    super.initState();
    _nickname.addListener(_contentChanged);
    _message.addListener(_contentChanged);
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    var info = const AppFeedbackInfo();
    try {
      info = await (widget.infoLoader?.call() ?? collectAppFeedbackInfo());
    } catch (_) {
      // The rows are optional; an empty set still lets the player write.
    }
    if (mounted) setState(() => _info = info);
  }

  void _contentChanged() => setState(() => _idDirty = true);

  @override
  void dispose() {
    _nickname.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_canSend) return;
    if (_idDirty) {
      _id = newAppFeedbackId();
      _idDirty = false;
    }
    setState(() {
      _sending = true;
      _failure = null;
    });
    final outcome = await _client.send(
      AppFeedbackSubmission(
        id: _id,
        category: _category,
        nickname: _nickname.text.trim(),
        message: _message.text.trim(),
        info: _info!,
      ),
    );
    if (!mounted) return;
    setState(() {
      _sending = false;
      _failure = outcome == AppFeedbackOutcome.sent ? null : outcome;
    });
    if (outcome == AppFeedbackOutcome.sent) {
      // _message.clear() runs _contentChanged, which rebuilds the card.
      _message.clear();
      showTitoSnackBar(context, AppZh.feedbackSent);
    }
  }

  Future<void> _openGithub() async {
    var opened = false;
    try {
      opened = await (widget.launcher ?? openUriExternally)(
        githubIssueUri(
          category: _category,
          message: _message.text,
          info: _info ?? const AppFeedbackInfo(),
        ),
      );
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      showTitoSnackBar(context, AppZh.feedbackGithubFailed);
    }
  }

  String? get _failureMessage => switch (_failure) {
    null => null,
    AppFeedbackOutcome.rateLimited => AppZh.feedbackFailedBusy,
    AppFeedbackOutcome.invalid => AppZh.feedbackFailedInvalid,
    AppFeedbackOutcome.sent ||
    AppFeedbackOutcome.unavailable => AppZh.feedbackFailedNetwork,
  };

  @override
  Widget build(BuildContext context) {
    final muted = SecondaryTypography.onCard.small12.copyWith(
      color: TitoTypography.mutedColor,
      height: 1.45,
    );
    final label = SecondaryTypography.onCard.body14.copyWith(
      fontWeight: TitoTypography.weight(FontWeight.w800),
    );
    final info = _info;
    return StickerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.feedback_outlined, color: TitoColors.deepBlue),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  AppZh.feedbackTitle,
                  style: SecondaryTypography.onCard.h15.copyWith(
                    fontWeight: TitoTypography.weight(FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(AppZh.feedbackIntro, style: muted),
          const SizedBox(height: 6),
          Text(AppZh.feedbackPublicNotice, style: muted),
          const SizedBox(height: 14),
          Text(AppZh.feedbackCategory, style: label),
          DropdownButton<AppFeedbackCategory>(
            key: const Key('feedback-category'),
            isExpanded: true,
            value: _category,
            items: [
              for (final category in AppFeedbackCategory.values)
                DropdownMenuItem(value: category, child: Text(category.label)),
            ],
            onChanged: _sending
                ? null
                : (value) => setState(() {
                    if (value != null && value != _category) {
                      _category = value;
                      _idDirty = true;
                    }
                  }),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('feedback-nickname'),
            controller: _nickname,
            maxLength: 40,
            decoration: InputDecoration(labelText: AppZh.feedbackNickname),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('feedback-message'),
            controller: _message,
            minLines: 4,
            maxLines: 8,
            maxLength: 2000,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              labelText: AppZh.feedbackMessage,
              hintText: AppZh.feedbackMessageHint,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          Text(AppZh.feedbackDiagnostics, style: label),
          const SizedBox(height: 4),
          if (info == null)
            const TitoInlineLoading()
          else
            for (final line in info.lines) Text(line, style: muted),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TitoPrimaryButton(
                  key: const Key('feedback-send'),
                  label: AppZh.feedbackSend,
                  showArrow: false,
                  expanded: true,
                  onPressed: _canSend ? _send : null,
                ),
              ),
              if (_sending) ...[
                const SizedBox(width: 10),
                const TitoInlineLoading(),
              ],
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('feedback-github'),
            onPressed: _openGithub,
            icon: const Icon(Icons.open_in_new_rounded),
            label: Text(AppZh.feedbackGithub),
          ),
          if (_failure != null) ...[
            const SizedBox(height: 12),
            TitoErrorPanel(
              framed: false,
              title: AppZh.feedbackFailedTitle,
              message: _failureMessage,
              onRetry: _canSend ? _send : null,
            ),
          ],
        ],
      ),
    );
  }
}
