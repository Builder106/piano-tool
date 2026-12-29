import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../brand/scale.dart';
import '../brand/buttons.dart';
import '../brand/palette.dart';
import '../brand/pencil_loop.dart';
import '../brand/pressable.dart';
import '../data/level_repository.dart';
import '../data/progress_repository.dart';
import '../engine/book_contents.dart';
import '../engine/review_schedule.dart';
import '../models/engine_models.dart';
import '../models/level_models.dart';
import '../practice/paper_staff.dart';
import '../practice/stage_controller.dart'
    show PracticePlan, activeDrillReturnProvider;
import 'next_step.dart';

/// Where a piece stands for this learner.
enum PieceState { learned, next, ready, locked }

/// A piece in the book's contents: its state and the line under its name.
class Piece {
  const Piece({
    required this.stage,
    required this.state,
    this.progress,
    this.opensAfter,
    this.due = false,
  });

  final StageModel stage;
  final PieceState state;
  final StageProgress? progress;
  final String? opensAfter;

  /// Learned, and worth playing again now so it is not forgotten.
  final bool due;

  String get status => switch (state) {
    PieceState.learned when due => 'Time to play it again',
    PieceState.learned =>
      'Learned. Best ${((progress?.bestAccuracy ?? 0) * 100).round()}%',
    PieceState.next => 'Up next',
    PieceState.ready => 'Ready to play',
    PieceState.locked => 'After $opensAfter',
  };
}

/// The pieces in learning order. The first open piece the learner has not
/// cleared is up next; a piece whose prerequisites are not cleared is locked.
List<Piece> placePieces(
  List<StageModel> stages,
  Map<String, StageProgress> progress, {
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final ordered = [...stages]..sort((a, b) => a.order.compareTo(b.order));
  final titles = {for (final s in ordered) s.id: s.title};
  var nextTaken = false;
  final pieces = <Piece>[];
  for (final stage in ordered) {
    final p = progress[stage.id];
    final unmet = stage.prerequisites
        .where((id) => progress[id]?.completed != true)
        .toList();
    final PieceState state;
    if (p?.completed == true) {
      state = PieceState.learned;
    } else if (unmet.isNotEmpty) {
      state = PieceState.locked;
    } else if (!nextTaken) {
      state = PieceState.next;
      nextTaken = true;
    } else {
      state = PieceState.ready;
    }
    pieces.add(
      Piece(
        stage: stage,
        state: state,
        progress: p,
        opensAfter: unmet.isEmpty ? null : titles[unmet.first],
        due: p != null && ReviewSchedule.isDue(p, today),
      ),
    );
  }
  return pieces;
}

/// The home screen is the method book's contents on the blue field, and the
/// chosen piece open on the white page beside it.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    super.key,
    this.onOpenPiece,
    this.onAddPiece,
    this.onListen,
    this.onOpenPieces,
    this.onOpenSettings,
  });

  /// Opens a piece laid out as the plan says.
  final void Function(Piece piece, PracticePlan plan)? onOpenPiece;

  /// Opens Listen and find.
  final VoidCallback? onListen;

  /// Adds a piece and returns its stage id when one was kept.
  final Future<String?> Function()? onAddPiece;
  final VoidCallback? onOpenPieces;
  final VoidCallback? onOpenSettings;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _chosen;

  @override
  Widget build(BuildContext context) {
    final repository = ref.watch(levelRepositoryProvider);
    final progress = ref.watch(stageProgressProvider);
    final body = switch ((repository, progress)) {
      (AsyncData(value: final r), AsyncData(value: final p)) => _book(
        context,
        placePieces(r.getAllStages(), p),
      ),
      _ => const SizedBox.expand(),
    };
    return ColoredBox(
      color: Palette.field,
      child: SafeArea(child: body),
    );
  }

  /// The page the book falls open at: the piece up next, or the last one
  /// learned when there is nothing left to learn.
  static Piece? _bookmark(List<Piece> pieces) =>
      pieces.where((p) => p.state == PieceState.next).firstOrNull ??
      pieces.where((p) => p.state != PieceState.locked).lastOrNull ??
      pieces.firstOrNull;

  /// Opens the warm-up a piece asks for, remembering the way back.
  void _warmUp(Piece piece, Piece drill) {
    ref
        .read(activeDrillReturnProvider.notifier)
        .startDrill(pieceStageId: piece.stage.id, drillStageId: drill.stage.id);
    widget.onOpenPiece!(drill, const PracticePlan());
  }

  Widget _book(BuildContext context, List<Piece> pieces) {
    final u = unitOf(context);
    final chosen =
        pieces.where((p) => p.stage.id == _chosen).firstOrNull ??
        _bookmark(pieces);
    void choose(String id) => setState(() => _chosen = id);
    final list = _Contents(
      pieces: pieces,
      chosen: chosen,
      u: u,
      onChoose: (p) => choose(p.stage.id),
      onAdd: widget.onAddPiece == null
          ? null
          : () async {
              final id = await widget.onAddPiece!();
              if (id != null && mounted) choose(id);
            },
    );
    final Widget page;
    if (chosen == null) {
      page = const SizedBox.shrink();
    } else {
      final step = NextStep.of(
        ref.watch(continueSuggestionProvider(chosen.stage.id)).value,
        chosen.progress,
        DateTime.now(),
        stages: [for (final p in pieces) p.stage],
      );
      final open = widget.onOpenPiece;
      final drill = chosen.state == PieceState.learned
          ? null
          : [
              for (final link in chosen.stage.drillLinks)
                ...pieces.where(
                  (p) =>
                      p.stage.id == link.drillStageId &&
                      p.state != PieceState.locked,
                ),
            ].firstOrNull;
      page = _Page(
        piece: chosen,
        step: step,
        u: u,
        onStart: open == null ? null : () => open(chosen, step.plan),
        link: switch (step) {
          NextStep(openInstead: final next?) => (
            label: 'Turn to ${next.title}',
            onPressed: () => choose(next.stageId),
          ),
          NextStep(other: final other?) when open != null => (
            label: other,
            onPressed: () => open(chosen, const PracticePlan()),
          ),
          _ when drill != null && open != null => (
            label: 'Warm up with ${drill.stage.title}',
            onPressed: () => _warmUp(chosen, drill),
          ),
          _ => null,
        },
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 720;
        return Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(36 * u, 18 * u, 24 * u, 0),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const _Brand(),
                    Wrap(
                      children: [
                        if (widget.onListen != null)
                          FieldAction(
                            label: 'Ear practice',
                            onPressed: widget.onListen,
                          ),
                        if (widget.onOpenPieces != null)
                          FieldAction(
                            label: 'All pieces',
                            onPressed: widget.onOpenPieces,
                          ),
                        if (widget.onOpenSettings != null)
                          FieldAction(
                            label: 'Settings',
                            onPressed: widget.onOpenSettings,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 11, child: list),
                        Expanded(flex: 9, child: page),
                      ],
                    )
                  : Column(
                      children: [
                        Expanded(flex: 5, child: list),
                        Expanded(flex: 6, child: page),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final u = unitOf(context);
    return Text(
      'Piano Tool',
      style: TextStyle(
        fontFamily: Fonts.ui,
        fontSize: 24 * u,
        color: Colors.white,
        fontVariations: const [FontVariation('wght', 800)],
      ),
    );
  }
}

class _Contents extends StatefulWidget {
  const _Contents({
    required this.pieces,
    required this.chosen,
    required this.u,
    required this.onChoose,
    required this.onAdd,
  });

  final List<Piece> pieces;
  final Piece? chosen;
  final double u;
  final void Function(Piece) onChoose;
  final VoidCallback? onAdd;

  @override
  State<_Contents> createState() => _ContentsState();
}

class _ContentsState extends State<_Contents> {
  final _chosenRow = GlobalKey();

  @override
  void initState() {
    super.initState();
    // The book opens with its bookmark in sight, however far down it is.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chosenRow.currentContext case final row?) {
        Scrollable.ensureVisible(row, alignment: 0.5);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final _Contents(:pieces, :chosen, :u, :onChoose, :onAdd) = widget;
    final numbers = {
      for (final (i, p) in pieces.indexed) p.stage.id: (i + 1, p),
    };
    final books = BookContentsEvaluator.defaultBooksFor([
      for (final p in pieces) p.stage,
    ]);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(36 * u, 20 * u, 24 * u, 24 * u),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, book) in books.indexed) ...[
            _Part(book.title, u: u, first: i == 0),
            for (final id in book.stageIds)
              if (numbers[id] case (final number, final piece)?)
                _Row(
                  key: piece == chosen ? _chosenRow : null,
                  number: '$number',
                  title: piece.stage.title,
                  note: piece.due ? piece.status : null,
                  edge: switch (piece.state) {
                    PieceState.locked => piece.status,
                    PieceState.learned when !piece.due => 'Learned',
                    _ => null,
                  },
                  circled: piece == chosen,
                  dim: piece.state == PieceState.locked,
                  small: piece.state == PieceState.locked,
                  u: u,
                  onTap: piece.state == PieceState.locked
                      ? null
                      : () => onChoose(piece),
                ),
          ],
          if (onAdd != null)
            _Row(
              number: '+',
              title: 'Add your own piece',
              small: true,
              u: u,
              onTap: onAdd,
            ),
        ],
      ),
    );
  }
}

/// The name of a part of the book, over a ruled line.
class _Part extends StatelessWidget {
  const _Part(this.title, {required this.u, required this.first});

  final String title;
  final double u;
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: (first ? 0 : 30) * u, bottom: 8 * u),
      padding: EdgeInsets.only(bottom: 8 * u),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white, width: 2)),
      ),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: TextStyle(
            fontFamily: Fonts.ui,
            fontSize: 21 * u,
            color: Colors.white,
            fontVariations: const [FontVariation('wght', 700)],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.number,
    required this.title,
    required this.u,
    this.note,
    this.edge,
    this.circled = false,
    this.dim = false,
    this.small = false,
    this.onTap,
  });

  final String number;
  final String title;
  final String? note;

  /// Where the piece stands, over at the edge like a page number.
  final String? edge;
  final bool circled;
  final bool dim;
  final bool small;
  final double u;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // White at 0.8 on the field keeps small type readable; anything fainter
    // does not.
    final color = dim ? Colors.white.withValues(alpha: 0.8) : Colors.white;
    TextStyle type(double size, double weight) => TextStyle(
      fontFamily: Fonts.ui,
      fontSize: size * u,
      height: 1.1,
      color: color,
      fontVariations: [FontVariation('wght', weight)],
    );
    return Pressable(
      label: [title, ?edge, ?note].join('. '),
      selected: circled,
      ring: Colors.white,
      onPressed: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: (small ? 9 : 15) * u),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            SizedBox(
              width: 52 * u,
              child: Text(number, style: type(small ? 20 : 24, 700)),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: CustomPaint(
                  foregroundPainter: circled ? const _WhiteLoop() : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: type(
                          small ? 28 : 44,
                          dim ? 600 : 800,
                        ).copyWith(letterSpacing: (small ? -0.3 : -1) * u),
                      ),
                      if (note != null) ...[
                        SizedBox(height: 2 * u),
                        Text(note!, style: type(17, 600)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (edge != null) ...[
              SizedBox(width: 12 * u),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 190 * u),
                child: Text(
                  edge!,
                  textAlign: TextAlign.end,
                  style: type(17, 600),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The chosen piece, circled in white pencil on the blue field.
class _WhiteLoop extends CustomPainter {
  const _WhiteLoop();

  @override
  void paint(Canvas canvas, Size size) {
    PencilLoopPainter(
      target: Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.width + 36,
        height: size.height + 24,
      ),
      color: Colors.white,
      width: 3.6,
    ).paint(canvas, size);
  }

  @override
  bool shouldRepaint(_WhiteLoop old) => false;
}

class _Page extends StatelessWidget {
  const _Page({
    required this.piece,
    required this.step,
    required this.u,
    required this.onStart,
    this.link,
  });

  final Piece piece;

  /// What the teacher says to do with it.
  final NextStep step;

  /// Another way on, when there is one.
  final ({String label, VoidCallback onPressed})? link;
  final double u;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final stage = piece.stage;
    // On a short screen, such as a phone on its side, the engraved preview
    // is dropped so Start is in view without scrolling. It is the screen's
    // height that counts: an upright phone has a short page but plenty of room.
    final short = MediaQuery.sizeOf(context).height < 480;
    return LayoutBuilder(
      builder: (context, box) {
        return Container(
          margin: EdgeInsets.only(top: 8 * u),
          padding: EdgeInsets.fromLTRB(
            48 * u,
            (short ? 24 : 40) * u,
            40 * u,
            (short ? 16 : 32) * u,
          ),
          decoration: const BoxDecoration(
            color: Palette.page,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(28)),
          ),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stage.title,
                      style: TextStyle(
                        fontFamily: Fonts.ui,
                        fontSize: 54 * u,
                        height: 1,
                        letterSpacing: -1.5 * u,
                        color: Palette.ink,
                        fontVariations: const [FontVariation('wght', 800)],
                      ),
                    ),
                    SizedBox(height: 12 * u),
                    Text(
                      stage.objective ?? stage.description,
                      style: TextStyle(
                        fontFamily: Fonts.ui,
                        fontSize: 21 * u,
                        height: 1.35,
                        color: Palette.graphite,
                      ),
                    ),
                    SizedBox(height: 8 * u),
                    Text(
                      step.note ?? piece.status,
                      style: TextStyle(
                        fontFamily: Fonts.ui,
                        fontSize: 19 * u,
                        height: 1.35,
                        color:
                            step.note != null || piece.state == PieceState.next
                            ? Palette.pencilBlue
                            : Palette.graphite,
                        fontVariations: const [FontVariation('wght', 700)],
                      ),
                    ),
                    if (!short) ...[
                      SizedBox(height: 16 * u),
                      SizedBox(
                        height: (box.maxHeight * 0.22).clamp(110, 210 * u),
                        // Only the opening shows; the rest runs off the page.
                        child: ClipRect(
                          child: StaticStaff(
                            level: stage.level,
                            notes: notesOf(stage.level),
                            noteStates: [
                              for (
                                var i = 0;
                                i < notesOf(stage.level).length;
                                i++
                              )
                                i == 0 ? NoteState.active : NoteState.upcoming,
                            ],
                          ),
                        ),
                      ),
                    ],
                    SizedBox(height: (short ? 16 : 20) * u),
                    Wrap(
                      spacing: 22 * u,
                      runSpacing: 6 * u,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StartButton(label: step.label, onPressed: onStart),
                        if (link case final way?)
                          PageLink(label: way.label, onPressed: way.onPressed),
                      ],
                    ),
                  ],
                ),
              ),
              if (_drawings[stage.id] case final name? when !short)
                SliverFillRemaining(child: _Drawing(name, u: u)),
            ],
          ),
        );
      },
    );
  }
}

/// A drawing for each lesson, about what it teaches: a ladder of eight rungs
/// for the scale, one long stride to two quick paws for mixed rhythms.
const _drawings = {
  'stage_beginner_middle_c': 'middle_c',
  'stage_beginner_cde': 'steps',
  'stage_beginner_rest': 'rest',
  'stage_beginner_half_note': 'hold',
  'stage_beginner_two_bar_phrase': 'phrase',
  'stage_1': 'scale',
  'stage_2': 'joy',
  'stage_3': 'mixed',
};

/// The lesson's drawing in what is left of the page, when enough is.
class _Drawing extends StatelessWidget {
  const _Drawing(this.name, {required this.u});

  final String name;
  final double u;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => box.maxHeight < 130 * u
          ? const SizedBox.shrink()
          : Padding(
              padding: EdgeInsets.only(top: 16 * u),
              child: Align(
                alignment: Alignment.bottomRight,
                child: Image.asset(
                  'assets/lessons/$name.png',
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
              ),
            ),
    );
  }
}
