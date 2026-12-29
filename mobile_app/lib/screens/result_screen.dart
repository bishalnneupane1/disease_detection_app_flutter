import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/app_config.dart';
import '../config/theme.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../widgets/widgets.dart';
import '../services/share_message.dart';
import '../services/voice_service.dart';

class ResultScreen extends StatefulWidget {
  final DiagnosisResult diagnosis;

  const ResultScreen({super.key, required this.diagnosis});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _isContributing = false;
  String? _confirmedLabel;
  final VoiceService _voiceService = VoiceService();
  bool _isSpeaking = false;

  bool get _showTreatments =>
      widget.diagnosis.isDisease && !widget.diagnosis.isDemo;

  bool get _isTrialResult =>
      !widget.diagnosis.isDemo &&
      !widget.diagnosis.isInconclusive &&
      AppConfig.trialCrops.contains(widget.diagnosis.cropType);

  @override
  void initState() {
    super.initState();
    // Load treatments for the diagnosed disease
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_showTreatments) {
        context
            .read<AppState>()
            .loadTreatments(widget.diagnosis.predictedDisease);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnosis Result'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          if (!widget.diagnosis.isDemo)
            IconButton(
              icon: Icon(_isSpeaking ? Icons.stop : Icons.volume_up),
              onPressed: _toggleSpeech,
              tooltip: _isSpeaking ? 'Stop' : 'Speak in Nepali',
            ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareResult,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildImageSection(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.diagnosis.isDemo) ...[
                    _buildNotice(
                      'This is a demo result from an older version of the '
                      'app. It was not based on your photo. Do not act on it.',
                      AppTheme.warningRed,
                    ),
                    const SizedBox(height: 16),
                  ],
                  _buildDiagnosisCard(),
                  const SizedBox(height: 24),
                  if (_isTrialResult) ...[
                    _buildNotice(
                      '${widget.diagnosis.cropType} diagnosis is on trial. '
                      'It has not proved reliable on real farm photos and can '
                      'name the wrong disease.',
                      AppTheme.warningRed,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (!widget.diagnosis.isDemo) ...[
                    if (_showTreatments) ...[
                      _buildNotice(
                        'This is an estimate from one photo and can be wrong. '
                        'Check with your local agricultural office before '
                        'you spray.',
                        AppTheme.accentOrange,
                      ),
                      const SizedBox(height: 16),
                    ],
                    widget.diagnosis.isInconclusive
                        ? _buildPhotoTips()
                        : _buildTreatmentSection(),
                    const SizedBox(height: 24),
                    _buildContributeSection(),
                  ],
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotice(String message, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }

  Widget _buildPhotoTips() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Take another photo',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 8),
        Text('• Fill the frame with one leaf'),
        Text('• Use daylight and keep the photo sharp'),
        Text('• Show the damaged part clearly'),
        Text('• Choose the crop yourself if you know it'),
      ],
    );
  }

  Widget _buildImageSection() {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[200],
      ),
      child: widget.diagnosis.imagePath.isNotEmpty
          ? Image.file(
              File(widget.diagnosis.imagePath),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _buildPlaceholder(),
            )
          : _buildPlaceholder(),
    ).animate().fadeIn();
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppTheme.primaryGreen.withValues(alpha: 0.1),
      child: const Center(
        child: Icon(Icons.eco, size: 80, color: AppTheme.primaryGreen),
      ),
    );
  }

  Widget _buildDiagnosisCard() {
    final diagnosis = widget.diagnosis;
    final (color, icon, title) = switch (diagnosis) {
      _ when diagnosis.isHealthy => (
          AppTheme.successGreen,
          Icons.check_circle,
          'Healthy Plant'
        ),
      _ when diagnosis.isInconclusive => (
          Colors.blueGrey,
          Icons.help_outline,
          'No clear result'
        ),
      _ => (AppTheme.warningRed, Icons.warning, 'Disease Detected'),
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 40),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: color),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.diagnosis.predictedDisease,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                  ],
                ),
              ),
              if (!diagnosis.isInconclusive)
                ConfidenceIndicator(
                  confidence: widget.diagnosis.confidence,
                  size: 70,
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildInfoChip(Icons.eco, 'Crop', widget.diagnosis.cropType),
              _buildInfoChip(
                Icons.access_time,
                'Time',
                _formatTime(widget.diagnosis.timestamp),
              ),
              if (widget.diagnosis.latitude != null)
                _buildInfoChip(Icons.location_on, 'GPS', '✓ Captured'),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2);
  }

  Widget _buildInfoChip(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.grey[600], size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildTreatmentSection() {
    return Consumer<AppState>(
      builder: (context, state, _) {
        if (widget.diagnosis.predictedDisease.toLowerCase() == 'healthy') {
          return _buildHealthyMessage();
        }

        if (state.currentTreatments.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.medical_services,
                    color: AppTheme.primaryGreen),
                const SizedBox(width: 8),
                Text(
                  'Treatment Recommendations',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...state.currentTreatments.asMap().entries.map(
                  (entry) => _buildTreatmentCard(entry.value, entry.key),
                ),
          ],
        ).animate().fadeIn(delay: 400.ms);
      },
    );
  }

  Widget _buildHealthyMessage() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.successGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.thumb_up, color: AppTheme.successGreen, size: 48),
          const SizedBox(height: 16),
          Text(
            'Your plant looks healthy!',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.successGreen,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Continue with regular care and monitoring.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).scale();
  }

  Widget _buildTreatmentCard(Treatment treatment, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _getTreatmentColor(treatment.type).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              treatment.typeIcon,
              style: const TextStyle(fontSize: 20),
            ),
          ),
        ),
        title: Text(
          treatment.name,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          treatment.type.toUpperCase(),
          style: TextStyle(
            color: _getTreatmentColor(treatment.type),
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (treatment.description.isNotEmpty) ...[
                  Text(treatment.description),
                  const SizedBox(height: 12),
                ],
                if (treatment.dosage.isNotEmpty)
                  _buildDetailRow('Dosage', treatment.dosage),
                if (treatment.applicationMethod.isNotEmpty)
                  _buildDetailRow('Application', treatment.applicationMethod),
                if (treatment.frequency.isNotEmpty)
                  _buildDetailRow('Frequency', treatment.frequency),
                if (treatment.precautions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    '⚠️ Precautions:',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  ...treatment.precautions.map((p) => Text('• $p')),
                ],
                if (treatment.sourceCitation.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified,
                            size: 16, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Source: ${treatment.sourceCitation}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontStyle: FontStyle.italic,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: 100 * index))
        .fadeIn()
        .slideX(begin: 0.1);
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Color _getTreatmentColor(String type) {
    switch (type.toLowerCase()) {
      case 'organic':
        return Colors.green;
      case 'chemical':
        return Colors.orange;
      case 'cultural':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Widget _buildContributeSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.teal.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.teal.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.science, color: Colors.teal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Help Build NADD Dataset',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.teal,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Is this diagnosis correct? Confirm it, or enter the right disease.',
          ),
          const SizedBox(height: 16),
          if (!_isContributing) ...[
            Row(
              children: [
                if (!widget.diagnosis.isInconclusive) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmDiagnosis(true),
                      icon: const Icon(Icons.check),
                      label: const Text('Correct'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.successGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => _isContributing = true),
                    icon: const Icon(Icons.edit),
                    label: const Text('Correct It'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.accentOrange,
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            _buildLabelCorrection(),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2);
  }

  Widget _buildLabelCorrection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('What is the correct disease?'),
        const SizedBox(height: 8),
        TextField(
          decoration: const InputDecoration(
            hintText: 'Enter correct disease name',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => _confirmedLabel = value,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _isContributing = false),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _confirmDiagnosis(false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                ),
                child: const Text('Submit'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _confirmDiagnosis(bool isCorrect) async {
    final label = isCorrect
        ? widget.diagnosis.predictedDisease
        : _confirmedLabel?.trim() ?? '';
    if (label.isEmpty) return;

    final uploaded = await context.read<AppState>().confirmDiagnosisLabel(
          widget.diagnosis.id,
          label,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(uploaded
              ? 'Thank you! Sent to the research dataset.'
              : 'Thank you! Saved on this phone.'),
          backgroundColor: Colors.teal,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      setState(() => _isContributing = false);
    }
  }

  Future<void> _toggleSpeech() async {
    if (_isSpeaking) {
      await _voiceService.stop();
      setState(() => _isSpeaking = false);
    } else {
      setState(() => _isSpeaking = true);

      // Get treatment names for speech
      final state = context.read<AppState>();
      final treatmentNames =
          state.currentTreatments.take(2).map((t) => t.name).toList();

      final spoken = await _voiceService.speakDiagnosisResult(
        disease: widget.diagnosis.predictedDisease,
        confidence: widget.diagnosis.confidence,
        crop: widget.diagnosis.cropType,
        treatments: treatmentNames,
      );

      if (mounted) {
        setState(() => _isSpeaking = false);
        if (!spoken) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('The voice is not installed on this phone. Connect '
                'to the internet, or install it in the text-to-speech '
                'settings.'),
          ));
        }
      }
    }
  }

  Future<void> _shareResult() async {
    final photo = widget.diagnosis.imagePath;
    try {
      await SharePlus.instance.share(ShareParams(
        text: shareMessage(widget.diagnosis),
        files: photo.isNotEmpty && File(photo).existsSync()
            ? [XFile(photo)]
            : null,
      ));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Sharing is not available on this phone.')),
      );
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
