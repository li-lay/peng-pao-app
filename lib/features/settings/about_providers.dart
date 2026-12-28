import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens an external [uri]; returns whether the platform accepted it.
typedef ExternalLinkOpener = Future<bool> Function(Uri uri);

/// The running app's version name (e.g. `1.2.0`), from the package metadata.
final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return info.version;
});

/// Injectable external link launcher so widget tests never touch the platform.
final linkOpenerProvider = Provider<ExternalLinkOpener>((ref) {
  return (uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
});
