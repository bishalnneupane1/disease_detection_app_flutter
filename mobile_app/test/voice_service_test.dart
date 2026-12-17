import 'dart:async';

import 'package:crop_disease_detector/services/voice_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('flutter_tts');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late bool voiceInstalled;
  late String spoken;

  setUp(() {
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getLanguages') return ['ne-NP'];
      if (call.method != 'speak') return 1;
      spoken =
          '${call.arguments is Map ? call.arguments['text'] : call.arguments}';
      if (voiceInstalled) return 1;
      // Android reports the error and never answers the call itself.
      unawaited(messenger.handlePlatformMessage(
        channel.name,
        channel.codec
            .encodeMethodCall(const MethodCall('speak.onError', 'no voice')),
        (_) {},
      ));
      return Completer<int>().future;
    });
  });

  Future<bool> speak() => VoiceService().speakDiagnosisResult(
        disease: 'Rice Blast',
        confidence: 0.9,
        crop: 'Rice',
        treatments: ['Tricyclazole'],
      );

  test('reports a missing voice instead of waiting forever', () async {
    voiceInstalled = false;
    expect(await speak().timeout(const Duration(seconds: 2)), isFalse);
  });

  test('a spoken disease carries the same caution as the screen', () async {
    voiceInstalled = true;
    expect(await speak(), isTrue);
    expect(spoken, contains('गलत हुन सक्छ'));
    expect(spoken, contains('कृषि कार्यालय'));
  });
}
