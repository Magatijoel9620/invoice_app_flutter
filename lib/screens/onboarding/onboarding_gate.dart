import 'package:flutter/material.dart';

import '../../services/onboarding_service.dart';
import 'onboarding_screen.dart';

/// Displays first-run onboarding only after the authenticated home has passed
/// its existing user-scope, sync/bootstrap, and business-setup gates.
class OnboardingGate extends StatefulWidget {
  const OnboardingGate({super.key, required this.userId, required this.child});

  final String userId;
  final Widget child;

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  late Future<bool> _completionFuture;
  bool _completedThisSession = false;

  @override
  void initState() {
    super.initState();
    _completionFuture = OnboardingService().isCompleted(widget.userId);
  }

  @override
  void didUpdateWidget(covariant OnboardingGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) {
      _completedThisSession = false;
      _completionFuture = OnboardingService().isCompleted(widget.userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_completedThisSession) return widget.child;

    return FutureBuilder<bool>(
      future: _completionFuture,
      builder: (context, snapshot) {
        // A preference read must never hold up an otherwise-ready app. Keep
        // the shell available while it resolves; if storage is unavailable,
        // show the app and try again on a later launch.
        if (snapshot.hasError || !snapshot.hasData) return widget.child;
        if (snapshot.data == true) return widget.child;

        return OnboardingScreen(
          userId: widget.userId,
          onFinished: () {
            if (mounted) setState(() => _completedThisSession = true);
          },
        );
      },
    );
  }
}
