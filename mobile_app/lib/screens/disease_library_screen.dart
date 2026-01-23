import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/theme.dart';
import '../models/models.dart';
import '../services/treatment_service.dart';

class DiseaseLibraryScreen extends StatefulWidget {
  const DiseaseLibraryScreen({super.key});

  @override
  State<DiseaseLibraryScreen> createState() => _DiseaseLibraryScreenState();
}

class _DiseaseLibraryScreenState extends State<DiseaseLibraryScreen> {
  final TreatmentService _treatmentService = TreatmentService();
  String _searchQuery = '';

  // Disease data organized by crop
  final Map<String, List<Map<String, dynamic>>> _diseaseData = {
    'Tomato': [
      {
        'name': 'Late Blight',
        'description': 'A devastating disease caused by Phytophthora infestans',
        'symptoms': [
          'Dark water-soaked spots on leaves',
          'White fuzzy growth on undersides',
          'Brown lesions on stems',
          'Fruit rot'
        ],
        'severity': 0.9,
      },
      {
        'name': 'Early Blight',
        'description': 'Caused by Alternaria solani fungus',
        'symptoms': [
          'Dark concentric rings on leaves',
          'Yellow halos around spots',
          'Lower leaves affected first'
        ],
        'severity': 0.7,
      },
      {
        'name': 'Leaf Mold',
        'description': 'Fungal disease common in humid conditions',
        'symptoms': [
          'Yellow spots on upper leaf surface',
          'Olive-green mold on undersides',
          'Leaves curl and drop'
        ],
        'severity': 0.5,
      },
      {
        'name': 'Bacterial Wilt',
        'description': 'Caused by Ralstonia solanacearum',
        'symptoms': [
          'Sudden wilting',
          'No yellowing before wilt',
          'Brown vascular tissue',
          'Bacterial ooze in water test'
        ],
        'severity': 0.95,
      },
      {
        'name': 'Septoria Leaf Spot',
        'description': 'Caused by Septoria lycopersici fungus',
        'symptoms': [
          'Small circular spots with dark borders',
          'Gray centers with black specks',
          'Lower leaves affected first',
          'Severe defoliation'
        ],
        'severity': 0.65,
      },
      {
        'name': 'Tomato Yellow Leaf Curl',
        'description': 'Viral disease transmitted by whiteflies',
        'symptoms': [
          'Upward curling of leaves',
          'Yellowing leaf margins',
          'Stunted plant growth',
          'Reduced fruit production'
        ],
        'severity': 0.85,
      },
    ],
    'Potato': [
      {
        'name': 'Late Blight',
        'description': 'Same pathogen as tomato late blight',
        'symptoms': [
          'Water-soaked lesions',
          'White sporulation',
          'Tuber rot',
          'Rapid plant death'
        ],
        'severity': 0.95,
      },
      {
        'name': 'Black Scurf',
        'description': 'Caused by Rhizoctonia solani',
        'symptoms': [
          'Black masses on tubers',
          'Stem canker',
          'Aerial tubers',
          'Delayed emergence'
        ],
        'severity': 0.6,
      },
      {
        'name': 'Common Scab',
        'description': 'Caused by Streptomyces scabies bacteria',
        'symptoms': [
          'Rough corky lesions on tubers',
          'Brown patches on skin',
          'Shallow to deep pits',
          'Affects tuber quality'
        ],
        'severity': 0.5,
      },
      {
        'name': 'Blackleg',
        'description': 'Bacterial disease by Pectobacterium species',
        'symptoms': [
          'Black rotting at stem base',
          'Slimy decay',
          'Wilting leaves',
          'Foul odor'
        ],
        'severity': 0.75,
      },
    ],
    'Rice': [
      {
        'name': 'Rice Blast',
        'description': 'Caused by Magnaporthe oryzae fungus',
        'symptoms': [
          'Diamond-shaped lesions',
          'Gray-green centers',
          'Neck rot',
          'Node blast'
        ],
        'severity': 0.85,
      },
      {
        'name': 'Brown Spot',
        'description': 'Caused by Bipolaris oryzae',
        'symptoms': [
          'Oval brown spots',
          'Gray centers',
          'On leaves and grains',
          'Seedling blight'
        ],
        'severity': 0.6,
      },
      {
        'name': 'Bacterial Leaf Blight',
        'description': 'Caused by Xanthomonas oryzae',
        'symptoms': [
          'Yellow-orange leaf streaks',
          'Wilting of seedlings',
          'Leaf edge necrosis'
        ],
        'severity': 0.8,
      },
      {
        'name': 'Sheath Blight',
        'description': 'Caused by Rhizoctonia solani',
        'symptoms': [
          'Oval lesions on leaf sheaths',
          'Greenish-gray spots',
          'Rapid spread upwards',
          'Lodging of plants'
        ],
        'severity': 0.7,
      },
    ],
    'Maize': [
      {
        'name': 'Maize Rust',
        'description': 'Caused by Puccinia sorghi',
        'symptoms': [
          'Reddish-brown pustules',
          'On both leaf surfaces',
          'Chlorosis around pustules'
        ],
        'severity': 0.7,
      },
      {
        'name': 'Northern Corn Leaf Blight',
        'description': 'Caused by Exserohilum turcicum',
        'symptoms': [
          'Long gray-green lesions',
          'Cigar-shaped spots',
          'Tan centers'
        ],
        'severity': 0.75,
      },
      {
        'name': 'Gray Leaf Spot',
        'description': 'Caused by Cercospora zeae-maydis',
        'symptoms': [
          'Rectangular gray lesions',
          'Parallel to leaf veins',
          'Brown borders',
          'Severe yield loss'
        ],
        'severity': 0.8,
      },
      {
        'name': 'Maize Streak Virus',
        'description': 'Viral disease transmitted by leafhoppers',
        'symptoms': [
          'Yellow streaks on leaves',
          'Stunted growth',
          'Poor ear development',
          'Chlorotic patterns'
        ],
        'severity': 0.85,
      },
    ],
    'Apple': [
      {
        'name': 'Apple Scab',
        'description': 'Caused by Venturia inaequalis',
        'symptoms': [
          'Olive-green spots',
          'Velvety lesions',
          'Leaf curling',
          'Fruit cracking'
        ],
        'severity': 0.7,
      },
      {
        'name': 'Fire Blight',
        'description': 'Bacterial disease by Erwinia amylovora',
        'symptoms': [
          'Shepherd\'s crook shoots',
          'Black scorched appearance',
          'Bacterial ooze'
        ],
        'severity': 0.9,
      },
      {
        'name': 'Powdery Mildew',
        'description': 'Caused by Podosphaera leucotricha',
        'symptoms': [
          'White powdery coating',
          'Distorted leaves',
          'Stunted shoot growth',
          'Russeting on fruit'
        ],
        'severity': 0.6,
      },
    ],
    'Wheat': [
      {
        'name': 'Wheat Rust',
        'description': 'Caused by Puccinia species (stripe, leaf, stem rust)',
        'symptoms': [
          'Orange-brown pustules',
          'Yellow stripes on leaves',
          'Reduced grain filling',
          'Stem weakening'
        ],
        'severity': 0.85,
      },
      {
        'name': 'Powdery Mildew',
        'description': 'Caused by Blumeria graminis',
        'symptoms': [
          'White powdery patches',
          'On leaves and stems',
          'Reduced photosynthesis',
          'Lower yield'
        ],
        'severity': 0.6,
      },
      {
        'name': 'Septoria Leaf Blotch',
        'description': 'Caused by Zymoseptoria tritici',
        'symptoms': [
          'Tan lesions with dark borders',
          'Black fruiting bodies',
          'Premature leaf death',
          'Lower leaves first'
        ],
        'severity': 0.7,
      },
    ],
    'Cucumber': [
      {
        'name': 'Downy Mildew',
        'description': 'Caused by Pseudoperonospora cubensis',
        'symptoms': [
          'Angular yellow spots',
          'Purple-gray mold underneath',
          'Rapid leaf death',
          'Cool wet conditions'
        ],
        'severity': 0.8,
      },
      {
        'name': 'Powdery Mildew',
        'description': 'Caused by Podosphaera xanthii',
        'symptoms': [
          'White powdery spots',
          'On upper leaf surfaces',
          'Leaf yellowing',
          'Reduced fruit quality'
        ],
        'severity': 0.65,
      },
      {
        'name': 'Bacterial Wilt',
        'description': 'Caused by Erwinia tracheiphila',
        'symptoms': [
          'Wilting single leaves',
          'Spreads to entire plant',
          'White bacterial strands',
          'Transmitted by beetles'
        ],
        'severity': 0.9,
      },
    ],
    'Pepper': [
      {
        'name': 'Bacterial Spot',
        'description': 'Caused by Xanthomonas campestris',
        'symptoms': [
          'Small water-soaked spots',
          'Brown raised lesions',
          'Defoliation',
          'Fruit spots and scabs'
        ],
        'severity': 0.75,
      },
      {
        'name': 'Phytophthora Blight',
        'description': 'Caused by Phytophthora capsici',
        'symptoms': [
          'Wilting and stem rot',
          'Dark lesions on fruit',
          'Root rot',
          'Rapid plant death'
        ],
        'severity': 0.9,
      },
      {
        'name': 'Anthracnose',
        'description': 'Caused by Colletotrichum species',
        'symptoms': [
          'Sunken circular spots on fruit',
          'Dark concentric rings',
          'Salmon-colored spores',
          'Post-harvest losses'
        ],
        'severity': 0.7,
      },
    ],
    'Grape': [
      {
        'name': 'Powdery Mildew',
        'description': 'Caused by Erysiphe necator',
        'symptoms': [
          'White powdery coating',
          'On leaves and berries',
          'Berry cracking',
          'Off-flavors in wine'
        ],
        'severity': 0.75,
      },
      {
        'name': 'Downy Mildew',
        'description': 'Caused by Plasmopara viticola',
        'symptoms': [
          'Yellow oily spots',
          'White mold on undersides',
          'Brown dead tissue',
          'Crop devastation'
        ],
        'severity': 0.85,
      },
      {
        'name': 'Black Rot',
        'description': 'Caused by Guignardia bidwellii',
        'symptoms': [
          'Brown leaf spots',
          'Black mummified berries',
          'Concentric rings on fruit',
          'Complete bunch loss'
        ],
        'severity': 0.8,
      },
    ],
    'Citrus': [
      {
        'name': 'Citrus Greening (HLB)',
        'description':
            'Caused by Candidatus Liberibacter - most devastating citrus disease',
        'symptoms': [
          'Blotchy mottled leaves',
          'Asymmetric yellowing',
          'Lopsided bitter fruit',
          'Tree decline and death'
        ],
        'severity': 0.98,
      },
      {
        'name': 'Citrus Canker',
        'description': 'Caused by Xanthomonas citri bacteria',
        'symptoms': [
          'Raised corky lesions',
          'Yellow halos',
          'On leaves, fruit, twigs',
          'Premature fruit drop'
        ],
        'severity': 0.8,
      },
      {
        'name': 'Melanose',
        'description': 'Caused by Diaporthe citri fungus',
        'symptoms': [
          'Raised brown spots',
          'Sandpaper texture',
          'Gummy deposits',
          'On fruit and leaves'
        ],
        'severity': 0.5,
      },
    ],
    'Banana': [
      {
        'name': 'Panama Disease (Fusarium Wilt)',
        'description':
            'Caused by Fusarium oxysporum - threatens global banana production',
        'symptoms': [
          'Yellowing older leaves',
          'Splitting pseudostem',
          'Brown vascular tissue',
          'Plant death'
        ],
        'severity': 0.95,
      },
      {
        'name': 'Black Sigatoka',
        'description': 'Caused by Mycosphaerella fijiensis',
        'symptoms': [
          'Brown-black leaf streaks',
          'Rapid leaf death',
          'Reduced bunch size',
          'Premature ripening'
        ],
        'severity': 0.85,
      },
      {
        'name': 'Bunchy Top Virus',
        'description': 'Viral disease spread by banana aphids',
        'symptoms': [
          'Dark green streaks',
          'Bunched rosette leaves',
          'Stunted growth',
          'No fruit production'
        ],
        'severity': 0.9,
      },
    ],
  };

  List<MapEntry<String, List<Map<String, dynamic>>>> get _filteredData {
    if (_searchQuery.isEmpty) {
      return _diseaseData.entries.toList();
    }

    final filtered = <String, List<Map<String, dynamic>>>{};
    for (var entry in _diseaseData.entries) {
      final matchingDiseases = entry.value
          .where((disease) =>
              disease['name']
                  .toString()
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              disease['description']
                  .toString()
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()))
          .toList();

      if (matchingDiseases.isNotEmpty) {
        filtered[entry.key] = matchingDiseases;
      }
    }
    return filtered.entries.toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Disease Library'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: _filteredData.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredData.length,
                    itemBuilder: (context, index) {
                      final entry = _filteredData[index];
                      return _buildCropSection(entry.key, entry.value, index);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppTheme.primaryGreen,
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search diseases...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) => setState(() => _searchQuery = value),
      ),
    ).animate().fadeIn();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No diseases found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCropSection(
      String crop, List<Map<String, dynamic>> diseases, int sectionIndex) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 12, top: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _getCropIcon(crop),
              const SizedBox(width: 8),
              Text(
                crop,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.primaryGreen,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
        ...diseases.asMap().entries.map(
              (entry) => _buildDiseaseCard(crop, entry.value, entry.key),
            ),
        const SizedBox(height: 16),
      ],
    )
        .animate(delay: Duration(milliseconds: 100 * sectionIndex))
        .fadeIn()
        .slideY(begin: 0.1);
  }

  Widget _getCropIcon(String crop) {
    final icons = {
      'Tomato': '🍅',
      'Potato': '🥔',
      'Rice': '🌾',
      'Maize': '🌽',
      'Apple': '🍎',
      'Wheat': '🌾',
      'Cucumber': '🥒',
      'Pepper': '🌶️',
      'Grape': '🍇',
      'Citrus': '🍊',
      'Banana': '🍌',
    };
    return Text(icons[crop] ?? '🌱', style: const TextStyle(fontSize: 20));
  }

  Widget _buildDiseaseCard(
      String crop, Map<String, dynamic> disease, int index) {
    final severity = (disease['severity'] as double?) ?? 0.5;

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
        title: Text(
          disease['name'] as String,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          disease['description'] as String,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        leading: _buildSeverityIndicator(severity),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Symptoms:',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                ...(disease['symptoms'] as List<String>).map(
                  (symptom) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Expanded(child: Text(symptom)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => _showTreatments(disease['name'] as String),
                  icon: const Icon(Icons.medical_services, size: 18),
                  label: const Text('View Treatments'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeverityIndicator(double severity) {
    Color color;
    String label;

    if (severity >= 0.8) {
      color = Colors.red;
      label = 'High';
    } else if (severity >= 0.5) {
      color = Colors.orange;
      label = 'Medium';
    } else {
      color = Colors.green;
      label = 'Low';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber, color: color, size: 16),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showTreatments(String diseaseName) async {
    final treatments =
        await _treatmentService.getTreatmentsForDisease(diseaseName);

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Treatments for $diseaseName',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: treatments.length,
                itemBuilder: (context, index) =>
                    _buildTreatmentTile(treatments[index]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTreatmentTile(Treatment treatment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(treatment.typeIcon, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      treatment.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      treatment.type.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (treatment.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(treatment.description),
          ],
          if (treatment.dosage.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('💊 Dosage: ${treatment.dosage}'),
          ],
          if (treatment.sourceCitation.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '📚 Source: ${treatment.sourceCitation}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
