// ロジック（logic.dart）の自動テストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:lunarlander/game/logic.dart';
import 'package:lunarlander/game/models.dart';

void main() {
  group('物理', () {
    test('噴射しないと重力で加速して落ちる', () {
      final l = Lander(x: 180, y: 0, vy: 0);
      stepLander(l, 0.1, false);
      expect(l.vy, closeTo(World.gravity * 0.1, 1e-6));
      expect(l.y > 0, isTrue);
    });
    test('噴射すると減速し、燃料が減る', () {
      final l = Lander(x: 180, y: 0, vy: 50, fuel: 100);
      stepLander(l, 0.1, true);
      // 重力+噴射: 50 + (30-75)*0.1 = 50 - 4.5 = 45.5
      expect(l.vy, closeTo(45.5, 1e-6));
      expect(l.fuel < 100, isTrue);
    });
    test('燃料0では噴射が効かない', () {
      final l = Lander(x: 180, y: 0, vy: 0, fuel: 0);
      stepLander(l, 0.1, true);
      expect(l.vy, closeTo(World.gravity * 0.1, 1e-6)); // 重力のみ
    });
  });

  group('着陸判定', () {
    test('地面到達', () {
      final l = Lander(x: 180, y: World.padY, vy: 10);
      expect(reachedGround(l), isTrue);
    });
    test('遅い速度＆パッド上なら成功', () {
      final l = Lander(x: 180, y: World.padY, vy: 20);
      expect(isSafeLanding(l, 180), isTrue);
    });
    test('速すぎると失敗', () {
      final l = Lander(x: 180, y: World.padY, vy: 100);
      expect(isSafeLanding(l, 180), isFalse);
    });
    test('パッドを外すと失敗', () {
      final l = Lander(x: 50, y: World.padY, vy: 10);
      expect(isSafeLanding(l, 300), isFalse);
    });
  });
}
