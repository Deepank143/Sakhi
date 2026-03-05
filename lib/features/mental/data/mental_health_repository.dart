import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'mood_entry.dart';
import 'journal_entry.dart';

/// Box names for mental health data
const String moodBoxName = 'mood_entries';
const String journalBoxName = 'journal_entries';

/// Mental health repository for managing mood and journal entries
class MentalHealthRepository {
  final Box<MoodEntry> _moodBox;
  final Box<JournalEntry> _journalBox;

  MentalHealthRepository(this._moodBox, this._journalBox);

  // ===== MOOD OPERATIONS =====

  /// Save a new mood entry
  Future<void> saveMood(MoodEntry entry) async {
    await _moodBox.put(entry.id, entry);
    _syncMoodToCloud(entry);
  }

  /// Cloud sync for mood
  Future<void> _syncMoodToCloud(MoodEntry entry) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('moods')
            .doc(entry.id)
            .set(entry.toJson());
      }
    } catch (e) {
      debugPrint('Mood sync failed: $e');
    }
  }

  /// Get all mood entries
  List<MoodEntry> getAllMoods() {
    return _moodBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  /// Watch for changes in mood entries
  Stream<List<MoodEntry>> watchMoods() async* {
    yield getAllMoods();
    await for (final _ in _moodBox.watch()) {
      yield getAllMoods();
    }
  }

  /// Get moods for a specific date
  List<MoodEntry> getMoodsForDate(DateTime date) {
    return _moodBox.values.where((entry) {
      return entry.timestamp.year == date.year &&
          entry.timestamp.month == date.month &&
          entry.timestamp.day == date.day;
    }).toList();
  }

  /// Get moods for the last N days
  List<MoodEntry> getMoodsForLastDays(int days) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _moodBox.values
        .where((entry) => entry.timestamp.isAfter(cutoff))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  /// Delete a mood entry
  Future<void> deleteMood(String id) async {
    await _moodBox.delete(id);
    _deleteMoodFromCloud(id);
  }

  Future<void> _deleteMoodFromCloud(String id) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('moods')
            .doc(id)
            .delete();
      }
    } catch (e) {
      debugPrint('Delete mood sync failed: $e');
    }
  }

  // ===== JOURNAL OPERATIONS =====

  /// Save a new journal entry
  Future<void> saveJournal(JournalEntry entry) async {
    await _journalBox.put(entry.id, entry);
    _syncJournalToCloud(entry);
  }

  Future<void> _syncJournalToCloud(JournalEntry entry) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Journal entries might be sensitive, consider encrypting content before cloud?
        // For MVP, we trust Firestore rules + HTTPS.
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('journals')
            .doc(entry.id)
            .set(entry.toJson());
      }
    } catch (e) {
      debugPrint('Journal sync failed: $e');
    }
  }

  /// Get all journal entries
  List<JournalEntry> getAllJournals() {
    return _journalBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  /// Get journal entries for a specific date
  List<JournalEntry> getJournalsForDate(DateTime date) {
    return _journalBox.values.where((entry) {
      return entry.timestamp.year == date.year &&
          entry.timestamp.month == date.month &&
          entry.timestamp.day == date.day;
    }).toList();
  }

  /// Delete a journal entry
  Future<void> deleteJournal(String id) async {
    await _journalBox.delete(id);
    _deleteJournalFromCloud(id);
  }

  Future<void> _deleteJournalFromCloud(String id) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('journals')
            .doc(id)
            .delete();
      }
    } catch (e) {
      debugPrint('Delete journal sync failed: $e');
    }
  }
}

/// Provider for mood entries box
final moodBoxProvider = Provider<Box<MoodEntry>>((ref) {
  throw UnimplementedError('Must be overridden in main');
});

/// Provider for journal entries box
final journalBoxProvider = Provider<Box<JournalEntry>>((ref) {
  throw UnimplementedError('Must be overridden in main');
});

/// Provider for mental health repository
final mentalHealthRepositoryProvider = Provider<MentalHealthRepository>((ref) {
  final moodBox = ref.watch(moodBoxProvider);
  final journalBox = ref.watch(journalBoxProvider);
  return MentalHealthRepository(moodBox, journalBox);
});

/// Provider for all mood entries
final moodEntriesProvider = StreamProvider<List<MoodEntry>>((ref) {
  final repository = ref.watch(mentalHealthRepositoryProvider);
  return repository.watchMoods();
});

/// Provider for all journal entries
final journalEntriesProvider = Provider<List<JournalEntry>>((ref) {
  final repository = ref.watch(mentalHealthRepositoryProvider);
  return repository.getAllJournals();
});
