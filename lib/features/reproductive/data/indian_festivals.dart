/// Indian Festival Calendar Data
/// Contains 15+ major Indian festivals with cycle-aware tips
library;

enum FestivalType { hindu, muslim, christian, national, sikh }

class IndianFestival {
  final String name;
  final String nameHindi;
  final DateTime date;
  final String emoji;
  final FestivalType type;
  final String description;
  final List<String> cycleTips;

  const IndianFestival({
    required this.name,
    required this.nameHindi,
    required this.date,
    required this.emoji,
    required this.type,
    required this.description,
    required this.cycleTips,
  });
}

/// Festival service for querying festivals relative to dates
class FestivalService {
  /// Get all upcoming festivals within the next N days
  static List<IndianFestival> getUpcomingFestivals({int days = 30}) {
    final now = DateTime.now();
    final endDate = now.add(Duration(days: days));

    return _festivals2026.where((festival) {
      return festival.date.isAfter(now.subtract(const Duration(days: 1))) &&
          festival.date.isBefore(endDate);
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  /// Get festival on a specific date (if any)
  static IndianFestival? getFestivalOnDate(DateTime date) {
    try {
      return _festivals2026.firstWhere(
        (f) =>
            f.date.year == date.year &&
            f.date.month == date.month &&
            f.date.day == date.day,
      );
    } catch (_) {
      return null;
    }
  }

  /// Get festivals in a specific month
  static List<IndianFestival> getFestivalsInMonth(int year, int month) {
    return _festivals2026
        .where((f) => f.date.year == year && f.date.month == month)
        .toList();
  }

  /// Get cycle-aware tip for a festival based on cycle phase
  static String getCycleTip(IndianFestival festival, String cyclePhase) {
    // Phase-specific tips
    final phaseTips = {
      'period':
          'During your period, take it easy and stay hydrated. ${festival.cycleTips.isNotEmpty ? festival.cycleTips[0] : ""}',
      'follicular':
          'Your energy is rising! Great time to celebrate. ${festival.cycleTips.length > 1 ? festival.cycleTips[1] : ""}',
      'ovulation': 'High energy phase - enjoy the festivities! Stay active.',
      'luteal': 'You may feel more tired. Pace yourself during celebrations.',
    };
    return phaseTips[cyclePhase.toLowerCase()] ??
        (festival.cycleTips.isNotEmpty
            ? festival.cycleTips[0]
            : 'Enjoy the festival!');
  }

  /// Next major festival (for home screen)
  static IndianFestival? getNextFestival() {
    final upcoming = getUpcomingFestivals(days: 45);
    return upcoming.isNotEmpty ? upcoming.first : null;
  }
}

/// 2026 Indian Festivals (15+ major festivals)
/// Note: Lunar calendar dates (Holi, Diwali, Eid) are approximate for 2026
final List<IndianFestival> _festivals2026 = [
  // January
  IndianFestival(
    name: 'Makar Sankranti',
    nameHindi: 'मकर संक्रांति',
    date: DateTime(2026, 1, 14),
    emoji: '🪁',
    type: FestivalType.hindu,
    description: 'Harvest festival marking sun\'s transition',
    cycleTips: [
      'Til (sesame) and jaggery are great for iron during periods',
      'Flying kites is light exercise - perfect for any cycle phase',
    ],
  ),
  IndianFestival(
    name: 'Republic Day',
    nameHindi: 'गणतंत्र दिवस',
    date: DateTime(2026, 1, 26),
    emoji: '🇮🇳',
    type: FestivalType.national,
    description: 'India\'s Republic Day',
    cycleTips: [
      'If attending parade, carry period supplies',
      'Stay hydrated during long outdoor events',
    ],
  ),

  // February
  IndianFestival(
    name: 'Maha Shivaratri',
    nameHindi: 'महाशिवरात्रि',
    date: DateTime(2026, 2, 15),
    emoji: '🔱',
    type: FestivalType.hindu,
    description: 'Night of Lord Shiva',
    cycleTips: [
      'If fasting, ensure you\'re not on heavy flow days',
      'Milk and fruits are light options if feeling weak',
    ],
  ),

  // March
  IndianFestival(
    name: 'Holi',
    nameHindi: 'होली',
    date: DateTime(2026, 3, 10),
    emoji: '🎨',
    type: FestivalType.hindu,
    description: 'Festival of Colors',
    cycleTips: [
      'Organic colors are safer if you have sensitive skin during periods',
      'Stay hydrated with thandai (without bhang if on medication)',
      'Wear comfortable, dark clothes if expecting period',
    ],
  ),

  // April
  IndianFestival(
    name: 'Ugadi / Gudi Padwa',
    nameHindi: 'उगादि / गुडी पाडवा',
    date: DateTime(2026, 3, 29),
    emoji: '🏮',
    type: FestivalType.hindu,
    description: 'New Year for Maharashtra & South India',
    cycleTips: [
      'Neem and jaggery mix is actually good for hormonal balance',
      'New beginnings - great time to start tracking your cycle!',
    ],
  ),
  IndianFestival(
    name: 'Ram Navami',
    nameHindi: 'राम नवमी',
    date: DateTime(2026, 4, 6),
    emoji: '🏹',
    type: FestivalType.hindu,
    description: 'Birth of Lord Rama',
    cycleTips: [
      'If fasting, opt for fruits and milk',
      'Take breaks from temple queues if feeling tired',
    ],
  ),

  // May
  IndianFestival(
    name: 'Buddha Purnima',
    nameHindi: 'बुद्ध पूर्णिमा',
    date: DateTime(2026, 5, 12),
    emoji: '☸️',
    type: FestivalType.hindu,
    description: 'Birth of Gautam Buddha',
    cycleTips: [
      'Meditation is especially helpful during PMS',
      'Full moon may affect your mood - practice mindfulness',
    ],
  ),

  // June
  IndianFestival(
    name: 'Eid ul-Fitr',
    nameHindi: 'ईद उल-फितर',
    date: DateTime(2026, 3, 20), // Approximate - varies by moon
    emoji: '🌙',
    type: FestivalType.muslim,
    description: 'End of Ramadan',
    cycleTips: [
      'After fasting month, ease back into regular eating',
      'Sheer khurma is iron-rich - good during periods',
    ],
  ),

  // July
  IndianFestival(
    name: 'Eid ul-Adha',
    nameHindi: 'ईद उल-अज़हा',
    date: DateTime(2026, 6, 17), // Approximate
    emoji: '🐑',
    type: FestivalType.muslim,
    description: 'Festival of Sacrifice',
    cycleTips: [
      'Protein-rich food is great for energy during periods',
      'Stay active but take rest if needed',
    ],
  ),

  // August
  IndianFestival(
    name: 'Raksha Bandhan',
    nameHindi: 'रक्षाबंधन',
    date: DateTime(2026, 8, 11),
    emoji: '🎀',
    type: FestivalType.hindu,
    description: 'Bond between siblings',
    cycleTips: [
      'Sweets in moderation help with period cravings',
      'Family gatherings can be tiring - pace yourself',
    ],
  ),
  IndianFestival(
    name: 'Independence Day',
    nameHindi: 'स्वतंत्रता दिवस',
    date: DateTime(2026, 8, 15),
    emoji: '🇮🇳',
    type: FestivalType.national,
    description: 'India\'s Independence Day',
    cycleTips: [
      'If attending flag hoisting, carry supplies',
      'Stay hydrated in August heat',
    ],
  ),
  IndianFestival(
    name: 'Janmashtami',
    nameHindi: 'जन्माष्टमी',
    date: DateTime(2026, 8, 22),
    emoji: '🦚',
    type: FestivalType.hindu,
    description: 'Birth of Lord Krishna',
    cycleTips: [
      'Midnight celebrations - ensure you rest if tired',
      'If fasting, break fast gently with light foods',
    ],
  ),

  // September
  IndianFestival(
    name: 'Ganesh Chaturthi',
    nameHindi: 'गणेश चतुर्थी',
    date: DateTime(2026, 9, 2),
    emoji: '🐘',
    type: FestivalType.hindu,
    description: 'Birth of Lord Ganesha',
    cycleTips: [
      'Modak is sweet comfort food for period days',
      'Take rest during long puja ceremonies',
    ],
  ),
  IndianFestival(
    name: 'Navratri Begins',
    nameHindi: 'नवरात्रि',
    date: DateTime(2026, 9, 21),
    emoji: '🪔',
    type: FestivalType.hindu,
    description: 'Nine nights of goddess worship',
    cycleTips: [
      '9-day fasting: eat light if you have your period',
      'Garba/Dandiya is great exercise - adjust intensity to your phase',
      'Sabudana khichdi provides energy during fasting + periods',
    ],
  ),

  // October
  IndianFestival(
    name: 'Dussehra',
    nameHindi: 'दशहरा',
    date: DateTime(2026, 10, 1),
    emoji: '🏹',
    type: FestivalType.hindu,
    description: 'Victory of good over evil',
    cycleTips: [
      'End of Navratri fasting - ease back into regular food',
      'Ramlila events can be long - sit when possible',
    ],
  ),
  IndianFestival(
    name: 'Karwa Chauth',
    nameHindi: 'करवा चौथ',
    date: DateTime(2026, 10, 13),
    emoji: '🌕',
    type: FestivalType.hindu,
    description: 'Fasting for spouse\'s longevity',
    cycleTips: [
      'Avoid strict fasting during heavy period days',
      'Pre-dawn meal (sargi) with iron-rich foods helps',
      'Break fast immediately if feeling unwell',
    ],
  ),
  IndianFestival(
    name: 'Diwali',
    nameHindi: 'दीपावली',
    date: DateTime(2026, 10, 20),
    emoji: '🪔',
    type: FestivalType.hindu,
    description: 'Festival of Lights',
    cycleTips: [
      'Shopping and cleaning can be exhausting - delegate if tired',
      'Dry fruits and sweets in moderation help energy levels',
      'Fire crackers smoke might irritate - stay indoors if sensitive',
    ],
  ),

  // November
  IndianFestival(
    name: 'Guru Nanak Jayanti',
    nameHindi: 'गुरु नानक जयंती',
    date: DateTime(2026, 11, 4),
    emoji: '🙏',
    type: FestivalType.sikh,
    description: 'Birth of Guru Nanak',
    cycleTips: [
      'Langar food is simple and nutritious',
      'Early morning prayers - rest well the night before',
    ],
  ),

  // December
  IndianFestival(
    name: 'Christmas',
    nameHindi: 'क्रिसमस',
    date: DateTime(2026, 12, 25),
    emoji: '🎄',
    type: FestivalType.christian,
    description: 'Birth of Jesus Christ',
    cycleTips: [
      'Holiday season stress can affect your cycle',
      'Enjoy treats in moderation - listen to your body',
    ],
  ),
];
