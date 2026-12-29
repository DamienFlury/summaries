#import "../lib.typ": *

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

#include "../diagrams/token-budget.typ"

The longer the conversation, the tighter the budget:

#[
  #set text(size: 9pt)
  #let b(content) = badge(orange, content)
  #b[history grows] $->$ #b[cost, latency, attention dilution] $->$ #b[select, summarize, retrieve or drop]
]

== Simple memory strategies
#include "../diagrams/memory-strategies.typ"
#merke[More compression results in lower token cost but also in a greater risk of losing nuance.]

== Memory as a policy
Memory is not just a database that stores everything, it also needs a _policy_ for what goes in
and what comes out. Memory is also not ground truth: stored facts can be stale, contradictory,
incorrectly extracted, irrelevant or privacy-sensitive. Memory management has four steps:

#include "../diagrams/memory-policy.typ"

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
