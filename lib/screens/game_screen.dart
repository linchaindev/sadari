import 'package:flutter/material.dart';
import '../models/ladder_model.dart';
import '../widgets/ladder_painter.dart';
import 'result_screen.dart';
import 'setup_screen.dart';

class GameScreen extends StatefulWidget {
  final LadderModel model;
  const GameScreen({super.key, required this.model});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _pathProgress;
  int? _selectedPlayer;
  bool _showAllResults = false;
  final Set<int> _revealedPlayers = {};

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _pathProgress = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOut,
    );
    _animController.addStatusListener((status) {
      if (status == AnimationStatus.completed && _selectedPlayer != null) {
        setState(() {
          _revealedPlayers.add(_selectedPlayer!);
        });
        _showResultDialog(_selectedPlayer!);
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _selectPlayer(int index) {
    if (_revealedPlayers.contains(index)) {
      _showResultDialog(index);
      return;
    }
    setState(() {
      _selectedPlayer = index;
    });
    _animController.forward(from: 0);
  }

  void _showResultDialog(int playerIndex) {
    final model = widget.model;
    final resultIndex = model.paths[playerIndex];
    final player = model.players[playerIndex];
    final result = model.results[resultIndex];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(player),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 64, color: Colors.amber),
            const SizedBox(height: 16),
            Text(
              result,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  void _revealAll() {
    setState(() {
      _showAllResults = true;
      for (int i = 0; i < widget.model.playerCount; i++) {
        _revealedPlayers.add(i);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final model = widget.model;
    final allRevealed = _revealedPlayers.length == model.playerCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('사다리 게임'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _revealAll,
            child: const Text('전체 공개'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Player name row
          _NameRow(
            names: model.players,
            onTap: _selectPlayer,
            selectedIndex: _selectedPlayer,
            revealedIndices: _revealedPlayers,
            isTop: true,
          ),
          // Ladder drawing
          Expanded(
            child: AnimatedBuilder(
              animation: _pathProgress,
              builder: (context, _) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  child: CustomPaint(
                    painter: LadderPainter(
                      model: model,
                      selectedPlayer: _selectedPlayer,
                      pathProgress: _pathProgress.value,
                      revealedPlayers: _revealedPlayers,
                      showAllResults: _showAllResults,
                      theme: theme,
                    ),
                    child: const SizedBox.expand(),
                  ),
                );
              },
            ),
          ),
          // Result name row
          _NameRow(
            names: model.results,
            onTap: null,
            selectedIndex: null,
            revealedIndices: _showAllResults
                ? Set<int>.from(
                    List.generate(model.playerCount, (i) => model.paths[i]))
                : _revealedPlayers
                    .map((p) => model.paths[p])
                    .toSet(),
            isTop: false,
          ),
          // Action buttons
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const SetupScreen()),
                    ),
                    icon: const Icon(Icons.refresh),
                    label: const Text('다시 설정'),
                  ),
                ),
                if (allRevealed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ResultScreen(model: model),
                        ),
                      ),
                      icon: const Icon(Icons.list_alt),
                      label: const Text('결과 보기'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NameRow extends StatelessWidget {
  final List<String> names;
  final void Function(int)? onTap;
  final int? selectedIndex;
  final Set<int> revealedIndices;
  final bool isTop;

  const _NameRow({
    required this.names,
    required this.onTap,
    required this.selectedIndex,
    required this.revealedIndices,
    required this.isTop,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: List.generate(names.length, (i) {
          final isSelected = selectedIndex == i;
          final isRevealed = revealedIndices.contains(i);
          Color bgColor = theme.colorScheme.surfaceVariant;
          if (isSelected) bgColor = theme.colorScheme.primary;
          if (isRevealed && !isSelected) bgColor = theme.colorScheme.secondaryContainer;

          return Expanded(
            child: GestureDetector(
              onTap: onTap != null ? () => onTap!(i) : null,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                  border: isSelected
                      ? Border.all(color: theme.colorScheme.primary, width: 2)
                      : null,
                ),
                child: Text(
                  names[i],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
