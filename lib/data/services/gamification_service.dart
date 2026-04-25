import 'package:tagihanku/data/models/user_model.dart';

class GamificationService {
  // XP Rules
  static const int xpPerPayment = 100;
  static const int xpPerOnTimePayment = 50; // Bonus for on-time
  static const int xpPerNewBill = 20;
  
  // Level Formula: 1000 XP per level (linear for simplicity, can be exponential)
  static int getXPToNextLevel(int currentLevel) {
    return 500 * currentLevel; // Level 1 needs 500, Level 2 needs 1000, etc.
  }

  static double getLevelProgress(int currentXP, int currentLevel) {
    int nextLevelXP = getXPToNextLevel(currentLevel);
    return (currentXP / nextLevelXP).clamp(0.0, 1.0);
  }

  static UserModel processXP(UserModel user, int xpGain) {
    int newXP = user.xp + xpGain;
    int newLevel = user.level;
    
    while (newXP >= getXPToNextLevel(newLevel)) {
      newXP -= getXPToNextLevel(newLevel);
      newLevel++;
    }
    
    return user.copyWith(
      level: newLevel,
      xp: newXP,
    );
  }

  static String getLevelName(int level) {
    if (level < 5) return 'Bill Rookie';
    if (level < 10) return 'Payment Keeper';
    if (level < 20) return 'Finance Guardian';
    if (level < 50) return 'Budget Warrior';
    return 'Money Master';
  }
}
