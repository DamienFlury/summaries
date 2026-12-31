# Generative AI exam summary

A Typst summary of the OST module "Generative AI", written in English, week by week alongside the lecture slides.
The user writes the text. You check it, fix it, style it, draw the graphics and answer questions about the material.

## "Start everything"

Start whatever is not already running:

1. `typst watch main.typ main.pdf` as a background task
2. `setsid -f okular main.pdf`
3. `setsid -f firefox "file:///home/damien/Documents/ost/gen-ai/course-materials/weekNN/lecture/slides/index.html#/<section-id>"`, opened at the slide where we stopped

## Slides

- The slides are reveal.js: `/home/damien/Documents/ost/gen-ai/course-materials/weekNN/lecture/slides/index.html`. Speaker notes are in `<aside class="notes">`, images in `../images/`.
- Strip HTML comments before counting or searching: some slides are commented out and never shown.
- The user refers to slides by page number. It can be one off from the `<section>` index, so confirm by the slide's content.
- The slides contain mistakes. Recalculate numbers and check claims; when a slide is wrong, say so and put the correct version in the summary.

## "Check"

The user has added text and wants it reviewed. Read the current file and `git diff -- '*.typ'` (`main.pdf` makes the full diff huge), then compare with the slides.

- Report first, edit after the user agrees ("ok fix it").
- List content errors first, then missing points worth adding, then typos. Give the replacement sentence for each.
- Call something wrong only if it is factually wrong. Label wording preferences as style; the user's simpler wording wins.
- If it is good, say so briefly.

## Editing

- The user edits the same files in parallel: re-read the passage right before changing it, and change only that passage.
- Keep the user's wording outside the agreed fixes. Restyling and restructuring leave the text unchanged.
- Before adding a point, search the other chapters for it. Extend the existing passage if there is one.
- After each change, check the watcher output and look at the rendered page, including page breaks.

## Writing style

- Short, simple sentences and bullets that are quick to revise from. Keep the slides' terms.
- Examples are short, concrete and easy to understand, and sit in the section they illustrate.

## Visual style

- Graphics follow the slide they come from: flat, compact, light coloured boxes, icons where they help. Put related graphics side by side to save space.
- Match the effort to the content: a small point gets a small graphic. When the user jokes about going further ("7th dimension"), it is a joke.
- Reuse the helpers in `lib.typ`; add a new one there when a style is used repeatedly.
  - `#example` for examples
  - `#terminal` only for model templates and raw API messages, not for plain examples
  - `#merke` ("Remember") for a rule to memorise, `#takeaway` ("Key takeaway") for the conclusion of a section
  - `#b[...]` for badges; redefine `b` inside `#[ ... ]` for another colour

## Structure

- One file per chapter in `chapters/`, included from `main.typ`, starting with `#import "../lib.typ": *`.
- One file per graphic in `diagrams/`, included with `#include "../diagrams/<name>.typ"`.
- Keep a heading or intro sentence with its graphic: `#block(sticky: true)[...]`. Keep code blocks whole: `#block(breakable: false)[...]`.

## Git

- Commit and push only when asked. "Check and if it's okay, commit" means: with content errors, report them and wait.
- Commit messages: `gen-ai: <what was added>`. Include the rebuilt `main.pdf`.

## Questions about the material

Answer in chat, briefly, with a concrete example; add to the summary only when asked. The user often restates an idea to test their understanding: say directly whether it is right, then correct the part that isn't.
