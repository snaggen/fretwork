// Bend arrows on every string, and every bend variant.
//
// Pins: the arrow starting just above its own fret number rather than floating
// in a lane, the head shape, the label clamped so it cannot run over the next
// event, and the return of a release landing back on the string.
//
// And the hold. A bend up, a hold and a release is three things, so a release
// is two arrows with a dashed rule between them rather than one stroke curving
// over — a stroke already bending downwards has nowhere to hang the rule. A
// bend that is *tied* is held for as long as the tie lasts, and its rule says
// so, ending with the last tied event rather than at its number.

#import "/src/lib.typ": *
#import "_common.typ": fixture, vt

#show: fixture.with("bends")

#tab(theme: vt, ```
q 7/1b 7/2b 7/3b 7/4b | 7/5b 7/6b h r
```)

#tab(theme: vt, ```
q 7/3b 7/3b(1/2) 7/3br 7/3B | 7/3Br 9/3b 12/3b(1/2) 14/3br
```)

// Held bends. The first is held through one tied quarter, the second across a
// barline and through two, and the third is not tied at all — so its rule ends
// with the release instead of carrying on.
#tab(theme: vt, ```
q 7/3b~ 7/3 5/3 3/3 | h 7/3b~ 7/3~ | w 7/3
```)

// Sixteenths leave each event about a staff space, so the labels have to be
// clamped rather than allowed to overlap their neighbours.
#tab(theme: vt, ```
s 7/3b 9/3b 7/3b 9/3b 7/3b 9/3b 7/3b 9/3b
7/3b 9/3b 7/3b 9/3b 7/3b 9/3b 7/3b 9/3b
```)

// Double stops bent together share one arrowhead and one label, each note
// curving up to it, rather than drawing two heads at the heights of their own
// strings — which set the labels on top of each other. On strings 1 and 2, on
// 2 and 3 with numbers of different widths, as a release, as a pre-bend, and
// held through a tie.
#tab(theme: vt, ```
q (12/1b(1/4) 12/2b(1/4)) (9/2b 10/3b) (12/1br 12/2br) (7/2B 7/3B) |
h (12/1b(1/4) 12/2b(1/4))~ q (12/1 12/2) r
```)

// Notes of one chord bent by different amounts cannot share a label, so their
// arrows stand side by side, the highest string's first, with the labels on
// one line. Two sizes on strings 1 and 2, on 2 and 3 with a third note bent
// with the first, three sizes, and a release whose return has to stop short of
// the arrow after it. The rows are wider than a quarter's room, so the events
// are widened to hold them — eighths most of all.
#tab(theme: vt, ```
q (7/1b 7/2b(1/2)) (9/2b(1/4) 10/3b) (7/1b 7/2b 9/3b(1/2)) (7/1b(1/4) 7/2b(1/2) 9/3b) |
q (7/1br 7/2b(1/2)) r e (7/1b 7/2b(1/2)) (7/2b(1/4) 9/3b) q r
```)
