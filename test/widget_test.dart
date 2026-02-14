import 'package:flutter_test/flutter_test.dart';
import 'package:sadari/models/ladder_model.dart';

void main() {
  group('LadderModel', () {
    test('paths cover all result indices', () {
      const n = 4;
      final model = LadderModel(
        playerCount: n,
        players: List.generate(n, (i) => '참가자 ${i + 1}'),
        results: List.generate(n, (i) => '결과 ${i + 1}'),
      );

      // Every path result should be a valid index
      for (int i = 0; i < n; i++) {
        expect(model.paths[i], inInclusiveRange(0, n - 1));
      }

      // All result indices should be assigned (bijection)
      final sortedPaths = List<int>.from(model.paths)..sort();
      expect(sortedPaths, List.generate(n, (i) => i));
    });

    test('getPath returns steps ending at correct column', () {
      const n = 4;
      final model = LadderModel(
        playerCount: n,
        players: List.generate(n, (i) => '참가자 ${i + 1}'),
        results: List.generate(n, (i) => '결과 ${i + 1}'),
      );

      for (int i = 0; i < n; i++) {
        final steps = model.getPath(i);
        expect(steps.last.col, model.paths[i]);
      }
    });
  });
}
