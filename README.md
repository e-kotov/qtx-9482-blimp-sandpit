# qtx-9482-blimp-sandpit

Temporary sandbox for testing **Quarto 1 (`quarto` 1.11.9)** and **Quarto 2 (`q2` 2.0.54)** side-by-side with Typst PDF (`paper.qmd` + `references.bib`) across GitHub Codespaces, VS Code, and Positron.

The devcontainer installs both `quarto` (Q1) and `q2` (Q2), puts `typst` and `pandoc` (3.15) on `PATH` for `q2`, and forwards port `4200`.

## Quarto 2 (`q2`) — live preview in Codespaces / VS Code

### Open automatically beside the editor (one-time setup)

In the Codespace terminal, pull the current sandbox and install its [preview extension](https://github.com/e-kotov/qtx-9482-blimp-sandpit/releases/tag/q2-preview-v0.1.0):

```bash
git pull --ff-only
curl -fL https://github.com/e-kotov/qtx-9482-blimp-sandpit/releases/download/q2-preview-v0.1.0/q2-sandbox-preview-0.1.0.vsix -o /tmp/q2-sandbox-preview-0.1.0.vsix &&
  code --install-extension /tmp/q2-sandbox-preview-0.1.0.vsix
```

Open `paper.qmd`, then run **Q2 Sandbox: Start Live Preview** from the Command Palette and pick a mode. The extension starts the server and opens the full preview URL beside the source. Close the preview pane or run **Q2 Sandbox: Stop Live Preview** before switching modes. No container rebuild is needed; if the new command is missing after installing, run **Developer: Reload Window**. Keep port `4200` forwarded and private. If VS Code Web cannot embed the private URL, use the URL in the **Q2 Sandbox Preview** Output channel in a regular browser tab.

### Open manually (no extension required)

1. In `paper.qmd`, press `Cmd/Ctrl+Shift+B` and choose **Q2: Live Preview — HTML on Save** or **Q2: Live Preview — Typst PDF**. To type directly into Quarto’s browser editor instead, choose **Q2: Collaborative Editor UI** (this writes edits to `paper.qmd`).
2. Copy the **full URL** printed in the task terminal. In the Command Palette (`Cmd/Ctrl+Shift+P`), run **Simple Browser: Show** and paste it. If needed, use **View: Move Editor into Next Group** to place the preview beside your source. The task does not open a browser tab on its own.
3. Edit `paper.qmd` and save to update the viewer. In the collaborative editor, try editing in its own source pane to see updates as you type.

The tasks share port `4200`. Stop the current task before switching modes. Keep the port private and, if it is missing from **Ports**, forward `4200` there. If the private URL cannot load inside VS Code Web, open the same full URL in a regular browser tab or use VS Code Desktop connected to the Codespace.

**Editor URL:** Keep the entire `/#/share/…` fragment printed for the current run. Opening only the port’s root from **Ports** shows Quarto Hub’s empty project list, not `paper.qmd`. The viewer URLs similarly include `?page=paper.qmd` to select the document. The HTML preview omits the Typst-only Lua word count.

You can also run the same commands in the terminal from the repo root:

```bash
bash .vscode/q2-preview.sh --to html
bash .vscode/q2-preview.sh --to typst
bash .vscode/q2-preview.sh --ui editor --allow-edit
bash .vscode/q2-preview.sh --share --ui editor
```

The last command explicitly starts a peer-to-peer share and prints a separate join string; only give it to intended collaborators.

### Quarto 1 (`quarto`) — split PDF tab workflow

1. Run `Q1: Watch Typst PDF on Save (split PDF tab)` (`quarto preview paper.qmd --to typst --no-serve`).
2. Open `paper.pdf` in a split editor tab beside `paper.qmd`.
3. Save `paper.qmd` (`Cmd/Ctrl+S`) to auto-rebuild `paper.pdf`.
