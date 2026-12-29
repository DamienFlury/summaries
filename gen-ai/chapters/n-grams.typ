#import "../lib.typ": *

= From n-grams to language models

== Guess the next character
Our bigram model has learned a probability distribution for the next character.

#table(
  columns: 8,
  align: (left, ..(center,) * 7),
  table.header([*Current*], [`a`], [`e`], [`l`], [`m`], [`n`], [`r`], [`<END>`]),
  [`<START>`], [*0.45*], [0.10], [0.05], [0.10], [0.05], [0.25], [0.00],
  [`a`], [0.00], [0.00], [0.20], [0.10], [*0.40*], [0.25], [0.05],
  [`n`], [0.32], [0.19], [0.00], [0.00], [*0.41*], [0.00], [0.08],
)

#merke[Always using the largest probability (greedy) results in `<START> -> a -> n -> n -> n -> ...`]

== Sampling
_Drawing randomly from a probability distribution_.

For example:
#table(
  columns: 2,
  table.header([*Random number $u$*], [*Sample*]),
  [$0 <= u < 0.4$], [`n`],
  [$0.4 <= u < 0.65$], [`r`],
  [$0.65 <= u < 0.85$], [`l`],
  [$0.85 <= u < 0.95$], [`m`],
  [$0.95 <= u <= 1$], [`<END>`],
)

If $u = 0.89 ->$ sample `m`

The seed then controls the pseudorandom draw. Same seed returns the same random numbers.

== n-grams
Instead of always guessing the next character from just the previous one,
an n-gram model uses the previous $n - 1$ characters.

// 1. Extract adjacent pairs:
//   ```
//   <START> -> A
//   A       -> N
//   N       -> N
//   N       -> A
//   A       -> <END>
//   ```

#table(
  columns: 3,
  table.header([*Model*], [*Uses this context*], [*Example prediction*]),
  [Unigram], [no previous character], $Pr("a")$,
  [Bigram], [1 previous character], $Pr("r" | "a")$,
  [Trigram], [2 previous characters], $Pr("i" | "ar")$,
  [4-gram], [3 previous characters], $Pr("a" | "ari")$,
)

=== Scaling problem
We have 27 possible next symbols (26 + `<END>`) and
27 possible current symbols (26 + `<START>`).

#table(
  columns: 4,
  table.header([*Model*], [*Number of contexts*], [*Next-character probabilities*], [*Table entries*]),
  [*Bigram*], $27$, $27$, $27^2$,
  [*Trigram*], $27^2$, $27$, $27^3$,
  [*4-gram*], $27^3$, $27$, $27^4$,
  [*10-gram*], $27^9$, $27$, $27^10$,
)

=== Sparse data problem
Certain contexts are never observed.
#grid(
  columns: (1fr, 1fr),
  [
    *Observed contexts*
    ```
    mar -> i
    ann -> a
    pet -> r
    ```
  ],
  [
    *Unobserved contexts*

    ```
    sdk -> ?
    qwe -> ?
    jnc -> ?
    ```
  ],
)
That's particularly problematic because at generation time,
the model might see contexts it never met during training.

- *Unseen context*: `sdk` never occurred, so there is no prediction at all.
- *Unseen transition*: the model saw "maria" but never "mario", so
  $Pr("o" | "mari") = 0$, even though "mario" is a plausible name.

== Core idea
n-grams are very limited and a naive approach, but the
core mental model of the loop stays the same:

#[
  #set text(size: 9pt)
  #badge(red)[learn patterns] $->$ #badge(blue)[predict next item distribution] $->$ #badge(blue)[sample] $->$ #badge(
    blue,
  )[append] $->$ #badge(blue)[repeat]
]

LLMs keep the same loop but replace the count table with a
neural network.

Usually, models don't work with raw characters, but with IDs.
