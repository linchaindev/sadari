import 'package:flutter/material.dart';
import '../models/ladder_model.dart';

class LadderPainter extends CustomPainter {
  final LadderModel model;
  final int? selectedPlayer;
  final double pathProgress; // 0.0 ~ 1.0
  final Set<int> revealedPlayers;
  final bool showAllResults;
  final ThemeData theme;

  LadderPainter({
    required this.model,
    required this.selectedPlayer,
    required this.pathProgress,
    required this.revealedPlayers,
    required this.showAllResults,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final n = model.playerCount;
    final rows = LadderModel.rowCount;

    final colSpacing = size.width / n;
    final rowSpacing = size.height / (rows + 1);
    final topPad = rowSpacing * 0.5;
    final bottomPad = rowSpacing * 0.5;
    final ladderHeight = size.height - topPad - bottomPad;
    final effectiveRowSpacing = ladderHeight / rows;

    Offset colX(int col) => Offset(colSpacing * col + colSpacing / 2, 0);

    double xAt(int col) => colSpacing * col + colSpacing / 2;
    double yAt(int row) {
      if (row < 0) return topPad;
      if (row >= rows) return topPad + ladderHeight;
      return topPad + row * effectiveRowSpacing;
    }

    // --- Grid paint (vertical lines) ---
    final gridPaint = Paint()
      ..color = theme.colorScheme.outlineVariant
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    for (int col = 0; col < n; col++) {
      canvas.drawLine(
        Offset(xAt(col), yAt(-1)),
        Offset(xAt(col), yAt(rows)),
        gridPaint,
      );
    }

    // --- Rung paint ---
    final rungPaint = Paint()
      ..color = theme.colorScheme.outline
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    for (int col = 0; col < n - 1; col++) {
      for (int row = 0; row < rows; row++) {
        if (model.rungs[col][row]) {
          final y = yAt(row) + effectiveRowSpacing / 2;
          canvas.drawLine(
            Offset(xAt(col), y),
            Offset(xAt(col + 1), y),
            rungPaint,
          );
        }
      }
    }

    // --- Draw revealed paths (completed) ---
    for (final playerIdx in revealedPlayers) {
      if (playerIdx == selectedPlayer && pathProgress < 1.0) continue;
      _drawCompletedPath(canvas, playerIdx, xAt, yAt, effectiveRowSpacing, size);
    }

    // --- Draw animating path ---
    if (selectedPlayer != null && !revealedPlayers.contains(selectedPlayer)) {
      _drawAnimatingPath(
        canvas, selectedPlayer!, xAt, yAt, effectiveRowSpacing, size);
    }
  }

  void _drawCompletedPath(
    Canvas canvas,
    int playerIdx,
    double Function(int) xAt,
    double Function(int) yAt,
    double rowSpacing,
    Size size,
  ) {
    final path = model.getPath(playerIdx);
    final paint = Paint()
      ..color = _playerColor(playerIdx).withOpacity(0.7)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final flutterPath = Path();
    _buildFlutterPath(flutterPath, path, xAt, yAt, rowSpacing);
    canvas.drawPath(flutterPath, paint);
  }

  void _drawAnimatingPath(
    Canvas canvas,
    int playerIdx,
    double Function(int) xAt,
    double Function(int) yAt,
    double rowSpacing,
    Size size,
  ) {
    final steps = model.getPath(playerIdx);
    final totalSegments = steps.length - 1;
    final progress = pathProgress * totalSegments;
    final currentSegment = progress.floor().clamp(0, totalSegments - 1);
    final segmentProgress = progress - currentSegment;

    final paint = Paint()
      ..color = _playerColor(playerIdx)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final flutterPath = Path();
    bool started = false;

    for (int i = 0; i < steps.length - 1; i++) {
      final from = steps[i];
      final to = steps[i + 1];
      final fromPt = _stepToOffset(from, xAt, yAt, rowSpacing);
      final toPt = _stepToOffset(to, xAt, yAt, rowSpacing);

      if (i < currentSegment) {
        if (!started) {
          flutterPath.moveTo(fromPt.dx, fromPt.dy);
          started = true;
        }
        flutterPath.lineTo(toPt.dx, toPt.dy);
      } else if (i == currentSegment) {
        if (!started) {
          flutterPath.moveTo(fromPt.dx, fromPt.dy);
          started = true;
        }
        final mid = Offset.lerp(fromPt, toPt, segmentProgress)!;
        flutterPath.lineTo(mid.dx, mid.dy);
        break;
      }
    }

    canvas.drawPath(flutterPath, paint);

    // Draw animated dot at current position
    if (steps.isNotEmpty) {
      final fromStep = steps[currentSegment];
      final toStep = steps[(currentSegment + 1).clamp(0, steps.length - 1)];
      final fromPt = _stepToOffset(fromStep, xAt, yAt, rowSpacing);
      final toPt = _stepToOffset(toStep, xAt, yAt, rowSpacing);
      final dotPt = Offset.lerp(fromPt, toPt, segmentProgress)!;

      canvas.drawCircle(
        dotPt,
        8,
        Paint()..color = _playerColor(playerIdx),
      );
      canvas.drawCircle(
        dotPt,
        5,
        Paint()..color = Colors.white,
      );
    }
  }

  Offset _stepToOffset(
    LadderStep step,
    double Function(int) xAt,
    double Function(int) yAt,
    double rowSpacing,
  ) {
    final x = xAt(step.col);
    double y;
    if (step.row < 0) {
      y = yAt(-1);
    } else if (step.row >= LadderModel.rowCount) {
      y = yAt(LadderModel.rowCount);
    } else {
      switch (step.direction) {
        case StepDirection.down:
        case StepDirection.end:
          y = yAt(step.row) + rowSpacing / 2;
          break;
        case StepDirection.left:
        case StepDirection.right:
          y = yAt(step.row) + rowSpacing / 2;
          break;
      }
    }
    return Offset(x, y);
  }

  void _buildFlutterPath(
    Path flutterPath,
    List<LadderStep> steps,
    double Function(int) xAt,
    double Function(int) yAt,
    double rowSpacing,
  ) {
    for (int i = 0; i < steps.length; i++) {
      final pt = _stepToOffset(steps[i], xAt, yAt, rowSpacing);
      if (i == 0) {
        flutterPath.moveTo(pt.dx, pt.dy);
      } else {
        flutterPath.lineTo(pt.dx, pt.dy);
      }
    }
  }

  Color _playerColor(int index) {
    const colors = [
      Color(0xFFE53935), // red
      Color(0xFF1E88E5), // blue
      Color(0xFF43A047), // green
      Color(0xFFFF8F00), // amber
      Color(0xFF8E24AA), // purple
      Color(0xFF00ACC1), // cyan
      Color(0xFFE91E63), // pink
      Color(0xFF558B2F), // lime green
    ];
    return colors[index % colors.length];
  }

  @override
  bool shouldRepaint(LadderPainter old) =>
      old.pathProgress != pathProgress ||
      old.selectedPlayer != selectedPlayer ||
      old.revealedPlayers != revealedPlayers ||
      old.showAllResults != showAllResults;
}
