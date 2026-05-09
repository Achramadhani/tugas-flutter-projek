import 'package:flutter/foundation.dart';

const _localNetworkHost = '10.72.210.5:8080';
const _androidEmulatorHost = '10.0.2.2:8080';
const _webHost = '10.72.210.5:8080';

String get apiHost {
  if (kIsWeb) {
    return _webHost;
  }

  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return _androidEmulatorHost;
    default:
      return _localNetworkHost;
  }
}

Uri apiUri([String path = '/api/mahasiswa']) {
  return Uri.http(apiHost, path);
}
