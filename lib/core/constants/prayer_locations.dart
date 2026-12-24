/// مدينة يُحسب لها مواقيت الصلاة.
class PrayerLocation {
  const PrayerLocation({
    required this.id,
    required this.city,
    required this.country,
    required this.label,
  });

  final String id;
  final String city;
  final String country;
  final String label;
}

/// طرق حساب المواقيت المتاحة في خدمة Aladhan.
class CalculationMethod {
  const CalculationMethod({required this.id, required this.label});

  final int id;
  final String label;
}

/// مدن جاهزة تبدأ بمصر، ثم أهم مدن العالم العربي.
const List<PrayerLocation> kPrayerLocations = <PrayerLocation>[
  PrayerLocation(id: 'cairo', city: 'Cairo', country: 'Egypt', label: 'القاهرة'),
  PrayerLocation(id: 'giza', city: 'Giza', country: 'Egypt', label: 'الجيزة'),
  PrayerLocation(
    id: 'alexandria',
    city: 'Alexandria',
    country: 'Egypt',
    label: 'الإسكندرية',
  ),
  PrayerLocation(id: 'mansoura', city: 'Mansoura', country: 'Egypt', label: 'المنصورة'),
  PrayerLocation(id: 'tanta', city: 'Tanta', country: 'Egypt', label: 'طنطا'),
  PrayerLocation(id: 'zagazig', city: 'Zagazig', country: 'Egypt', label: 'الزقازيق'),
  PrayerLocation(id: 'ismailia', city: 'Ismailia', country: 'Egypt', label: 'الإسماعيلية'),
  PrayerLocation(id: 'portsaid', city: 'Port Said', country: 'Egypt', label: 'بورسعيد'),
  PrayerLocation(id: 'suez', city: 'Suez', country: 'Egypt', label: 'السويس'),
  PrayerLocation(id: 'damietta', city: 'Damietta', country: 'Egypt', label: 'دمياط'),
  PrayerLocation(id: 'fayoum', city: 'Faiyum', country: 'Egypt', label: 'الفيوم'),
  PrayerLocation(id: 'minya', city: 'Minya', country: 'Egypt', label: 'المنيا'),
  PrayerLocation(id: 'asyut', city: 'Asyut', country: 'Egypt', label: 'أسيوط'),
  PrayerLocation(id: 'sohag', city: 'Sohag', country: 'Egypt', label: 'سوهاج'),
  PrayerLocation(id: 'qena', city: 'Qena', country: 'Egypt', label: 'قنا'),
  PrayerLocation(id: 'luxor', city: 'Luxor', country: 'Egypt', label: 'الأقصر'),
  PrayerLocation(id: 'aswan', city: 'Aswan', country: 'Egypt', label: 'أسوان'),
  PrayerLocation(id: 'hurghada', city: 'Hurghada', country: 'Egypt', label: 'الغردقة'),
  PrayerLocation(
    id: 'sharm',
    city: 'Sharm El Sheikh',
    country: 'Egypt',
    label: 'شرم الشيخ',
  ),
  PrayerLocation(id: 'makkah', city: 'Makkah', country: 'Saudi Arabia', label: 'مكة المكرمة'),
  PrayerLocation(id: 'madinah', city: 'Medina', country: 'Saudi Arabia', label: 'المدينة المنورة'),
  PrayerLocation(id: 'riyadh', city: 'Riyadh', country: 'Saudi Arabia', label: 'الرياض'),
  PrayerLocation(id: 'jeddah', city: 'Jeddah', country: 'Saudi Arabia', label: 'جدة'),
  PrayerLocation(id: 'dubai', city: 'Dubai', country: 'United Arab Emirates', label: 'دبي'),
  PrayerLocation(
    id: 'abudhabi',
    city: 'Abu Dhabi',
    country: 'United Arab Emirates',
    label: 'أبو ظبي',
  ),
  PrayerLocation(id: 'doha', city: 'Doha', country: 'Qatar', label: 'الدوحة'),
  PrayerLocation(id: 'kuwait', city: 'Kuwait City', country: 'Kuwait', label: 'الكويت'),
  PrayerLocation(id: 'amman', city: 'Amman', country: 'Jordan', label: 'عمّان'),
  PrayerLocation(id: 'beirut', city: 'Beirut', country: 'Lebanon', label: 'بيروت'),
  PrayerLocation(id: 'damascus', city: 'Damascus', country: 'Syria', label: 'دمشق'),
  PrayerLocation(id: 'baghdad', city: 'Baghdad', country: 'Iraq', label: 'بغداد'),
  PrayerLocation(id: 'khartoum', city: 'Khartoum', country: 'Sudan', label: 'الخرطوم'),
  PrayerLocation(id: 'tripoli', city: 'Tripoli', country: 'Libya', label: 'طرابلس'),
  PrayerLocation(id: 'tunis', city: 'Tunis', country: 'Tunisia', label: 'تونس'),
  PrayerLocation(id: 'algiers', city: 'Algiers', country: 'Algeria', label: 'الجزائر'),
  PrayerLocation(id: 'rabat', city: 'Rabat', country: 'Morocco', label: 'الرباط'),
  PrayerLocation(id: 'casablanca', city: 'Casablanca', country: 'Morocco', label: 'الدار البيضاء'),
  PrayerLocation(id: 'istanbul', city: 'Istanbul', country: 'Turkey', label: 'إسطنبول'),
];

/// طرق الحساب الشائعة، والأولى هي الافتراضية في مصر.
const List<CalculationMethod> kCalculationMethods = <CalculationMethod>[
  CalculationMethod(id: 5, label: 'الهيئة المصرية العامة للمساحة'),
  CalculationMethod(id: 4, label: 'جامعة أم القرى — مكة المكرمة'),
  CalculationMethod(id: 3, label: 'رابطة العالم الإسلامي'),
  CalculationMethod(id: 1, label: 'جامعة العلوم الإسلامية — كراتشي'),
  CalculationMethod(id: 2, label: 'الجمعية الإسلامية لأمريكا الشمالية'),
  CalculationMethod(id: 8, label: 'منطقة الخليج'),
  CalculationMethod(id: 9, label: 'الكويت'),
  CalculationMethod(id: 10, label: 'قطر'),
  CalculationMethod(id: 13, label: 'تركيا'),
  CalculationMethod(id: 16, label: 'دبي'),
  CalculationMethod(id: 17, label: 'ماليزيا (JAKIM)'),
  CalculationMethod(id: 21, label: 'المغرب'),
];
