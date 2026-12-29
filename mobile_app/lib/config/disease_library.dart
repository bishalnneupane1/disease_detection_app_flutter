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
    {
      'name': 'Bacterial Spot',
      'description': 'Caused by Xanthomonas bacteria, spread by rain splash',
      'symptoms': [
        'Small dark water-soaked spots',
        'Spots turn brown with yellow halos',
        'Raised scabby spots on fruit',
      ],
      'severity': 0.6,
    },
    {
      'name': 'Target Spot',
      'description': 'Caused by the fungus Corynespora cassiicola',
      'symptoms': [
        'Brown spots with rings like a target',
        'Spots join and leaves yellow',
        'Sunken spots on fruit',
      ],
      'severity': 0.55,
    },
    {
      'name': 'Tomato Mosaic Virus',
      'description': 'A virus spread by hands, tools and seed',
      'symptoms': [
        'Light and dark green mottling',
        'Curled or narrow leaves',
        'Stunted plants and uneven ripening',
      ],
      'severity': 0.65,
    },
    {
      'name': 'Two-Spotted Spider Mite',
      'description': 'A tiny mite that sucks sap, worst in hot dry weather',
      'symptoms': [
        'Fine yellow speckles on leaves',
        'Fine webbing under leaves',
        'Leaves turn bronze and dry',
      ],
      'severity': 0.5,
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
    {
      'name': 'Early Blight',
      'description': 'Caused by the fungus Alternaria solani',
      'symptoms': [
        'Brown spots with rings like a target',
        'Yellowing around the spots',
        'Older leaves affected first',
      ],
      'severity': 0.6,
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
    {
      'name': 'Bacterial Leaf Streak',
      'description': 'Caused by Xanthomonas oryzae pv. oryzicola',
      'symptoms': [
        'Narrow water-soaked streaks between veins',
        'Streaks turn yellow-brown',
        'Tiny beads of bacterial ooze',
      ],
      'severity': 0.6,
    },
    {
      'name': 'Bacterial Panicle Blight',
      'description': 'Caused by Burkholderia glumae, worse in hot weather',
      'symptoms': [
        'Discolored, unfilled grains',
        'Panicles stay upright',
        'Brown patches at the grain base',
      ],
      'severity': 0.65,
    },
    {
      'name': 'Dead Heart (Stem Borer)',
      'description': 'Damage by stem borer caterpillars inside the stem',
      'symptoms': [
        'Central shoot dries and turns brown',
        'Dry shoot pulls out easily',
        'White empty panicles later (whitehead)',
      ],
      'severity': 0.7,
    },
    {
      'name': 'Downy Mildew',
      'description': 'Caused by Sclerophthora macrospora, favored by flooding',
      'symptoms': [
        'Stunted plants',
        'Twisted, yellow-striped leaves',
        'Deformed panicles',
      ],
      'severity': 0.5,
    },
    {
      'name': 'Rice Hispa (Insect)',
      'description': 'Damage by the hispa beetle and its larvae',
      'symptoms': [
        'White streaks where beetles scrape leaves',
        'Blotches from larvae tunnelling inside',
        'Leaves turn whitish and dry',
      ],
      'severity': 0.55,
    },
    {
      'name': 'Leaf Scald',
      'description': 'Caused by the fungus Microdochium oryzae',
      'symptoms': [
        'Lesions start at leaf tips or edges',
        'Bands of light tan and dark brown',
        'Leaf tips dry out',
      ],
      'severity': 0.5,
    },
    {
      'name': 'Tungro',
      'description': 'A virus disease spread by green leafhoppers',
      'symptoms': [
        'Yellow to orange leaves from the tip',
        'Stunted plants with fewer tillers',
        'Delayed flowering and poor grain',
      ],
      'severity': 0.8,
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
    {
      'name': 'Black Rot',
      'description': 'Caused by the fungus Botryosphaeria obtusa',
      'symptoms': [
        'Purple spots that enlarge with brown centers ("frog-eye")',
        'Rotting fruit with rings',
        'Sunken cankers on branches',
      ],
      'severity': 0.65,
    },
    {
      'name': 'Cedar Apple Rust',
      'description': 'A rust fungus that needs juniper (cedar) trees nearby',
      'symptoms': [
        'Bright yellow-orange spots on leaves',
        'Small tubes under the spots',
        'Early leaf drop',
      ],
      'severity': 0.5,
    },
  ],
  'Wheat': [
    {
      'name': 'Yellow Rust',
      'description':
          'Stripe rust, caused by Puccinia striiformis; likes cool weather',
      'symptoms': [
        'Yellow pustules in stripes along the veins',
        'Yellow powder rubs off on fingers',
        'Reduced grain filling'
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
    {
      'name': 'Brown Rust',
      'description': 'Leaf rust, caused by Puccinia triticina',
      'symptoms': [
        'Scattered round orange-brown pustules',
        'Mostly on the upper leaf surface',
        'Leaves dry early',
      ],
      'severity': 0.75,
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
    {
      'name': 'Esca (Black Measles)',
      'description': 'A wood disease caused by several fungi',
      'symptoms': [
        'Yellow or red stripes between leaf veins (tiger stripes)',
        'Small dark spots on berries',
        'Sudden drying of shoots',
      ],
      'severity': 0.7,
    },
    {
      'name': 'Isariopsis Leaf Spot',
      'description': 'Caused by the fungus Pseudocercospora vitis',
      'symptoms': [
        'Dark brown irregular spots',
        'Spots with yellow edges',
        'Early leaf drop',
      ],
      'severity': 0.45,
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
      'name': 'Sigatoka',
      'description':
          'Leaf spot caused by Pseudocercospora fungi (yellow and black Sigatoka)',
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
    {
      'name': 'Cordana',
      'description': 'Cordana leaf spot, caused by Neocordana musae',
      'symptoms': [
        'Oval pale brown spots',
        'Dark border and yellow halo',
        'Spots often along leaf edges',
      ],
      'severity': 0.4,
    },
    {
      'name': 'Pestalotiopsis',
      'description': 'Leaf spot caused by Pestalotiopsis fungi',
      'symptoms': [
        'Brown to grey spots',
        'Tiny black dots inside the spots',
        'Leaf edges dry out',
      ],
      'severity': 0.4,
    },
    {
      'name': 'Xanthomonas Wilt',
      'description':
          'Banana bacterial wilt (Xanthomonas vasicola pv. musacearum), spread by insects and tools',
      'symptoms': [
        'Leaves yellow and wilt',
        'Yellow ooze from cut stems',
        'Fruit ripens early and unevenly; male bud rots',
      ],
      'severity': 0.95,
    },
  ],
  'Peach': [
    {
      'name': 'Bacterial Spot',
      'description': 'Caused by Xanthomonas arboricola pv. pruni',
      'symptoms': [
        'Small angular purple-brown spots',
        'Spot centers fall out (shot holes)',
        'Cracked, pitted fruit',
      ],
      'severity': 0.55,
    },
  ],
  'Cherry': [
    {
      'name': 'Powdery Mildew',
      'description': 'Caused by the fungus Podosphaera clandestina',
      'symptoms': [
        'White powdery patches on leaves',
        'Curled young leaves',
        'Patches on fruit',
      ],
      'severity': 0.45,
    },
  ],
  'Strawberry': [
    {
      'name': 'Leaf Scorch',
      'description': 'Caused by the fungus Diplocarpon earlianum',
      'symptoms': [
        'Many small purple spots',
        'Leaves look burned between spots',
        'Leaves dry and curl',
      ],
      'severity': 0.45,
    },
  ],
};
