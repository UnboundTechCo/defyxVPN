import 'package:defyx_vpn/features/home/presentation/widgets/connection/connection_timer.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/pulse_rings.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/shield_button.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/platform/animation_service.dart';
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
    with TickerProviderStateMixin {
  final AnimationService _animationService = AnimationService();
  late AnimationController _animationController;
  late AnimationController _shieldLoadingController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _shieldRotationAnimation;

  final ConnectionTimer _timer = ConnectionTimer();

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
    _timer
      ..load()
      ..addListener(_handleTimerTick);
  }

  void _initializeDimensions() {
    // Base dimensions that scale properly with screen size
    _buttonSize = ConnectionButton.shieldSize;
    _iconSize = 55.w;
    _animationSize = 105.w; // Extra large to completely fill shield
    _pulseMaxSize = ConnectionButton.outerSize;
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: _animationService.adjustDuration(
        const Duration(milliseconds: 2000),
      ),
    );
    _animationService.conditionalRepeat(_animationController, reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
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
    _timer.dispose();
    _animationController.dispose();
    _shieldLoadingController.dispose();
    super.dispose();
  }

  void _handleTimerTick() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final connectionState = ref.watch(vpn.connectionStateProvider);

        // Handle timer based on connection status
        _handleTimerState(connectionState.status);

        return Stack(
          alignment: Alignment.center,
          children: [
            // Pulse animation rings
            PulseRings(
              animation: _animationController,
              pulse: _pulseAnimation,
              size: _pulseMaxSize,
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

            // Timer display
            _buildTimerDisplay(connectionState.status),
          ],
        );
      },
    );
  }

  void _handleTimerState(vpn.ConnectionStatus status) {
    switch (status) {
      case vpn.ConnectionStatus.connected:
        if (!_timer.isRunning) {
          _timer.start();
        }
        _shieldLoadingController.stop();
        break;
      case vpn.ConnectionStatus.disconnected:
        if (_timer.isRunning) {
          _timer.stop();
        }
        if (_timer.seconds > 0) {
          _timer.reset();
        }
        _shieldLoadingController.stop();
        break;
      case vpn.ConnectionStatus.loading:
        _shieldLoadingController.stop();
        break;
      case vpn.ConnectionStatus.analyzing:
        _animationService.conditionalRepeat(_shieldLoadingController);
        break;
      case vpn.ConnectionStatus.disconnecting:
        if (_timer.isRunning) {
          _timer.stop();
        }
        _animationService.conditionalRepeat(_shieldLoadingController);
        break;
      default:
        if (_timer.isRunning) {
          _timer.stop();
        }
        _shieldLoadingController.stop();
    }
  }

  Widget _buildTimerDisplay(vpn.ConnectionStatus status) {
    if (status != vpn.ConnectionStatus.connected) {
      return const SizedBox.shrink();
    }

    return Positioned(
      bottom: 70.h,
      child: Text(
        _timer.formattedTime,
        style: TextStyle(
          color: Colors.white,
          fontSize: 16.sp,
          fontFamily: AppTheme.fontFamily,
          fontWeight: FontWeight.w500,
          letterSpacing: 2.0,
        ),
      ),
    );
  }
}
