# LLP-PHASEB-COPYBTN-001B-REV1 — Corrected Patch 1 anchor

Status: corrected patch specification
Supersedes only Patch 1's heading-match instruction in `LLP-PHASEB-COPYBTN-001B.md`. Patches 2–4 and all validation/receipt requirements remain unchanged.
Scope: local scratch harness only; this document is the only repository change in this task. Do not modify application/repository source files.
Target scratch directory: `%TEMP%/llp-phase-b-opfs-20261222`
Vite task: `b55vsz5z4` (already running; hot reload is expected).

## Ruling

The existing heading contains mojibake in place of the intended ASCII hyphen. Preserve its exact existing bytes for this task. Do not repair, normalize, or otherwise edit the heading. Encoding repair is a separate change and is out of scope.

## Corrected Patch 1 — `index.html`

Find the existing `<h1>` element whose text begins with `LLP Phase B` and ends with `OPFS evaluation`. Identify it by those surrounding text portions and its opening/closing `h1` tags. Do not match, copy, or depend on the corrupted characters between those portions.

Immediately after that element's closing `</h1>` tag, insert:

```html
<div>
  <button id="copy-output" type="button">Copy output</button>
  <span id="copy-status" role="status" aria-live="polite"></span>
</div>
```

Do not move or alter the heading, existing explanatory paragraph, selector, or database-operation buttons. If there is not exactly one matching heading element, stop and report the diff; do not choose an alternative anchor.

## Patch 2 — `src/main.js`: element references

Find this existing line near the top:

```javascript
const output = document.querySelector('#output');
```

Immediately after it, insert:

```javascript
const copyOutputButton = document.querySelector('#copy-output');
const copyStatus = document.querySelector('#copy-status');
```

## Patch 3 — `src/main.js`: busy-state scope

Find the existing function:

```javascript
function setBusy(value) {
  operationBusy = value;
  for (const button of document.querySelectorAll('button')) {
    button.disabled = value;
  }
}
```

Replace only the selector string in the query with the database-operation button IDs. The resulting function must be exactly:

```javascript
function setBusy(value) {
  operationBusy = value;
  for (const button of document.querySelectorAll('#open, #write, #verify, #opfs')) {
    button.disabled = value;
  }
}
```

This deliberately leaves the Copy output button enabled while database operations are busy.

## Patch 4 — `src/main.js`: clipboard handler

Find the existing strategy-change listener near the bottom:

```javascript
strategySelect.addEventListener('change', () => {
```

Immediately before that listener, insert this complete handler:

```javascript
copyOutputButton.addEventListener('click', async () => {
  const text = output.textContent;

  copyStatus.textContent = '';

  try {
    if (!navigator.clipboard?.writeText) {
      throw new Error('Clipboard API is unavailable in this browser context.');
    }

    await navigator.clipboard.writeText(text);
    copyStatus.textContent = 'Output copied.';
  } catch (error) {
    copyStatus.textContent = `Copy failed: ${error.message}`;
  }
});
```

Do not add a deprecated clipboard fallback, permission prompt, dependency, or automatic copy behavior. Clipboard writing must remain initiated by the user's direct click.

## Preconditions and execution constraints

- Confirm the scratch harness is the expected Phase B harness.
- Read the current `index.html` and `src/main.js`; do not overwrite either file wholesale.
- If any insertion anchor or existing code differs from the context above, stop and report the diff instead of adapting the patch independently.
- Preserve all existing harness code and browser storage. No installs, cache clearing, browser storage changes, server restart, Git operations in the scratch harness, or repository-source edits.
- Do not restart Vite. Its existing hot reload should update the page.

## Validation

1. Save the two scratch files.
2. Confirm the page reloads without a syntax/runtime error and that **Copy output** appears immediately below the heading.
3. Click **Copy output** once.
4. Confirm the status reads `Output copied.`.
5. Paste into a temporary plain-text editor. Compare the pasted text with the complete current contents of the page's `#output` element, including the final newline if present.
6. If clipboard access fails, report the exact visible `Copy failed: ...` status and any console error. Do not attempt a workaround; stop for review.
7. If convenient during an already-planned database operation, observe that Copy output remains enabled while the four database-operation buttons are disabled. Do not initiate a database operation solely to test this.
8. Test in Chrome, Edge, and Firefox only if those browser sessions are already available and doing so does not disturb the existing test data. Record browser-by-browser results; do not clear data or create new probe records.

## Required receipt

Report as `LLP-PHASEB-COPYBTN-001B: PASS / PARTIAL / FAIL`, including:

- Exact scratch files changed.
- Whether Vite hot reload succeeded without a server restart.
- Button placement and copy status result.
- Paste comparison result.
- Browser coverage and any exact failure message.
- Confirmation that the existing PowerSync/OPFS records were not changed.

Existing record counts to preserve: Chrome 5, Edge 10, Firefox 5. Firefox full browser-restart test `LLP-PHASEB-015` remains DEFERRED. Do not run it as part of this task.
