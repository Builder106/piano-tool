# Piano Tool app design

Status: method-book direction chosen 2026-11-08. It replaces the retired
desk and pencil interface and the "Strung" open-grand concept, whose
Blender renders made the app look antiquated.

## Brief

- **Subject:** a piano tutor that listens (microphone or MIDI), shows the
  score, and marks every note.
- **Audience:** everyday beginners. No jargon in the interface.
- **Job:** make practice feel alive and make it obvious what to play next.
- **Platforms:** iOS, Android, web, macOS, Windows, Linux, from one Flutter
  codebase.
- **Constraint:** the app makes no sound while the microphone is listening,
  because the detector would hear it. Feedback during play is visual. The
  exceptions are the times the microphone is off: on-screen keys, Hear it,
  and Ear practice.

## Concept

The app is a lesson book and a teacher's pencil. A pupil's copy gets circled
and ticked, and that is already what the brand mark is: middle C, circled.

- **Field and pages.** A flat blue field, white pages on it, ink engraving
  in Bravura. No gradients, glass, glow, shadows or photographic renders.
- **Two pencils.** Blue says what to play and what was right: the loop round
  the next note and the next key, ticks under notes played well. Red says
  what to fix and the grade: a loop round a missed note, a loop round the
  score. Colour never carries a meaning alone; every state also has a shape
  (loop, tick, ring, line).
- **Plain words.** Titles are set large, heavy and left-aligned in
  Atkinson Hyperlegible Next. Sentences say what happened and what to do
  next. No stat cards, no eyebrow labels, no percentages shown as a dial.

## Structure

| Screen | What it is |
|---|---|
| Home | the book's contents on the field, in parts (First steps, First pieces, Your own pieces), one row per piece, the chosen piece circled in white pencil; the opened page beside it with the piece's aim, its first bars engraved, a drawing for the lesson, a line on what to do next and the button that does it |
| Find the notes | before a new piece (with on-screen keys it listens at once and the circled keys are tapped): the first few notes it asks for are circled on the keyboard and named as large letters, each ticked in blue as it is played, in any order; a digital piano's key strike counts at once and the microphone needs the same note twice; Start listening asks for the microphone only when pressed, and Skip goes straight to practice |
| Practice | a page with the music scrolling right to left through a blue pencil strike line, and a keyboard below with the key to play next circled; one line of words above the music says what to do or what was just heard; Back, Hear it, Set up, Speed and Start sit on the field above, and only Speed or Whole piece, and Pause, stay while it plays |
| Set up | four questions in place of the music while it is stopped: which bars (tap them on the staff), should it wait for you, how fast, and any help (count-in, click, finger numbers) |
| Results | the page handed back marked: the whole piece with a tick under each note played well and a red loop round each miss, the grade circled in red, one sentence about what to repeat, and Practise bar N |
| Ear practice | two notes play; the first is named and circled, and the second is found on the keys. It starts with a few near notes and adds more as they are learned. No streaks and no score to keep up |
| All pieces | one white page listing every piece with where it stands; a piece you added has Remove (asked in place, no dialog); Add your own piece sits at the foot |
| Settings | four questions, each a few words with the chosen one circled in blue pencil: how you play (microphone, digital piano, both, or on-screen keys), how fast a piece starts, how exact marking is, and whether to check the input again |
| Add a piece | show it by recording, an audio file or a YouTube link; the service writes the notes down, the learner sees them engraved, hears them, puts wrong notes right (pitch, length, place, hand, or take it out), names the piece and keeps it or throws it away. Native builds only: the web build has no import service, so the door is not shown |

The input check (play middle C) is a line of words on the practice page. It
is skipped with on-screen keys, since a tap is certain. If the microphone is
refused, Practice and Find the notes offer Use screen keys on the spot.

### On-screen keys

For someone with no piano, as Simply Piano's touch course is. The keyboard
at the foot of Practice and Find the notes can be tapped. A press plays the
note and is reported as a key strike, exactly like a digital piano's, so the
engine needs no special case. On a computer the letter keys play too, with
A S D F G H J K as the white keys from middle C up. It is one of the four choices in Settings,
and `PaperKeyboard` stays a drawing when no press handler is given.

## Not built yet

- Holding a tapped key: a note rings for under a second and stops on its
  own, and letting go does nothing.

## Lesson drawings

Each built-in lesson has one ink drawing with a single blue pencil mark that
shows its idea: a ladder for a scale, a piano with middle C circled. They are
drawn as vectors by `design/lessons/draw.py` and exported to `assets/lessons/`.

## Type

Atkinson Hyperlegible Next for everything, including the wordmark. Bravura
for music. See `brand/README.md`.

## Studies

`design/screens/pencil.html` is the chosen look as a playable study (keys
`a s d f g h j k l`; add `#home`, `#lesson`, `#practice` or `#results` to
the address). `colour.html`, `index.html` and their `shots/` are earlier,
rejected directions kept for reference: glass and glow was called AI slop,
a colour for every note was called childish, and the realistic piano was
called antiquated.
