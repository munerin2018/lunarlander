// =============================================================
// logic.dart
// ルナランダーの計算部分（純粋なロジック）。
//   ・重力と噴射で着陸船を1フレーム進める
//   ・着陸地点に到達したか
//   ・着陸成功か（速度が十分小さく、パッドの上か）
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

import 'models.dart';

// 着陸船を dt 秒ぶん進める（lander を直接書き換える）。
//   thrusting … 噴射中か（燃料が残っているときのみ効く）
void stepLander(Lander lander, double dt, bool thrusting) {
  // 重力で下向きに加速
  lander.vy += World.gravity * dt;
  // 噴射（燃料がある間だけ上向きに加速し、燃料を消費）
  if (thrusting && lander.fuel > 0) {
    lander.vy -= World.thrust * dt;
    lander.fuel -= World.fuelBurn * dt;
    if (lander.fuel < 0) lander.fuel = 0;
  }
  // 位置の更新（落下が正なので y を増やす）
  lander.y += lander.vy * dt;
}

// 着陸地点（地面）に到達したか。
bool reachedGround(Lander lander) => lander.y >= World.padY;

// 着陸成功か：到達時に、速度が安全範囲内 かつ パッドの上にいる。
bool isSafeLanding(Lander lander, double padCenterX) {
  final slow = lander.vy <= World.safeSpeed;
  final onPad = (lander.x - padCenterX).abs() <= World.padHalfWidth;
  return slow && onPad;
}
