const vscode = require('vscode');
const { spawn } = require('node:child_process');
const { stat } = require('node:fs/promises');
const path = require('node:path');
const readline = require('node:readline');
const { setTimeout: delay } = require('node:timers/promises');

const launcher = '.vscode/q2-preview.sh';
const origin = 'http://127.0.0.1:4200';
const modes = [
  { label: 'HTML on Save', args: ['--to', 'html'] },
  { label: 'Typst PDF', args: ['--to', 'typst'] },
  { label: 'Collaborative Editor', description: 'writes edits to paper.qmd', args: ['--ui', 'editor', '--allow-edit'] },
];
let active;

function stop(session = active) {
  if (!session || active !== session) return;
  active = undefined;
  session.abort.abort();
  session.panel?.dispose();
  if (session.child.pid && session.child.exitCode === null && session.child.signalCode === null) {
    // The launcher is a Bash pipeline in Codespaces. Stop q2 and Bash together.
    try { process.kill(-session.child.pid, 'SIGINT'); } catch (error) {
      if (error.code !== 'ESRCH') throw error;
    }
  }
}

async function waitForPreview(signal) {
  for (let attempt = 0; attempt < 30 && !signal.aborted; attempt++) {
    try {
      const response = await fetch(origin, { signal: AbortSignal.any([signal, AbortSignal.timeout(500)]) });
      await response.body?.cancel();
      if (response.ok) return true;
    } catch { /* q2 can print the URL just before it listens. */ }
    await delay(100, undefined, { signal });
  }
  return false;
}

function showPreview(session, mode, url) {
  const previewOrigin = new URL(url).origin;
  const attr = url.replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;');
  // Let the nested q2 page run scripts; the wrapper's CSP disallows its own.
  const panel = vscode.window.createWebviewPanel('q2Sandbox.preview', `Q2: ${mode.label}`, vscode.ViewColumn.Beside, {
    enableScripts: true,
    localResourceRoots: [],
  });
  session.panel = panel;
  panel.onDidDispose(() => stop(session));
  panel.webview.html = `<!doctype html>
<meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; frame-src ${previewOrigin}; style-src 'unsafe-inline'">
<style>html, body { margin: 0; padding: 0; height: 100%; } iframe { display: block; width: 100%; height: 100%; border: 0; }</style>
<iframe title="Quarto 2 live preview" src="${attr}" sandbox="allow-scripts allow-forms allow-same-origin allow-downloads"></iframe>`;
}

function activate(context) {
  const output = vscode.window.createOutputChannel('Q2 Sandbox Preview');
  context.subscriptions.push(output,
    vscode.commands.registerCommand('q2Sandbox.stopPreview', () => stop()),
    vscode.commands.registerCommand('q2Sandbox.startPreview', async () => {
      if (active) {
        active.panel?.reveal();
        vscode.window.showInformationMessage('A Q2 preview is already running. Stop it to change modes.');
        return;
      }
      const editor = vscode.window.activeTextEditor;
      const root = (editor && vscode.workspace.getWorkspaceFolder(editor.document.uri))?.uri.fsPath
        ?? vscode.workspace.workspaceFolders?.[0]?.uri.fsPath;
      if (!root || process.platform === 'win32' || !(await stat(path.join(root, launcher)).catch(() => undefined))?.isFile()) {
        vscode.window.showErrorMessage('Open the sandbox folder in Codespaces, macOS, or Linux to use this launcher.');
        return;
      }
      const mode = await vscode.window.showQuickPick(modes, { placeHolder: 'Choose a Quarto 2 live preview' });
      if (!mode || active) return;
      const abort = new AbortController();
      const child = spawn('bash', [launcher, ...mode.args], { cwd: root, detached: true, stdio: ['ignore', 'pipe', 'pipe'] });
      const session = { child, abort, panel: undefined };
      active = session;
      output.clear();
      const failed = async (message) => {
        if (active !== session) return;
        stop(session);
        if (await vscode.window.showErrorMessage(message, 'Show Output') === 'Show Output') output.show();
      };
      child.once('error', (error) => void failed(`Could not start Q2: ${error.message}`));
      child.once('close', (code) => void failed(`Q2 preview stopped (exit ${code ?? 'by signal'}).`));
      child.stderr.on('data', (data) => output.append(data.toString()));
      let opening = false;
      readline.createInterface({ input: child.stdout }).on('line', async (line) => {
        output.appendLine(line);
        const url = /^\s*→ (https?:\/\/\S+)$/.exec(line)?.[1];
        if (!url || opening || active !== session) return;
        opening = true;
        try {
          if (await waitForPreview(abort.signal)) {
            if (active === session) showPreview(session, mode, url);
          } else {
            void failed('Q2 did not start listening on port 4200.');
          }
        } catch (error) {
          if (!abort.signal.aborted) void failed(`Could not open the Q2 preview: ${error.message}`);
        }
      });
    }));
}

exports.activate = activate;
exports.deactivate = () => stop();
