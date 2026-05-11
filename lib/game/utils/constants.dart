class GameConfig {
  // Physics
  static const double gravity = 2800.0;
  static const double jumpVelocity = -950.0;

  // Speed
  static const double initialSpeed = 350.0;
  static const double maxSpeed = 1400.0;
  static const double speedAcceleration = 9.0; // per second

  // Dino dimensions
  static const double dinoWidth = 80.0;
  static const double dinoHeight = 96.0;
  static const double dinoDuckHeight = 56.0;

  // Ground
  static const double groundHeight = 20.0;
  static const double groundFraction = 0.78; // ground Y = screenH * fraction

  // Scoring
  static const double scoreRate = 0.02; // score per frame unit
  static const int milestoneInterval = 100;

  // Obstacles
  static const double minSpawnInterval = 0.9;
  static const double maxSpawnInterval = 2.8;

  // Overlay IDs
  static const String mainMenuOverlay = 'MainMenu';
  static const String gameOverOverlay = 'GameOver';
  static const String pauseOverlay = 'Pause';
}
