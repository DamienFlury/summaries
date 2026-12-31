#import "../lib.typ": *

= Why Retrieval?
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

#include "../diagrams/bm25.typ"

=== BM25 misses a relevant document
#block(sticky: true)[BM25 cannot find relevant documents that use different words than the query:]

#include "../diagrams/bm25-miss.typ"

To borrow a book _in person_, the library has to be open, so C4 is needed to answer the question. But it
shares no word with the query and scores 0. The LLM never sees it, while the document about laptops makes it into the context.
To find C4, we have to search by *meaning* instead of words.
