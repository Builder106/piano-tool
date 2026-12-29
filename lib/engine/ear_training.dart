import 'dart:math' as math;

/// How well one distance is known: how many times in a row it was found first
/// time when it was due, and when to ask again.
class EarMemory {
  const EarMemory({this.step = 0, this.due});

  factory EarMemory.fromJson(Map<String, dynamic> json) => EarMemory(
    step: (json['step'] as num?)?.toInt() ?? 0,
    due: DateTime.tryParse(json['due'] as String? ?? ''),
  );

  final int step;
  final DateTime? due;

  Map<String, dynamic> toJson() => {
    'step': step,
    if (due != null) 'due': due!.toIso8601String(),
  };
}

/// Two notes to hear, the second to be found on the keyboard.
class EarQuestion {
  const EarQuestion({required this.first, required this.second});

  final int first;
  final int second;

  /// White keys from the first note to the second: 1 is the next key up, -2
  /// two keys down.
  int get keys =>
      EarTraining.whiteIndex(second) - EarTraining.whiteIndex(first);

  /// "a third up".
  String get name =>
      '${EarTraining.distanceNames[keys.abs()]} ${keys > 0 ? 'up' : 'down'}';
}

/// Chooses which distances between two notes to ask for, and remembers how it
/// went, so the ones that are hard come back soon and the easy ones rest.
class EarTraining {
  EarTraining({Map<int, EarMemory> memory = const {}, math.Random? random})
    : memory = {...memory},
      _random = random ?? math.Random();

  /// Distances in the order they are met. Small ones first: they are what
  /// beginners' tunes are made of.
  static const ladder = [1, -1, 2, -2, 4, -4, 3, -3, 7, -7];
  static const distanceNames = {
    1: 'a step',
    2: 'a third',
    3: 'a fourth',
    4: 'a fifth',
    7: 'an octave',
  };

  /// How many distances a beginner starts with, and how well the ones in play
  /// have to be known before two more join.
  static const opening = 4;
  static const knownAt = 2;
  static const questionsInARound = 6;

  /// Days to wait after each time in a row a distance is found first time.
  static const waits = [0, 1, 3, 7, 14, 30];

  final Map<int, EarMemory> memory;
  final math.Random _random;

  /// The distances being practised now.
  List<int> get inPlay {
    var count = opening;
    while (count < ladder.length &&
        ladder.take(count).every((k) => (memory[k]?.step ?? 0) >= knownAt)) {
      count += 2;
    }
    return ladder.take(count).toList();
  }

  bool _isDue(int keys, DateTime now) {
    final due = memory[keys]?.due;
    return due == null || !now.isBefore(due);
  }

  /// A round of questions: due distances first, the least known ahead, then
  /// the rest. No distance is asked twice running.
  List<EarQuestion> round(DateTime now) {
    final pool = inPlay..shuffle(_random);
    int rank(int k) => (_isDue(k, now) ? 0 : 100) + (memory[k]?.step ?? 0);
    pool.sort((a, b) => rank(a).compareTo(rank(b)));
    return [
      for (var i = 0; i < questionsInARound; i++) _ask(pool[i % pool.length]),
    ];
  }

  static const _white = [0, 2, 4, 5, 7, 9, 11];

  /// The [n]th white key from middle C.
  static int whiteKey(int n) => 60 + 12 * (n ~/ 7) + _white[n % 7];

  /// White keys from middle C to [midi].
  static int whiteIndex(int midi) =>
      (midi - 60) ~/ 12 * 7 + _white.indexOf((midi - 60) % 12);

  /// Places a distance somewhere between middle C and the C above, so both
  /// notes are ones a beginner has met.
  EarQuestion _ask(int keys) {
    final low = _random.nextInt(8 - keys.abs());
    final high = low + keys.abs();
    return EarQuestion(
      first: whiteKey(keys > 0 ? low : high),
      second: whiteKey(keys > 0 ? high : low),
    );
  }

  /// Records an answer. [firstTime] is whether the note was found without a
  /// wrong key.
  void answer(EarQuestion q, {required bool firstTime, required DateTime now}) {
    if (!firstTime) {
      memory[q.keys] = EarMemory(due: now);
      return;
    }
    // Getting it right again before it is due proves little.
    if (!_isDue(q.keys, now)) return;
    final step = (memory[q.keys]?.step ?? 0) + 1;
    memory[q.keys] = EarMemory(
      step: step,
      due: DateTime(
        now.year,
        now.month,
        now.day + waits[step.clamp(0, waits.length - 1)],
      ),
    );
  }
}
