import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Provides connectivity awareness. Shows a banner when offline.
class ConnectivityBanner extends StatefulWidget {
  final Widget child;

  const ConnectivityBanner({super.key, required this.child});

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends State<ConnectivityBanner> {
  late StreamSubscription<List<ConnectivityResult>> _subscription;
  bool _isConnected = true;

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      final connected = results.isNotEmpty &&
          !results.every((r) => r == ConnectivityResult.none);
      if (mounted && connected != _isConnected) {
        setState(() => _isConnected = connected);
      }
    });
  }

  Future<void> _checkConnectivity() async {
    try {
      final results = await Connectivity().checkConnectivity();
      if (mounted) {
        setState(() {
          _isConnected = results.isNotEmpty &&
              !results.every((r) => r == ConnectivityResult.none);
        });
      }
    } catch (_) {
      // Fallback: assume connected
      if (mounted) {
        setState(() => _isConnected = true);
      }
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: _isConnected ? 0 : 36,
          child: _isConnected
              ? const SizedBox.shrink()
              : Material(
                  color: colorScheme.error,
                  child: const SizedBox(
                    width: double.infinity,
                    height: 36,
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.wifi_off, color: Colors.white, size: 16),
                          SizedBox(width: 8),
                          Text(
                            'No internet — quiz generation unavailable',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
        Expanded(child: widget.child),
      ],
    );
  }
}

/// A simple connectivity-aware mixin for checking connectivity before actions.
mixin ConnectivityCheck {
  Future<bool> isOnline() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.isNotEmpty &&
          !results.every((r) => r == ConnectivityResult.none);
    } catch (_) {
      return true; // Fallback: assume connected
    }
  }
}
