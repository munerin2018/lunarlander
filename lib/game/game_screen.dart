// =============================================================
// game_screen.dart
// ルナランダー本体（画面・ループ・入力・UI）。
//   ・重力で落下する着陸船を、噴射（タップ長押し/スペース）で減速
//   ・燃料が限られる。安全な速度でパッドに着けば成功、速すぎ/外れると墜落
// 計算は logic.dart、描画は lander_painter.dart に分けています。
// =============================================================

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'lander_painter.dart';
import 'logic.dart';
import 'models.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();
  final FocusNode _focusNode = FocusNode();

  late Lander _lander;
  double _padX = World.width / 2;
  bool _thrusting = false;
  GameState _state = GameState.ready;
  String _message = '';

  Timer? _timer;
  static const double _dt = 0.016;

  @override
  void dispose() {
    _timer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  void _start() {
    _lander = Lander(x: World.width / 2, y: 40, vy: 0);
    // 着陸パッドの位置をランダムに（端に寄りすぎないように）
    _padX = World.padHalfWidth + 20 +
        _random.nextDouble() * (World.width - World.padHalfWidth * 2 - 40);
    _thrusting = false;
    _state = GameState.playing;
    _message = '';

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) => _tick());
    setState(() {});
  }

  void _tick() {
    if (_state != GameState.playing) return;
    stepLander(_lander, _dt, _thrusting);

    if (reachedGround(_lander)) {
      _lander.y = World.padY;
      if (isSafeLanding(_lander, _padX)) {
        _state = GameState.landed;
        _message = '🎉 着陸成功！（速度 ${_lander.vy.toStringAsFixed(0)}）';
      } else {
        _state = GameState.crashed;
        final reason = (_lander.x - _padX).abs() > World.padHalfWidth
            ? 'パッドを外した'
            : '速すぎた（${_lander.vy.toStringAsFixed(0)}）';
        _message = '💥 墜落…（$reason）';
      }
      _timer?.cancel();
    }
    setState(() {});
  }

  void _setThrust(bool on) {
    if (_state != GameState.playing) return;
    setState(() => _thrusting = on);
  }

  void _onKey(KeyEvent e) {
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.arrowUp) {
      if (e is KeyDownEvent) _setThrust(true);
      if (e is KeyUpEvent) _setThrust(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E1A),
      body: SafeArea(
        child: KeyboardListener(
          focusNode: _focusNode,
          autofocus: true,
          onKeyEvent: _onKey,
          child: Column(
            children: [
              _buildStatusBar(),
              Expanded(child: Center(child: _buildField())),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBar() {
    final fuel = _state == GameState.ready ? World.startFuel : _lander.fuel;
    final speed = _state == GameState.ready ? 0.0 : _lander.vy;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('⛽ ${fuel.toStringAsFixed(0)}',
              style: const TextStyle(color: Colors.white, fontSize: 16)),
          Text('速度 ${speed.toStringAsFixed(0)}',
              style: TextStyle(
                  color: speed > World.safeSpeed ? Colors.redAccent : Colors.greenAccent,
                  fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildField() {
    return AspectRatio(
      aspectRatio: World.width / World.height,
      child: Listener(
        onPointerDown: (_) => _onTapField(),
        onPointerUp: (_) => _setThrust(false),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: LanderPainter(
                  x: _state == GameState.ready ? World.width / 2 : _lander.x,
                  y: _state == GameState.ready ? 40 : _lander.y,
                  padCenterX: _padX,
                  thrusting: _thrusting && _state == GameState.playing,
                ),
              ),
            ),
            if (_state == GameState.ready)
              _buildOverlay('🌙 ルナランダー', 'Start'),
            if (_state == GameState.landed) _buildOverlay(_message, 'もう一度'),
            if (_state == GameState.crashed) _buildOverlay(_message, 'もう一度'),
          ],
        ),
      ),
    );
  }

  // 押し始め：開始 or 噴射ON
  void _onTapField() {
    if (_state == GameState.playing) {
      _setThrust(true);
    } else {
      _start();
    }
  }

  Widget _buildOverlay(String title, String button) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.6),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _start,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                  textStyle: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
                child: Text(button),
              ),
              const SizedBox(height: 10),
              const Text('押している間だけ噴射（スペース/↑も可）\n緑のパッドにゆっくり着地しよう',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
