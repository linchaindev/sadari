import 'package:flutter/material.dart';
import 'setup_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primaryContainer,
              theme.colorScheme.secondaryContainer,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const _LadderIcon(),
                const SizedBox(height: 32),
                Text(
                  '사다리 게임',
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ladder Game',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 48),
                FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SetupScreen()),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('게임 시작'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    textStyle: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LadderIcon extends StatelessWidget {
  const _LadderIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 150,
      child: CustomPaint(
        painter: _LadderIconPainter(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _LadderIconPainter extends CustomPainter {
  final Color color;
  _LadderIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const cols = 3;
    const rows = 4;
    final colSpacing = size.width / (cols - 1);
    final rowSpacing = size.height / (rows + 1);

    // Vertical lines
    for (int i = 0; i < cols; i++) {
      canvas.drawLine(
        Offset(i * colSpacing, 0),
        Offset(i * colSpacing, size.height),
        paint,
      );
    }

    // Horizontal rungs (decorative)
    final rungs = [
      [0, 1], // row1: col0-col1
      [1, 2], // row2: col1-col2
      [0, 1], // row3: col0-col1
      [1, 2], // row4: col1-col2
    ];
    for (int r = 0; r < rows; r++) {
      final y = (r + 1) * rowSpacing;
      final c = rungs[r];
      canvas.drawLine(
        Offset(c[0] * colSpacing, y),
        Offset(c[1] * colSpacing, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LadderIconPainter old) => old.color != color;
}
