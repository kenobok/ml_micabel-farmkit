// Static crop data — no network, no database, fully offline.

class CropInfo {
  final String id;
  final String name;
  final String emoji;
  final String category; // Tuber | Cereal | Vegetable | Legume | Fruit
  final String description;

  /// Planting months per region (1 = Jan … 12 = Dec).
  final Map<String, List<int>> plantingMonths;

  /// Days from planting to harvest.
  final int daysToMaturity;

  /// Estimated yield in tonnes per hectare.
  final double yieldPerHectare;

  final String soilType;
  final String spacing;
  final String fertiliser;
  final String waterNeeds;
  final List<String> commonPests;
  final List<String> careSteps;

  const CropInfo({
    required this.id,
    required this.name,
    required this.emoji,
    required this.category,
    required this.description,
    required this.plantingMonths,
    required this.daysToMaturity,
    required this.yieldPerHectare,
    required this.soilType,
    required this.spacing,
    required this.fertiliser,
    required this.waterNeeds,
    required this.commonPests,
    required this.careSteps,
  });

  /// Planting months for a given region (falls back to all months if region unknown).
  List<int> monthsForRegion(String region) =>
      plantingMonths[region] ?? plantingMonths.values.first;

  bool canPlantInRegionMonth(String region, int month) =>
      monthsForRegion(region).contains(month);
}

// ── Regions ─────────────────────────────────────────────────────
const List<String> kRegions = ['North', 'Middle Belt', 'South'];
const Map<String, String> kRegionDescriptions = {
  'North': 'Kano, Kaduna, Sokoto, Katsina, Bauchi — Sahel & Sudan savannah',
  'Middle Belt': 'Benue, Plateau, Nassarawa, FCT, Niger — Guinea savannah',
  'South': 'Lagos, Oyo, Rivers, Enugu, Cross River — Rainforest & coastal',
};

// ── Month names ──────────────────────────────────────────────────
const List<String> kMonthNames = [
  '', 'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
const List<String> kMonthShort = [
  '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

// ── Crop catalogue ───────────────────────────────────────────────
const List<CropInfo> kCrops = [

  CropInfo(
    id: 'yam',
    name: 'Yam',
    emoji: '🍠',
    category: 'Tuber',
    description:
        'Yam (Dioscorea spp.) is Nigeria\'s most culturally significant crop '
        'and a top earner for smallholder farmers. It thrives in well-drained '
        'loamy soils and requires earthed-up mounds for the tubers to develop.',
    plantingMonths: {
      'North': [2, 3, 4],
      'Middle Belt': [3, 4],
      'South': [2, 3, 4],
    },
    daysToMaturity: 210,
    yieldPerHectare: 15,
    soilType: 'Well-drained, deep loamy soil. pH 5.5–6.5.',
    spacing: '1 m × 1 m on mounds at least 30 cm high.',
    fertiliser:
        'Compost at planting. NPK 15-15-15 at 6 weeks. MOP at 10–12 weeks.',
    waterNeeds: 'Moderate. Avoid waterlogging. Drought-tolerant once established.',
    commonPests: [
      'Yam beetle (Heteroligus meles)',
      'Yam mosaic virus',
      'Scale insects',
      'Mealy bugs',
    ],
    careSteps: [
      'Prepare high mounds (30–40 cm) and incorporate compost before planting.',
      'Plant seed yams of 200–500 g treated with wood ash or fungicide.',
      'Stake vines at 4–6 weeks to support growth.',
      'Apply NPK 15-15-15 at 6 weeks after sprouting.',
      'Weed twice during the first 10 weeks.',
      'Apply MOP at tuber bulking stage (10–12 weeks) to boost tuber size.',
      'Harvest when leaves yellow and vines begin to dry (5–7 months).',
    ],
  ),

  CropInfo(
    id: 'cassava',
    name: 'Cassava',
    emoji: '🌿',
    category: 'Tuber',
    description:
        'Cassava is Nigeria\'s most important staple by volume, tolerant of '
        'poor soils and prolonged drought. It is processed into garri, fufu, '
        'starch, and flour.',
    plantingMonths: {
      'North': [5, 6],
      'Middle Belt': [3, 4, 5],
      'South': [3, 4, 9, 10],
    },
    daysToMaturity: 365,
    yieldPerHectare: 20,
    soilType: 'Sandy loam to loam. pH 5.5–6.5. Tolerates poor soils.',
    spacing: '1 m × 1 m. Plant stem cuttings (25–30 cm) at a 45° angle.',
    fertiliser:
        'NPK 15-15-15 at 8 weeks. Top-dress with urea at 3 months if needed.',
    waterNeeds: 'Drought-tolerant. Needs rain or irrigation at establishment.',
    commonPests: [
      'Cassava mealybug (Phenacoccus manihoti)',
      'Cassava green mite',
      'Cassava mosaic disease (CMD)',
      'Cassava bacterial blight (CBB)',
    ],
    careSteps: [
      'Select healthy, disease-free stem cuttings from 8–12-month-old plants.',
      'Plant at the onset of rains to ensure good establishment.',
      'Weed at 4, 8, and 12 weeks after planting.',
      'Apply NPK 15-15-15 at 8 weeks (150–200 kg/ha).',
      'Monitor for mosaic virus — remove and destroy infected plants.',
      'Harvest at 12–18 months when roots have sized up.',
    ],
  ),

  CropInfo(
    id: 'maize',
    name: 'Maize (Corn)',
    emoji: '🌽',
    category: 'Cereal',
    description:
        'Maize is the most widely grown cereal in Nigeria, used for food, '
        'animal feed, and industrial starch. It responds very well to good '
        'agronomic practices and improved seed varieties.',
    plantingMonths: {
      'North': [5, 6],
      'Middle Belt': [4, 5],
      'South': [3, 4, 8, 9],
    },
    daysToMaturity: 90,
    yieldPerHectare: 3,
    soilType: 'Well-drained loamy soil. pH 5.8–7.0.',
    spacing: '75 cm × 25 cm (2 seeds per hole, thin to 1 plant).',
    fertiliser:
        'NPK 15-15-15 at planting (60 kg/ha). Urea 3–4 weeks after emergence.',
    waterNeeds: 'High. Critical at silking (tasselling) stage.',
    commonPests: [
      'Fall armyworm (Spodoptera frugiperda)',
      'Stem borers',
      'Maize weevil (storage)',
      'Leaf blight',
    ],
    careSteps: [
      'Plough and harrow field. Apply compost or manure before planting.',
      'Plant 2 seeds per hole at 3–5 cm depth at onset of rains.',
      'Apply NPK 15-15-15 at planting and thin to 1 plant/hole at 2 weeks.',
      'Apply urea (top-dress) 3–4 weeks after emergence.',
      'Weed at 3 and 6 weeks. Maize cannot compete with weeds early on.',
      'Scout for fall armyworm weekly. Spray neem or approved insecticide if found.',
      'Harvest when husks dry and kernels are hard (80–95 days).',
    ],
  ),

  CropInfo(
    id: 'tomato',
    name: 'Tomato',
    emoji: '🍅',
    category: 'Vegetable',
    description:
        'Tomato is a high-value vegetable crop grown across Nigeria. Dry-season '
        'production with irrigation typically yields premium prices when fresh '
        'supply is low on the market.',
    plantingMonths: {
      'North': [9, 10, 11],
      'Middle Belt': [9, 10],
      'South': [9, 10, 11],
    },
    daysToMaturity: 90,
    yieldPerHectare: 20,
    soilType: 'Well-drained loam or sandy loam. pH 6.0–7.0.',
    spacing: '60 cm × 50 cm. Transplant seedlings raised in nursery (3–4 weeks).',
    fertiliser:
        'Compost at land prep. NPK 15-15-15 at transplanting. CAN at 3–4 weeks.',
    waterNeeds: 'High and consistent. Irregular watering causes blossom-end rot.',
    commonPests: [
      'Tomato leaf miner (Tuta absoluta)',
      'Whitefly (transmits viruses)',
      'Early and late blight (Alternaria, Phytophthora)',
      'Bacterial wilt',
    ],
    careSteps: [
      'Raise seedlings in nursery beds for 3–4 weeks before transplanting.',
      'Transplant in the evening or on a cloudy day to reduce transplant shock.',
      'Stake plants at 30 cm height to keep fruits off the ground.',
      'Water consistently — drip irrigation is best to avoid leaf wetness.',
      'Apply CAN or urea 3 weeks after transplanting for leafy growth.',
      'Switch to potassium-rich fertiliser (MOP) at flowering to improve fruit set.',
      'Harvest at breaker stage (first colour change) for longest shelf life.',
    ],
  ),

  CropInfo(
    id: 'pepper',
    name: 'Pepper (Tatashe / Rodo)',
    emoji: '🫑',
    category: 'Vegetable',
    description:
        'Pepper (both sweet tatashe and hot rodo) is one of Nigeria\'s most '
        'economically important vegetable crops. It is dried, blended, and used '
        'fresh across all Nigerian cuisines.',
    plantingMonths: {
      'North': [9, 10],
      'Middle Belt': [9, 10],
      'South': [3, 4, 9, 10],
    },
    daysToMaturity: 120,
    yieldPerHectare: 10,
    soilType: 'Sandy loam to clay loam. pH 5.5–6.8.',
    spacing: '60 cm × 45 cm after nursery transplanting.',
    fertiliser:
        'NPK 20-10-10 at transplanting. Top-dress with CAN at 4 and 8 weeks.',
    waterNeeds: 'Moderate. Avoid drought stress during flowering.',
    commonPests: [
      'Aphids (Myzus persicae)',
      'Thrips',
      'Pepper mosaic virus',
      'Anthracnose (fruit rot)',
    ],
    careSteps: [
      'Raise seedlings in nursery for 4–5 weeks.',
      'Transplant at 6-leaf stage in the evening.',
      'Mulch around plants to conserve soil moisture.',
      'Spray neem oil weekly as a preventive for aphids and thrips.',
      'Remove and destroy virus-infected plants immediately.',
      'Begin harvesting green peppers at 10–12 weeks; red/dry at 16–18 weeks.',
    ],
  ),

  CropInfo(
    id: 'onion',
    name: 'Onion',
    emoji: '🧅',
    category: 'Vegetable',
    description:
        'Onion is best grown in the dry season in Nigeria, particularly in '
        'the northern states near Sokoto, Kebbi, and Kano. It commands high '
        'prices at markets across the country.',
    plantingMonths: {
      'North': [10, 11],
      'Middle Belt': [10, 11],
      'South': [10, 11],
    },
    daysToMaturity: 120,
    yieldPerHectare: 15,
    soilType: 'Sandy loam with good drainage. pH 6.0–7.5.',
    spacing: '30 cm × 10 cm in raised beds or ridges.',
    fertiliser:
        'Compost at land prep. NPK 15-15-15 at transplanting. Sulphate of ammonia at 3 weeks.',
    waterNeeds: 'High. Irrigate every 5–7 days in dry season.',
    commonPests: [
      'Thrips (Thrips tabaci)',
      'Purple blotch (Alternaria porri)',
      'Downy mildew',
      'Onion bulb mites (storage)',
    ],
    careSteps: [
      'Sow seeds in nursery or use sets (small bulbs) for transplanting.',
      'Transplant at 6–7 weeks when seedlings are pencil-thick.',
      'Irrigate consistently — dry periods halt bulb formation.',
      'Side-dress with NPK at 4 weeks; reduce nitrogen near harvest.',
      'Stop irrigation 2 weeks before harvest to firm up bulbs.',
      'Harvest when tops fall over and outer skin papery. Cure in shade for 2 weeks.',
    ],
  ),

  CropInfo(
    id: 'cowpea',
    name: 'Cowpea (Beans)',
    emoji: '🫘',
    category: 'Legume',
    description:
        'Cowpea (Vigna unguiculata) is Nigeria\'s most important grain legume '
        'and a key protein source. It fixes atmospheric nitrogen, making it an '
        'excellent rotation crop that improves soil fertility.',
    plantingMonths: {
      'North': [6, 7],
      'Middle Belt': [6, 7],
      'South': [4, 5, 9],
    },
    daysToMaturity: 75,
    yieldPerHectare: 0.8,
    soilType: 'Sandy loam to loam. pH 5.5–6.5. Tolerates poor soils.',
    spacing: '75 cm × 20 cm (2 seeds/hole).',
    fertiliser:
        'Single superphosphate (SSP) at planting — 50 kg/ha. Avoid excess nitrogen.',
    waterNeeds: 'Low to moderate. Drought-tolerant but needs rain at flowering.',
    commonPests: [
      'Pod borers (Maruca vitrata)',
      'Cowpea aphid (Aphis craccivora)',
      'Thrips',
      'Bruchid weevil (storage pest)',
    ],
    careSteps: [
      'Plant at onset of rains. Inoculate seeds with Rhizobium for better N-fixation.',
      'Apply SSP (phosphate) only — cowpea fixes its own nitrogen.',
      'Weed at 3 and 6 weeks.',
      'Scout for pod borers from 6 weeks onward — spray neem extract if found.',
      'Harvest when 80% of pods are dry (brown). Avoid leaving in field after maturity.',
      'Sun-dry pods and thresh. Store in hermetic bags to prevent weevil damage.',
    ],
  ),

  CropInfo(
    id: 'groundnut',
    name: 'Groundnut (Peanut)',
    emoji: '🥜',
    category: 'Legume',
    description:
        'Groundnut is a major oil seed and protein crop in Nigeria, especially '
        'in the northern states. The haulms also serve as high-quality livestock feed.',
    plantingMonths: {
      'North': [5, 6],
      'Middle Belt': [5, 6],
      'South': [4, 5],
    },
    daysToMaturity: 120,
    yieldPerHectare: 1.5,
    soilType: 'Well-drained sandy loam. pH 5.5–7.0. Loose soil for peg penetration.',
    spacing: '60 cm × 15 cm.',
    fertiliser:
        'SSP at planting (30 kg P₂O₅/ha). Gypsum at peg formation stage.',
    waterNeeds: 'Moderate. Critical at flowering and peg formation.',
    commonPests: [
      'Groundnut rosette virus',
      'Leaf spot (Cercospora spp.)',
      'Thrips (virus vector)',
      'Aphids',
    ],
    careSteps: [
      'Till soil deeply (25–30 cm) so pegs can penetrate easily.',
      'Treat seeds with Thiram fungicide before planting.',
      'Apply SSP at planting — groundnut needs phosphorus, not nitrogen.',
      'Weed twice in the first 8 weeks before canopy closure.',
      'Apply gypsum (calcium sulphate) at 30 days to prevent empty pods.',
      'Harvest by pulling plants when leaves begin to yellow (110–130 days).',
      'Dry pods in the sun for 5–7 days before storage.',
    ],
  ),

  CropInfo(
    id: 'soybean',
    name: 'Soybean',
    emoji: '🌱',
    category: 'Legume',
    description:
        'Soybean is a high-protein legume increasingly grown in Nigeria\'s '
        'Middle Belt for food, oil, and livestock feed. It is one of the most '
        'profitable rotation crops for cereal farmers.',
    plantingMonths: {
      'North': [6, 7],
      'Middle Belt': [5, 6],
      'South': [4, 5],
    },
    daysToMaturity: 120,
    yieldPerHectare: 2.5,
    soilType: 'Well-drained loamy soil. pH 6.0–7.0.',
    spacing: '60 cm × 5 cm (drilled) or 60 cm × 10 cm (planted).',
    fertiliser:
        'SSP 50 kg/ha at planting. Rhizobium inoculant for N-fixation. Avoid excess N.',
    waterNeeds: 'Moderate. Drought-tolerant but sensitive at pod fill.',
    commonPests: [
      'Soybean pod suckers (Riptortus dentipes)',
      'Soybean mosaic virus',
      'Frog-eye leaf spot',
      'Rust (Phakopsora pachyrhizi)',
    ],
    careSteps: [
      'Inoculate seeds with Bradyrhizobium inoculant before planting for best yields.',
      'Apply SSP phosphate — soybean fixes its own nitrogen with good inoculation.',
      'Weed at 3 and 6 weeks. Soybean is sensitive to weed competition.',
      'Spray for pod suckers from 8 weeks onward.',
      'Harvest when 95% of pods are brown and leaves have dropped (110–130 days).',
      'Thresh and sun-dry grain to below 13% moisture for safe storage.',
    ],
  ),

  CropInfo(
    id: 'rice',
    name: 'Rice',
    emoji: '🌾',
    category: 'Cereal',
    description:
        'Rice is Nigeria\'s most consumed grain by urban households. Upland rice '
        'can be grown without standing water on well-drained slopes; lowland/paddy '
        'rice is grown in valleys and floodplains.',
    plantingMonths: {
      'North': [6, 7],
      'Middle Belt': [5, 6],
      'South': [5, 6],
    },
    daysToMaturity: 150,
    yieldPerHectare: 4,
    soilType: 'Loam to clay loam. pH 5.5–6.5. Waterlogging-tolerant (lowland).',
    spacing: '25 cm × 25 cm transplanted; or 20 cm row spacing (direct seeding).',
    fertiliser:
        'NPK 15-15-15 at 2 weeks. Urea top-dress at tillering (4 weeks) and panicle initiation.',
    waterNeeds: 'High (lowland: standing water 5–10 cm). Upland: relies on rainfall.',
    commonPests: [
      'Rice blast (Pyricularia oryzae)',
      'Rice yellow mottle virus (RYMV)',
      'Stemborer (Chilo suppressalis)',
      'Birds at grain fill',
    ],
    careSteps: [
      'Select improved varieties (e.g., FARO 44, NERICA) for best yield.',
      'For upland rice: direct seed in rows at onset of rains.',
      'Apply NPK at 2 weeks; urea at tillering (4 weeks) and panicle initiation.',
      'Weed at 3, 6, and 9 weeks. Weeds are the biggest upland yield thief.',
      'Scout for blast disease — avoid excess nitrogen which worsens blast.',
      'Harvest when 80–85% of grains are golden-brown. Use a sickle or combine.',
      'Thresh immediately and dry grain to 14% moisture for milling.',
    ],
  ),

  CropInfo(
    id: 'sweet_potato',
    name: 'Sweet Potato',
    emoji: '🍠',
    category: 'Tuber',
    description:
        'Sweet potato is fast-maturing, nutritious, and suitable for both '
        'home consumption and sale. Orange-fleshed varieties are rich in '
        'vitamin A, making them a key food-security crop.',
    plantingMonths: {
      'North': [6, 7],
      'Middle Belt': [5, 6],
      'South': [3, 4, 9],
    },
    daysToMaturity: 120,
    yieldPerHectare: 15,
    soilType: 'Sandy loam. pH 5.5–6.5. Avoid heavy clay.',
    spacing: '100 cm × 30 cm on ridges.',
    fertiliser:
        'NPK 15-15-15 at 2 weeks (60 kg/ha). Top-dress with MOP at 6 weeks.',
    waterNeeds: 'Moderate. Drought-tolerant once vines cover the ground.',
    commonPests: [
      'Sweet potato weevil (Cylas puncticollis)',
      'Sweet potato virus disease',
      'Whiteflies',
      'Scurf (Monilochaetes infuscans)',
    ],
    careSteps: [
      'Plant vine cuttings (30 cm) on ridges at a 45° angle.',
      'Ensure cuttings come from disease-free mother plants.',
      'Apply NPK at 2 weeks after planting.',
      'Weed twice in the first 6 weeks until vines smother weeds.',
      'Avoid excessive nitrogen — it promotes vine growth over tuber formation.',
      'Harvest at 3.5–4 months when leaves begin to yellow and stems crack soil.',
    ],
  ),

  CropInfo(
    id: 'plantain',
    name: 'Plantain / Banana',
    emoji: '🍌',
    category: 'Fruit',
    description:
        'Plantain and banana are perennial crops that produce for 3–5 years '
        'from a single planting. They are a major food and income source in '
        'southern Nigeria and generate ratoon (second) crops automatically.',
    plantingMonths: {
      'North': [5, 6],
      'Middle Belt': [3, 4],
      'South': [3, 4, 9, 10],
    },
    daysToMaturity: 365,
    yieldPerHectare: 20,
    soilType: 'Deep, well-drained loam rich in organic matter. pH 5.5–7.0.',
    spacing: '3 m × 3 m (1,100 plants/ha). Allow one ratoon per plant.',
    fertiliser:
        'Compost (10 kg per plant) at planting. NPK 15-15-15 every 3 months.',
    waterNeeds: 'High. Sensitive to drought. Mulch heavily to conserve moisture.',
    commonPests: [
      'Black sigatoka (Pseudocercospora fijiensis)',
      'Banana weevil (Cosmopolites sordidus)',
      'Fusarium wilt (Panama disease)',
      'Nematodes',
    ],
    careSteps: [
      'Plant suckers or tissue-culture plantlets from clean, disease-free sources.',
      'Dig deep planting holes (60 cm × 60 cm). Incorporate compost.',
      'Mulch with dry grass or banana leaves to conserve moisture.',
      'Desuck — allow only one ratoon sucker per plant to develop.',
      'Apply NPK every 3 months around the drip line of the plant.',
      'Prop bunches with bamboo poles to prevent toppling under bunch weight.',
      'Harvest when fingers are plump and the crown (tip) begins to round (10–14 months for first bunch).',
    ],
  ),

  CropInfo(
    id: 'watermelon',
    name: 'Watermelon',
    emoji: '🍉',
    category: 'Fruit',
    description:
        'Watermelon is a fast-maturing, high-value fruit crop that grows '
        'well in warm, dry conditions with irrigation. It is especially '
        'profitable in the north during the dry season.',
    plantingMonths: {
      'North': [2, 3, 10, 11],
      'Middle Belt': [2, 3, 10],
      'South': [2, 3],
    },
    daysToMaturity: 90,
    yieldPerHectare: 25,
    soilType: 'Sandy loam. pH 6.0–7.0. Excellent drainage required.',
    spacing: '2 m × 1 m (hills of 2–3 seeds; thin to 1 plant).',
    fertiliser:
        'NPK 20-20-20 at planting. Switch to low-nitrogen, high-K at fruiting.',
    waterNeeds: 'High at establishment and fruiting. Reduce at final ripening.',
    commonPests: [
      'Aphids and whiteflies (virus vectors)',
      'Fusarium wilt',
      'Anthracnose',
      'Cucumber mosaic virus',
    ],
    careSteps: [
      'Prepare ridges or raised beds. Incorporate compost before planting.',
      'Plant seeds 3 cm deep after the last frost or at dry season onset with irrigation.',
      'Thin to one strong plant per hill at 2 weeks.',
      'Pollination: ensure bees are present or hand-pollinate in early morning.',
      'Apply foliar potassium at fruit set to improve size and sweetness.',
      'Harvest when the tendril nearest the fruit dries and the ground spot turns yellow.',
    ],
  ),

  CropInfo(
    id: 'okra',
    name: 'Okra (Lady\'s Finger)',
    emoji: '🥦',
    category: 'Vegetable',
    description:
        'Okra is one of Nigeria\'s most widely consumed vegetables, used in '
        'soups across all regions. It is fast-growing, heat-tolerant, and '
        'ideal for both home gardens and commercial production.',
    plantingMonths: {
      'North': [5, 6, 9],
      'Middle Belt': [4, 5],
      'South': [3, 4, 9],
    },
    daysToMaturity: 60,
    yieldPerHectare: 6,
    soilType: 'Loamy soil. pH 6.0–7.5.',
    spacing: '60 cm × 30 cm.',
    fertiliser:
        'NPK 15-15-15 at 2 weeks. CAN top-dress at 4 weeks.',
    waterNeeds: 'Moderate. Water-stressed okra becomes tough and fibrous.',
    commonPests: [
      'Aphids',
      'Jassids (leafhoppers)',
      'Okra mosaic virus',
      'Powdery mildew',
    ],
    careSteps: [
      'Soak seeds overnight before planting to improve germination.',
      'Plant 2 seeds per hole; thin to 1 plant at 2 weeks.',
      'Apply NPK 2 weeks after emergence.',
      'Water consistently — irregular watering causes stunted pods.',
      'Harvest pods every 2–3 days when 8–10 cm long. Older pods become woody.',
      'Stop harvesting 2 weeks before end of season to allow seed pods to mature.',
    ],
  ),

  CropInfo(
    id: 'spinach_efo',
    name: 'Spinach (Efo Tete)',
    emoji: '🥬',
    category: 'Vegetable',
    description:
        'Efo Tete (African spinach/Amaranth) is a fast-growing leafy vegetable '
        'consumed throughout Nigeria. It grows almost year-round and is a popular '
        'backyard and commercial crop for urban and peri-urban farmers.',
    plantingMonths: {
      'North': [3, 4, 5, 9, 10],
      'Middle Belt': [3, 4, 5, 9, 10],
      'South': [3, 4, 5, 9, 10],
    },
    daysToMaturity: 45,
    yieldPerHectare: 10,
    soilType: 'Loamy soil, high organic matter. pH 5.5–7.0.',
    spacing: '30 cm × 20 cm or broadcast in prepared beds.',
    fertiliser:
        'Compost or manure. CAN or urea every 2 weeks for lush leaf growth.',
    waterNeeds: 'High. Water every 1–2 days in dry weather.',
    commonPests: [
      'Aphids',
      'Cutworms',
      'Slugs and snails',
      'Leaf miners',
    ],
    careSteps: [
      'Prepare seedbed and broadcast seeds thinly. Cover lightly with soil.',
      'Thin to final spacing at 10–14 days.',
      'Apply nitrogen fertiliser (CAN/urea) every 2 weeks for leafy growth.',
      'Water daily in dry conditions.',
      'Harvest leaves progressively from 4–5 weeks. Cut top 10–15 cm.',
      'Allow to re-grow and harvest again — plant produces 3–4 cuts.',
    ],
  ),

  CropInfo(
    id: 'bitter_leaf',
    name: 'Bitter Leaf (Ewuro)',
    emoji: '🍃',
    category: 'Vegetable',
    description:
        'Bitter leaf (Vernonia amygdalina) is a perennial shrub cultivated '
        'for its edible and medicinal leaves. It is a low-input crop that '
        'can produce continuously once established.',
    plantingMonths: {
      'North': [5, 6],
      'Middle Belt': [4, 5],
      'South': [3, 4, 9],
    },
    daysToMaturity: 60,
    yieldPerHectare: 5,
    soilType: 'Tolerates most soils. Prefers loamy soil. pH 5.0–7.0.',
    spacing: '1 m × 1 m from stem cuttings.',
    fertiliser: 'Compost or organic manure. Minimal fertiliser required.',
    waterNeeds: 'Low to moderate. Very drought-tolerant once established.',
    commonPests: [
      'Stem borers',
      'Leaf-feeding caterpillars',
      'Leaf spot diseases',
    ],
    careSteps: [
      'Plant stem cuttings (20–30 cm) directly in prepared soil.',
      'Water for the first 2–3 weeks until cuttings establish.',
      'Mulch around plants to conserve moisture.',
      'Prune every 4–6 weeks to harvest and stimulate bushy re-growth.',
      'Apply compost once per season for sustained production.',
      'Propagate new plants from cuttings whenever needed.',
    ],
  ),

  CropInfo(
    id: 'cucumber',
    name: 'Cucumber',
    emoji: '🥒',
    category: 'Vegetable',
    description:
        'Cucumber is a profitable short-cycle crop especially suited to '
        'dry-season production with drip irrigation. It is widely consumed '
        'fresh and has a growing demand in urban Nigerian markets.',
    plantingMonths: {
      'North': [10, 11, 2, 3],
      'Middle Belt': [9, 10, 3],
      'South': [2, 3, 9],
    },
    daysToMaturity: 60,
    yieldPerHectare: 20,
    soilType: 'Sandy loam. pH 6.0–7.0. Excellent drainage.',
    spacing: '1.5 m × 50 cm on ridges. Trellis for vertical growth.',
    fertiliser:
        'NPK 20-20-20 at planting. CAN at 3 weeks. K-rich fertiliser at fruiting.',
    waterNeeds: 'High. Consistent moisture prevents bitter fruits.',
    commonPests: [
      'Cucumber mosaic virus (CMV)',
      'Downy mildew',
      'Aphids and whiteflies',
      'Fruit flies',
    ],
    careSteps: [
      'Direct-seed 2–3 seeds per hole; thin to 1 plant at 2 weeks.',
      'Erect a trellis (bamboo, wire or rope) for vines to climb — improves yield.',
      'Drip irrigate or water at the base — wet leaves encourage mildew.',
      'Apply fungicide at first sign of downy mildew.',
      'Harvest every 2 days once fruits reach market size (15–20 cm).',
      'Never leave over-mature fruits on the vine — it stops further production.',
    ],
  ),

  CropInfo(
    id: 'carrot',
    name: 'Carrot',
    emoji: '🥕',
    category: 'Vegetable',
    description:
        'Carrot grows best in cool, dry conditions and is primarily cultivated '
        'in Nigeria\'s northern states and Jos Plateau during the dry season. '
        'It commands good market prices and stores well post-harvest.',
    plantingMonths: {
      'North': [10, 11],
      'Middle Belt': [10, 11],
      'South': [10, 11],
    },
    daysToMaturity: 90,
    yieldPerHectare: 15,
    soilType: 'Deep, loose sandy loam. pH 6.0–6.8. Free of stones.',
    spacing: '30 cm × 5 cm (broadcast in rows and thin).',
    fertiliser:
        'NPK 15-15-15 at 3 weeks. Avoid excess nitrogen (forked roots).',
    waterNeeds: 'Moderate and consistent. Irregular watering causes cracking.',
    commonPests: [
      'Carrot fly (Psila rosae)',
      'Alternaria leaf blight',
      'Aphids',
      'Nematodes',
    ],
    careSteps: [
      'Till soil deeply (30 cm) and break up all clods — loose soil = straight carrots.',
      'Mix seeds with fine sand before broadcasting for even distribution.',
      'Water lightly and frequently until germination (10–14 days).',
      'Thin to final spacing at 3 weeks after germination.',
      'Apply NPK at 3 weeks. Do not over-fertilise with nitrogen.',
      'Harvest at 80–100 days when roots are well-sized. Avoid leaving in ground too long.',
    ],
  ),

  CropInfo(
    id: 'sorghum',
    name: 'Sorghum (Guinea corn)',
    emoji: '🌾',
    category: 'Cereal',
    description:
        'Sorghum is the most drought-tolerant staple cereal in Nigeria and '
        'a key food security crop in the north. It is used for pito (beer), '
        'tuwo, and as animal feed.',
    plantingMonths: {
      'North': [5, 6],
      'Middle Belt': [5, 6],
      'South': [4, 5],
    },
    daysToMaturity: 120,
    yieldPerHectare: 2,
    soilType: 'Tolerates poor soils. Best in loam. pH 5.5–7.5.',
    spacing: '75 cm × 20 cm.',
    fertiliser: 'NPK 15-15-15 at planting. Urea top-dress at 4 weeks.',
    waterNeeds: 'Low. Highly drought-tolerant.',
    commonPests: [
      'Sorghum shoot fly (Atherigona soccata)',
      'Stem borers',
      'Bird damage at grain fill',
      'Grain mould in humid areas',
    ],
    careSteps: [
      'Plant at the onset of rains. 2–3 seeds per hole, thin to 1.',
      'Apply NPK at planting; top-dress with urea at 4 weeks.',
      'Weed at 3 and 6 weeks.',
      'Monitor for shoot fly in seedling stage — treat early if needed.',
      'Bird-scare is essential during grain fill (8–12 weeks after heading).',
      'Harvest when panicle heads are fully dry. Thresh and store in a cool dry place.',
    ],
  ),

  CropInfo(
    id: 'millet',
    name: 'Millet (Pearl millet)',
    emoji: '🌿',
    category: 'Cereal',
    description:
        'Pearl millet (Pennisetum glaucum) is the main staple of Nigeria\'s '
        'Sahel region, grown in very dry areas where maize cannot survive. '
        'It is used for tuwo, kunu, and animal feed.',
    plantingMonths: {
      'North': [5, 6],
      'Middle Belt': [5, 6],
      'South': [4, 5],
    },
    daysToMaturity: 90,
    yieldPerHectare: 1.5,
    soilType: 'Sandy soils. pH 5.0–8.0. Extremely tolerant of poor soils.',
    spacing: '75 cm × 30 cm.',
    fertiliser: 'Low input. Apply 30 kg N/ha at 3 weeks if soil is very poor.',
    waterNeeds: 'Very low. Among the most drought-tolerant cereals.',
    commonPests: [
      'Striga (witchweed — a parasitic plant)',
      'Downy mildew',
      'Stem borers',
      'Birds',
    ],
    careSteps: [
      'Plant 2–3 seeds per hole at 3 cm depth at first rains.',
      'Thin to 1–2 plants per hole at 2 weeks.',
      'Apply a small amount of NPK if soil is very poor.',
      'Weed at 3 weeks — millet establishes fast and competes well afterward.',
      'Monitor for Striga (small purple/yellow parasite) — hand-pull before flowering.',
      'Harvest heads when grains are hard and cannot be dented with a fingernail.',
    ],
  ),
];

// ── Lookup helpers ───────────────────────────────────────────────

/// Find a crop by its ID.
CropInfo? cropById(String id) {
  try {
    return kCrops.firstWhere((c) => c.id == id);
  } catch (_) {
    return null;
  }
}

/// All unique categories.
List<String> get kCategories {
  final cats = kCrops.map((c) => c.category).toSet().toList();
  cats.sort();
  return cats;
}

/// Crops that can be planted in a given region and month.
List<CropInfo> cropsForRegionMonth(String region, int month) =>
    kCrops.where((c) => c.canPlantInRegionMonth(region, month)).toList();
