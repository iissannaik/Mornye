import 'package:flutter/foundation.dart';

class AppInfo {
  static const String version = '5.5.0+2';
  static const String buildNumber = '2';

  /// The version shown to people; debug builds stay internal.
  static String get displayVersion => versionLabel();

  @visibleForTesting
  static String versionLabel({bool debug = kDebugMode}) =>
      debug ? 'Internal' : version;

  /// User-facing name for this extended edition.
  static const String appName = 'Mornye+';
  /// Stable product identity used by protocol headers and saved backups.
  static const String productName = 'Mornye';
  static const String license = 'LGPL-3.0-only';
  static const String copyright = '© 2026 Zarz Eleutherius';

  static const String mobileAuthor = 'zarzet';
  static const String maintainerName = 'Issan Naik';
  static const String maintainerGithub = 'iissannaik';
  static const String instagramHandle = '@muntazir_issan';
  static const String instagramUrl = 'https://instagram.com/muntazir_issan';

  /// The edition maintainer's UPI, offered on the Donate page.
  static const String upiId = 'issannaik@pingpay';
  static const String upiPayeeName = maintainerName;
  static String get upiUrl {
    final id = Uri.encodeComponent(upiId);
    final name = Uri.encodeComponent(upiPayeeName);
    return 'upi://pay?pa=$id&pn=$name&cu=INR';
  }

  static const String githubRepo = 'iissannaik/Mornye';
  static const String githubUrl = 'https://github.com/$githubRepo';
  static const String websiteUrl = 'https://iissannaik.github.io';

  /// Desktop packages are published here; the source stays in [githubRepo].
  static const String desktopGithubRepo = 'mornyeapp/Mornye-Desktop';
  // The server keeps the endpoint name from before the rename.
  static const String remoteConfigApiUrl =
      'https://api.zarz.moe/v1/spotiflac-mobile/config';

  static const String kofiUrl = 'https://ko-fi.com/zarzet';
  static const String githubSponsorsUrl = 'https://github.com/sponsors/zarzet/';
}
