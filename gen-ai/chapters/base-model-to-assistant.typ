#import "../lib.typ": *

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
