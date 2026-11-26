# Math writing archive

This repository organizes LaTeX proposals, problem solutions, and puzzles.
Most documents are standalone; keep each source file beside any assets it
needs.

## Layout

- `problems/` contains numbered AMM, CMJ, and MM items, Purdue problems,
  and the AMM proposal.
- `proofs-without-words/` contains proofs without words and the CMJ and MM
  proposals.
- `puzzles/` contains the Nurikabe and Sudoku work.

Problem documents are grouped by their original file identifier within
publisher-specific folders. Individual documents are generally kept beside
their source and any assets they need. Original `.tex` and available `.pdf`
files are retained. The Sudoku directory also preserves both source files,
`sudoku.tex` and `try.tex`.

## Building

Compile a document from its folder with a LaTeX toolchain, for example:

```text
latexmk -pdf amm12345.tex
```

Replace the example with the source filename in that folder. Some documents
use publisher-specific LaTeX classes or packages (including `college-math-j`
and `mathmag`); obtain and install those from an authorized source before
building the corresponding proposal.

## Git and publication

LaTeX build byproducts are excluded in `.gitignore`; source files and existing
PDFs are kept.