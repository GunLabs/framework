import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  test('AppVersionService 会格式化版本号与构建号', () async {
    final service = AppVersionService(
      loader: () async =>
          const AppVersionInfo(version: '1.0.13', buildNumber: '14'),
    );

    expect(await service.getMarketingVersion(), '1.0.13');
    expect(await service.getVersionLabel(), 'v1.0.13+14');
  });

  test('AppVersionService 会缓存成功的版本读取结果', () async {
    int loadCount = 0;
    final service = AppVersionService(
      loader: () async {
        loadCount += 1;
        return const AppVersionInfo(version: '1.0.13', buildNumber: '14');
      },
    );

    await service.getMarketingVersion();
    await service.getVersionLabel();

    expect(loadCount, 1);
  });

  test('AppVersionService 读取失败时返回占位并允许后续重试', () async {
    int loadCount = 0;
    final service = AppVersionService(
      loader: () async {
        loadCount += 1;
        if (loadCount == 1) {
          throw Exception('load failed');
        }
        return const AppVersionInfo(version: '1.0.13', buildNumber: '14');
      },
    );

    expect(await service.getVersionLabel(), 'v--');
    expect(await service.getVersionLabel(), 'v1.0.13+14');
    expect(loadCount, 2);
  });
}