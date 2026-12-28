#import "cover.typ": cover

#set heading(numbering: "1.1.1")
#set par(justify: true)
#set page(numbering: "1")

#let info-icon = box(
  circle(radius: 0.45em, fill: teal.darken(30%), inset: 0pt)[
    #set align(center + horizon)
    #text(fill: white, size: 0.7em, weight: "bold")[i]
  ],
)
#let merke(content) = block(fill: teal.lighten(70%), inset: 8pt, width: 100%)[
  // The grid centers the icon on the cap height of the title
  #grid(
    columns: 2,
    column-gutter: 0.35em,
    align: horizon,
    info-icon, [*Remember*],
  )
  #v(0.65em, weak: true)
  #content
]

// Vector in math: $vc(e)$
#let vc(x) = $upright(bold(#x))$

// Short description directly below a heading
#let subtitle(content) = block(above: 0.7em, below: 1.4em, text(fill: luma(100), style: "italic", content))

// Light box for short examples
#let example(content) = block(
  width: 100%,
  breakable: false,
  fill: luma(245),
  stroke: (left: 2pt + luma(170)),
  inset: 8pt,
  content,
)

// Dark terminal window for code blocks
#let terminal(title, height: auto, content) = block(
  width: 100%,
  height: height,
  fill: rgb("#1e1e2e"),
  radius: 5pt,
  inset: 8pt,
)[
  #set text(size: 7.5pt, fill: rgb("#cdd6f4"))
  #set raw(theme: none)
  #show raw: set text(size: 7.5pt)
  // JSON keys blue, other strings green
  #show regex("\"[^\"]*\":?"): it => text(
    fill: if it.text.ends-with(":") { rgb("#89b4fa") } else { rgb("#a6e3a1") },
    it,
  )
  #show regex("<\|\w+\|>"): set text(fill: rgb("#cba6f7")) // special tokens
  #let dot(color) = circle(radius: 2.5pt, fill: rgb(color))
  #grid(
    columns: 4,
    column-gutter: 3pt,
    align: horizon,
    dot("#f38ba8"),
    dot("#f9e2af"),
    dot("#a6e3a1"),
    [#h(4pt)#text(font: ("Adwaita Sans", "Noto Sans"), fill: rgb("#9399b2"), title)],
  )
  #v(8pt, weak: true)
  #content
]

#let Pr = math.op("P")

#set page(margin: 2cm)
// Keep tables on one page
#show table: set block(breakable: false)

#cover(title: [Generative AI], subtitle: [Summary], author: [Damien Flury])

= Generative AI

== Types
- Autoregressive: One step at a time (e.g. ChatGPT)
- Diffusion: Iterative denoising (Image generation)
- Latent Variable (e.g. VAEs)
- Adversarial: Generator vs discriminator (e.g. GANs)

== Taxonomy
*Generative Models*
- Explicit density
  - Approximate density
    - VAEs
    - Energy-based models
    - Diffusion models
  - Tractable density
    - Autoregressive models
    - Normalizing flow models
- Implicit density
  - Generative adversarial networks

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
#let badge(color, content) = box(
  fill: color.lighten(80%),
  stroke: color.lighten(40%),
  radius: 100%,
  inset: 8pt,
)[#content]
// Red badge; redefine `b` inside a #[ ... ] block for another colour.
#let b(content) = badge(red, content)

#[
  #set text(size: 9pt)
  #badge(red)[learn patterns] $->$ #badge(blue)[predict next item distribution] $->$ #badge(blue)[sample] $->$ #badge(
    blue,
  )[append] $->$ #badge(blue)[repeat]
]

LLMs keep the same loop but replace the count table with a
neural network.

Usually, models don't work with raw characters, but with IDs.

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

#include "diagrams/embedding-vs-context.typ"

=== Contextual representations of "bank"
The same token gets a different vector depending on its context,
close to words with a related meaning.

#include "diagrams/contextual-bank.typ"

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

#include "diagrams/typo.typ"

== Transformers
The Transformer maps the current context to a score for *every* possible next token in the vocabulary.

#include "diagrams/next-token-scores.typ"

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

#include "diagrams/logit-rules.typ"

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

#include "diagrams/temperature-top-p.typ"

These are useful heuristics, not universal recipes.

=== Generation limits
`max_tokens`, stop sequences and the context window don't affect _which_ token is selected,
but _how long_ the generation continues.

== Context window
The *context window* is the limited number of tokens the model can consider at once.
If the input doesn't fit, it must be truncated, rejected or compressed.

#include "diagrams/context-window.typ"

= From base model to assistant

== Foundation models
A foundation model is a large model trained on broad, diverse data (usually with self-supervision) that can be adapted to many downstream tasks.

== Base LLM
A base LLM is a pre-trained language model optimized for next token prediction.
It can continue text fluently but isn't necessarily trained to act like an assistant
$->$ it's just a very sophisticated autocomplete.

== Instruction tuning
Instruction tuning adapts a base model to follow user requests more directly.

== Reinforcement Learning from Human Feedback (RLHF)
There are different continuations possible and some are better than others. In
RLHF, a human chooses the better response.
A reward model then learns those preferences and is used to optimize the LLM (its weights change).

#[
  #set text(size: 9pt)
  #b[pre-training] $->$ #b[base model] $->$ #b[instruction tuning] $->$ #b[preference post-training] $->$ #b[assistant model]
]

== Chat format
#merke[
  A model input is usually not just user text but contains certain reserved tokens. The OpenAI library accepts JSON for it.
  #grid(
    columns: (1fr, 1fr),
    gutter: 8pt,
    terminal("Application", height: 110pt)[
      ```json
      [
        {
          "role": "user",
          "content": "Explain generative AI."
        }
      ]
      ```
    ],
    terminal("Model input", height: 110pt)[
      ```
      <|start_of_role|>user<|end_of_role|>
      Explain generative AI.
      <|end_of_text|>
      <|start_of_role|>assistant<|end_of_role|>

      ↓ tokenizer

      [12840, 374, 264, ...]
      ```
    ],
  )
]

= Using LLMs in practice

== Ways to change model behaviour <behaviour>
+ Change the *model*: Instruction tuning, RLHF (actually change the weights!)
+ Change the *input*: Prompt, system instructions, context
+ Change the *decoding*: Temperature, top-k, top-p
+ Change the *compute*: Reason longer, sample more, verify
+ Change the *application*: Retrieval, tools, guardrails, workflows

== Model, tokenizer and runtime
Different tools expose different parts of the same model ecosystem.
- Hugging Face (model repository): tokenizer, configuration, model artifacts
- Ollama (local inference runtime): loads model, runs inference, exposes an API
- Our Python code (application): sends messages, receives outputs, inspects usage

== Requirements and AI engineering
In real applications we want the output to be useful and to satisfy our requirements.

#[

  #b[model capability] + #b[requirements] + #b[checks] $->$ #b[usable output]
]

#merke[*AI engineering* is the discipline of designing, building, integrating, deploying, and maintaining AI-based systems by applying software engineering, data engineering, and machine learning practices to transform AI models into reliable, scalable, and useful applications.]

== Choosing a model size
Large parameter count can enable strong capabilities --- but bigger is not always better.
- Task quality & model fit
- Latency & throughput
- Cost
- Privacy & deployment constraints


= Anatomy of a prompt
== Model templates
Model templates differ from model to model. The tokenizer knows the template of its model and
turns the messages into the right format:

#terminal("Python")[
  ```python
  from transformers import AutoTokenizer

  tok = AutoTokenizer.from_pretrained(model_id)

  messages = [
    {"role": "system", "content": "You are a concise tutor."},
    {"role": "user", "content": "Explain generative AI in one sentence."}
  ]

  text = tok.apply_chat_template(messages, tokenize=False, add_generation_prompt=True)
  print(text)
  ```
]

Same messages, different output:

#grid(
  columns: (1fr, 1fr),
  gutter: 8pt,
  terminal("microsoft/Phi-3-mini-4k-instruct")[
    ```
    <|system|>
    You are a concise tutor.<|end|>
    <|user|>
    Explain generative AI in one sentence.<|end|>
    <|assistant|>
    ```
  ],
  terminal("ibm-granite/granite-4.1-3b")[
    ```
    <|start_of_role|>system<|end_of_role|>You are a concise tutor.<|end_of_text|>
    <|start_of_role|>user<|end_of_role|>Explain generative AI in one sentence.<|end_of_text|>
    <|start_of_role|>assistant<|end_of_role|>
    ```
  ],
)

== Roles are not always the same
The common mental model consists of:
- *system prompt*: global instructions
- *user prompt*: request
- *assistant prompt*: model response

*Gemma* on the other hand consists only of two types:
- *user*
- *model*
System-like instructions are then placed inside the initial user turn.

== Anatomy of a rich chat prompt

#include "diagrams/rich-chat-prompt.typ"

The model just receives an ordered token sequence.

= Context engineering
#subtitle[Building state around a stateless model]
== Context
The context of a model is everything the model can see _now_: system message, current user message,
examples, retrieved data, and selected parts of the conversation history and
long-term memory/persisted application state.
The model itself is stateless, so the application has to pass all of this with every call.

- *Context*: everything the model can see in this call
- *Conversation history*: previous user and assistant messages chosen for this call
- *Memory*: stored by the application, only has an effect once it's put back into the context

== The context window is a finite token budget
For each call, the model can only process a finite sequence. All parts compete for the same space:

#include "diagrams/token-budget.typ"

The longer the conversation, the tighter the budget:

#[
  #set text(size: 9pt)
  #let b(content) = badge(orange, content)
  #b[history grows] $->$ #b[cost, latency, attention dilution] $->$ #b[select, summarize, retrieve or drop]
]

== Simple memory strategies
#include "diagrams/memory-strategies.typ"
#merke[More compression results in lower token cost but also in a greater risk of losing nuance.]

== Memory as a policy
Memory is not just a database that stores everything, it also needs a _policy_ for what goes in
and what comes out. Memory is also not ground truth: stored facts can be stale, contradictory,
incorrectly extracted, irrelevant or privacy-sensitive. Memory management has four steps:

#include "diagrams/memory-policy.typ"

*Retrieve* is part of _context construction_: the application decides what the model sees in this
call. For the prompt "Find me a restaurant", only the relevant facts are retrieved:

#[
  #set text(size: 9pt)
  #let used(content) = badge(green, content)
  #let unused(content) = badge(gray, text(fill: luma(130), content))
  #grid(
    columns: 2,
    column-gutter: 10pt,
    row-gutter: 6pt,
    align: horizon,
    [*Stored*], [#used[likes sushi] #unused[owns dogs] #used[hates coriander]],
    [*In the context*], [#used[likes sushi] #used[hates coriander]],
  )
]

= Prompting
- *Zero-shot:* Instruction + task, no demonstration
- *One-shot:* One demonstration of desired input #math.arrow output behaviour
- *Few-shot:* Several demonstrations, including edge cases

== In-context learning vs fine-tuning
_In-context learning_ does not change the weights. It persists only while the
examples stay in context and costs more tokens each call #math.arrow prompt engineering.

_Fine-tuning_ changes the weights. The examples are in the training data set and it costs
training + deployment lifecycle #math.arrow model training.

== Prompt engineering
_Engineering principle:_ treat prompts as artifacts to version, test and evaluate --- don't just tweak them until they "look right".

_Prompt optimization:_ prompt v1 #math.arrow eval set #math.arrow score #math.arrow prompt v2 #math.arrow repeat

_Robustness:_ run two prompts with the same meaning but different wording on the same examples. Compare accuracy & variance: if they differ a lot, we rely on lucky phrasing.

#merke[Prompting does not guarantee security: the model processes instructions and untrusted content together. Ensure it through authorization/access control instead of prompting "Never reveal secrets, make no mistakes."]

== Prompt chaining (decomposition)
Break one complex task into smaller model calls and compose the results.

#include "diagrams/prompt-chaining.typ"

#include "diagrams/decomposition.typ"

With extra steps, retries or checks, we are no longer designing just a prompt, but rather
an entire inference process: we cross from _input design_ to _compute allocation_.

== One generation path
A key limitation of ordinary autoregressive generation is, that we throw away
the alternative next tokens. *A locally best next token does not guarantee the
globally best sequence* however.

== Beam search
#include "diagrams/beam-search.typ"

== Chain-of-thought few-shot
*Example*
```
Q: Roger owns 5 tennis balls and buys two 3-ball cans. Total?
A: Two cans add 2×3 = 6. Then 5+6 = 11.
```
*New problem*
```
Q: A cafeteria has 23 apples, uses 20, then buys 6. How many now?
A: 23−20 = 3; then 3+6 = 9 ✓
```

#math.arrow The classic result: demonstrations containing intermediate steps
can improve multi-step arithmetic, common sense and symbolic reasoning.

=== Why Chain-of-thought prompting can help
_Careful: chain-of-thought prompting #math.eq.not prompt chaining. Chain-of-thought prompting is just *one* model call._
- Decompose: A larger problem is split into smaller sub-problems that the model can analyze
- The model uses a scratchpad: Earlier tokens (in the same call) build context for later tokens.
- Show a procedure: Few-shot examples can specify the output but also *how to approach a problem*.
- Expose checkpoints: Intermediate results give more room for checks (by the
  model) in between #math.arrow #box(fill: gray.lighten(70%), inset: 8pt)[`step -> check -> continue`.]

Instead of jumping directly from question to answer, the model generates
*intermediate steps*. It is one way to allocate more computation along a single
trajectory.

#example[
  *Task:* Get all users with their emails.
  + *Understand:* We need a list of all users, each with a name and an email.
  + *Problem:* The `users` table has no email column. The emails are in the `emails` table, which
    stores a `user_id`.
  + *Solve:* Join both tables on the user ID: \
    `SELECT u.name, e.email FROM users u JOIN emails e ON e.user_id = u.id`
  + *Check:* The task says _all_ users, but `JOIN` drops users without an email.
  + *Fix:* Use `LEFT JOIN`, so that these users stay in the list with an empty email.

  *Answer:* `SELECT u.name, e.email FROM users u LEFT JOIN emails e ON e.user_id = u.id`
]

=== Parallel Compute with multiple trajectories
The application sends the same prompt to the model several times. Because of sampling, the model
generates several independent solutions (paths):
- *Self-consistency:* aggregate the final answers, e.g. by majority vote.
- *Best-of-N:* a separate scorer/verifier picks the best one.

#example[
  *Task:* Get all users with their emails.
  The model solves the same task three times, independently:
  - *Path 1:* `LEFT JOIN` in the database #math.arrow one query, all users included
  - *Path 2:* `JOIN` in the database #math.arrow one query, but users without an email are missing
  - *Path 3:* Load both tables and match them in code #math.arrow correct, but two queries and more code

  *Verifier:* Run a test with a user that has no email. Path 2 fails, paths 1 and 3 pass. \
  *Answer:* Path 1, because it is correct and the simplest.
]

This is also called _Generate #math.arrow Evaluate #math.arrow Select_:

#include "diagrams/generate-evaluate-select.typ"

Reasoning can therefore be treated as a _search_ for new approaches: we explore several paths before
committing to one, so an early mistake in one path doesn't ruin the final answer.

== Reasoning models
Prompting can _ask_ for intermediate steps, reasoning models are _trained_ to use them well:
1. *Base model:* pre-trained, general-purpose, strong foundation
2. *Post-training for reasoning:* Reinforcement learning with reasoning trajectories and verification signals to teach effective thinking.
3. *Inference with adaptive internal compute:* At inference time (when using the
  model), the model decides how much thinking is necessary. An easy question gets fewer steps than a complex question.

== Two scaling axes
More compute can improve quality, but it costs more --- on both sides:

#include "diagrams/scaling-axes.typ"

#merke[As engineers we aren't asking "How can we make the model think as much
  as possible?", but we are aware of the trade-offs and care about "How much
  computational power do I need for this problem? How much latency and cost is
  it worth?"]

Compute is one of five ways to change model behaviour, see @behaviour.

= Retrieval
== Why not give the LLM everything?
- The corpus can exceed the context window
- Longer prompts increase inference work, latency and token cost
- Irrelevant documents compete with useful evidence
- Even if everything fits, relevant information can get lost among the rest (needle-in-a-haystack problem)
- _Lost in the middle_: with the same documents, the answer quality depends on where the relevant one is placed. The beginning and end work best

Context capacity (does it fit?) and context selection (is it the right information?) are different problems.

== Long context vs retrieval
*Long context:*
- Cannot miss a document during retrieval, because nothing is filtered out.
- Is simple when the source set is small.
- Can waste a lot of inference compute on irrelevant tokens.

*Retrieval first:*
- Selects a smaller evidence set.
- Can lower context costs and preserves provenance#footnote[Provenance = origin, dt. "Herkunft"].
- Can fail if retrieval misses required evidence.


== RAG
_Retrieval-Augmented Generation_ (RAG) first retrieves the passages that are relevant
to the question, then the LLM generates its answer based on them.

#b[large external collection] #math.arrow #b[retrieve candidates] #math.arrow #b[select evidence] #math.arrow #b[LLM context]

== Retrieval algorithms
=== BM25: a strong lexical baseline
BM25 is _lexical_: it matches exact words, not meaning. A document scores well if it contains informative query terms.

#include "diagrams/bm25.typ"

=== BM25 misses a relevant document
#block(sticky: true)[BM25 cannot find relevant documents that use different words than the query:]

#include "diagrams/bm25-miss.typ"

To borrow a book _in person_, the library has to be open, so C4 is needed to answer the question. But it
shares no word with the query and scores 0. The LLM never sees it, while the document about laptops makes it into the context.
To find C4, we have to search by *meaning* instead of words.

== Embeddings
#subtitle[A learned mapping from an object into a vector space.]

#b[text $x$] #math.arrow #b[embedding model $f(x)$] #math.arrow #b[vector $vc(e) = f(x) in RR^d$]
- The dimension $d$ is fixed by the model
- Individual dimensions usually have no human-readable meaning (there is no "gender", "age" or "color" dimension).
  Meaning is spread across many of them
- Geometry is important: texts with a similar meaning end up close together in the vector space

=== Embeddings vs one-hot
#grid(
  columns: (1fr, 1fr),
  [
    *One-hot:*
    ```
    cat = [1, 0, 0, 0, ...]
    ```
    - Sparse
    - Dimension grows with vocabulary
    - No learned similarity
  ],
  [
    *Learned embeddings:*
    ```
    cat = [0.21, -0.81, 0.44, ...]
    ```
    - Dense
    - Fixed dimension
    - Geometry can encode useful relationships
  ],
)

#merke[One-hot encodings don't capture meaning: $"cat" dot "dog" = 0$, but also $"cat" dot "car" = 0$; cat should be closer to dog than to car.]

=== Transformers create contextual representations
The same word can have different meanings in different contexts. For example,
a _river bank_ is different from a _money bank_. Transformers create *different
contextual vectors* depending on the context.

The initial token embedding of "bank" is the same in both cases, because it is just a
vocabulary lookup. Only the Transformer layers make the vectors different.
