import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/theme.dart';
import '../providers/app_state.dart';
import '../models/models.dart';

class HeatmapScreen extends StatefulWidget {
  const HeatmapScreen({super.key});

  @override
  State<HeatmapScreen> createState() => _HeatmapScreenState();
}

class _HeatmapScreenState extends State<HeatmapScreen> {
  final MapController _mapController = MapController();
  String? _selectedDisease;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().loadAllDiagnoses();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Disease Heatmap'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showInfo,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(child: _buildMap()),
          _buildLegend(),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      child: Row(
        children: [
          const Icon(Icons.filter_list, color: AppTheme.primaryGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Consumer<AppState>(
              builder: (context, state, _) {
                final diseases = state.allDiagnoses
                    .where((d) => d.isDisease && !d.isDemo)
                    .map((d) => d.predictedDisease)
                    .toSet()
                    .toList();

                return DropdownButtonFormField<String>(
                  initialValue: _selectedDisease,
                  decoration: const InputDecoration(
                    hintText: 'All Diseases',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('All Diseases'),
                    ),
                    ...diseases.map((d) => DropdownMenuItem(
                          value: d,
                          child: Text(d),
                        )),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedDisease = value);
                  },
                );
              },
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.2);
  }

  Widget _buildMap() {
    return Consumer<AppState>(
      builder: (context, state, _) {
        // Filter diagnoses with GPS data
        final diagnosesWithGps = state.allDiagnoses
            .where((d) => d.isDisease && !d.isDemo)
            .where((d) => d.latitude != null && d.longitude != null)
            .where((d) =>
                _selectedDisease == null ||
                d.predictedDisease == _selectedDisease)
            .toList();

        if (diagnosesWithGps.isEmpty) {
          return _buildEmptyState();
        }

        // Calculate center based on data points
        final avgLat =
            diagnosesWithGps.map((d) => d.latitude!).reduce((a, b) => a + b) /
                diagnosesWithGps.length;
        final avgLon =
            diagnosesWithGps.map((d) => d.longitude!).reduce((a, b) => a + b) /
                diagnosesWithGps.length;

        return FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: LatLng(avgLat, avgLon),
            initialZoom: 8,
            minZoom: 5,
            maxZoom: 18,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.nadd.crop_disease_detector',
            ),
            MarkerLayer(
              markers: _buildMarkers(diagnosesWithGps),
            ),
            // Heatmap circles layer
            CircleLayer(
              circles: _buildHeatmapCircles(diagnosesWithGps),
            ),
          ],
        );
      },
    );
  }

  List<Marker> _buildMarkers(List<DiagnosisResult> diagnoses) {
    return diagnoses.map((d) {
      return Marker(
        point: LatLng(d.latitude!, d.longitude!),
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _showDiagnosisDetails(d),
          child: Container(
            decoration: BoxDecoration(
              color:
                  _getDiseaseColor(d.predictedDisease).withValues(alpha: 0.8),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.eco,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      );
    }).toList();
  }

  List<CircleMarker> _buildHeatmapCircles(List<DiagnosisResult> diagnoses) {
    // Group by approximate location
    final Map<String, List<DiagnosisResult>> locationGroups = {};

    for (var d in diagnoses) {
      // Round to 2 decimal places for grouping
      final key =
          '${d.latitude!.toStringAsFixed(2)}_${d.longitude!.toStringAsFixed(2)}';
      locationGroups.putIfAbsent(key, () => []);
      locationGroups[key]!.add(d);
    }

    return locationGroups.entries.map((entry) {
      final group = entry.value;
      final avgLat =
          group.map((d) => d.latitude!).reduce((a, b) => a + b) / group.length;
      final avgLon =
          group.map((d) => d.longitude!).reduce((a, b) => a + b) / group.length;

      // Size based on number of cases
      final radius = 1000.0 + (group.length * 500);

      // Color based on severity (number of cases)
      Color color;
      if (group.length >= 5) {
        color = Colors.red.withValues(alpha: 0.3);
      } else if (group.length >= 3) {
        color = Colors.orange.withValues(alpha: 0.3);
      } else {
        color = Colors.yellow.withValues(alpha: 0.3);
      }

      return CircleMarker(
        point: LatLng(avgLat, avgLon),
        radius: radius,
        useRadiusInMeter: true,
        color: color,
        borderColor: color.withValues(alpha: 0.6),
        borderStrokeWidth: 2,
      );
    }).toList();
  }

  Color _getDiseaseColor(String disease) {
    final colors = {
      'Late Blight': Colors.red,
      'Early Blight': Colors.orange,
      'Powdery Mildew': Colors.purple,
      'Bacterial Wilt': Colors.brown,
      'Leaf Mold': Colors.teal,
      'Rice Blast': Colors.indigo,
      'Maize Rust': Colors.amber,
    };
    return colors[disease] ?? AppTheme.primaryGreen;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.map, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No GPS-tagged diagnoses',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Scan leaves with GPS enabled to see the heatmap',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.camera_alt),
            label: const Text('Start Scanning'),
          ),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Disease Concentration',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildLegendItem('Low (1-2)', Colors.yellow),
              _buildLegendItem('Medium (3-4)', Colors.orange),
              _buildLegendItem('High (5+)', Colors.red),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.2);
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.5),
            shape: BoxShape.circle,
            border: Border.all(color: color),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  void _showDiagnosisDetails(DiagnosisResult diagnosis) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getDiseaseColor(diagnosis.predictedDisease)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.bug_report,
                    color: _getDiseaseColor(diagnosis.predictedDisease),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        diagnosis.predictedDisease,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        diagnosis.cropType,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Text(
                  diagnosis.confidencePercentage,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: diagnosis.isHighConfidence
                        ? AppTheme.successGreen
                        : AppTheme.accentOrange,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow(Icons.location_on, 'Location',
                '${diagnosis.latitude?.toStringAsFixed(4)}, ${diagnosis.longitude?.toStringAsFixed(4)}'),
            _buildInfoRow(Icons.access_time, 'Date',
                '${diagnosis.timestamp.day}/${diagnosis.timestamp.month}/${diagnosis.timestamp.year}'),
            if (diagnosis.isValidated)
              _buildInfoRow(Icons.verified, 'Status', 'Farmer Verified'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value),
        ],
      ),
    );
  }

  void _showInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disease Heatmap'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'This map shows the geographic distribution of detected crop diseases.'),
            SizedBox(height: 12),
            Text('Features:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('• Markers show individual diagnoses'),
            Text('• Circles indicate disease concentration'),
            Text('• Tap markers for details'),
            Text('• Filter by disease type'),
            SizedBox(height: 12),
            Text(
                'This data contributes to the Nepal Agricultural Disease Dataset (NADD) for research purposes.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}
