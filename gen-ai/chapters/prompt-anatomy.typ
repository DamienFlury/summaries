#import "../lib.typ": *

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

#include "../diagrams/rich-chat-prompt.typ"

The model just receives an ordered token sequence.
