---
name: overleaf
description: Writing into an Overleaf paper that is cloned as git repo inside the current project (data/overleaf/<ID>/) - text, figures, tables, references. Use whenever the user says "write to overleaf", "put in overleaf", "add to the paper / manuscript / overleaf", or asks to add a figure, table, section or citation to the paper. Always pull (merge the user's online edits) before changing anything, and commit + push right after the change so it shows on overleaf.com.
---

# Overleaf projects

## Where the paper lives

- Every project has a `data/` folder; the Overleaf paper is a git clone in **`<project>/data/overleaf/<ID>/`**, `<ID>` the
  Overleaf project id (the part after `overleaf.com/project/`), remote `origin = https://git.overleaf.com/<ID>`.
- Find it: `ls <project>/data/overleaf/`. One folder: that is the paper. Several: use the one the user names (id or title,
  `grep -l '\\title' <folder>/*.tex`); unclear: ask which one. None: ask for the project id, then
  `git clone https://git.overleaf.com/<ID> <project>/data/overleaf/<ID>`.
- `data/` is git-ignored in the project: the paper is its own git repo. Never add it to the project's repo, never copy
  project code into the paper repo.
- The main file: the `.tex` with `\documentclass` (e.g. `main.tex`, `midl-fullpaper.tex`); the bibliography: the file named in
  `\bibliography{...}` / `\addbibresource{...}`.

## What "write to overleaf" means

- **"write / put / add to overleaf", "in the paper", "add this figure / table to the paper"**: change the files in the
  paper repo directly, then commit and push (below). The result is online; say so with the link.
- **"draft", "show me", "write a paragraph" (no Overleaf named)**: answer in the chat only; do not touch the paper repo.
  Offer to put it in Overleaf.
- Unsure which: ask once ("in Overleaf, or here first?").

## Every change: pull, change, compile, commit, push

1. **Pull first, always** (the user edits online too):
   `git -C <paper> status --short` (local leftovers: show them, ask), then `git -C <paper> pull --no-rebase`.
   A merge conflict: show the conflicting lines, ask which to keep; never force, never `reset --hard`, never discard the
   user's online edits.
2. **Change** only what was asked, in the user's style (their macros, citation command, tense, British / American
   spelling); small diffs, no reformatting of untouched text.
3. **Compile check** if LaTeX is installed (`latexmk -pdf -interaction=nonstopmode` in a copy in a temp folder, not in
   the repo: no build files in the repo): no new errors, no undefined citations / references. No LaTeX: say it was not
   compiled.
4. **Commit and push right away** (the user's standing permission for the paper repo only):
   `git -C <paper> add <changed files>`, `git -C <paper> commit -m "<what changed>"`, `git -C <paper> push`.
   A rejected push (someone edited online meanwhile): pull again, merge, push again. Then report: the files changed,
   the commit, the link `https://www.overleaf.com/project/<ID>` (Overleaf recompiles on reload).

## Text

- Into the right `\section` / place; keep `\cite` keys valid.
- Claims about the project's own results: from the actual result files (tables, logs), with the numbers checked;
  flag any sentence of the paper the new results contradict (e.g. the abstract).

## Figures

- Make the figure in the project as usual (the project's figure folder, e.g. `data/figures/<topic>/`), then **copy** it to
  `<paper>/figures/<name>.pdf` (vector) or `.png` (300 dpi); stable, descriptive file names (re-running replaces it).
- Insert `\begin{figure}...\includegraphics[width=\linewidth]{figures/<name>}...\caption{...}\label{fig:<name>}\end{figure}`
  and reference it in the text (`Figure~\ref{fig:<name>}`). Fonts readable at the printed width; no huge files (> 5 MB).

## Tables

- From the project's result files (csv / xlsx), never typed by hand: a LaTeX `tabular` (booktabs: `\toprule`, `\midrule`,
  `\bottomrule`; best bold, second underlined if the project does that), mean ± std where there are seeds / folds,
  units in the header, the same rounding as the text.
- Put it in `<paper>/tables/<name>.tex` and `\input{tables/<name>}` it (regenerating replaces the file, the main text
  stays clean); caption + `\label{tab:<name>}`.

## References

- Only real references: from the user's Zotero library (zotero MCP: search, then export BibTeX), a DOI, or the user.
  Never invent a citation; a claim without a source: write `% TODO cite` and say so.
- Add new entries to the paper's `.bib` (keys as exported; no duplicates: check the key and the title first).

## Credentials

- Overleaf git asks for a git authentication token (Overleaf: Account settings -> Git integration), stored by the user's
  git credential helper. Never print it, never put it in a URL, a commit or a log. A failing login: tell the user to
  renew the token; do not work around it.
