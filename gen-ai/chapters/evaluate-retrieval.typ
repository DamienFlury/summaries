#import "../lib.typ": *

= Evaluate retrieval
#subtitle[Measure evidence selection/retrieval before actual generation.]

== Precision\@K and Recall\@K
#include "../diagrams/precision-recall.typ"

The same formulas with true/false positives and negatives:
$ "Precision" = "TP" / ("TP" + "FP") quad quad "Recall" = "TP" / ("TP" + "FN") $
- *TP:* returned and relevant
- *FP:* returned, but not relevant
- *FN:* relevant, but not returned

*Large $K$:* If we return everything, Recall\@K is 1, but Precision\@K is almost 0.
A perfect recall alone therefore does not mean that the retrieval is good.

#merke[A high precision can still miss an essential condition. High recall can return lots of distractors.]

== Average precision rewards early relevant results
Average precision (AP\@K) is just another measurement.
We take the precision _for each relevant addition_.

#example[
  Let's say we have the top-5 ranking:

  #stack(dir: ltr, spacing: 4pt, b[1. relevant], b[2. no], b[3. relevant], b[4. no], b[5. no])

  Two documents are relevant, index 1 and 3.
  #show math.equation: set block(above: 6pt)
  #show table: set block(above: 8pt)
  #table(
    columns: 2,
    stroke: none,
    align: (center + horizon, left),
    inset: (x: 10pt, y: 4pt),
    table.header([*Rank*], [*Precision at that rank*]),
    table.hline(stroke: 0.8pt + luma(120)),
    [1], $(1 "relevant") / (1 "result") = 1.00$,
    table.hline(stroke: 0.5pt + luma(210)),
    [3], $(2 "relevant") / (3 "results") approx 0.67$,
  )

  $ "AP@5" = (1.00 + 0.67) / 2 approx 0.83 $
]

== MAP\@K averages out AP\@K across queries
#align(center, table(
  columns: 3,
  stroke: none,
  align: (center, center, left),
  inset: (x: 12pt, y: 6pt),
  table.header([*Query*], [*Relevant ranks in top 5*], [*AP\@5*]),
  table.hline(stroke: 0.8pt + luma(120)),
  [Q1], [1 and 3], [$(1/1 + 2/3) / 2 approx 0.83$],
  table.hline(stroke: 0.5pt + luma(210)),
  [Q2], [2 and 5], [$(1/2 + 2/5) / 2 approx 0.45$],
))

$
  "MAP@5" = ("AP@5"("Q1") + "AP@5"("Q2")) / 2 approx (0.83 + 0.45) / 2 = 0.64
$

== Choosing the right metric
#table(
  columns: (auto, 1fr, 1fr),
)
