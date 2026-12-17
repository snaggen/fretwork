#import "helpers.typ": ok, eq, report
#import "/src/rational.typ" as r
#import "/src/model.typ" as m
#import "/src/theme.typ": theme
#import "/src/layout/beams.typ": beat-unit, dots-of, flags-of, group-beams, sub-beams, tuplet-runs
#import "/src/layout/metre.typ": beam-boundaries, beat-structure
#import "/src/layout/spacing.typ": event-natural, measure-natural
#import "/src/layout/system.typ": justify-factor, layout-part, pack
#import "/src/parse/dsl.typ": parse, parse-measures
#import "/src/render/tabstaff.typ"
#import "/src/render/chordnames.typ"
#import "/src/render/dynamics.typ"
#import "/src/render/rhythm.typ"

#let thm = theme(staff-space: 3mm)
#let events(src) = parse-measures(src).first().events

// --- note values ----------------------------------------------------------

#eq(flags-of(m.event(duration: m.durations.q)), 0, "a quarter has no flags")
#eq(flags-of(m.event(duration: m.durations.e)), 1, "an eighth has one")
#eq(flags-of(m.event(duration: m.durations.s)), 2, "a sixteenth has two")
#eq(flags-of(m.event(duration: m.durations.h)), -1, "a half is below the flag threshold")
#eq(flags-of(m.event(duration: m.durations.w)), -2, "and a whole further below")
#eq(flags-of(m.event(duration: r.rat(3, den: 8))), 0, "a dotted quarter flags like a quarter")
#eq(dots-of(m.event(duration: r.rat(3, den: 8))), 1, "…and reports its dot")
#eq(flags-of(m.event()), none, "an unknown duration has no flag count")

// --- beat units -----------------------------------------------------------

#eq(beat-unit((4, 4)), r.rat(1, den: 4), "4/4 beats in quarters")
#eq(beat-unit((3, 4)), r.rat(1, den: 4), "3/4 too")
#eq(beat-unit((6, 8)), r.rat(3, den: 8), "6/8 is compound: three eighths to a beat")
#eq(beat-unit((12, 8)), r.rat(3, den: 8), "12/8 likewise")
#eq(beat-unit((3, 8)), r.rat(1, den: 8), "3/8 is simple, not compound")
#eq(beat-unit(none), none, "no time signature, no beat")

// --- beat structure and beam boundaries -----------------------------------

#eq(beat-structure((4, 4)).len(), 4, "4/4 has four beats")
#eq(
  beat-structure((6, 8)),
  (r.rat(3, den: 8), r.rat(3, den: 8)),
  "6/8 has two beats, each a dotted quarter",
)
#eq(r.sum(beat-structure((7, 8))), r.rat(7, den: 8), "an irregular metre still fills its bar")
#eq(beat-structure((7, 8)).map(r.to-float), (0.25, 0.25, 0.375), "7/8 counts 2+2+3")
#eq(beat-structure(none), (), "no time signature, no beats")

#eq(
  beam-boundaries((4, 4), m.durations.e),
  (r.rat(1, den: 2), r.rat(1)),
  "eighths in 4/4 may only end at the half-bar",
)
#eq(
  beam-boundaries((4, 4), m.durations.s),
  (r.rat(1, den: 4), r.rat(1, den: 2), r.rat(3, den: 4), r.rat(1)),
  "sixteenths have no exception, so they end on every beat",
)
#ok(
  beam-boundaries((4, 4), m.durations.e).any(b => b == r.rat(1, den: 2)),
  "the middle of a 4/4 bar is always a boundary",
)
#ok(
  beam-boundaries((2, 2), m.durations.e).any(b => b == r.rat(1, den: 2)),
  "…and of a 2/2 bar",
)
#eq(beam-boundaries(none, m.durations.e), (), "no time signature, no boundaries")

// --- beam grouping --------------------------------------------------------
// Beams show how the bar is counted, so a group ends where the metre allows —
// which is the half-bar for eighths in 4/4, and the beat for shorter values.

#eq(
  group-beams(events("e 0/6 0/6 0/6 0/6 0/6 0/6 0/6 0/6"), (4, 4)),
  ((0, 1, 2, 3), (4, 5, 6, 7)),
  "eighths in 4/4 beam in half-bars",
)
#eq(
  group-beams(events("s 0/6 0/6 0/6 0/6 0/6 0/6 0/6 0/6"), (4, 4)),
  ((0, 1, 2, 3), (4, 5, 6, 7)),
  "sixteenths keep to the beat, so eight of them are still two groups",
)
#eq(
  group-beams(events("e 0/6 0/6 0/6 0/6"), (2, 4)),
  ((0, 1, 2, 3),),
  "a short bar of eighths beams whole in 2/4",
)
#eq(
  group-beams(events("e 0/6 0/6 0/6 0/6 0/6 0/6"), (3, 4)),
  ((0, 1, 2, 3, 4, 5),),
  "…and in 3/4",
)
#eq(
  group-beams(events("e 0/6 0/6 0/6 0/6 0/6"), (5, 8)),
  ((0, 1, 2), (3, 4)),
  "5/8 counts 3+2 and beams the same way",
)
// One short value pulls the whole run back to the beat: the shortest note in a
// run is what chooses its rule.
#eq(
  group-beams(events("e 0/6 0/6 0/6 s 0/6 0/6"), (4, 4)),
  ((0, 1), (2, 3, 4)),
  "a sixteenth among eighths groups the run by the beat",
)
// A figure that steps over a boundary rather than landing on it stays whole,
// which is what says the syncopation is deliberate.
#eq(
  group-beams(events("s 0/6 0/6 0/6 e 0/6 s 0/6 0/6 0/6"), (4, 4)),
  ((0, 1, 2, 3, 4, 5, 6),),
  "an eighth straddling a beat carries the beam across it",
)
#eq(
  group-beams(events("s 0/6 0/6 0/6 0/6"), (4, 4)),
  ((0, 1, 2, 3),),
  "four sixteenths fill one beat and beam together",
)
// Measured by what a triplet eighth sounds for — a twelfth — and not by the
// eighth it is written as, which would let two of them share the half-bar.
#eq(
  group-beams(events("{3: e 0/6 2/6 3/6} {3: e 5/6 7/6 8/6}"), (4, 4)),
  ((0, 1, 2), (3, 4, 5)),
  "each triplet of eighths fills a beat and beams on its own",
)
#eq(
  group-beams(events("q 0/6 e 0/6 0/6"), (4, 4)),
  ((1, 2),),
  "a quarter is not beamed and does not join the group after it",
)
#eq(
  group-beams(events("e 0/6 r 0/6 0/6"), (4, 4)),
  ((0,), (2, 3)),
  "a rest breaks the beam",
)
#eq(
  group-beams(events("e 0/6 0/6 0/6 0/6 0/6 0/6"), (6, 8)),
  ((0, 1, 2), (3, 4, 5)),
  "6/8 beams in threes",
)
#eq(
  group-beams(events("h 0/6 0/6"), (4, 4)),
  (),
  "half notes form no beam groups at all",
)
#eq(
  group-beams(events("0/6 0/6"), (4, 4)),
  (),
  "events with no duration are not beamed",
)

// A sixteenth pair inside a beat of eighths shares the primary beam but only
// the pair carries the second.
#let mixed = events("e 0/6 s 0/6 0/6")
#eq(group-beams(mixed, (4, 4)), ((0, 1, 2),), "the whole beat is one group")
#eq(sub-beams(mixed, (0, 1, 2), 1), ((0, 1, 2),), "the primary beam spans the group")
#eq(sub-beams(mixed, (0, 1, 2), 2), ((1, 2),), "the second beam spans only the sixteenths")

// --- tuplets --------------------------------------------------------------

#let trip = events("{3: e 0/6 2/6 3/6} q 0/6")
#eq(
  tuplet-runs(trip),
  ((tuplet: (count: 3, of: 2), indices: (0, 1, 2)),),
  "consecutive events with the same tuplet form one run",
)
#eq(tuplet-runs(events("q 0/6 0/6")), (), "no tuplet, no runs")

// Two triplets in a row carry identical records, so only the beat grid parts
// them — and it has to, or one bracket is drawn across both groups.
#let pair = events("{3: e 0/6 2/6 3/6} {3: e 5/6 7/6 8/6} h 0/6")
#eq(tuplet-runs(pair).len(), 1, "without a signature two triplets read as one run")
#eq(
  tuplet-runs(pair, time: (4, 4)).map(run => run.indices),
  ((0, 1, 2), (3, 4, 5)),
  "in 4/4 each triplet fills a beat and gets its own run",
)
// A triplet that does not begin on a beat is still one run: the rule parts runs
// at beat boundaries, it does not require one at the start.
#eq(
  tuplet-runs(events("e 0/6 {3: e 2/6 3/6 5/6}"), time: (4, 4)).map(run => run.indices),
  ((1, 2, 3),),
  "a syncopated triplet stays whole",
)

// --- optical spacing ------------------------------------------------------
// Width grows with duration, but far more slowly: a whole note is nowhere near
// eight times as wide as an eighth.

#let w(src) = event-natural(thm, events(src).first(), 4mm)
#ok(w("e 0/6") < w("q 0/6"), "an eighth is narrower than a quarter")
#ok(w("q 0/6") < w("h 0/6"), "a quarter is narrower than a half")
#ok(w("w 0/6") < 4 * w("e 0/6"), "a whole note is not eight times an eighth")
#ok(w("w 0/6") > w("h 0/6"), "but it is still the widest")

// A wide glyph sets the floor, so a bar mixing 0 and 12 keeps its columns clear.
#ok(
  event-natural(thm, events("t 0/6").first(), 12mm) >= 12mm,
  "a wide fret number is never overlapped by the next event",
)

#let natural = measure-natural(
  thm,
  parse-measures("q 0/6 0/6 0/6 0/6").first(),
  ((total: 4mm, anchor: 4mm),) * 4,
)
#eq(natural.events.len(), 4, "one width per event")
#ok(
  natural.total > natural.events.fold(0mm, (a, b) => a + b),
  "the measure total includes its padding",
)

// --- packing and justification --------------------------------------------

#eq(pack((30mm, 30mm, 30mm), 100mm, 10mm), ((0, 1, 2),), "three measures fit on one system")
#eq(pack((30mm, 30mm, 30mm), 70mm, 10mm), ((0, 1), (2,)), "the third overflows to the next")
#eq(pack((80mm,), 50mm, 10mm), ((0,),), "an oversized measure still gets a system")
#eq(pack((), 100mm, 10mm), (), "no measures, no systems")

#eq(justify-factor(50mm, 100mm), 2.0, "an interior system stretches to the margin")
#eq(justify-factor(200mm, 100mm), 0.5, "an overfull system is compressed")
#eq(justify-factor(10mm, 100mm, alone: true), 1.0, "a barely started lone system is not stretched")
#ok(
  justify-factor(90mm, 100mm, alone: true) > 1.0,
  "a nearly full lone system is justified like any other",
)
#eq(
  justify-factor(60mm, 100mm, alone: true),
  1.0,
  "a lone system below the fill threshold keeps its natural width",
)
// The system that *closes* a longer passage is spaced at the density of the one
// above it: as loose as the music has been, and no looser.
#eq(
  justify-factor(50mm, 100mm, previous: 1.2),
  1.2,
  "a closing system is stretched no further than the system above it",
)
#eq(
  justify-factor(90mm, 100mm, previous: 4.0),
  100mm / 90mm,
  "…and never past the margin",
)
#eq(
  justify-factor(50mm, 100mm, previous: 0.8),
  1.0,
  "…nor squeezed below its natural width because the system above was overfull",
)
#eq(justify-factor(200mm, 100mm, previous: 1.5), 0.5, "an overfull closing system is still squeezed")

// `last-system: "justify"` stretches the closing system to the margin like the
// rest, so every system of a passage is the same length; by default it keeps
// the density of the one above and stops short.
#context {
  let widths-of(thm, src) = {
    let part = parse(src)
    let widths = part.measures.map(m => m.events.map(ev => tabstaff.event-metrics(thm, ev)))
    layout-part(thm, part, widths, 120mm, thm.tab-mark-width).map(s => s.width)
  }
  // Two bars to a system, and the second pair a little narrower than the first
  // once it is set at the first one's density.
  let src = "q 7/3 7/3 7/3 7/3 | " * 4
  let matched = widths-of(thm, src)
  let justified = widths-of(theme(staff-space: 3mm, last-system: "justify"), src)
  ok(matched.len() > 1, "the passage takes more than one system")
  ok(matched.last() < matched.first() - 1mm, "by default the closing system stops short")
  ok(
    calc.abs((justified.last() - justified.first()).to-absolute()) < 0.01mm,
    "justified, it is as long as the system above",
  )
  eq(justified.slice(0, -1), matched.slice(0, -1), "the systems above it are not affected")
}

// --- reserved room above the staff ----------------------------------------
// Bends and slurs are anchored to their own string, so how far they reach above
// the top line depends on which string that is. The staff lane reserves exactly
// that much, which is what keeps a bend clear of the rhythm lane above it.

#context {
  let system(src) = {
    let part = parse(src)
    let widths = part.measures.map(m => m.events.map(ev => tabstaff.event-metrics(thm, ev)))
    layout-part(thm, part, widths, 120mm, thm.tab-mark-width).first()
  }
  let over(src) = tabstaff.overflow-above(thm, system(src))
  let under(src) = tabstaff.overflow-below(thm, 6, system(src))

  eq(over("q 0/6 0/6 0/6 0/6"), 0pt, "plain notes need no room above the staff")
  ok(over("q 7/1b 0/6 0/6 0/6") > 0pt, "a bend on the top string does")
  ok(
    over("q 7/6b 0/6 0/6 0/6") < over("q 7/1b 0/6 0/6 0/6"),
    "the same bend on the bottom string needs less, since the staff itself gives room",
  )
  ok(over("q 5/1h7 0/6 0/6 0/6") > 0pt, "a slur on the top string needs room too")
  ok(
    over("q 5/1h7 0/6 0/6 0/6") < over("q 7/1b 0/6 0/6 0/6"),
    "but less than a bend, which climbs further and carries a label",
  )
  eq(over("q 5/6h7 0/6 0/6 0/6"), 0pt, "a slur low on the staff needs none at all")

  // A slur leaving a number's side is held far lower than one springing over its
  // top, so that it stays inside its own string's space.
  let span = 4 * thm.staff-space
  ok(
    tabstaff.slur-apex(thm, span, side: true) < tabstaff.slur-apex(thm, span),
    "a side-attached slur peaks lower than a top-attached one",
  )
  ok(
    tabstaff.slur-apex(thm, span, side: true) < thm.staff-space,
    "…and below the line one space up, which is what it has to clear",
  )
  // A fret number is centred on its line, so half of one on the top string
  // stands above the staff and the lane above has to clear it. Lower down the
  // number is inside the staff and asks for nothing.
  ok(over("q 5/1 0/6 0/6 0/6") > 0pt, "a number on the top string stands above the staff")
  eq(over("q 5/2 0/6 0/6 0/6"), 0pt, "…and one a string down does not")

  // A tie is drawn under its line, so it reserves nothing above — and below only
  // when it is on the lowest string, where it leaves the staff.
  eq(
    over("q 5/1~ 5/1 0/6 0/6"),
    over("q 5/1 5/1 0/6 0/6"),
    "a tie asks for no room above the staff",
  )
  eq(
    under("q 5/1~ 5/1 0/6 0/6"),
    under("q 5/1 5/1 0/6 0/6"),
    "…nor below, while it hangs inside the staff",
  )
  ok(
    under("q 5/6~ 5/6 0/6 0/6") > under("q 5/1~ 5/1 0/6 0/6"),
    "…but a tie on the lowest string hangs past it, and that has to be reserved",
  )
  ok(
    tabstaff.tie-depth(thm, span, side: true) < tabstaff.tie-depth(thm, span),
    "a chord's tie, leaving the numbers' flanks, dips less than a lone note's",
  )
  ok(
    tabstaff.tie-depth(thm, span) < thm.staff-space,
    "…and neither reaches the line below, which is what they must clear",
  )

  // Chord names keep one row wherever they fit side by side. Passing chords an
  // eighth apart do not, and then the later one is stacked a row further out
  // rather than printed over its neighbour.
  let chord-row = chordnames.height(thm)
  eq(chordnames.lane-for(thm, system("q 0/6 0/6 0/6 0/6"), 120mm).height, 0pt,
     "no chord, no chord lane")
  eq(chordnames.lane-for(thm, system("q @Am 0/6 0/6 @E 0/6 0/6"), 120mm).height, chord-row,
     "chords with room between them share one row")
  ok(chordnames.lane-for(thm, system("t @Adim7 0/6 @Cdim7 0/6 @Ebdim7 0/6 q 0/6 0/6 0/6"), 120mm).height > chord-row,
     "…and names too close to fit side by side are stacked")

  // The dynamics lane costs nothing at all until something is written in it,
  // which is what lets it be added below every staff unconditionally.
  eq(dynamics.lane-for(thm, system("q 0/6 0/6 0/6 0/6"), 120mm).height, 0pt,
     "no dynamic, no lane")
  ok(dynamics.lane-for(thm, system("!mf q 0/6 0/6 0/6 0/6"), 120mm).height > 0pt,
     "…and a dynamic opens one")
  ok(dynamics.lane-for(thm, system("{cresc: q 0/6 0/6 0/6 0/6}"), 120mm).height > 0pt,
     "…as does a gradual change on its own")

  // Rests are drawn inside the staff, so a bar of nothing but them needs no
  // rhythm lane at all — and a bar that mixes them with notes still does.
  eq(rhythm.lane-for(thm, system("q r r r r"), 120mm).height, 0pt,
     "a bar of rests asks for no rhythm lane")
  ok(rhythm.lane-for(thm, system("q r 0/6 r 0/6"), 120mm).height > 0pt,
     "…but one note in it brings the lane back for that note's stem")

  // A whole note is written as nothing at all in this notation, so a bar of
  // them must collapse the lane too. Confirmed in the reference music, where
  // eight bars of one tied whole note each carry no ink in the rhythm row.
  eq(rhythm.lane-for(thm, system("w 0/6 | w 0/6"), 120mm).height, 0pt,
     "a bar of whole notes asks for no rhythm lane either")
  ok(rhythm.lane-for(thm, system("h 0/6 0/6"), 120mm).height > 0pt,
     "…while a half note, which is a stem cut in two, still needs one")
  // A tuplet brackets below the beam, which is room the plain lane does not
  // have.
  ok(
    rhythm.lane-for(thm, system("{3: e 0/6 2/6 3/6} q 0/6 0/6"), 120mm).height
      > rhythm.lane-for(thm, system("e 0/6 2/6 q 0/6 0/6 0/6"), 120mm).height,
    "a tuplet claims room below the beam for its bracket",
  )
  // An augmentation mark claims none: it sits in the slot above the beam stack,
  // which is inside the stem's own length however many beams the note carries.
  eq(
    rhythm.lane-for(thm, system("q. 0/6 e 2/6 q 0/6 0/6"), 120mm).height,
    rhythm.lane-for(thm, system("q 0/6 0/6 0/6 0/6"), 120mm).height,
    "an augmentation mark costs the lane nothing",
  )
  eq(
    rhythm.lane-for(thm, system("s. 0/6 t 2/6 e 3/6 q 0/6 0/6 0/6"), 120mm).height,
    rhythm.lane-for(thm, system("q 0/6 0/6 0/6 0/6"), 120mm).height,
    "…not even on a sixteenth, whose mark clears two beams",
  )

  // A rest is drawn on the staff, so it has to claim the room its glyph needs.
  // Optical spacing alone buys a thirty-second almost none, and the glyph is
  // wider than a fret number — left unclaimed, fast rests overlap each other.
  // Fed the same width the renderer measures, as the layout engine does.
  let natural-of(src) = {
    let ev = events(src).first()
    event-natural(thm, ev, tabstaff.event-metrics(thm, ev).total)
  }
  ok(
    natural-of("t r") >= tabstaff.rest-glyph(thm, events("t r").first()).width,
    "a rest is never narrower than the glyph it prints",
  )
  ok(
    natural-of("t r") > natural-of("t 0/6"),
    "…and a thirty-second rest is wider than a thirty-second note, its glyph being wider",
  )
  eq(
    tabstaff.rest-glyph(thm, events("q 0/6").first()),
    none,
    "a note prints no rest glyph",
  )
  eq(
    tabstaff.rest-glyph(thm, m.event(rest: true)),
    none,
    "…nor does a rest whose length is unknown",
  )

  // A ghost note prints in parentheses, so it is wider than the bare number and
  // the gap in the string line has to follow.
  ok(
    tabstaff.event-metrics(thm, events("q 5/3g").first()).anchor
      > tabstaff.event-metrics(thm, events("q 5/3").first()).anchor,
    "a ghost note claims the width of its parentheses",
  )

  // An ornate repeat sign's serifs reach past the staff at both ends. Above, the
  // room is reserved by the lane at the two stretches where they stand, not by
  // the staff across the whole system — a serif on a barline must not lift a
  // mark in the middle of the bar.
  let ornate = theme(staff-space: 3mm, repeat-style: "ornate")
  let ornate-system(src) = {
    let part = parse(src)
    let widths = part.measures.map(m => m.events.map(ev => tabstaff.event-metrics(ornate, ev)))
    layout-part(ornate, part, widths, 120mm, ornate.tab-mark-width).first()
  }
  let repeated = ornate-system("|: q 0/6 0/6 0/6 0/6 :|")
  eq(
    tabstaff.overflow-above(ornate, repeated),
    0pt,
    "an ornate repeat reserves no room above the staff itself",
  )

  let spans = tabstaff.repeat-serif-spans(ornate, repeated)
  eq(spans.len(), 2, "it reserves a span in the lane at each of its two serifs")
  ok(spans.all(s => s.x1 > s.x0 and s.height > 0pt), "…each with room to stand in")
  ok(
    spans.first().x1 <= spans.last().x0,
    "…one at the opening barline and one at the closing barline",
  )
  eq(
    tabstaff.repeat-serif-spans(ornate, ornate-system("q 0/6 0/6 0/6 0/6")).len(),
    0,
    "…and none where there is no repeat to draw",
  )
  eq(
    tabstaff.repeat-serif-spans(thm, ornate-system("|: q 0/6 0/6 0/6 0/6 :|")).len(),
    0,
    "…nor for a plain repeat sign, which has no serifs",
  )
  eq(
    tabstaff.repeat-serif-spans(ornate, repeated, above: 10 * ornate.staff-space).len(),
    0,
    "…nor where the staff has already reserved past the serif's reach",
  )

  // Below the staff there is no lane that can pack around them, so the room is
  // reserved as it always was.
  ok(
    tabstaff.overflow-below(ornate, 6, repeated)
      > tabstaff.overflow-below(thm, 6, system("|: q 0/6 0/6 0/6 0/6 :|")),
    "room below is reserved by the staff, which the plain style does not need",
  )
}

#report("layout")
