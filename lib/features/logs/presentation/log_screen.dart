import 'package:defyx_vpn/features/logs/application/log_viewer_notifier.dart';
import 'package:defyx_vpn/features/logs/presentation/log_popup_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// For backward compatibility if someone uses the LogScreen directly
class LogScreen extends ConsumerStatefulWidget {
  const LogScreen({super.key});

  @override
  ConsumerState<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends ConsumerState<LogScreen> {
  @override
  void initState() {
    super.initState();

    // Show logs immediately
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(logsProvider.notifier).showLatest();

      // Start auto-refresh to get new logs
      ref.read(logsProvider.notifier).startAutoRefresh();
      _showLogPopup();
    });
  }

  void _showLogPopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.r),
          ),
          insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: const LogPopupContent(),
        );
      },
    ).then((_) {
      ref.read(logsProvider.notifier).stopAutoRefresh();
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

// Shared entry point for showing the log viewer as a full-screen overlay
void showAppLogsOverlay(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: const Color.fromARGB(13, 0, 0, 0),
          child: const LogScreen(),
        ),
      );
    },
  );
}
