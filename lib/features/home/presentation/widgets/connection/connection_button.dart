import 'package:defyx_vpn/features/home/presentation/widgets/connection/connection_timer.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/pulse_rings.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/shield_button.dart';
import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/shared/widgets/low_frame_rate_ticker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as vpn;

class ConnectionButton extends StatefulWidget {
  final VoidCallback onTap;

  const ConnectionButton({super.key, required this.onTap});

  /// Side of the shield button itself.
  static double get shieldSize => 120.w;

  /// Side of the whole widget (the outermost pulse ring); the shield sits in
  /// its centre.
  static double get outerSize => 350.w;

  /// Distance from the widget's top edge to the bottom tip of the shield.
  static double get shieldBottom => (outerSize + shieldSize) / 2;

  @override
  State<ConnectionButton> createState() => _ConnectionButtonState();
}

class _ConnectionButtonState extends State<ConnectionButton>
    with TickerProviderStateMixin, LowFrameRateTickerProviderStateMixin {
  final AnimationService _animationService = AnimationService();
  late AnimationController _animationController;
  late AnimationController _shieldLoadingController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _shieldRotationAnimation;

  // Responsive dimensions
  late double _buttonSize;
  late double _iconSize;
  late double _animationSize;
  late double _pulseMaxSize;

  @override
  void initState() {
    super.initState();
    _initializeDimensions();
    _setupAnimations();
  }

  void _initializeDimensions() {
    // Base dimensions that scale properly with screen size
    _buttonSize = ConnectionButton.shieldSize;
    _iconSize = 55.w;
    _animationSize = 105.w; // Extra large to completely fill shield
    _pulseMaxSize = ConnectionButton.outerSize;
  }

  void _setupAnimations() {
    // The pulse runs as long as the main screen is open (on Windows for a
    // while after each change of status): at a decorative frame rate. The
    // shield's loading sweep below keeps the display's rate.
    _animationController = AnimationController(
      vsync: lowFrameRateVsync,
      duration: _animationService.adjustDuration(
        const Duration(milliseconds: 2000),
      ),
    );
    _animationService.repeatDecoration(_animationController);

    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _shieldLoadingController = AnimationController(
      vsync: this,
      duration: _animationService.adjustDuration(
        const Duration(milliseconds: 1500),
      ),
    );

    _shieldRotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _shieldLoadingController, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _shieldLoadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final connectionState = ref.watch(vpn.connectionStateProvider);

        _handleShieldAnimation(connectionState.status);
        ref.listen(
          vpn.connectionStateProvider.select((state) => state.status),
          (_, _) => _animationService.repeatDecoration(_animationController),
        );

        // The pulse repaints every frame, and the shield's loading animations
        // while connecting. Their own layers keep the rest of the page (the
        // header, the ad box and its blurred picture) from being repainted
        // with them.
        return RepaintBoundary(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Pulse animation rings
              RepaintBoundary(
                child: PulseRings(pulse: _pulseAnimation, size: _pulseMaxSize),
              ),

              // Main connection button
              ShieldButton(
                onTap: widget.onTap,
                status: connectionState.status,
                rotation: _shieldRotationAnimation,
                size: _buttonSize,
                iconSize: _iconSize,
                animationSize: _animationSize,
              ),

              _buildTimerDisplay(connectionState),
            ],
          ),
        );
      },
    );
  }

  void _handleShieldAnimation(vpn.ConnectionStatus status) {
    switch (status) {
      case vpn.ConnectionStatus.analyzing:
      case vpn.ConnectionStatus.disconnecting:
        _animationService.conditionalRepeat(_shieldLoadingController);
        break;
      default:
        _shieldLoadingController.stop();
    }
  }

  Widget _buildTimerDisplay(vpn.ConnectionState connectionState) {
    final connectedAt = connectionState.connectedAt;
    if (connectionState.status != vpn.ConnectionStatus.connected ||
        connectedAt == null) {
      return const SizedBox.shrink();
    }

    return Positioned(
      bottom: 70.h,
      child: ConnectionTimer(connectedAt: connectedAt),
    );
  }
}
