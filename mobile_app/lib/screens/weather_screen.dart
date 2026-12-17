import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/theme.dart';
import '../services/weather_service.dart';
import '../config/app_config.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService _weatherService = WeatherService();
  WeatherData? _weatherData;
  DiseaseRiskAssessment? _riskAssessment;
  bool _isLoading = true;
  String? _error;
  String _selectedCrop = 'Tomato';

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _refresh() => _loadWeather(forceRefresh: true);

  Future<void> _loadWeather({bool forceRefresh = false}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final weather =
          await _weatherService.getCurrentWeather(forceRefresh: forceRefresh);
      if (!mounted) return;
      if (weather != null) {
        setState(() {
          _weatherData = weather;
          _riskAssessment =
              _weatherService.calculateDiseaseRisk(weather, _selectedCrop);
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Unable to fetch weather data';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _updateRisk(String crop) {
    setState(() {
      _selectedCrop = crop;
      if (_weatherData != null) {
        _riskAssessment =
            _weatherService.calculateDiseaseRisk(_weatherData!, crop);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather & Disease Risk'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorState()
              : _buildContent(),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Weather Unavailable',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(_error ?? 'Please check your internet connection'),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_weatherData?.isSaved == true) _buildSavedNotice(),
            _buildWeatherCard(),
            const SizedBox(height: 20),
            _buildCropSelector(),
            const SizedBox(height: 20),
            _buildRiskCard(),
            const SizedBox(height: 20),
            _buildFactorsCard(),
            const SizedBox(height: 20),
            _buildRecommendationsCard(),
            const SizedBox(height: 20),
            _buildForecastCard(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedNotice() {
    final saved = _weatherData!.timestamp;
    final time = '${saved.day}/${saved.month}/${saved.year} '
        '${saved.hour.toString().padLeft(2, '0')}:'
        '${saved.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text('No internet. Showing weather saved on $time.'),
    );
  }

  Widget _buildWeatherCard() {
    if (_weatherData == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade400, Colors.blue.shade700],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        'Current Weather',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '📍 ${_weatherService.currentLocationName}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_weatherData!.temperature.toStringAsFixed(1)}°C',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    _weatherData!.weatherDescription,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              )),
              Text(
                _weatherData!.weatherIcon,
                style: const TextStyle(fontSize: 64),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildWeatherStat('💧', 'Humidity', '${_weatherData!.humidity}%'),
              _buildWeatherStat(
                  '🌧️', 'Rain', '${_weatherData!.precipitation}mm'),
              _buildWeatherStat('💨', 'Wind',
                  '${_weatherData!.windSpeed.toStringAsFixed(1)}km/h'),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.2);
  }

  Widget _buildWeatherStat(String icon, String label, String value) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8), fontSize: 12)),
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildCropSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Your Crop',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppConfig.supportedCrops.map((crop) {
            final isSelected = crop == _selectedCrop;
            return FilterChip(
              label: Text(crop),
              selected: isSelected,
              onSelected: (_) => _updateRisk(crop),
              selectedColor: AppTheme.primaryGreen.withValues(alpha: 0.2),
              checkmarkColor: AppTheme.primaryGreen,
            );
          }).toList(),
        ),
      ],
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildRiskCard() {
    if (_riskAssessment == null) return const SizedBox.shrink();

    Color riskColor;
    String riskLabel;
    IconData riskIcon;

    switch (_riskAssessment!.riskLevel) {
      case RiskLevel.high:
        riskColor = Colors.red;
        riskLabel = 'HIGH RISK';
        riskIcon = Icons.warning;
        break;
      case RiskLevel.medium:
        riskColor = Colors.orange;
        riskLabel = 'MEDIUM RISK';
        riskIcon = Icons.info;
        break;
      case RiskLevel.low:
        riskColor = Colors.green;
        riskLabel = 'LOW RISK';
        riskIcon = Icons.check_circle;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: riskColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: riskColor, width: 2),
      ),
      child: Column(
        children: [
          Icon(riskIcon, color: riskColor, size: 48),
          const SizedBox(height: 12),
          Text(
            riskLabel,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: riskColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Disease Risk for $_selectedCrop',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: _riskAssessment!.riskScore,
            backgroundColor: riskColor.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation(riskColor),
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
          ),
          const SizedBox(height: 8),
          Text(
            _riskAssessment!.riskPercentage,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: riskColor,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.95, 0.95));
  }

  Widget _buildFactorsCard() {
    if (_riskAssessment == null || _riskAssessment!.riskFactors.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber, color: AppTheme.accentOrange),
              const SizedBox(width: 8),
              Text(
                'Risk Factors',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._riskAssessment!.riskFactors.map((factor) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('⚠️ '),
                    Expanded(child: Text(factor)),
                  ],
                ),
              )),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildRecommendationsCard() {
    if (_riskAssessment == null || _riskAssessment!.recommendations.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb, color: AppTheme.primaryGreen),
              const SizedBox(width: 8),
              Text(
                'Recommendations',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.primaryGreen,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._riskAssessment!.recommendations.map((rec) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('✅ '),
                    Expanded(child: Text(rec)),
                  ],
                ),
              )),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildForecastCard() {
    if (_weatherData == null || _weatherData!.dailyMaxTemp.isEmpty) {
      return const SizedBox.shrink();
    }

    final days = [
      'Today',
      'Tomorrow',
      'Day 3',
      'Day 4',
      'Day 5',
      'Day 6',
      'Day 7'
    ];

    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '7-Day Forecast',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 115,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _weatherData!.dailyMaxTemp.length.clamp(0, 7),
              itemBuilder: (context, index) {
                return Container(
                  width: 70,
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        days[index],
                        style: const TextStyle(fontSize: 10),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_weatherData!.dailyPrecipitationProbability.length > index ? _weatherData!.dailyPrecipitationProbability[index] : 0}%',
                        style: const TextStyle(fontSize: 9, color: Colors.blue),
                      ),
                      const Text('🌧️', style: TextStyle(fontSize: 14)),
                      Text(
                        '${_weatherData!.dailyMaxTemp[index].toStringAsFixed(0)}°',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms);
  }
}
