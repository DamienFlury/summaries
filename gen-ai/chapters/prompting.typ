#import "../lib.typ": *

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

#include "../diagrams/prompt-chaining.typ"

#include "../diagrams/decomposition.typ"

With extra steps, retries or checks, we are no longer designing just a prompt, but rather
an entire inference process: we cross from _input design_ to _compute allocation_.

== One generation path
A key limitation of ordinary autoregressive generation is, that we throw away
the alternative next tokens. *A locally best next token does not guarantee the
globally best sequence* however.

== Beam search
#include "../diagrams/beam-search.typ"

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

#include "../diagrams/generate-evaluate-select.typ"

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

#include "../diagrams/scaling-axes.typ"

#merke[As engineers we aren't asking "How can we make the model think as much
  as possible?", but we are aware of the trade-offs and care about "How much
  computational power do I need for this problem? How much latency and cost is
  it worth?"]

Compute is one of five ways to change model behaviour, see @behaviour.
