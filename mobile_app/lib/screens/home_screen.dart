import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/theme.dart';
import '../config/app_config.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import '../services/offline_service.dart';
import 'capture_screen.dart';
import 'history_screen.dart';
import 'disease_library_screen.dart';
import 'contribute_screen.dart';
import 'heatmap_screen.dart';
import 'result_screen.dart';
import 'weather_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final OfflineService _offlineService = OfflineService();
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().initialize();
      _initOfflineService();
    });
  }

  Future<void> _initOfflineService() async {
    await _offlineService.initialize();
    setState(() => _isOnline = _offlineService.isOnline);
    _offlineService.addListener((isOnline) {
      if (mounted) setState(() => _isOnline = isOnline);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!_isOnline) _buildOfflineBanner(),
                  _buildWelcomeCard(),
                  const SizedBox(height: 24),
                  _buildQuickStats(),
                  const SizedBox(height: 24),
                  _buildFeatures(),
                  const SizedBox(height: 24),
                  _buildRecentDiagnoses(),
                  const SizedBox(height: 24),
                  const DeveloperCard(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateTo(const CaptureScreen()),
        icon: const Icon(Icons.camera_alt),
        label: const Text('Scan Leaf'),
        backgroundColor: AppTheme.accentOrange,
      ).animate().scale(delay: 500.ms),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          AppConfig.appName,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.info_outline),
          onPressed: _showAboutDialog,
        ),
      ],
    );
  }

  Widget _buildWelcomeCard() {
    return GradientCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, Farmer! 👋',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Detect crop diseases instantly and get science-based treatment recommendations.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(
              Icons.eco,
              color: Colors.white,
              size: 48,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.orange.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: Colors.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Offline Mode',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.orange),
                ),
                Text(
                  'Leaf diagnosis still works. Weather and maps need internet.',
                  style: TextStyle(fontSize: 12, color: Colors.orange.shade800),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.5);
  }

  Widget _buildQuickStats() {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Statistics',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    icon: Icons.document_scanner,
                    title: 'Total Scans',
                    value: state.totalScans.toString(),
                    color: AppTheme.primaryGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    icon: Icons.bug_report,
                    title: 'Diseases Found',
                    value: state.diseasesFound.toString(),
                    color: AppTheme.accentOrange,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildFeatures() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Features',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        FeatureButton(
          icon: Icons.camera_alt,
          title: 'Scan Leaf',
          subtitle: 'Capture or upload a leaf image',
          onTap: () => _navigateTo(const CaptureScreen()),
          iconColor: AppTheme.primaryGreen,
        ),
        const SizedBox(height: 12),
        FeatureButton(
          icon: Icons.history,
          title: 'Diagnosis History',
          subtitle: 'View your past diagnoses',
          onTap: () => _navigateTo(const HistoryScreen()),
          iconColor: Colors.blue,
        ),
        const SizedBox(height: 12),
        FeatureButton(
          icon: Icons.library_books,
          title: 'Disease Library',
          subtitle: 'Browse diseases & treatments',
          onTap: () => _navigateTo(const DiseaseLibraryScreen()),
          iconColor: Colors.purple,
        ),
        const SizedBox(height: 12),
        FeatureButton(
          icon: Icons.science,
          title: 'Contribute to Research',
          subtitle: 'Help build NADD dataset',
          onTap: () => _navigateTo(const ContributeScreen()),
          iconColor: Colors.teal,
        ),
        const SizedBox(height: 12),
        FeatureButton(
          icon: Icons.map,
          title: 'Disease Heatmap',
          subtitle: 'View disease distribution map',
          onTap: () => _navigateTo(const HeatmapScreen()),
          iconColor: Colors.red,
        ),
        const SizedBox(height: 12),
        FeatureButton(
          icon: Icons.cloud,
          title: 'Weather & Risk',
          subtitle: 'Check disease risk forecast',
          onTap: () => _navigateTo(const WeatherScreen()),
          iconColor: Colors.blue,
        ),
      ],
    );
  }

  Widget _buildRecentDiagnoses() {
    return Consumer<AppState>(
      builder: (context, state, _) {
        if (state.recentDiagnoses.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Diagnoses',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: () => _navigateTo(const HistoryScreen()),
                  child: const Text('See All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...state.recentDiagnoses.take(3).map(
                  (diagnosis) => _buildDiagnosisCard(diagnosis),
                ),
          ],
        );
      },
    );
  }

  Widget _buildDiagnosisCard(DiagnosisResult diagnosis) {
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
      child: ListTile(
        onTap: () => _navigateTo(ResultScreen(diagnosis: diagnosis)),
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: diagnosis.imagePath.isNotEmpty
              ? Image.file(
                  File(diagnosis.imagePath),
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
                )
              : _buildPlaceholderImage(),
        ),
        title: Text(
          diagnosis.predictedDisease,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(diagnosis.isDemo
                ? '${diagnosis.cropType} (demo result)'
                : diagnosis.cropType),
            const SizedBox(height: 4),
            Text(
              _formatDate(diagnosis.timestamp),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        trailing: diagnosis.isInconclusive
            ? null
            : ConfidenceIndicator(
                confidence: diagnosis.confidence,
                size: 50,
              ),
      ),
    ).animate().fadeIn().slideX(begin: 0.1);
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 60,
      height: 60,
      color: AppTheme.primaryGreen.withValues(alpha: 0.1),
      child: const Icon(Icons.eco, color: AppTheme.primaryGreen),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _navigateTo(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: AppConfig.appName,
      applicationVersion: AppConfig.appVersion,
      applicationIcon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.primaryGreen,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.eco, color: Colors.white, size: 48),
      ),
      children: [
        const Text(
          'A research-oriented AI system for crop disease detection with scientifically grounded treatment recommendations.',
        ),
        const SizedBox(height: 16),
        const Text(
          'Building Nepal Agricultural Disease Dataset (NADD)',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
