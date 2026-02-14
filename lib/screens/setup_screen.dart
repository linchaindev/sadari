import 'package:flutter/material.dart';
import '../models/ladder_model.dart';
import 'game_screen.dart';

class SetupScreen extends StatefulWidget {
  final int? initialPlayerCount;
  final List<String>? initialPlayers;
  final List<String>? initialResults;

  const SetupScreen({
    super.key,
    this.initialPlayerCount,
    this.initialPlayers,
    this.initialResults,
  });

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late int _playerCount;
  final List<TextEditingController> _playerControllers = [];
  final List<TextEditingController> _resultControllers = [];

  @override
  void initState() {
    super.initState();
    _playerCount = widget.initialPlayerCount ?? 4;
    _initControllers();
  }

  void _initControllers() {
    for (final c in _playerControllers) {
      c.dispose();
    }
    for (final c in _resultControllers) {
      c.dispose();
    }
    _playerControllers.clear();
    _resultControllers.clear();

    for (int i = 0; i < _playerCount; i++) {
      _playerControllers.add(
        TextEditingController(
          text: widget.initialPlayers != null && i < widget.initialPlayers!.length
              ? widget.initialPlayers![i]
              : '참가자 ${i + 1}',
        ),
      );
      _resultControllers.add(
        TextEditingController(
          text: widget.initialResults != null && i < widget.initialResults!.length
              ? widget.initialResults![i]
              : _defaultResults[i % _defaultResults.length],
        ),
      );
    }
  }

  static const _defaultResults = ['당첨', '꽝', '2등', '3등', '5000원', '커피'];

  @override
  void dispose() {
    for (final c in _playerControllers) {
      c.dispose();
    }
    for (final c in _resultControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _onPlayerCountChanged(int count) {
    setState(() {
      _playerCount = count;
      _initControllers();
    });
  }

  void _startGame() {
    final players = _playerControllers.map((c) {
      final t = c.text.trim();
      return t.isEmpty ? '참가자' : t;
    }).toList();

    final results = _resultControllers.map((c) {
      final t = c.text.trim();
      return t.isEmpty ? '꽝' : t;
    }).toList();

    final model = LadderModel(
      playerCount: _playerCount,
      players: players,
      results: results,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => GameScreen(model: model)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('게임 설정'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Player count selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('참가 인원', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filled(
                          onPressed: _playerCount > 2
                              ? () => _onPlayerCountChanged(_playerCount - 1)
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            '$_playerCount',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        IconButton.filled(
                          onPressed: _playerCount < 8
                              ? () => _onPlayerCountChanged(_playerCount + 1)
                              : null,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Player and result names
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _playerCount,
              itemBuilder: (context, i) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: _LabeledTextField(
                          label: '참가자 ${i + 1}',
                          controller: _playerControllers[i],
                          icon: Icons.person,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(Icons.arrow_forward, size: 18),
                      ),
                      Expanded(
                        child: _LabeledTextField(
                          label: '결과 ${i + 1}',
                          controller: _resultControllers[i],
                          icon: Icons.emoji_events,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: _startGame,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('시작!'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                textStyle: theme.textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;

  const _LabeledTextField({
    required this.label,
    required this.controller,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18),
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        isDense: true,
      ),
      style: const TextStyle(fontSize: 14),
    );
  }
}
