import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sakhi/shared/providers/user_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Scaffold minimal Hive set up for tests
    SharedPreferences.setMockInitialValues({});
  });

  group('UserProfile', () {
    test('Default profile is initialized correctly', () {
      final profile = UserProfile(
        id: 'test-123',
        name: 'Test',
        email: 'test@example.com',
      );

      expect(profile.id, 'test-123');
      expect(profile.name, 'Test');
      expect(profile.isDemoMode, true); // default
      expect(profile.selectedGoals, isEmpty);
    });

    test('copyWith updates fields correctly', () {
      final profile = UserProfile(id: '123', name: 'Original');
      final updated =
          profile.copyWith(name: 'Updated', onboardingComplete: true);

      expect(updated.name, 'Updated');
      expect(updated.id, '123');
      expect(updated.onboardingComplete, true);
    });

    test('JSON serialization works', () {
      final profile = UserProfile(
        id: 'user456',
        name: 'Json Test',
        selectedGoals: ['mental', 'pregnancy'],
      );

      final map = profile.toJson();
      expect(map['id'],
          'user456'); // The fromJson/toJson method uses 'id' key in the provider file
      expect(map['selectedGoals'], ['mental', 'pregnancy']);

      final restored = UserProfile.fromJson(map);
      expect(restored.name, 'Json Test');
      expect(restored.selectedGoals.length, 2);
    });
  });
}
