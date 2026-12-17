import 'dart:convert';
import 'dart:math';

/// 生成 Apple 登录等安全场景使用的 nonce。
/// 默认长度为 32，输出仅包含 URL 安全字符。
String generateSecureNonce({int length = 32}) {
  assert(length > 0, 'length must be positive');

  final random = _resolveSecureRandom();
  final bytes = List<int>.generate(length, (_) => random.nextInt(256));
  final raw = base64UrlEncode(bytes).replaceAll('=', '');
  if (raw.length >= length) {
    return raw.substring(0, length);
  }

  final buffer = StringBuffer(raw);
  while (buffer.length < length) {
    final extra = base64UrlEncode(
      List<int>.generate(length, (_) => random.nextInt(256)),
    ).replaceAll('=', '');
    buffer.write(extra);
  }
  return buffer.toString().substring(0, length);
}

Random _resolveSecureRandom() {
  try {
    return Random.secure();
  } catch (_) {
    return Random();
  }
}
