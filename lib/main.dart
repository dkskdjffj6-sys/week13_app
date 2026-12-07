import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  // [🎯 Effective Dart: const 생성자 활용] 컴파일 타임 상수로 불필요한 위젯 리빌드 방지
  runApp(const BrickBreakerApp());
}

/// Root widget of the Brick Breaker application.
// [🎯 Effective Dart: UpperCamelCase 클래스 명명 규칙 준수]
class BrickBreakerApp extends StatelessWidget {
  // [🎯 Effective Dart: super parameter 문법을 적용한 const 생성자]
  const BrickBreakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // [🎯 Effective Dart: 일관된 작은따옴표('...') 문자열 사용]
      title: 'Brick Breaker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1E1E2C),
      ),
      home: const BrickBreakerGamePage(),
    );
  }
}

/// Representation of a single brick in the game grid.
// [🎯 Effective Dart: 불변 필드는 final, 초기화 매개변수 initializing formals 활용]
class Brick {
  Brick({
    required this.x,
    required this.y,
    required this.color,
    this.isBroken = false,
  });

  final double x;
  final double y;
  final Color color;
  bool isBroken;
}

/// Direction enum for ball movement.
// [🎯 Effective Dart: lowerCamelCase 열거형 값 네이밍]
enum Direction { up, down, left, right }

/// Main game page handling state, loops, and user interaction.
class BrickBreakerGamePage extends StatefulWidget {
  const BrickBreakerGamePage({super.key});

  @override
  State<BrickBreakerGamePage> createState() => _BrickBreakerGamePageState();
}

class _BrickBreakerGamePageState extends State<BrickBreakerGamePage> {
  // [🎯 Effective Dart: static const 상수 및 lowerCamelCase 식별자 네이밍]
  static const brickRows = 4;
  static const brickCols = 6;
  static const brickWidth = 0.28; // width in coordinate space (-1.0 to 1.0)
  static const brickHeight = 0.05;
  static const brickGap = 0.03;
  static const paddleWidth = 0.45; // width in coordinate space
  static const paddleHeight = 0.03;
  static const ballRadius = 0.03;

  // Ball position (-1 to 1)
  double _ballX = 0.0;
  double _ballY = 0.2;
  double _ballSpeedX = 0.015;
  double _ballSpeedY = -0.015;

  // Paddle position (-1 to 1)
  double _paddleX = 0.0;
  final double _paddleY = 0.85;

  // Game state
  bool _hasGameStarted = false;
  bool _isGameOver = false;
  bool _isGameWon = false;
  int _score = 0;
  Timer? _gameTimer;

  // [🎯 Effective Dart: 제네릭 타입 표기와 불변 컬렉션 선언]
  final List<Brick> _bricks = [];

  final List<Color> _rowColors = const [
    Color(0xFFFF5964),
    Color(0xFFFFB400),
    Color(0xFF35A7FF),
    Color(0xFF38B000),
  ];

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  @override
  void dispose() {
    // [🎯 Effective Dart: 리소스 해제(cancel) 및 null safety 세이프티 가드]
    _gameTimer?.cancel();
    super.dispose();
  }

  void _resetGame() {
    _gameTimer?.cancel();
    _ballX = 0.0;
    _ballY = 0.2;
    // [🎯 Effective Dart: 타입 추론(final) 및 인라인 삼항연산자]
    _ballSpeedX = 0.014 * (Random().nextBool() ? 1 : -1);
    _ballSpeedY = -0.015;
    _paddleX = 0.0;
    _hasGameStarted = false;
    _isGameOver = false;
    _isGameWon = false;
    _score = 0;

    _bricks.clear();
    const startY = -0.75;
    const startX = -0.85;

    // [🎯 Effective Dart: 중첩 반복문 및 명확한 지역 변수 스코프]
    for (var r = 0; r < brickRows; r++) {
      for (var c = 0; c < brickCols; c++) {
        final x = startX + c * (brickWidth + brickGap);
        final y = startY + r * (brickHeight + brickGap);
        _bricks.add(
          Brick(
            x: x,
            y: y,
            color: _rowColors[r % _rowColors.length],
          ),
        );
      }
    }
  }

  void _startGame() {
    // [🎯 Effective Dart: 조기 반환(Early Return)을 통한 중첩 방지]
    if (_hasGameStarted) return;

    setState(() {
      _hasGameStarted = true;
      _isGameOver = false;
      _isGameWon = false;
    });

    _gameTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      _updateGame();
    });
  }

  void _updateGame() {
    setState(() {
      _ballX += _ballSpeedX;
      _ballY += _ballSpeedY;

      // Wall collision (Left / Right)
      if (_ballX - ballRadius <= -1.0) {
        _ballX = -1.0 + ballRadius;
        _ballSpeedX = -_ballSpeedX;
      } else if (_ballX + ballRadius >= 1.0) {
        _ballX = 1.0 - ballRadius;
        _ballSpeedX = -_ballSpeedX;
      }

      // Ceiling collision (Top)
      if (_ballY - ballRadius <= -1.0) {
        _ballY = -1.0 + ballRadius;
        _ballSpeedY = -_ballSpeedY;
      }

      // Paddle collision
      final isBallAbovePaddle = _ballY + ballRadius >= _paddleY - paddleHeight / 2;
      final isBallBelowPaddleTop = _ballY - ballRadius <= _paddleY + paddleHeight / 2;
      final isBallWithinPaddleWidth =
          _ballX >= _paddleX - paddleWidth / 2 && _ballX <= _paddleX + paddleWidth / 2;

      if (isBallAbovePaddle && isBallBelowPaddleTop && isBallWithinPaddleWidth && _ballSpeedY > 0) {
        _ballSpeedY = -_ballSpeedY;
        // Apply angle based on hit location on paddle
        final hitOffset = (_ballX - _paddleX) / (paddleWidth / 2);
        _ballSpeedX = hitOffset * 0.02;
      }

      // Brick collision
      // [🎯 Effective Dart: for-in 루프를 사용한 깔끔한 순회]
      for (final brick in _bricks) {
        if (!brick.isBroken) {
          final isInsideX =
              _ballX + ballRadius >= brick.x && _ballX - ballRadius <= brick.x + brickWidth;
          final isInsideY =
              _ballY + ballRadius >= brick.y && _ballY - ballRadius <= brick.y + brickHeight;

          if (isInsideX && isInsideY) {
            brick.isBroken = true;
            _score += 10;
            _ballSpeedY = -_ballSpeedY;

            // [🎯 Effective Dart: Iterable.every 고차 함수를 활용한 컬렉션 조건 검사]
            if (_bricks.every((b) => b.isBroken)) {
              _isGameWon = true;
              _gameTimer?.cancel();
            }
            break;
          }
        }
      }

      // Bottom fall (Game Over)
      if (_ballY >= 1.0) {
        _isGameOver = true;
        _gameTimer?.cancel();
      }
    });
  }

  void _movePaddle(DragUpdateDetails details, double screenWidth) {
    if (!_hasGameStarted || _isGameOver || _isGameWon) return;

    setState(() {
      // Convert screen delta to coordinate delta (-1.0 to 1.0 range)
      final coordinateDelta = (details.delta.dx / screenWidth) * 2.0;
      _paddleX = (_paddleX + coordinateDelta).clamp(
        -1.0 + paddleWidth / 2,
        1.0 - paddleWidth / 2,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // [🎯 Effective Dart: 로컬 변수 타입 추론 final 사용]
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text('벽돌깨기 게임'),
        centerTitle: true,
        backgroundColor: const Color(0xFF161622),
        elevation: 0,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(
                '점수: $_score',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00F5D4),
                ),
              ),
            ),
          ),
        ],
      ),
      body: GestureDetector(
        onHorizontalDragUpdate: (details) => _movePaddle(details, screenWidth),
        onTap: () {
          if (!_hasGameStarted || _isGameOver || _isGameWon) {
            if (_isGameOver || _isGameWon) {
              setState(_resetGame);
            }
            _startGame();
          }
        },
        child: Container(
          color: const Color(0xFF1E1E2C),
          child: Stack(
            children: [
              // [🎯 Effective Dart: Collection-for 및 Collection-if를 활용한 선언적 UI 구성]
              for (final brick in _bricks)
                if (!brick.isBroken)
                  Positioned(
                    left: ((brick.x + 1) / 2) * screenWidth,
                    top: ((brick.y + 1) / 2) * mediaQuery.size.height * 0.75,
                    child: Container(
                      width: (brickWidth / 2) * screenWidth,
                      height: 18,
                      decoration: BoxDecoration(
                        color: brick.color,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: brick.color.withAlpha(120),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),

              // Ball
              Align(
                alignment: Alignment(_ballX, _ballY),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFFFFF),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white70,
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),

              // Paddle
              Align(
                alignment: Alignment(_paddleX, _paddleY),
                child: Container(
                  width: (paddleWidth / 2) * screenWidth,
                  height: 16,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00F5D4),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x6600F5D4),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),

              // [🎯 Effective Dart: Collection-if 기반의 상태별 오버레이 렌더링]
              // Overlay: Start Screen
              if (!_hasGameStarted && !_isGameOver && !_isGameWon)
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(180),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      '화면을 탭하여 게임 시작\n(좌우로 드래그하여 패들 조작)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),

              // Overlay: Game Over Screen
              if (_isGameOver)
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(200),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFF5964), width: 2),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'GAME OVER',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFF5964),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '최종 점수: $_score',
                          style: const TextStyle(fontSize: 18, color: Colors.white),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          '화면을 탭하여 다시 도전',
                          style: TextStyle(fontSize: 14, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),

              // Overlay: Game Won Screen
              if (_isGameWon)
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(200),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF38B000), width: 2),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          '🎉 VICTORY! 🎉',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF38B000),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '최종 점수: $_score',
                          style: const TextStyle(fontSize: 18, color: Colors.white),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          '화면을 탭하여 다시 시작',
                          style: TextStyle(fontSize: 14, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
