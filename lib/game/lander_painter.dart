// =============================================================
// lander_painter.dart
// ルナランダーの描画担当（CustomPainter）。
//   ・宇宙の背景・地面・着陸パッド
//   ・着陸船（噴射中は炎を表示）
// ワールド座標を画面サイズへ拡大して描きます。
// =============================================================

import 'package:flutter/material.dart';

import 'models.dart';

class LanderPainter extends CustomPainter {
  final double x;
  final double y;
  final double padCenterX;
  final bool thrusting;

  LanderPainter({
    required this.x,
    required this.y,
    required this.padCenterX,
    required this.thrusting,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / World.width;
    Offset sp(double wx, double wy) => Offset(wx * scale, wy * scale);

    // 宇宙の背景
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0B0E1A));

    // 地面
    final groundTop = World.padY * scale;
    canvas.drawRect(
      Rect.fromLTWH(0, groundTop, size.width, size.height - groundTop),
      Paint()..color = const Color(0xFF3A3A3A),
    );

    // 着陸パッド（緑）
    canvas.drawRect(
      Rect.fromLTWH(
        (padCenterX - World.padHalfWidth) * scale,
        groundTop - 3,
        World.padHalfWidth * 2 * scale,
        6,
      ),
      Paint()..color = const Color(0xFF66BB6A),
    );

    // 噴射の炎
    if (thrusting) {
      final flame = Path()
        ..moveTo((x - 5) * scale, (y + 8) * scale)
        ..lineTo((x + 5) * scale, (y + 8) * scale)
        ..lineTo(x * scale, (y + 20) * scale)
        ..close();
      canvas.drawPath(flame, Paint()..color = Colors.orangeAccent);
    }

    // 着陸船（本体＋脚）
    final body = Paint()..color = const Color(0xFFCFD8DC);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH((x - 8) * scale, (y - 8) * scale, 16 * scale, 16 * scale),
          Radius.circular(4 * scale)),
      body,
    );
    final leg = Paint()
      ..color = const Color(0xFF90A4AE)
      ..strokeWidth = 2;
    canvas.drawLine(sp(x - 8, y + 8), sp(x - 12, y + 14), leg);
    canvas.drawLine(sp(x + 8, y + 8), sp(x + 12, y + 14), leg);
  }

  @override
  bool shouldRepaint(covariant LanderPainter oldDelegate) => true;
}
