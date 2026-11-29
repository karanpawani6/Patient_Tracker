import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../l10n/l10n.dart';
import '../state/auth_provider.dart';

/// NFR-02: logs the user out after 15 minutes without any interaction.
///
/// How it works:
/// 1. It wraps the whole app, so it sees every tap, mouse move, scroll and
///    key press, and records the time of the latest one.
/// 2. Twice a minute a timer compares "now" with that time. If the gap is
///    longer than the limit and someone is logged in, it logs them out.
///
/// Storing a timestamp and checking it occasionally is cheaper than
/// restarting a timer on every mouse movement.
class InactivityWatcher extends StatefulWidget {
  final Widget child;
  const InactivityWatcher({super.key, required this.child});

  @override
  State<InactivityWatcher> createState() => _InactivityWatcherState();
}

class _InactivityWatcherState extends State<InactivityWatcher> {
  late final AuthProvider _auth;
  late final Timer _timer;
  DateTime _lastActivity = DateTime.now();

  @override
  void initState() {
    super.initState();
    _auth = context.read<AuthProvider>();
    // Logging in counts as activity, so the clock starts fresh.
    _auth.addListener(_markActivity);
    // Key presses do not pass through the pointer Listener below.
    HardwareKeyboard.instance.addHandler(_onKey);
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _check());
  }

  @override
  void dispose() {
    _timer.cancel();
    _auth.removeListener(_markActivity);
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  void _markActivity() => _lastActivity = DateTime.now();

  bool _onKey(KeyEvent event) {
    _markActivity();
    return false; // false = "not handled": the key still reaches text fields.
  }

  void _check() {
    if (!_auth.isSignedIn) return;
    final idleFor = DateTime.now().difference(_lastActivity);
    if (idleFor >= AppConfig.inactivityLimit) {
      _auth.logout(
        reason: L10n.current.inactivityLogout(
          AppConfig.inactivityLimit.inMinutes,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      // translucent: we only observe the events; widgets below still get them.
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _markActivity(),
      onPointerMove: (_) => _markActivity(),
      onPointerHover: (_) => _markActivity(),
      onPointerSignal: (_) => _markActivity(),
      child: widget.child,
    );
  }
}
