import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';

class CopyableLink extends StatefulWidget {
  final String text;

  const CopyableLink({super.key, required this.text});

  @override
  State<CopyableLink> createState() => _CopyableLinkState();
}

class _CopyableLinkState extends State<CopyableLink> {
  /// Takes the tick away again.
  Timer? _untick;
  bool _copied = false;

  @override
  void dispose() {
    _untick?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _copied = true);
    _untick?.cancel();
    _untick = Timer(
      const Duration(seconds: 1),
      () => setState(() => _copied = false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      hint: _copied ? null : l10n.spokenCopies,
      value: _copied ? l10n.spokenCopied : null,
      liveRegion: _copied,
      child: InkWell(
        borderRadius: BorderRadius.circular(8.r),
        onTap: _copy,
        child: Container(
          height: 56.h,
          padding: EdgeInsets.symmetric(vertical: 0.h, horizontal: 15.w),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.text,
                style: TextStyle(fontSize: 14.sp, color: Colors.black),
              ),
              _copied
                  ? Icon(Icons.check_circle, size: 15.w, color: Colors.green)
                  : Icon(Icons.content_copy, size: 15.w, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
