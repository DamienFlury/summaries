#import "../lib.typ": *

= Language models
#[
  #let b(content) = badge(teal)[#content]
  #b[text seen so far] $->$ #b[possible continuations] $->$ #b[probabilities]
]

== Autoregressive models
- Predict the next token in a sequence
- Represent words and sentences as vectors (embeddings) in high dimensional spaces
- Learn statistical patterns of how tokens fit together in context

=== Embedding vs. context
An embedding describes a token on its own. The Transformer adds the context.

#include "../diagrams/embedding-vs-context.typ"

=== Contextual representations of "bank"
The same token gets a different vector depending on its context,
close to words with a related meaning.

#include "../diagrams/contextual-bank.typ"

=== From text to transformer
#[
  #set text(size: 9pt)
  #let b(content) = badge(purple)[#content]

  #b[Text] $->$ #b[Tokenizer] $->$ #b[Token IDs] $->$ #b[Embedding Lookup] $->$ #b[Vectors] $->$ #b[Transformer]
]

The *tokenizer* splits the text into tokens and maps each token to its ID in the vocabulary:

#table(
  columns: 6,
  align: (left, ..(center,) * 5),
  [*Text*], table.cell(colspan: 5)[`Generative AI is`],
  [*Tokens*], [`Gen`], [`era`], [`tive`], [`AI`], [`is`],
  [*Token IDs*], [`791`], [`8415`], [`1234`], [`5678`], [`9012`],
)

The *embedding lookup* then indexes into the embedding table (a big matrix) and gets the embedding vector of each token.

#merke[Instead of a big, sparse lookup table, we learn a function that can generalize. Modern LLMs use a transformer for this function.]

Typos are fine, the tokenizer can usually still represent the word with smaller subword or
byte-level units. The Transformer can then probably guess the meaning from context. It may
require a bit more tokens.

#include "../diagrams/typo.typ"

== Transformers
The Transformer maps the current context to a score for *every* possible next token in the vocabulary.

#include "../diagrams/next-token-scores.typ"

These scores are called *logits*. They are not probabilities yet. *Softmax* turns them into
$Pr("next token" | "context")$.

#[
  #set text(size: 9pt)
  #grid(
    columns: 2,
    column-gutter: 12pt,
    row-gutter: 8pt,
    align: horizon,
    [
      *Name generator*
    ],
    [
      #b[Counts] $->$ #b[Normalize] $->$ #b[Probabilities]
    ],

    [
      *Neural language model*
    ],
    [
      #b[Neural Network] $->$ #b[Logits] $->$ #b[Softmax] $->$ #b[Probabilities]
    ],
  )
]

== Decoding
=== Softmax
$
  Pr_i = e^(x_i) / (sum_j e^(x_j)), quad "where" x_i equiv "Logit" i
$

#include "../diagrams/logit-rules.typ"

=== Temperature
$
  Pr_i (T) = e^(x_i \/ T) / (sum_j e^(x_j \/ T))
$

Equivalently, raise the softmax probabilities to the power of $1 \/ T$ and normalize again:
$
  Pr_i (T) = Pr_i^(1 \/ T) / (sum_j Pr_j^(1 \/ T))
$
Without normalizing again, the values would no longer sum to 1 (for $T != 1$).

Effect of the temperature:
- $T < 1$: sharper distribution, likely tokens become even more likely ($T -> 0$: greedy)
- $T = 1$: normal softmax
- $T > 1$: flatter distribution, unlikely tokens get a better chance ($T -> infinity$: uniform)

=== Top-k
Top-k just removes the bottom $(n - k)$ entries and keeps the top $k$:

Example with $k = 3$:
#[
  #let off(content) = text(fill: gray, content)
  #table(
    columns: 4,
    align: (left, center, center, center),
    table.header([*Token*], [*Probability*], [*Candidate?*], [*Renormalized*]),
    [`mat`], [0.45], text(fill: green.darken(30%), sym.checkmark), [0.53],
    [`floor`], [0.25], text(fill: green.darken(30%), sym.checkmark), [0.29],
    [`chair`], [0.15], text(fill: green.darken(30%), sym.checkmark), [0.18],
    off[`table`], off[0.10], text(fill: red, sym.crossmark), off[0],
    off[`moon`], off[0.05], text(fill: red, sym.crossmark), off[0],
  )
]
Renormalizing divides by the remaining sum, e.g. $0.45 \/ (0.45 + 0.25 + 0.15) approx 0.53$.

=== Top-p
Keeps the smallest set whose _cumulative_ probabilities reach $p$:

Example with $p = 0.80$:
#[
  #let off(content) = text(fill: gray, content)
  #table(
    columns: 4,
    align: (left, center, center, center),
    table.header([*Token*], [*Probability*], [*Cumulative*], [*Candidate?*]),
    [`mat`], [0.45], [0.45], text(fill: green.darken(30%), sym.checkmark),
    [`floor`], [0.25], [0.70], text(fill: green.darken(30%), sym.checkmark),
    [`chair`], [0.15], [0.85], text(fill: green.darken(30%), sym.checkmark),
    off[`table`], off[0.10], off[0.95], text(fill: red, sym.crossmark),
    off[`moon`], off[0.05], off[1.00], text(fill: red, sym.crossmark),
  )
]

=== Temperature $times$ Top-p
Two knobs, different effects: *temperature* reshapes the distribution, *top-p* cuts it off.

#include "../diagrams/temperature-top-p.typ"

These are useful heuristics, not universal recipes.

=== Generation limits
`max_tokens`, stop sequences and the context window don't affect _which_ token is selected,
but _how long_ the generation continues.

== Context window
The *context window* is the limited number of tokens the model can consider at once.
If the input doesn't fit, it must be truncated, rejected or compressed.

#include "../diagrams/context-window.typ"
