import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../model/card_model.dart';
import '../../services/auth_service.dart';
import '../../services/ad_service.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  List<CardModel> _cards = [];
  List<int> _selectedIndexes = [];
  int _score = 0;
  int _moves = 0;
  bool _isProcessing = false;
  Timer? _gameTimer;
  int _seconds = 0;
  int _matchedPairs = 0;

  final List<String> _emojis = [
    '🎮', '🎯', '🎲', '🎨', '🎭', '🎪',
    '⚽', '🏀', '🎸', '🎹', '🎺', '🎻',
  ];

  @override
  void initState() {
    super.initState();
    _initializeGame();
    _startTimer();
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _seconds++);
    });
  }

  void _initializeGame() {
    final random = Random();
    final selectedEmojis = (_emojis.toList()..shuffle()).take(6).toList();
    final gameEmojis = [...selectedEmojis, ...selectedEmojis]..shuffle();

    _cards = gameEmojis
        .asMap()
        .entries
        .map((entry) => CardModel(
      id: entry.key,
      emoji: entry.value,
      isFlipped: false,
      isMatched: false,
    ))
        .toList();

    setState(() {
      _selectedIndexes = [];
      _score = 0;
      _moves = 0;
      _matchedPairs = 0;
      _seconds = 0;
    });
  }

  void _onCardTap(int index) {
    if (_isProcessing ||
        _cards[index].isFlipped ||
        _cards[index].isMatched ||
        _selectedIndexes.length >= 2) {
      return;
    }

    setState(() {
      _cards[index].isFlipped = true;
      _selectedIndexes.add(index);
    });

    if (_selectedIndexes.length == 2) {
      _moves++;
      _checkMatch();
    }
  }

  void _checkMatch() {
    _isProcessing = true;
    final firstIndex = _selectedIndexes[0];
    final secondIndex = _selectedIndexes[1];

    if (_cards[firstIndex].emoji == _cards[secondIndex].emoji) {
      // Match found
      setState(() {
        _cards[firstIndex].isMatched = true;
        _cards[secondIndex].isMatched = true;
        _score += 10;
        _matchedPairs++;
      });

      _selectedIndexes.clear();
      _isProcessing = false;

      // Check if game is complete
      if (_matchedPairs == 6) {
        _gameComplete();
      }
    } else {
      // No match
      Timer(const Duration(milliseconds: 1000), () {
        setState(() {
          _cards[firstIndex].isFlipped = false;
          _cards[secondIndex].isFlipped = false;
          _selectedIndexes.clear();
          _isProcessing = false;
        });
      });
    }
  }

  void _gameComplete() {
    _gameTimer?.cancel();

    // Calculate bonus based on time and moves
    final timeBonus = max(0, 100 - _seconds);
    final moveBonus = max(0, 50 - _moves * 2);
    final totalScore = _score + timeBonus + moveBonus;

    final authService = Provider.of<AuthService>(context, listen: false);
    authService.updateHighScore(totalScore);

    // Show interstitial ad
    final adService = Provider.of<AdService>(context, listen: false);
    adService.showInterstitialAd();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('🎉 Congratulations!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('You completed the game!'),
            const SizedBox(height: 16),
            _buildResultRow('Moves', '$_moves'),
            _buildResultRow('Time', '${_seconds}s'),
            _buildResultRow('Base Score', '$_score'),
            _buildResultRow('Time Bonus', '+$timeBonus'),
            _buildResultRow('Move Bonus', '+$moveBonus'),
            const Divider(),
            _buildResultRow('Total Score', '$totalScore', isBold: true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Back to Home'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _initializeGame();
              _startTimer();
            },
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? Colors.purple : null,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Memory Match'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _gameTimer?.cancel();
              _initializeGame();
              _startTimer();
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.purple.shade400,
              Colors.purple.shade100,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Score Panel
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildScoreCard('Score', '$_score', Icons.star),
                    _buildScoreCard('Moves', '$_moves', Icons.touch_app),
                    _buildScoreCard('Time', '${_seconds}s', Icons.timer),
                  ],
                ),
              ),
              // Game Grid
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _cards.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => _onCardTap(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                            color: _cards[index].isMatched
                                ? Colors.green.shade300
                                : (_cards[index].isFlipped
                                ? Colors.white
                                : Colors.purple.shade300),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Center(
                            child: _cards[index].isFlipped || _cards[index].isMatched
                                ? Text(
                              _cards[index].emoji,
                              style: const TextStyle(fontSize: 40),
                            )
                                : const Icon(
                              Icons.help_outline,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.purple, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.purple,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}