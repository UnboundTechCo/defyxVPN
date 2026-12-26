import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/application/assistant_preferences_provider.dart';
import 'package:defyx_vpn/features/support/application/support_draft_provider.dart';
import 'package:defyx_vpn/features/support/domain/support_desk.dart';
import 'package:defyx_vpn/features/support/domain/support_draft.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_choices.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_message_box.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' show DateFormat;

/// The support form: the topic, its quick questions one at a time, then one
/// message with everything. What is picked stays on top; a tap takes it
/// back. This device is picked already, unless its details aren't shared.
class ChatQuestionForm extends ConsumerWidget {
  const ChatQuestionForm({super.key, required this.desk, required this.onSend});

  final SupportDesk desk;
  final Future<bool> Function(String text, {ChatForm? form}) onSend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final draft = ref.watch(supportDraftProvider);
    final notifier = ref.read(supportDraftProvider.notifier);
    final topic = draft.topic;
    final device = ref.watch(chatDeviceProvider).valueOrNull;
    final shares = ref.watch(assistantPreferencesProvider).shareDetails;
    if (topic == null) {
      return ChatChoices(
        key: const ValueKey('chat-form'),
        question: l10n.supportFormTopic,
        choices: [
          for (final topic in desk.topics)
            (topic.value, topic.label.of(locale.languageCode)),
        ],
        onPick: (value) => notifier.pickTopic(
          desk.topics.firstWhere((topic) => topic.value == value),
          platform: shares ? device?.platform : null,
        ),
      );
    }
    final next = draft.next(desk);
    return Column(
      key: const ValueKey('chat-form'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            ChatOption(
              key: const ValueKey('chat-picked-topic'),
              label: topic.label.of(locale.languageCode),
              picked: true,
              onTap: notifier.dropTopic,
            ),
            for (final field in topic.fields)
              for (final (value, label) in _choices(field, locale))
                if (draft.details[field.key] == value)
                  ChatOption(
                    key: ValueKey('chat-picked-${field.key}'),
                    label: label,
                    picked: true,
                    onTap: () => notifier.unpick(field.key),
                  ),
          ],
        ),
        SizedBox(height: 14.h),
        if (next != null)
          ChatChoices(
            key: ValueKey('chat-field-${next.key}'),
            question: next.label.of(locale.languageCode),
            choices: _choices(next, locale),
            onPick: (value) => notifier.pick(next.key, value),
            skip: l10n.supportFormSkip,
            onSkip: () => notifier.skip(next.key),
          )
        else ...[
          const _Hints(),
          SizedBox(height: 10.h),
          ChatMessageBox(
            onSend: (text) => onSend(text, form: draft.form),
            min: minQuestionLength,
            lines: 4,
          ),
        ],
      ],
    );
  }

  List<(Object, String)> _choices(DeskField field, Locale locale) =>
      field.options.isNotEmpty
      ? [
          for (final option in field.options)
            (option.value, option.label.of(locale.languageCode)),
        ]
      : [
          for (final item in desk.recent[field.key] ?? const <DeskRecent>[])
            (item.id, _recentLabel(item, locale)),
        ];

  /// "#12 · 12 EUR · 17/12/2026".
  static String _recentLabel(DeskRecent item, Locale locale) => [
    '#${item.id}',
    if (item.what.isNotEmpty) item.what,
    if (item.at case final at?)
      DateFormat.yMd(locale.toString()).format(at.toLocal()),
  ].join(' · ');
}

/// What makes one message enough, over the text field.
class _Hints extends StatelessWidget {
  const _Hints();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    TextStyle style(Color color) =>
        TextStyle(color: color, fontSize: 12.sp, height: 1.5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.supportFormHints, style: style(ChatColors.ink)),
        for (final hint in [
          l10n.supportFormHintWhat,
          l10n.supportFormHintError,
          l10n.supportFormHintTried,
        ])
          Text('•  $hint', style: style(ChatColors.inkMuted)),
      ],
    );
  }
}
