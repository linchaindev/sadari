import 'dart:math';

class LadderModel {
  final int playerCount;
  final List<String> players;
  final List<String> results;
  late final List<List<bool>> rungs; // rungs[col][row]: horizontal rung at column col, row row
  late final List<int> paths; // paths[i] = result index for player i
  bool isRevealed = false;
  int? revealingPlayer; // currently animating player index

  LadderModel({
    required this.playerCount,
    required List<String> players,
    required List<String> results,
  })  : players = List<String>.from(players),
        results = List<String>.from(results) {
    _generateLadder();
  }

  static const int rowCount = 8; // number of horizontal rung rows

  void _generateLadder() {
    final rand = Random();
    // rungs[col] is a list of booleans for each row
    // A rung at (col, row) means there's a horizontal bridge between column col and col+1
    rungs = List.generate(playerCount - 1, (col) {
      return List.generate(rowCount, (_) => false);
    });

    // Randomly place rungs, ensuring no two adjacent columns share a rung at the same row
    for (int row = 0; row < rowCount; row++) {
      int col = 0;
      while (col < playerCount - 1) {
        if (rand.nextDouble() < 0.45) {
          rungs[col][row] = true;
          col += 2; // skip next column to avoid adjacent rungs
        } else {
          col++;
        }
      }
    }

    _calculatePaths();
  }

  void _calculatePaths() {
    paths = List<int>.generate(playerCount, (i) {
      int pos = i;
      for (int row = 0; row < rowCount; row++) {
        // Check right
        if (pos < playerCount - 1 && rungs[pos][row]) {
          pos++;
        }
        // Check left
        else if (pos > 0 && rungs[pos - 1][row]) {
          pos--;
        }
      }
      return pos;
    });
  }

  /// Returns the step-by-step path positions for player [playerIndex]
  List<LadderStep> getPath(int playerIndex) {
    final steps = <LadderStep>[];
    int pos = playerIndex;
    steps.add(LadderStep(col: pos, row: -1, direction: StepDirection.down));

    for (int row = 0; row < rowCount; row++) {
      // Check right
      if (pos < playerCount - 1 && rungs[pos][row]) {
        steps.add(LadderStep(col: pos, row: row, direction: StepDirection.right));
        pos++;
        steps.add(LadderStep(col: pos, row: row, direction: StepDirection.down));
      }
      // Check left
      else if (pos > 0 && rungs[pos - 1][row]) {
        steps.add(LadderStep(col: pos, row: row, direction: StepDirection.left));
        pos--;
        steps.add(LadderStep(col: pos, row: row, direction: StepDirection.down));
      } else {
        steps.add(LadderStep(col: pos, row: row, direction: StepDirection.down));
      }
    }

    steps.add(LadderStep(col: pos, row: rowCount, direction: StepDirection.end));
    return steps;
  }
}

enum StepDirection { down, left, right, end }

class LadderStep {
  final int col;
  final int row;
  final StepDirection direction;

  const LadderStep({
    required this.col,
    required this.row,
    required this.direction,
  });
}
