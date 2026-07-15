// =============================================================
// models.dart
// ルナランダーのデータと固定値。
//   ・物理（重力・噴射）・着陸判定 は logic.dart
//   ・画面（ループ・入力・UI）は game_screen.dart
//   ・描画は lander_painter.dart
// 座標はワールド座標で統一します。
// =============================================================

enum GameState { ready, playing, landed, crashed }

class World {
  static const double width = 360;
  static const double height = 480;
  static const double gravity = 30; // 重力加速度
  static const double thrust = 75; // 噴射の加速度（上向き）
  static const double padY = 440; // 着陸地点の高さ（地面）
  static const double padHalfWidth = 40; // 着陸パッドの半分の幅
  static const double safeSpeed = 45; // 安全に着陸できる最大速度
  static const double startFuel = 100; // 初期燃料
  static const double fuelBurn = 30; // 1秒あたりの燃料消費
}

// 着陸船。
//   x,y    … 位置
//   vy     … 縦の速度（落下が正）
//   fuel   … 残り燃料
class Lander {
  double x;
  double y;
  double vy;
  double fuel;
  Lander({required this.x, required this.y, this.vy = 0, this.fuel = World.startFuel});
}
