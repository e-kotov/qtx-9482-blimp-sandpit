# qtx-9482-blimp-sandpit

Temporary sandbox for testing **Quarto 1 (`quarto` 1.11.9)** and **Quarto 2 (`q2` 2.0.54)** side-by-side with Typst PDF (`paper.qmd` + `references.bib`) across GitHub Codespaces, VS Code, and Positron.

The devcontainer installs both `quarto` (Q1) and `q2` (Q2), puts `typst` and `pandoc` (3.15) on `PATH` for `q2`, forwards port `4200`, and routes `q2 preview` straight into VS Code's built-in **Simple Browser** (`workbench.externalUriOpeners` → `simpleBrowser.open`).

## Quick start (Codespaces / VS Code)

Press `Cmd/Ctrl+Shift+B` to choose a preview task (opens in a split Simple Browser tab beside `paper.qmd`), or run in the terminal:

### Quarto 2 (`q2`) — live auto-updating preview

- **Live Typst PDF preview (auto-recompiles in pdf.js):**
  ```bash
  q2 preview paper.qmd --port 4200 --browser "$BROWSER"
  ```
- **Live HTML preview (updates in-place as you edit):**
  ```bash
  q2 preview paper.qmd --to html --port 4200 --browser "$BROWSER"
  ```
- **In-browser collaborative editor (Monaco + live preview; `--allow-edit` writes back to disk):**
  ```bash
  q2 preview paper.qmd --ui editor --allow-edit --port 4200 --browser "$BROWSER"
  ```
- **End-to-end encrypted P2P live share (Automerge + iroh):**
  ```bash
  q2 preview paper.qmd --share --ui editor --port 4200 --browser "$BROWSER"
  ```
  (Add `--allow-edit` only if guests should be able to save edits to disk.)

### Quarto 1 (`quarto`) — split PDF tab workflow

1. Run `Q1: Watch Typst PDF on Save (split PDF tab)` (`quarto preview paper.qmd --to typst --no-serve`).
2. Open `paper.pdf` in a split editor tab beside `paper.qmd`.
3. Save `paper.qmd` (`Cmd/Ctrl+S`) to auto-rebuild `paper.pdf`.
