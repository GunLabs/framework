import 'package:flutter/material.dart';
import '../../services/sp_service.dart';
import '../splash/studio_splash_screen.dart';

typedef OnFrameworkSplashLoad = Future<void> Function();

class FrameworkSplashPage extends StatelessWidget {
  final OnFrameworkSplashLoad onLoad;
  final VoidCallback onCompleted;

  const FrameworkSplashPage({
    super.key,
    required this.onLoad,
    required this.onCompleted
  });

  Future<void> _init() async {
    await SpService.instance.init();
    await onLoad();
  }

  @override
  Widget build(BuildContext context) {
    return StudioSplashScreen(
      onInitialization: _init,
      onFinished: onCompleted,
    );
  }
}