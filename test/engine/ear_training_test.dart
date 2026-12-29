import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/engine/ear_training.dart';

void main() {
  final now = DateTime(2026, 3, 1, 10);

  test('questions stay on white keys from middle C to the next C', () {
    for (var seed = 0; seed < 40; seed++) {
      final ear = EarTraining(
        memory: {
          for (final k in EarTraining.ladder) k: const EarMemory(step: 5),
        },
        random: math.Random(seed),
      );
      for (final q in ear.round(now)) {
        for (final midi in [q.first, q.second]) {
          expect(midi, inInclusiveRange(60, 72));
          expect(EarTraining.whiteKey(EarTraining.whiteIndex(midi)), midi);
        }
        expect(EarTraining.ladder, contains(q.keys));
      }
    }
  });

  test('a beginner starts with four distances and no repeats in a row', () {
    final round = EarTraining(random: math.Random(1)).round(now);
    expect(round, hasLength(EarTraining.questionsInARound));
    expect(round.map((q) => q.keys.abs()).toSet(), {1, 2});
    for (var i = 1; i < round.length; i++) {
      expect(round[i].keys, isNot(round[i - 1].keys));
    }
  });

  test('two more distances join once all in play are known', () {
    const known = EarMemory(step: EarTraining.knownAt);
    expect(
      EarTraining(memory: {1: known, -1: known, 2: known}).inPlay,
      hasLength(4),
    );
    expect(
      EarTraining(memory: {1: known, -1: known, 2: known, -2: known}).inPlay,
      [1, -1, 2, -2, 4, -4],
    );
  });

  test('a distance found first time rests; a missed one comes back now', () {
    final ear = EarTraining();
    const q = EarQuestion(first: 60, second: 64);
    ear.answer(q, firstTime: true, now: now);
    expect(ear.memory[2]!.step, 1);
    expect(ear.memory[2]!.due, DateTime(2026, 3, 2));
    // Again the same day proves nothing more.
    ear.answer(q, firstTime: true, now: now);
    expect(ear.memory[2]!.step, 1);
    ear.answer(q, firstTime: false, now: now);
    expect(ear.memory[2]!.step, 0);
    expect(ear.round(now).map((q) => q.keys), contains(2));
  });

  test('distances have the names musicians use', () {
    expect(const EarQuestion(first: 60, second: 64).name, 'a third up');
    expect(const EarQuestion(first: 72, second: 60).name, 'an octave down');
    expect(const EarQuestion(first: 64, second: 65).name, 'a step up');
  });

  test('memory survives being written down', () {
    final memory = EarMemory(step: 3, due: now);
    final back = EarMemory.fromJson(memory.toJson());
    expect((back.step, back.due), (3, now));
  });
}
