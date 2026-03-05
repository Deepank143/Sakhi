/// Indian Crisis Helplines Data
/// Comprehensive categorized helplines for FR-105 compliance
/// Includes national and state-specific helplines
library;

enum HelplineCategory {
  emergency,
  womenSafety,
  mentalHealth,
  childFamily,
  legalAid,
  health,
}

class Helpline {
  final String name;
  final String nameHindi;
  final String number;
  final String description;
  final HelplineCategory category;
  final String emoji;
  final String? stateCode; // null = national
  final bool is24x7;
  final bool isTollFree;

  const Helpline({
    required this.name,
    required this.nameHindi,
    required this.number,
    required this.description,
    required this.category,
    required this.emoji,
    this.stateCode,
    this.is24x7 = true,
    this.isTollFree = true,
  });
}

/// Indian state codes and names
class IndianStates {
  static const Map<String, String> states = {
    'ALL': 'All India (National)',
    'AP': 'Andhra Pradesh',
    'AR': 'Arunachal Pradesh',
    'AS': 'Assam',
    'BR': 'Bihar',
    'CG': 'Chhattisgarh',
    'DL': 'Delhi NCR',
    'GA': 'Goa',
    'GJ': 'Gujarat',
    'HR': 'Haryana',
    'HP': 'Himachal Pradesh',
    'JK': 'Jammu & Kashmir',
    'JH': 'Jharkhand',
    'KA': 'Karnataka',
    'KL': 'Kerala',
    'MP': 'Madhya Pradesh',
    'MH': 'Maharashtra',
    'MN': 'Manipur',
    'ML': 'Meghalaya',
    'MZ': 'Mizoram',
    'NL': 'Nagaland',
    'OD': 'Odisha',
    'PB': 'Punjab',
    'RJ': 'Rajasthan',
    'SK': 'Sikkim',
    'TN': 'Tamil Nadu',
    'TG': 'Telangana',
    'TR': 'Tripura',
    'UP': 'Uttar Pradesh',
    'UK': 'Uttarakhand',
    'WB': 'West Bengal',
  };

  static String getName(String code) => states[code] ?? code;
}

/// All helplines database
class HelplineDatabase {
  static const List<Helpline> nationalHelplines = [
    // Emergency
    Helpline(
      name: 'Emergency Services',
      nameHindi: 'आपातकालीन सेवाएं',
      number: '112',
      description: 'Police, Fire, Ambulance - Single emergency number',
      category: HelplineCategory.emergency,
      emoji: '🚨',
    ),
    Helpline(
      name: 'Police',
      nameHindi: 'पुलिस',
      number: '100',
      description: 'Police emergency helpline',
      category: HelplineCategory.emergency,
      emoji: '👮',
    ),
    Helpline(
      name: 'Ambulance',
      nameHindi: 'एम्बुलेंस',
      number: '102',
      description: 'Medical emergency and ambulance services',
      category: HelplineCategory.emergency,
      emoji: '🚑',
    ),
    Helpline(
      name: 'Fire',
      nameHindi: 'अग्निशमन',
      number: '101',
      description: 'Fire emergency services',
      category: HelplineCategory.emergency,
      emoji: '🚒',
    ),

    // Women Safety
    Helpline(
      name: 'Women Helpline',
      nameHindi: 'महिला हेल्पलाइन',
      number: '181',
      description: 'National Commission for Women - 24x7 support',
      category: HelplineCategory.womenSafety,
      emoji: '👩',
    ),
    Helpline(
      name: 'NCW WhatsApp',
      nameHindi: 'NCW व्हाट्सएप',
      number: '7217735372',
      description: 'National Commission for Women WhatsApp helpline',
      category: HelplineCategory.womenSafety,
      emoji: '💬',
      is24x7: false,
    ),
    Helpline(
      name: 'Domestic Violence',
      nameHindi: 'घरेलू हिंसा',
      number: '1091',
      description: 'Protection from domestic violence',
      category: HelplineCategory.womenSafety,
      emoji: '🏠',
    ),
    Helpline(
      name: 'Missing Persons',
      nameHindi: 'लापता व्यक्ति',
      number: '1094',
      description: 'Report missing women and children',
      category: HelplineCategory.womenSafety,
      emoji: '🔍',
    ),

    // Mental Health
    Helpline(
      name: 'iCall',
      nameHindi: 'आईकॉल',
      number: '9152987821',
      description: 'TISS Mumbai psychosocial helpline (Mon-Sat 8am-10pm)',
      category: HelplineCategory.mentalHealth,
      emoji: '🧠',
      is24x7: false,
    ),
    Helpline(
      name: 'Vandrevala Foundation',
      nameHindi: 'वंद्रेवाला फाउंडेशन',
      number: '18602662345',
      description: '24x7 mental health support in multiple languages',
      category: HelplineCategory.mentalHealth,
      emoji: '💚',
    ),
    Helpline(
      name: 'NIMHANS',
      nameHindi: 'निम्हान्स',
      number: '08046110007',
      description: 'National Institute of Mental Health (Mon-Sat 9am-4:30pm)',
      category: HelplineCategory.mentalHealth,
      emoji: '🏥',
      is24x7: false,
    ),
    Helpline(
      name: 'Connecting Trust',
      nameHindi: 'कनेक्टिंग ट्रस्ट',
      number: '9922001122',
      description: 'Suicide prevention (Everyday 12pm-8pm)',
      category: HelplineCategory.mentalHealth,
      emoji: '🤝',
      is24x7: false,
    ),
    Helpline(
      name: 'AASRA',
      nameHindi: 'आसरा',
      number: '9820466726',
      description: '24x7 suicide prevention and emotional support',
      category: HelplineCategory.mentalHealth,
      emoji: '💙',
    ),

    // Child & Family
    Helpline(
      name: 'Childline',
      nameHindi: 'चाइल्डलाइन',
      number: '1098',
      description: '24x7 helpline for children in distress',
      category: HelplineCategory.childFamily,
      emoji: '👶',
    ),
    Helpline(
      name: 'Child Abuse Hotline',
      nameHindi: 'बाल शोषण हॉटलाइन',
      number: '1800112011',
      description: 'Report child abuse - Ministry of WCD',
      category: HelplineCategory.childFamily,
      emoji: '🛡️',
    ),
    Helpline(
      name: 'Senior Citizen',
      nameHindi: 'वरिष्ठ नागरिक',
      number: '14567',
      description: 'Elder abuse and assistance helpline',
      category: HelplineCategory.childFamily,
      emoji: '👴',
    ),

    // Legal Aid
    Helpline(
      name: 'NALSA',
      nameHindi: 'नालसा',
      number: '15100',
      description: 'National Legal Services Authority - Free legal aid',
      category: HelplineCategory.legalAid,
      emoji: '⚖️',
    ),
    Helpline(
      name: 'Cyber Crime',
      nameHindi: 'साइबर अपराध',
      number: '1930',
      description: 'Report cyber crimes, online harassment',
      category: HelplineCategory.legalAid,
      emoji: '💻',
    ),
    Helpline(
      name: 'Anti Human Trafficking',
      nameHindi: 'मानव तस्करी विरोधी',
      number: '1800112099',
      description: 'Report human trafficking',
      category: HelplineCategory.legalAid,
      emoji: '🚫',
    ),

    // Health
    Helpline(
      name: 'Ayushman Bharat',
      nameHindi: 'आयुष्मान भारत',
      number: '14555',
      description: 'Health insurance and scheme queries',
      category: HelplineCategory.health,
      emoji: '💊',
    ),
    Helpline(
      name: 'Blood Bank',
      nameHindi: 'ब्लड बैंक',
      number: '104',
      description: 'Blood availability and donation info',
      category: HelplineCategory.health,
      emoji: '🩸',
    ),
  ];

  static const List<Helpline> stateHelplines = [
    // Delhi
    Helpline(
      name: 'Delhi Women Helpline',
      nameHindi: 'दिल्ली महिला हेल्पलाइन',
      number: '1091',
      description: 'Delhi Police Women Helpline',
      category: HelplineCategory.womenSafety,
      emoji: '👩',
      stateCode: 'DL',
    ),
    Helpline(
      name: 'Himmat App Support',
      nameHindi: 'हिम्मत ऐप सपोर्ट',
      number: '01123469526',
      description: 'Delhi Police safety app support',
      category: HelplineCategory.womenSafety,
      emoji: '📱',
      stateCode: 'DL',
    ),

    // Maharashtra
    Helpline(
      name: 'Mumbai Women Safety',
      nameHindi: 'मुंबई महिला सुरक्षा',
      number: '103',
      description: 'Mumbai Police women safety cell',
      category: HelplineCategory.womenSafety,
      emoji: '👩',
      stateCode: 'MH',
    ),
    Helpline(
      name: 'Maharashtra Mental Health',
      nameHindi: 'महाराष्ट्र मानसिक स्वास्थ्य',
      number: '18002334567',
      description: 'State mental health helpline',
      category: HelplineCategory.mentalHealth,
      emoji: '🧠',
      stateCode: 'MH',
    ),

    // Karnataka
    Helpline(
      name: 'Karnataka Women Helpline',
      nameHindi: 'कर्नाटक महिला हेल्पलाइन',
      number: '1091',
      description: 'Karnataka State Women Helpline',
      category: HelplineCategory.womenSafety,
      emoji: '👩',
      stateCode: 'KA',
    ),
    Helpline(
      name: 'Bengaluru City Police Women',
      nameHindi: 'बेंगलुरु पुलिस महिला',
      number: '08022943225',
      description: 'Bengaluru City Police women cell',
      category: HelplineCategory.womenSafety,
      emoji: '👮',
      stateCode: 'KA',
    ),

    // Tamil Nadu
    Helpline(
      name: 'Tamil Nadu Women Helpline',
      nameHindi: 'तमिलनाडु महिला हेल्पलाइन',
      number: '1091',
      description: 'Tamil Nadu State Women Helpline',
      category: HelplineCategory.womenSafety,
      emoji: '👩',
      stateCode: 'TN',
    ),
    Helpline(
      name: 'SNEHI',
      nameHindi: 'स्नेही',
      number: '04424640050',
      description: 'Chennai mental health support (2pm-8pm)',
      category: HelplineCategory.mentalHealth,
      emoji: '💚',
      stateCode: 'TN',
      is24x7: false,
    ),

    // Kerala
    Helpline(
      name: 'Kerala Women Helpline',
      nameHindi: 'केरल महिला हेल्पलाइन',
      number: '1091',
      description: 'Kerala State Women Helpline',
      category: HelplineCategory.womenSafety,
      emoji: '👩',
      stateCode: 'KL',
    ),
    Helpline(
      name: 'Thankam (Pink Patrol)',
      nameHindi: 'थंकम (पिंक पेट्रोल)',
      number: '1515',
      description: 'Kerala Pink Patrol for women safety',
      category: HelplineCategory.womenSafety,
      emoji: '🩷',
      stateCode: 'KL',
    ),

    // Uttar Pradesh
    Helpline(
      name: 'UP Women Helpline',
      nameHindi: 'यूपी महिला हेल्पलाइन',
      number: '1090',
      description: 'Uttar Pradesh Women Powerline',
      category: HelplineCategory.womenSafety,
      emoji: '👩',
      stateCode: 'UP',
    ),

    // Gujarat
    Helpline(
      name: 'Gujarat Abhayam',
      nameHindi: 'गुजरात अभयम',
      number: '181',
      description: 'Gujarat women and child helpline',
      category: HelplineCategory.womenSafety,
      emoji: '👩',
      stateCode: 'GJ',
    ),

    // Rajasthan
    Helpline(
      name: 'Rajasthan Women Helpline',
      nameHindi: 'राजस्थान महिला हेल्पलाइन',
      number: '1091',
      description: 'Rajasthan State Women Helpline',
      category: HelplineCategory.womenSafety,
      emoji: '👩',
      stateCode: 'RJ',
    ),

    // West Bengal
    Helpline(
      name: 'West Bengal Women Helpline',
      nameHindi: 'पश्चिम बंगाल महिला हेल्पलाइन',
      number: '1091',
      description: 'West Bengal State Women Helpline',
      category: HelplineCategory.womenSafety,
      emoji: '👩',
      stateCode: 'WB',
    ),
    Helpline(
      name: 'Kolkata Police Women',
      nameHindi: 'कोलकाता पुलिस महिला',
      number: '03322145970',
      description: 'Kolkata Police women cell',
      category: HelplineCategory.womenSafety,
      emoji: '👮',
      stateCode: 'WB',
    ),
  ];
}

/// Service for querying helplines
class HelplineService {
  /// Get all national helplines
  static List<Helpline> getNationalHelplines() {
    return HelplineDatabase.nationalHelplines;
  }

  /// Get helplines for a specific state
  static List<Helpline> getStateHelplines(String stateCode) {
    return HelplineDatabase.stateHelplines
        .where((h) => h.stateCode == stateCode)
        .toList();
  }

  /// Get all helplines for a state (national + state-specific)
  static List<Helpline> getAllHelplinesForState(String stateCode) {
    return [
      ...HelplineDatabase.nationalHelplines,
      ...getStateHelplines(stateCode),
    ];
  }

  /// Get helplines by category
  static List<Helpline> getByCategory(
    HelplineCategory category, {
    String? stateCode,
  }) {
    final helplines = stateCode == null || stateCode == 'ALL'
        ? HelplineDatabase.nationalHelplines
        : getAllHelplinesForState(stateCode);

    return helplines.where((h) => h.category == category).toList();
  }

  /// Get emergency helplines (always first priority)
  static List<Helpline> getEmergencyHelplines() {
    return HelplineDatabase.nationalHelplines
        .where((h) => h.category == HelplineCategory.emergency)
        .toList();
  }

  /// Get category display info
  static Map<String, dynamic> getCategoryInfo(HelplineCategory category) {
    switch (category) {
      case HelplineCategory.emergency:
        return {
          'name': 'Emergency',
          'nameHindi': 'आपातकाल',
          'emoji': '🆘',
          'color': 0xFFE53935, // Red
        };
      case HelplineCategory.womenSafety:
        return {
          'name': 'Women Safety',
          'nameHindi': 'महिला सुरक्षा',
          'emoji': '👩',
          'color': 0xFFE91E63, // Pink
        };
      case HelplineCategory.mentalHealth:
        return {
          'name': 'Mental Health',
          'nameHindi': 'मानसिक स्वास्थ्य',
          'emoji': '🧠',
          'color': 0xFF4CAF50, // Green
        };
      case HelplineCategory.childFamily:
        return {
          'name': 'Child & Family',
          'nameHindi': 'बच्चे और परिवार',
          'emoji': '👶',
          'color': 0xFFFF9800, // Orange
        };
      case HelplineCategory.legalAid:
        return {
          'name': 'Legal Aid',
          'nameHindi': 'कानूनी सहायता',
          'emoji': '⚖️',
          'color': 0xFF1A237E, // Navy
        };
      case HelplineCategory.health:
        return {
          'name': 'Health Services',
          'nameHindi': 'स्वास्थ्य सेवाएं',
          'emoji': '🏥',
          'color': 0xFF2196F3, // Blue
        };
    }
  }
}
