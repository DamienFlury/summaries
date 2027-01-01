#import "cover.typ": cover

#set heading(numbering: "1.1.1")
#set par(justify: true)
#set page(numbering: "1")
#set page(margin: 2cm)
// Keep tables on one page
#show table: set block(breakable: false)
#show table: set math.frac(style: "horizontal")

#cover(title: [Generative AI], subtitle: [Summary], author: [Damien Flury])

#include "chapters/generative-ai.typ"
#include "chapters/n-grams.typ"
#include "chapters/language-models.typ"
#include "chapters/base-model-to-assistant.typ"
#include "chapters/llms-in-practice.typ"
#include "chapters/prompt-anatomy.typ"
#include "chapters/context-engineering.typ"
#include "chapters/prompting.typ"
#include "chapters/why-retrieval.typ"
#include "chapters/embeddings.typ"
#include "chapters/retrieval.typ"
#include "chapters/evaluate-retrieval.typ"
