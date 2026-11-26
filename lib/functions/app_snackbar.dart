import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Root messenger key, wired into GetMaterialApp in main.dart.
final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Safe replacement for Get.snackbar.
///
/// Get.snackbar looks up an Overlay from Get.overlayContext, which on recent
/// Flutter versions sits above the Overlay and throws "No Overlay widget
/// found". This uses Flutter's ScaffoldMessenger instead, and falls back to a
/// console print when the app UI is not built yet (e.g. during init).
/// Parameters mirror Get.snackbar so call sites stay unchanged.
void showAppSnackbar(
  String title,
  String message, {
  SnackPosition? snackPosition,
  Duration? duration,
  Color? backgroundColor,
}) {
  final messenger = rootScaffoldMessengerKey.currentState;
  if (messenger == null) {
    debugPrint('[$title] $message');
    return;
  }
  try {
    messenger.showSnackBar(
      SnackBar(
        content: Text('$title: $message'),
        backgroundColor: backgroundColor,
        duration: duration ?? const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  } catch (e) {
    debugPrint('[$title] $message (snackbar failed: $e)');
  }
}
