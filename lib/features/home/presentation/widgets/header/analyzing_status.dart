import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/analyzing_content.dart';

class AnalyzingStatus extends ConsumerWidget {
  const AnalyzingStatus({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(connectionStateProvider).status;
    final isAnalyzing = status == ConnectionStatus.analyzing;

    return AnimatedSize(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      alignment: AlignmentDirectional.centerStart,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: isAnalyzing ? 1.0 : 0.0,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 300),
          scale: isAnalyzing ? 1.0 : 0.9,
          alignment: Alignment.centerLeft,
          child: isAnalyzing ? AnalyzingContent() : const SizedBox.shrink(),
        ),
      ),
    );
  }
}
