import 'package:shared_preferences/shared_preferences.dart';

class HighScoreManager {
  static const String _key = 'dino_run_high_score';
  static int _highScore = 0;

  static int get highScore => _highScore;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _highScore = prefs.getInt(_key) ?? 0;
  }

  static Future<void> saveIfBetter(int score) async {
    if (score > _highScore) {
      _highScore = score;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_key, _highScore);
    }
  }

  static void updateInMemory(int score) {
    if (score > _highScore) {
      _highScore = score;
    }
  }
}
