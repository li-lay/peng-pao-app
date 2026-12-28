import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peng_pao_app/l10n/delegates.dart';

void main() {
  const delegates = kmFallbackLocalizationsDelegates;

  test('fallback delegates support km and load non-null values for km and en', () async {
    expect(delegates, hasLength(3));
    for (final delegate in delegates) {
      expect(delegate.isSupported(const Locale('km')), isTrue);
      expect(delegate.isSupported(const Locale('en')), isTrue);
      expect(await delegate.load(const Locale('km')), isNotNull);
      expect(await delegate.load(const Locale('en')), isNotNull);
    }
  });

  test('fallback delegates load an English fallback for an unsupported locale', () async {
    for (final delegate in delegates) {
      expect(await delegate.load(const Locale('zz')), isNotNull);
    }
  });
}
