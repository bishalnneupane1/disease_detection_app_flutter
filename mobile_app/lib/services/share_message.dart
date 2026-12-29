import '../config/app_config.dart';
import '../models/models.dart';

/// Text to send with a shared scan, for example to an agriculture officer.
///
/// It leaves out the GPS position, so sharing does not reveal the farm.
String shareMessage(DiagnosisResult diagnosis) {
  final time = diagnosis.timestamp;
  String two(int n) => n.toString().padLeft(2, '0');
  final when = '${two(time.day)}/${two(time.month)}/${time.year} '
      '${two(time.hour)}:${two(time.minute)}';

  final result = diagnosis.isInconclusive
      ? 'Not sure. The photo did not give a clear result.'
      : '${diagnosis.predictedDisease} '
          '(${(diagnosis.confidence * 100).round()}% sure)';

  return [
    'Crop: ${diagnosis.cropType}',
    'Result: $result',
    'Scanned: $when',
    if (AppConfig.trialCrops.contains(diagnosis.cropType))
      '${diagnosis.cropType} diagnosis is on trial and can be wrong.',
    'This is an estimate from one photo. Please check it with a local '
        'agricultural office.',
    'Sent from Crop Disease Detector',
  ].join('\n');
}
