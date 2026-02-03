import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shows a warning dialog when a compromised (rooted/jailbroken) device
/// is detected. The app will force-exit — no bypass is allowed.
Future<void> showSecurityWarningDialog(BuildContext context) async {
  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: const Text('Security Warning'),
        content: const Text(
          'This device appears to be rooted/jailbroken. '
          'For your security, this app cannot run on compromised devices.',
        ),
        actions: [
          TextButton(
            onPressed: () => SystemNavigator.pop(),
            child: const Text('Exit App'),
          ),
        ],
      ),
    ),
  );
}
