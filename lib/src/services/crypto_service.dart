

import 'dart:convert';

import 'package:crypto/crypto.dart';
import '../di/fx_service_locator.dart';

class CryptoService {

  static final CryptoService _default = CryptoService._internal();
  CryptoService._internal();
  static CryptoService get instance =>
      FxServiceLocator.instance.find<CryptoService>() ?? _default;

  String md5EncodeToString(String data) {
    return md5.convert(utf8.encode(data)).toString();
  }

  String sha256Encode(String data) {
    return sha256.convert(utf8.encode(data)).toString();
  }

}