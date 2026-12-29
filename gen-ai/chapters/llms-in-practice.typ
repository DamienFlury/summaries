#import "../lib.typ": *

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
