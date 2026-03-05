/// Pregnancy tips data - week by week guidance
class PregnancyTips {
  static WeekTip getWeekTip(int week) {
    final clampedWeek = week.clamp(1, 40);
    return _weekTips[clampedWeek] ?? _getInterpolated(clampedWeek);
  }

  static final Map<int, WeekTip> _weekTips = {
    1: WeekTip(
      week: 1,
      babySize: 'Poppy seed',
      babyLength: '~0.1 cm',
      babyWeight: '< 1 g',
      development: 'Fertilization occurs! The journey begins.',
      tip: 'Start taking prenatal vitamins with folic acid.',
    ),
    4: WeekTip(
      week: 4,
      babySize: 'Poppy seed',
      babyLength: '0.1 cm',
      babyWeight: '< 1 g',
      development: 'The embryo implants in the uterine wall.',
      tip: 'Avoid alcohol and smoking. Stay hydrated!',
    ),
    8: WeekTip(
      week: 8,
      babySize: 'Raspberry',
      babyLength: '1.6 cm',
      babyWeight: '1 g',
      development: 'Baby\'s heart is beating! Tiny fingers forming.',
      tip: 'Eat small, frequent meals to manage nausea.',
    ),
    12: WeekTip(
      week: 12,
      babySize: 'Lime',
      babyLength: '5.4 cm',
      babyWeight: '14 g',
      development:
          'End of first trimester! Risk of miscarriage drops significantly.',
      tip: 'Schedule your NT scan if not done yet.',
    ),
    16: WeekTip(
      week: 16,
      babySize: 'Avocado',
      babyLength: '11.6 cm',
      babyWeight: '100 g',
      development: 'Baby can hear sounds! May start feeling flutters.',
      tip: 'Start talking to your baby - they can hear you!',
    ),
    20: WeekTip(
      week: 20,
      babySize: 'Banana',
      babyLength: '16.4 cm',
      babyWeight: '300 g',
      development: 'Halfway there! Anatomy scan time.',
      tip: 'This is when you might find out the gender!',
    ),
    24: WeekTip(
      week: 24,
      babySize: 'Corn on the cob',
      babyLength: '30 cm',
      babyWeight: '600 g',
      development:
          'Viability week - baby could survive outside with intensive care.',
      tip: 'Watch for signs of gestational diabetes.',
    ),
    28: WeekTip(
      week: 28,
      babySize: 'Eggplant',
      babyLength: '37.6 cm',
      babyWeight: '1 kg',
      development: 'Third trimester begins! Baby can open eyes.',
      tip: 'Start counting kicks - aim for 10 movements in 2 hours.',
    ),
    32: WeekTip(
      week: 32,
      babySize: 'Squash',
      babyLength: '42 cm',
      babyWeight: '1.7 kg',
      development: 'Baby is practicing breathing. May have hiccups!',
      tip: 'Pack your hospital bag soon.',
    ),
    36: WeekTip(
      week: 36,
      babySize: 'Papaya',
      babyLength: '47 cm',
      babyWeight: '2.6 kg',
      development: 'Baby is almost ready! May drop into pelvis.',
      tip: 'Weekly checkups start now. Know contrraction signs.',
    ),
    37: WeekTip(
      week: 37,
      babySize: 'Honeydew melon',
      babyLength: '48 cm',
      babyWeight: '2.9 kg',
      development: 'Full term! Baby is ready to meet you.',
      tip: 'Rest as much as possible. Baby could come any day!',
    ),
    40: WeekTip(
      week: 40,
      babySize: 'Watermelon',
      babyLength: '51 cm',
      babyWeight: '3.4 kg',
      development: 'Due date! Baby is fully developed.',
      tip: 'Stay calm. Some babies come a bit late - it\'s normal!',
    ),
  };

  // Fill in missing weeks with interpolated data
  static WeekTip _getInterpolated(int week) {
    final lowerWeeks = _weekTips.keys.where((w) => w <= week).toList()..sort();
    final upperWeeks = _weekTips.keys.where((w) => w > week).toList()..sort();

    if (lowerWeeks.isEmpty) return _weekTips[4]!;
    if (upperWeeks.isEmpty) return _weekTips[40]!;

    final lower = _weekTips[lowerWeeks.last]!;
    return WeekTip(
      week: week,
      babySize: lower.babySize,
      babyLength: lower.babyLength,
      babyWeight: lower.babyWeight,
      development:
          'Week $week - Your baby continues to grow and develop daily.',
      tip: lower.tip,
    );
  }
}

class WeekTip {
  final int week;
  final String babySize;
  final String babyLength;
  final String babyWeight;
  final String development;
  final String tip;

  WeekTip({
    required this.week,
    required this.babySize,
    required this.babyLength,
    required this.babyWeight,
    required this.development,
    required this.tip,
  });
}
