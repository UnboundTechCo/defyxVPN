import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:defyx_vpn/shared/widgets/app_dialog.dart';
import 'package:defyx_vpn/shared/widgets/app_text_field.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SignOutDialog extends StatelessWidget {
  const SignOutDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const SignOutDialog(),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _ConfirmDialogLayout(
      title: l10n.signOutTitle,
      message: l10n.signOutConfirmation,
      confirmLabel: l10n.signOut,
      onConfirm: () => Navigator.of(context).pop(true),
    );
  }
}

class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const DeleteAccountDialog(),
    );
    return confirmed ?? false;
  }

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _matches(String typed, String word) =>
      typed.trim().toUpperCase() == word.toUpperCase();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final word = l10n.deleteAccountConfirmWord;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) => _ConfirmDialogLayout(
        title: l10n.deleteAccountTitle,
        titleColor: const Color(0xFFEF4444),
        message: l10n.deleteAccountConfirmation,
        confirmLabel: l10n.deleteAccount,
        onConfirm: _matches(value.text, word)
            ? () => Navigator.of(context).pop(true)
            : null,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.deleteAccountTypeToConfirm(word),
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: AppTheme.fontFamily,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
            SizedBox(height: 8.h),
            AppTextField(
              controller: _controller,
              hintText: word,
              size: AppTextFieldSize.small,
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmDialogLayout extends StatelessWidget {
  final String title;
  final Color titleColor;
  final String message;
  final Widget? body;
  final String confirmLabel;
  final VoidCallback? onConfirm;

  const _ConfirmDialogLayout({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.onConfirm,
    this.titleColor = Colors.black87,
    this.body,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppDialog(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18.sp,
              fontFamily: AppTheme.fontFamily,
              fontWeight: FontWeight.w700,
              color: titleColor,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            message,
            style: TextStyle(
              fontSize: 14.sp,
              fontFamily: AppTheme.fontFamily,
              color: Colors.black54,
              height: 1.5,
            ),
          ),
          if (body != null) ...[SizedBox(height: 20.h), body!],
          SizedBox(height: 24.h),
          AppButton(
            label: confirmLabel,
            onPressed: onConfirm,
            isDisabled: onConfirm == null,
            variant: AppButtonVariant.error,
            round: AppButtonRound.medium,
          ),
          SizedBox(height: 8.h),
          AppButton(
            label: l10n.cancel,
            onPressed: () => Navigator.of(context).pop(false),
            variant: AppButtonVariant.secondary,
            round: AppButtonRound.medium,
            autofocus: TvSupport.isTv,
          ),
        ],
      ),
    );
  }
}
