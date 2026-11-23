/**
 * SafarNama PK - Pakistan Travel Budget & Fuel Intelligence Dataset
 * Real-world highway distances, motorway toll rates, vehicle fuel economies,
 * stay pricing tiers, and local excursion expenses.
 */

export const ORIGIN_CITIES = [
  { id: 'islamabad', name: 'Islamabad / Rawalpindi', province: 'Federal Capital', icon: 'fa-city' },
  { id: 'lahore', name: 'Lahore', province: 'Punjab', icon: 'fa-mosque' },
  { id: 'karachi', name: 'Karachi', province: 'Sindh', icon: 'fa-anchor' },
  { id: 'peshawar', name: 'Peshawar', province: 'Khyber Pakhtunkhwa', icon: 'fa-archway' },
  { id: 'multan', name: 'Multan', province: 'South Punjab', icon: 'fa-sun' },
  { id: 'faisalabad', name: 'Faisalabad', province: 'Punjab', icon: 'fa-industry' },
  { id: 'quetta', name: 'Quetta', province: 'Balochistan', icon: 'fa-mountain' },
];

export const POPULAR_DESTINATIONS = [
  {
    id: 'hunza',
    name: 'Hunza Valley & Khunjerab Pass',
    region: 'Gilgit-Baltistan',
    image: 'https://images.unsplash.com/photo-1589182373726-e4f658ab50f0?auto=format&fit=crop&w=800&q=80',
    altitude: '2,500m - 4,693m',
    bestSeason: 'May to October',
    highlights: ['Attabad Lake', 'Passu Cones', 'Baltit Fort', 'Babusar / KKH'],
    jeepRequiredNotes: 'Car reaches Karimabad & Passu comfortably; 4x4 needed for Shimshal or Khunjerab in winter.'
  },
  {
    id: 'skardu',
    name: 'Skardu, Shigar & Deosai Plains',
    region: 'Gilgit-Baltistan',
    image: 'https://images.unsplash.com/photo-1627894483216-2138af692e32?auto=format&fit=crop&w=800&q=80',
    altitude: '2,228m - 4,114m',
    bestSeason: 'June to October',
    highlights: ['Shangrila Lake', 'Katpana Cold Desert', 'Deosai Plains', 'Basho Valley'],
    jeepRequiredNotes: 'Carpeted S-1 Expressway to Skardu; 4x4 Jeep mandatory for Deosai Plains & Basho.'
  },
  {
    id: 'swat',
    name: 'Swat Valley & Kalam',
    region: 'Khyber Pakhtunkhwa',
    image: 'https://images.unsplash.com/photo-1596401057633-54a8fe8ef647?auto=format&fit=crop&w=800&q=80',
    altitude: '980m - 2,000m',
    bestSeason: 'Year-Round (Snow in Jan-Feb)',
    highlights: ['Malam Jabba Ski Resort', 'Kalam Valley', 'Mahodand Lake', 'Fizagat Park'],
    jeepRequiredNotes: 'Motorway M-16 till Chakdara; sedans reach Kalam; 4x4 needed for Mahodand Lake.'
  },
  {
    id: 'naran',
    name: 'Naran, Kaghan & Babusar Pass',
    region: 'Khyber Pakhtunkhwa',
    image: 'https://images.unsplash.com/photo-1586348943529-beaae6c28db9?auto=format&fit=crop&w=800&q=80',
    altitude: '2,409m - 4,173m',
    bestSeason: 'June to October',
    highlights: ['Lake Saif-ul-Malook', 'Lulusar Lake', 'Babusar Top', 'Kunhar River Rafting'],
    jeepRequiredNotes: 'Carpeted N-15 up to Babusar; local 4x4 Jeep strictly mandatory for Lake Saif-ul-Malook.'
  },
  {
    id: 'neelum',
    name: 'Neelum Valley & Arang Kel',
    region: 'Azad Jammu & Kashmir',
    image: 'https://images.unsplash.com/photo-1609137144820-2210d65b93d3?auto=format&fit=crop&w=800&q=80',
    altitude: '1,615m - 2,550m',
    bestSeason: 'April to October',
    highlights: ['Kutton Waterfall', 'Keran Border View', 'Sharda Peeth', 'Arang Kel Cable Car'],
    jeepRequiredNotes: 'Car reaches Keran/Sharda; 4x4 Jeep recommended beyond Sharda towards Taobat / Ratti Gali.'
  },
  {
    id: 'kumrat',
    name: 'Kumrat Valley & Jahaz Banda',
    region: 'Upper Dir, KPK',
    image: 'https://images.unsplash.com/photo-1544735716-392fe2489ffa?auto=format&fit=crop&w=800&q=80',
    altitude: '2,400m - 3,100m',
    bestSeason: 'May to September',
    highlights: ['Kumrat Pine Forest', 'Panjkora River', 'Katora Lake', 'Jahaz Banda Meadows'],
    jeepRequiredNotes: 'Sedan reaches Thal; Thal to Kumrat forest requires 4x4 high-clearance vehicle.'
  },
  {
    id: 'gwadar',
    name: 'Gwadar & Makran Coastal Highway',
    region: 'Balochistan',
    image: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=800&q=80',
    altitude: 'Sea Level - 100m',
    bestSeason: 'October to March (Winter)',
    highlights: ['Kund Malir Beach', 'Princess of Hope', 'Ormara Beach', 'Hammerhead Peninsula'],
    jeepRequiredNotes: 'Entire N-10 Coastal Highway is silky smooth tarmac. Perfect for any sedan or hatchback.'
  },
  {
    id: 'murree',
    name: 'Murree, Galiyat & Nathia Gali',
    region: 'Punjab & KPK Hill Stations',
    image: 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=800&q=80',
    altitude: '2,200m - 2,500m',
    bestSeason: 'Year-Round (Summer Breeze & Winter Snow)',
    highlights: ['Mall Road Murree', 'Pipeline Track Ayubia', 'Miranjani Peak', 'Mukshpuri Top'],
    jeepRequiredNotes: 'Paved 4-lane expressway and carpeted hill roads. Ideal for all family cars.'
  }
];

/**
 * Route Matrix: Distances (km, one-way), Tolls (PKR, one-way), and Highway Route names
 */
export const ROUTE_MATRIX = {
  // Islamabad
  'islamabad-hunza': { distanceKm: 585, tollPKR: 1250, highway: 'M-15 Hazara Motorway → KKH N-35 / Babusar N-15' },
  'islamabad-skardu': { distanceKm: 645, tollPKR: 1250, highway: 'M-15 Hazara Motorway → KKH N-35 → S-1 Skardu Expressway' },
  'islamabad-swat': { distanceKm: 245, tollPKR: 850, highway: 'M-1 Motorway → Swat Expressway M-16 → Mingora / Kalam' },
  'islamabad-naran': { distanceKm: 265, tollPKR: 650, highway: 'M-15 Hazara Motorway (Mansehra) → Kaghan Valley N-15' },
  'islamabad-neelum': { distanceKm: 220, tollPKR: 350, highway: 'Murree Expressway (E-75) → Kohala Bridge → Muzaffarabad' },
  'islamabad-kumrat': { distanceKm: 380, tollPKR: 900, highway: 'M-1 → Swat Expressway → Chakdara → Dir → Thal' },
  'islamabad-gwadar': { distanceKm: 1720, tollPKR: 6800, highway: 'M-2 → M-4 → M-5 Multan-Sukkur → RCD Highway / N-85' },
  'islamabad-murree': { distanceKm: 65, tollPKR: 180, highway: 'Murree Expressway (E-75) Islamabad to Murree Toll' },

  // Lahore
  'lahore-hunza': { distanceKm: 955, tollPKR: 3950, highway: 'M-2 Motorway → M-15 Hazara Motorway → KKH N-35' },
  'lahore-skardu': { distanceKm: 1015, tollPKR: 3950, highway: 'M-2 Motorway → M-15 → KKH N-35 → S-1 Skardu Expressway' },
  'lahore-swat': { distanceKm: 615, tollPKR: 3550, highway: 'M-2 Motorway → M-1 → Swat Expressway M-16' },
  'lahore-naran': { distanceKm: 635, tollPKR: 3350, highway: 'M-2 Motorway → Hazara Motorway M-15 → N-15 Kaghan Highway' },
  'lahore-neelum': { distanceKm: 590, tollPKR: 3050, highway: 'M-2 Motorway → Rawalpindi Ring / E-75 → Muzaffarabad' },
  'lahore-kumrat': { distanceKm: 750, tollPKR: 3600, highway: 'M-2 Motorway → M-1 → Swat Expressway → Dir' },
  'lahore-gwadar': { distanceKm: 1420, tollPKR: 5400, highway: 'M-3 Motorway → M-4 → M-5 Sukkur → Khuzdar → N-85 Gwadar' },
  'lahore-murree': { distanceKm: 435, tollPKR: 2880, highway: 'M-2 Motorway (Lahore-Islamabad) → Murree Expressway E-75' },

  // Karachi
  'karachi-hunza': { distanceKm: 2150, tollPKR: 8900, highway: 'M-9 → M-5 Motorway → M-4 → M-2 → M-15 → KKH N-35' },
  'karachi-skardu': { distanceKm: 2210, tollPKR: 8900, highway: 'M-9 → M-5 → M-4 → M-2 → M-15 → KKH → S-1 Expressway' },
  'karachi-swat': { distanceKm: 1810, tollPKR: 8500, highway: 'M-9 → M-5 → M-4 → M-1 → Swat Expressway M-16' },
  'karachi-naran': { distanceKm: 1830, tollPKR: 8300, highway: 'M-9 → M-5 → M-4 → M-2 → M-15 → N-15 Kaghan' },
  'karachi-neelum': { distanceKm: 1785, tollPKR: 8000, highway: 'M-9 → M-5 → M-4 → M-2 → E-75 → Muzaffarabad' },
  'karachi-kumrat': { distanceKm: 1945, tollPKR: 8550, highway: 'M-9 → M-5 → M-4 → M-1 → M-16 → Dir → Kumrat' },
  'karachi-gwadar': { distanceKm: 630, tollPKR: 850, highway: 'N-10 Makran Coastal Highway (Hub → Kund Malir → Ormara → Gwadar)' },
  'karachi-murree': { distanceKm: 1630, tollPKR: 7830, highway: 'M-9 → M-5 → M-4 → M-2 → E-75 Murree Expressway' },

  // Peshawar
  'peshawar-hunza': { distanceKm: 635, tollPKR: 1450, highway: 'M-1 Motorway → M-15 Hazara Motorway → KKH N-35' },
  'peshawar-skardu': { distanceKm: 695, tollPKR: 1450, highway: 'M-1 Motorway → M-15 → KKH → S-1 Skardu Expressway' },
  'peshawar-swat': { distanceKm: 175, tollPKR: 450, highway: 'M-1 Motorway → Swat Expressway M-16 via Kernal Sher Khan' },
  'peshawar-naran': { distanceKm: 315, tollPKR: 850, highway: 'M-1 Motorway → M-15 Hazara Motorway → N-15 Kaghan' },
  'peshawar-neelum': { distanceKm: 270, tollPKR: 550, highway: 'M-1 → Murree / Abbottabad bypass → Muzaffarabad' },
  'peshawar-kumrat': { distanceKm: 310, tollPKR: 500, highway: 'M-1 → Swat Expressway → Chakdara → Dir → Thal' },
  'peshawar-gwadar': { distanceKm: 1850, tollPKR: 7100, highway: 'M-1 → M-2 → M-4 → M-5 → N-85 / Makran Coast' },
  'peshawar-murree': { distanceKm: 215, tollPKR: 380, highway: 'M-1 Motorway (Peshawar-Islamabad) → E-75 Murree Expressway' },

  // Multan
  'multan-hunza': { distanceKm: 1120, tollPKR: 4400, highway: 'M-4 Motorway → M-2 → M-15 Hazara Motorway → KKH N-35' },
  'multan-skardu': { distanceKm: 1180, tollPKR: 4400, highway: 'M-4 → M-2 → M-15 → KKH → S-1 Skardu Expressway' },
  'multan-swat': { distanceKm: 780, tollPKR: 4000, highway: 'M-4 Motorway → M-2 → M-1 → Swat Expressway M-16' },
  'multan-naran': { distanceKm: 800, tollPKR: 3800, highway: 'M-4 → M-2 → M-15 → N-15 Kaghan Highway' },
  'multan-neelum': { distanceKm: 755, tollPKR: 3500, highway: 'M-4 → M-2 → E-75 → Muzaffarabad' },
  'multan-kumrat': { distanceKm: 915, tollPKR: 4050, highway: 'M-4 → M-2 → M-1 → M-16 → Dir → Kumrat' },
  'multan-gwadar': { distanceKm: 1100, tollPKR: 3600, highway: 'M-5 Sukkur → Khuzdar / N-85 → Hoshab → Gwadar' },
  'multan-murree': { distanceKm: 600, tollPKR: 3330, highway: 'M-4 Motorway → M-2 → E-75 Murree Expressway' },

  // Faisalabad
  'faisalabad-hunza': { distanceKm: 900, tollPKR: 3600, highway: 'M-4 Motorway → M-2 → M-15 Hazara Motorway → KKH N-35' },
  'faisalabad-skardu': { distanceKm: 960, tollPKR: 3600, highway: 'M-4 → M-2 → M-15 → KKH → S-1 Skardu Expressway' },
  'faisalabad-swat': { distanceKm: 560, tollPKR: 3200, highway: 'M-4 → M-2 → M-1 → Swat Expressway M-16' },
  'faisalabad-naran': { distanceKm: 580, tollPKR: 3000, highway: 'M-4 → M-2 → M-15 → N-15 Kaghan Highway' },
  'faisalabad-neelum': { distanceKm: 535, tollPKR: 2700, highway: 'M-4 → M-2 → E-75 → Muzaffarabad' },
  'faisalabad-kumrat': { distanceKm: 695, tollPKR: 3250, highway: 'M-4 → M-2 → M-1 → M-16 → Dir' },
  'faisalabad-gwadar': { distanceKm: 1320, tollPKR: 5000, highway: 'M-4 → M-5 Sukkur → Khuzdar → N-85 Gwadar' },
  'faisalabad-murree': { distanceKm: 380, tollPKR: 2530, highway: 'M-4 → M-2 → E-75 Murree Expressway' },

  // Quetta
  'quetta-hunza': { distanceKm: 1480, tollPKR: 3800, highway: 'N-50 (Zhob / D.I. Khan) → M-14 Hakla-D.I. Khan → M-15 → KKH' },
  'quetta-skardu': { distanceKm: 1540, tollPKR: 3800, highway: 'N-50 → M-14 Motorway → M-15 → KKH → S-1 Skardu' },
  'quetta-swat': { distanceKm: 1140, tollPKR: 3400, highway: 'N-50 → M-14 Motorway → M-1 → Swat Expressway M-16' },
  'quetta-naran': { distanceKm: 1160, tollPKR: 3200, highway: 'N-50 → M-14 Motorway → M-15 → N-15 Kaghan' },
  'quetta-neelum': { distanceKm: 1115, tollPKR: 2900, highway: 'N-50 → M-14 Motorway → E-75 → Muzaffarabad' },
  'quetta-kumrat': { distanceKm: 1275, tollPKR: 3450, highway: 'N-50 → M-14 → M-1 → M-16 → Dir → Kumrat' },
  'quetta-gwadar': { distanceKm: 760, tollPKR: 400, highway: 'N-25 (Kalat / Khuzdar) → N-85 (Panjgur / Turbat) → Gwadar' },
  'quetta-murree': { distanceKm: 960, tollPKR: 2730, highway: 'N-50 → M-14 Hakla Motorway → E-75 Murree Expressway' },
};

/**
 * Vehicle profiles tailored to Pakistan roads
 */
export const VEHICLE_OPTIONS = [
  {
    id: 'bike',
    name: 'Adventure Motorbike',
    subtext: '125cc - 250cc (YBR, CB150, Benelli)',
    avgKmPerLiter: 38,
    fuelType: 'petrol',
    icon: 'fa-motorcycle',
    capacity: '1 - 2 riders',
    recommendedFor: 'Solo adventurers, budget riders, motorcycle touring clubs',
  },
  {
    id: 'hatchback',
    name: 'Economy Hatchback',
    subtext: 'Alto 660cc, Cultus, WagonR, Vitz',
    avgKmPerLiter: 16.5,
    fuelType: 'petrol',
    icon: 'fa-car-side',
    capacity: '3 - 4 people',
    recommendedFor: 'Couples, small budget families on carpeted routes (Hunza/Naran/Swat)',
  },
  {
    id: 'sedan',
    name: 'Executive Sedan',
    subtext: 'Corolla GLi/Grande, Civic, City, Yaris',
    avgKmPerLiter: 13.0,
    fuelType: 'petrol',
    icon: 'fa-car',
    capacity: '4 - 5 people',
    recommendedFor: 'Family comfort, highway cruising, smooth motorway suspension',
  },
  {
    id: 'crossover',
    name: 'Crossover SUV',
    subtext: 'Sportage, Tucson, Vezel, Oshan X7, Haval',
    avgKmPerLiter: 10.5,
    fuelType: 'petrol',
    icon: 'fa-car-rear',
    capacity: '5 people',
    recommendedFor: 'Generous luggage space, elevated road clearance, uphill power',
  },
  {
    id: 'suv4x4',
    name: 'Rugged 4WD / Off-Roader',
    subtext: 'Toyota Prado, Fortuner, Land Cruiser, Hilux Revo',
    avgKmPerLiter: 8.5,
    fuelType: 'diesel',
    icon: 'fa-truck-monster',
    capacity: '6 - 7 people',
    recommendedFor: 'Extreme mountain passes, high gradient rocky tracks, river crossings',
  },
  {
    id: 'van',
    name: 'Hiace Grand Cabin / Coaster',
    subtext: 'Toyota Hiace TRH200 or 20-Seater Coaster',
    avgKmPerLiter: 7.5,
    fuelType: 'diesel',
    icon: 'fa-van-shuttle',
    capacity: '10 - 14 people',
    recommendedFor: 'Large university groups, extended corporate teams, joint families',
  },
];

/**
 * Fuel prices in Pakistan (PKR per Litre) - realistic average 2024-2026
 */
export const DEFAULT_FUEL_PRICES = {
  petrol: 275,
  diesel: 282,
  hobc: 305, // High Octane
};

/**
 * Accommodation Tiers (PKR per room per night)
 */
export const ACCOMMODATION_TIERS = [
  {
    id: 'backpacker',
    name: 'Backpacker / Glamping Tent',
    pricePerRoomNight: 2800,
    tag: 'Budget Friendly',
    icon: 'fa-campground',
    description: 'Clean valley guest houses, riverside glamping pods, or shared hostel suites.',
  },
  {
    id: 'standard',
    name: 'Comfort Hotel (3-Star)',
    pricePerRoomNight: 7500,
    tag: 'Most Popular',
    icon: 'fa-hotel',
    description: 'Private bathroom, reliable hot water, electric heating, backup generator.',
  },
  {
    id: 'premium',
    name: 'Boutique Resort / Wooden Chalet',
    pricePerRoomNight: 16500,
    tag: 'Scenic Luxury',
    icon: 'fa-tree',
    description: 'Balcony overlooking glaciers/lakes, complimentary buffet breakfast, fire pit.',
  },
  {
    id: 'luxury',
    name: '5-Star Heritage / Serena Resorts',
    pricePerRoomNight: 34000,
    tag: 'Ultra Premium',
    icon: 'fa-crown',
    description: 'Luxury suites (Hunza Serena, Shigar Fort, Pearl Continental), spa, curated service.',
  },
];

/**
 * Dining & Food Tiers (PKR per person per day)
 */
export const DINING_TIERS = [
  {
    id: 'dhaba',
    name: 'Dhabas & Local Specialties',
    costPerPersonDay: 1600,
    icon: 'fa-mug-hot',
    details: 'Fresh dhoodh patti chai, parathas, authentic Shinwari Karahi, and roadside fruit.',
  },
  {
    id: 'standard',
    name: 'Family Restaurants & Cafes',
    costPerPersonDay: 3200,
    icon: 'fa-utensils',
    details: 'Continental breakfasts, lakefront trout fish dinners, café coffee & snacks.',
  },
  {
    id: 'fine',
    name: 'Resort Buffets & Gourmet BBQ',
    costPerPersonDay: 5800,
    icon: 'fa-champagne-glasses',
    details: 'Full buffet breakfasts, live barbecue nights, multi-course dining & mocktails.',
  },
];

/**
 * Local Activities & Mountain Excursions Addons
 */
export const POPULAR_ADDONS = [
  {
    id: 'localJeep',
    name: 'Local 4x4 Mountain Jeep Hire',
    category: 'transport',
    description: 'Mandatory rugged local jeep for off-road tracks (e.g., Saif-ul-Malook or Deosai).',
    costPKR: 12500,
    unit: 'flat / trip',
    icon: 'fa-mountain-sun',
  },
  {
    id: 'boating',
    name: 'Attabad Lake / Dam Boat Cruise',
    category: 'activity',
    description: 'Scenic motorboat or jet-ski ride on emerald turquoise alpine water.',
    costPKR: 2000,
    unit: 'per person',
    icon: 'fa-sailboat',
  },
  {
    id: 'parkEntry',
    name: 'National Park & Historical Fort Passes',
    category: 'tickets',
    description: 'Entry fees for Baltit Fort, Altit Fort, Deosai National Park conservation fund.',
    costPKR: 1200,
    unit: 'per person',
    icon: 'fa-ticket',
  },
  {
    id: 'winterGear',
    name: 'Snow Chains & Winter Trekking Poles',
    category: 'safety',
    description: 'Rental snow chains for tires, trekking poles, and thermal windbreakers.',
    costPKR: 3500,
    unit: 'flat / trip',
    icon: 'fa-snowflake',
  },
];
