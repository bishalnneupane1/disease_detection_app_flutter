/// Diseases shown in the Disease Library, by crop.
///
/// Each disease the model can diagnose should have an entry with the same
/// name, so people can read about a result.
final Map<String, List<Map<String, dynamic>>> diseaseLibrary = {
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
