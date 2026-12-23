import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/data/level_repository.dart';
import 'package:piano_tool/home/home_screen.dart';
import 'package:piano_tool/models/level_models.dart';

void main() {
  final stages = LevelRepository().getAllStages();

  test('a new learner has one piece up next and the rest locked', () {
    final pieces = placePieces(stages, const {});
    expect(pieces.map((p) => p.state), [
      PieceState.next,
      PieceState.locked,
      PieceState.locked,
      PieceState.locked,
      PieceState.locked,
      PieceState.locked,
      PieceState.locked,
      PieceState.locked,
    ]);
    expect(pieces[0].stage.id, 'stage_beginner_middle_c');
    expect(pieces[1].status, 'After Middle C');
  });

  test('a cleared piece is learned and the following one is next', () {
    final pieces = placePieces(stages, const {
      'stage_beginner_middle_c': StageProgress(
        stageId: 'stage_beginner_middle_c',
        bestAccuracy: 0.96,
        completed: true,
      ),
    });
    expect(pieces[0].state, PieceState.learned);
    expect(pieces[0].status, 'Learned. Best 96%');
    expect(pieces[1].state, PieceState.next);
    expect(pieces[2].status, 'After C, D and E');
  });
}
