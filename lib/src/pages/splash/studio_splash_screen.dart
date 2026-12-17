import 'package:flutter/material.dart';

import '../../services/log_service.dart';

/// GunLabs 工作室应用的通用启动页。
/// 
/// 通过复杂的代码动画展示工作室 Logo ({G}) 和名称。
/// 支持亮色/暗色模式，并具有边缘呼吸光效。
class StudioSplashScreen extends StatefulWidget {
  /// 要运行的初始化任务（例如：应用启动引导）。
  final Future<void> Function() onInitialization;

  /// 初始化和动画完成后的回调。
  final VoidCallback onFinished;

  /// 显示启动页的最短持续时间。默认为 2 秒。
  final Duration minDuration;

  const StudioSplashScreen({
    super.key,
    required this.onInitialization,
    required this.onFinished,
    this.minDuration = const Duration(seconds: 2),
  });

  @override
  State<StudioSplashScreen> createState() => _StudioSplashScreenState();
}

class _StudioSplashScreenState extends State<StudioSplashScreen> with TickerProviderStateMixin {
  late AnimationController _entranceController;
  late AnimationController _pulseController;

  late Animation<double> _leftBracketPos;
  late Animation<double> _rightBracketPos;
  late Animation<double> _gScale;
  late Animation<double> _gOpacity;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    // 进场动画控制器
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // 脉冲动画控制器（呼吸效果）
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000), // 呼吸节奏较慢
    );

    // 1. 括号从两侧滑入
    _leftBracketPos = Tween<double>(begin: -60.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutQuart),
      ),
    );
    _rightBracketPos = Tween<double>(begin: 60.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutQuart),
      ),
    );

    // 2. 'G' 放大并淡入
    _gScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.4, 0.8, curve: Curves.elasticOut),
      ),
    );
    _gOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.4, 0.6, curve: Curves.easeIn),
      ),
    );

    // 3. 文字上浮并淡入
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.7, 1.0, curve: Curves.easeIn),
      ),
    );
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    // 4. 脉冲动画（缩放力度稍强）
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    // 开始动画
    _entranceController.forward();
    // 立即开始呼吸动画，确保全程可见
    _pulseController.repeat(reverse: true);
    
    _startInitialization();
  }

  Future<void> _startInitialization() async {
    final startTime = DateTime.now();
    
    try {
      await widget.onInitialization();
    } catch (e) {
      LogService.instance.error('StudioSplashScreen', 'initialization error', error: e);
    }

    final elapsedTime = DateTime.now().difference(startTime);
    final remainingTime = widget.minDuration - elapsedTime;

    if (remainingTime > Duration.zero) {
      await Future.delayed(remainingTime);
    }
    
    if (mounted) {
      widget.onFinished();
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0A0A0A) : Colors.white;
    final fgColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 边缘呼吸光效
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              // 使用 _pulseController 值 (0..1) 来调节不透明度
              final pulseVal = _pulseController.value; 
              
              // 亮色模式：使用纯黑产生强烈的暗角呼吸
              // 暗色模式：使用白色产生发光呼吸
              final glowColor = isDark ? Colors.white : Colors.black;
              
              // 统一呼吸不透明度参数，确保两种模式下效果强度一致
              const double baseOpacity = 0.15;
              const double peakOpacity = 0.40;
              final double currentOpacity = baseOpacity + ((peakOpacity - baseOpacity) * pulseVal);

              return Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    // 半径 1.0 意味着渐变圆刚好触及屏幕短边（通常是宽度）
                    // 这样能保证屏幕四角有明显的颜色覆盖
                    radius: 1.0, 
                    colors: [
                      Colors.transparent,
                        glowColor.withValues(alpha: currentOpacity), 
                    ],
                    // 从 0.2 开始渐变，让光效覆盖范围更广
                    stops: const [0.2, 1.0], 
                  ),
                ),
              );
            },
          ),

          // 主要内容
          Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([_entranceController, _pulseController]),
              builder: (context, child) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo 容器
                    ScaleTransition(
                      scale: _pulseAnimation,
                      child: SizedBox(
                        height: 120,
                        width: 160,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // 左括号 {
                            Transform.translate(
                              offset: Offset(_leftBracketPos.value, 0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '{',
                                  style: TextStyle(
                                    fontSize: 90,
                                    fontWeight: FontWeight.w200,
                                    color: fgColor,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                            // 右括号 }
                            Transform.translate(
                              offset: Offset(_rightBracketPos.value, 0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '}',
                                  style: TextStyle(
                                    fontSize: 90,
                                    fontWeight: FontWeight.w200,
                                    color: fgColor,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                            // 中间 G
                            Transform.scale(
                              scale: _gScale.value,
                              child: Opacity(
                                opacity: _gOpacity.value,
                                child: Text(
                                  'G',
                                  style: TextStyle(
                                    fontSize: 70,
                                    fontWeight: FontWeight.w900,
                                    color: fgColor,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    // 工作室名称
                    FadeTransition(
                      opacity: _textOpacity,
                      child: SlideTransition(
                        position: _textSlide,
                        child: Column(
                          children: [
                            Text(
                              'GunLabs',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: fgColor,
                                letterSpacing: 6.0,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: 40,
                              height: 2,
                              color: fgColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
