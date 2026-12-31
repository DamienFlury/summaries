#import "../lib.typ": *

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

#include "../diagrams/bm25.typ"

=== BM25 misses a relevant document
#block(sticky: true)[BM25 cannot find relevant documents that use different words than the query:]

#include "../diagrams/bm25-miss.typ"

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

=== Measuring similarity
To measure how close two embeddings are, we use the *cosine similarity*:
$
  cos(theta) = (vc(x) dot vc(y))/(norm(vc(x)) norm(vc(y)))
$
So we essentially just measure the angle between them. Same direction
(regardless of length) is always $1$, perpendicular vectors give $0$ and
opposite vectors give $-1$.

If the vectors are normalized to length 1, the cosine similarity is simply the dot product.

=== Semantic retrieval
#include "../diagrams/semantic-retrieval.typ"

#takeaway[
  #set par(justify: false)
  #grid(
    columns: (auto, 1fr),
    column-gutter: 10pt,
    row-gutter: 9pt,
    [*Semantic retrieval*],
    [helps to find the relevant passage even if the query uses different words: \
      _"doors open"_ $<->$ _"library opens"_],

    [*RAG*], [uses the retrieved documents to generate a *grounded* answer],
  )
]

=== Pooling
A Transformer calculates one embedding for each token. For retrieval, however, we
want a single vector for the whole text. One way to get it is *mean pooling*:
$
  vc(e) = 1/T sum_(i=1)^T vc(e)_i
$
where $T$ is the number of tokens and $vc(e)_i$ the embedding of token $i$.

#merke[Pooling is model-specific. Use the same pooling algorithm that was used for training.]


#example[
  *Example:* multilingual-e5-large-instruct

  #grid(
    columns: (1fr, 1fr),
    column-gutter: 12pt,
    row-gutter: 8pt,
    [*Query* (with instruction)], [*Document* (text only)],
    [
      _Instruct:_ Retrieve passages that answer the query. \
      _Query:_ How can I keep a library book longer?
    ],
    [A book loan can be renewed once unless another reader has reserved the book.],

    [$arrow.b$ E5 with mean pooling \ $vc(q) in RR^1024$], [$arrow.b$ E5 with mean pooling \ $vc(d) in RR^1024$],
  )

  Both vectors are normalized, so $vc(q) dot vc(d)$ is the cosine similarity. Text beyond 512 tokens is cut off.
]


==== Usage
#block(breakable: false)[
```py
from sentence_transformers import SentenceTransformer
model = SentenceTransformer("intfloat/multilingual-e5-large-instruct")
task = "Given a web search query, retrieve relevant passages that answer the query"
query = f"Instruct: {task}\nQuery: How can I keep a book longer?"
documents = [
  "Books may be borrowed for 28 days.",
  "A book loan can be renewed once unless another reader has reserved it.",
  "The library opens Monday to Friday."
]
q = model.encode([query], normalize_embeddings=True)
D = model.encode(documents, normalize_embeddings=True)
scores = D @ q[0]
```
]

=== Multimodal embeddings
The input to an embedding model does not need to be just text; it can also be
images, audio, video, PDFs, etc.

For models trained into a shared space, semantically related objects from
different modalities can be close (e.g. "A dog running through grass" $<->$ A
picture of a dog running).

*Example:*
CLIP supports text and image embeddings. It is trained with contrastive learning on matching and non-matching image--text pairs.
It is mostly used for cross-modal retrieval, zero-shot image classification and image similarity.

=== The embedding contract
Query and document vectors are only comparable if they follow the same *contract*:
- Both vectors need to be in *compatible space* (from compatible encoders).
- *Correct input mode:* Some models use different query and document prefixes (or modes).
- *Correct metric:* cosine, dot-product, normalization and distance must match
- *Correct input length:* longer text might be truncated

#merke[Same dimension does not mean same embedding space. Changing the embedding model usually means re-embedding the whole collection.]

#table(
  columns: (auto, 1fr),
  table.header([*What can differ?*], [*Question to ask*]),
  [Output size], [How many dimensions are produced (which vector space, e.g. $RR^1024$)?],
  [Input length], [How much text can be embedded before it is truncated?],
  [Query/document mode], [Are different prefixes, instructions or encoders required?],
  [Languages/domain], [Was the model trained for the language and data we care about?],
  [Modalities], [Text only, or images and rich documents?],
  [Metric + normalization], [Cosine, dot-product, L2? Should vectors be normalized?],
  [Deployment], [Local model or hosted API?],
)
