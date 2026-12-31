#import "../lib.typ": *

= Retrieval in Practice
Do not embed an entire document, otherwise, several problems appear:
- Too much mixed content: One vector alone can hardly summarize everything,
  especially when there are different topics covered.
- Relevant information is diluted: the part answering the query might be just
  one sentence in the document.
- Context windows & embedding limits: entire document at once might be
  truncated.
- Efficiency: sending an entire document to the LLM costs more than just the
  relevant passage.

*Solution:* _Chunking_ gives retrieval finer granularity: retrieve the relevant
passage instead of the whole document.

#include "../diagrams/vector-search-pipeline.typ"

== Indexing and querying
*Documents:* #b[extract text] #math.arrow #b[chunk] #math.arrow #b[embed passages] #math.arrow #b[store index]

*Query:* #b[embed query] #math.arrow #b[search index] #math.arrow #b[return top-k passages]

== RAG in practice
=== A bad boundary can remove the answer
#example[
  A book loan can be renewed once unless another reader has reserved the book.

  We can chunk this accidentally like:
  A. "A book can renewed once",
  B. "unless another reader has reserved the book."
]

*Solution:* Preserve condition and solution together. Preserve a heading such
as "Library #math.arrow Renewals".

=== Chunking granularity
#table(
  columns: (auto, auto, auto),
  table.header([*Strategy*], [*Benefit*], [*Risk*]),
  [Whole document], [Simple; broad context], [Mixed topics, dilution, truncation, weak local matches],
  [Sentence/paragraph],
  [Often follows semantic boundaries naturally],
  [Can lose headings, referents or surrounding conditions],

  [Token window + overlap], [Predictable size; repeated boundary context], [Duplicate results],
  [Structure-aware], [Keep headings, clauses, tables, records together], [Requires reliable document parsing],
)

=== Storing more than just the embedding
Storing a richer object allows us to cite and inspect the source and avoids stale evidence with version metadata.
#terminal("Rich embedding object")[```json
{
  "chunk_id": "C2",
  "document_id": "library-guide",
  "section": "Renewals",
  "page": 3,
  "version": "2026-09",
  "allowed_groups": ["students", "staff"],
  "text": "A book loan can be renewed once unless ..."
}
```]

=== Lexical vs. dense search
- *Lexical search* matches words, e.g. BM25. Best for names, codes and exact
  terms ("Error E1042"), but can miss paraphrases.
- *Dense search* compares embeddings (semantic retrieval). Finds "renew a loan"
  for "keep a book for longer", but can confuse related topics.

=== Hybrid retrieval
Lexical search is more exact, dense search is more general, so we often combine
both: each search returns its own *top-k list*, then we fuse the two lists and
remove duplicates. The result is one _candidate set_.

#b[lexical ranking] + #b[dense ranking] #math.arrow #b[fusion] #math.arrow #b[candidate set]

==== Reciprocal Rank Fusion (RRF)
RRF fuses the lists using only the ranks. For each document $d$, add up its
contribution from every list $i$ it appears in:
$ "RRF"(d) = sum_i 1 / (c + "rank"_i (d)) $
- $c$ is a constant, usually 60.
- Rank 1 is the best rank. The higher the rank number, the less it contributes.
- Ranks are always comparable, unlike the raw scores: a BM25 score and a cosine
  similarity are on different scales.

#example[
  #table(
    columns: 5,
    table.header([*Document*], [*BM25 rank*], [*Dense rank*], [*RRF contribution*], [*Final rank*]),
    [A], [1], [2], $1/61 + 1/62 = 0.0325$, [1],
    [B], [2], [-], $1/62 = 0.0161$, [3],
    [C], [3], [1], $1/63 + 1/61 = 0.0323$, [2],
    [D], [-], [3], $1/63 = 0.0159$, [4],
  )
]

=== Reranking
The first search is fast but rough. A _reranker_ sorts the candidates again, more
carefully:

#b[candidate set] #math.arrow #b[reranker] #math.arrow #b[final ranking]

- It reads the query and one chunk *together* and scores how relevant the chunk
  is, typically with a _cross-encoder_.
- Too slow for the whole corpus (one model run per chunk), so only the candidates
  are reranked.
- It can only reorder: a chunk the first search missed stays missing.
- *Fusion* merges several lists by rank, *reranking* reads the text.

#b[BM25 + dense] #math.arrow #b[fusion] #math.arrow #b[candidate set] #math.arrow #b[reranker] #math.arrow #b[final ranking]

=== Coverage-noise tension
A lower $k$ has more focus, lower cost but a higher risk of missing required
evidence. A large $k$ has more coverage, but also more distractors and more
context & reranking work.

=== Retrieve broadly, then rerank
Rerank is more expensive, so we first retrieve.

#badge(green)[all chunks] #math.arrow #badge(green)[fast
  retrieval] #math.arrow #badge(green)[50 candidates] #math.arrow
#badge(blue)[reranker] #math.arrow #badge(blue)[5 passages]

#text(fill: green)[*Stage 1:*]
- Cheap per candidate
- Search a large collection
- Aim for candidate recall
#text(fill: blue)[*Stage 2:*]
- More expensive scoring
- Only score the candidate set
- Improve final ordering

=== Balancing reranking
...

```py
from sentence_transformers import CrossEncoder

reranker = CrossEncoder(
    "cross-encoder/ms-marco-MiniLM-L6-v2"
)

query = "How do I renew a library book?"
candidates = [doc1, doc2, doc3, doc4]

pairs = [(query, doc) for doc in candidates]
scores = reranker.predict(pairs)

ranking = sorted(
    zip(scores, candidates),
    key=lambda x: x[0],
    reverse=True
)
```

=== Exact vs approximate nearest neighbours
#grid(
  columns: (1fr, 1fr),
  [
    *Exact search*
    - Checks the full searchable set.
    - Returns the exact nearest neighbours under the chosen metric.
    - Cost grows with the number of stored vectors.
  ],
  [
    *Approximate search*
    - Visits only part of the search structure.
    - Can trade neighbour recall for latency/memory.
    - Needs its own recall and latency evaluation.
  ],
)

=== Tools in a retrieval stack
#table(
  columns: 3,
  table.header([*Layer*], [*Responsibility*], [*Examples*]),
  [Similarity-search library], [Build and search vector indexes], [FAISS],
  [Database extension], [Add vector search to an existing database], [PostgreSQL + pgvector],
  [Vector/retrieval database], [Lexical search + vector search + filters], [Elasticsearch, OpenSearch],
  [Managed vector service], [Hosted indexes and operational management], [Pinecone],
)
