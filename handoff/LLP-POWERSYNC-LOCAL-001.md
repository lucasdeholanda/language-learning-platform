# LLP-POWERSYNC-LOCAL-001 — Phase B OPFS Browser Evaluation

**Replacement handoff — revision 2**  
**Status:** Approved to execute by Lucas for Phase B only.  
**Target branch:** `design/v0-plan-revision-2`  
**Repository:** `lucasdeholanda/language-learning-platform`  
**Execution shell:** Windows PowerShell 5.1  
**Working location:** Disposable directory under the current user's TEMP directory.  
**Repository mutations:** None.  
**Phase C:** Not authorized.

This document replaces the earlier chat handoff. Execute only the commands and manual checks below. Do not improvise, broaden scope, repair failures, or continue after a stop condition.

## 1. Approval and bounded permissions

Lucas approved Phase B (PowerSync OPFS persistence/browser evaluation). Lucas separately clarified that installs necessary to run this task are allowed only when they are not dangerous and are free.

**The only approved package installation** is a local npm install, inside the new disposable temp directory, of exactly:

- `@powersync/web@2.7.2`
- `vite@7.2.2`

This is a public npm registry operation and a non-global installation. npm will also resolve and install the transitive dependencies declared by those two pinned packages; that automatic dependency tree is part of the approved install. Do not add any other direct dependency or manually install an extra package. Do not use `npx` to download or execute packages.

Not approved:
- Global installs or changes to system PATH.
- Installing, upgrading, or changing Node.js, npm, browsers, browser drivers, or system software.
- Paid software, paid services, accounts, cloud resources, or subscriptions.
- PowerSync Service, backend, API, database server, Docker, PostgreSQL, JWT, or authentication setup.
- CI, GitHub Actions, commits, pushes, branch changes, repository edits, or Git operations.
- LAN binding, firewall changes, system/browser policy changes, storage clearing, quota exhaustion, or destructive cleanup.
- Any package/version beyond the two exact pins above.

Node.js and npm must already be installed. If absent, or if Node is below 20.19.0, stop and report. Do not install or upgrade them.

## 2. Objective

Evaluate local browser persistence for three PowerSync Web SDK storage selections:

1. Explicit `WASQLiteVFS.SimpleOpfsVFS`
2. Explicit `WASQLiteVFS.OPFSCoopSyncVFS`
3. `vfs: 'auto'`

Use synthetic probe records only. Establish whether committed records survive page reload and full browser-process restart, whether writes work offline after the app has loaded, and whether there is observable OPFS storage evidence.

PowerSync local-only mode is intentional: **the harness must never call `connect()`**. No PowerSync Service endpoint or authentication is involved.

## 3. Fixed boundaries

- Scratch directory: `$env:TEMP\llp-phase-b-opfs-20261222`
- HTTP bind address: `127.0.0.1` only
- HTTP port: `4179`, strict (fail if occupied)
- Package versions: exactly as listed in section 1
- Browser test data: synthetic UUIDs and SHA-256 hashes only
- Browser candidates: Chrome, Edge, Firefox, if already installed
- Mobile Safari and Android Chrome: not tested by this desktop-only loopback harness
- Private browsing: capability/error observation only; never a durable-persistence pass
- Quota failure: not simulated; do not fill storage or alter browser quotas
- Multi-tab: test only where the browser and selected VFS permit safe observation; report unsupported or inconclusive rather than forcing it

The scratch directory must not already exist. If it exists, stop and preserve it. Do not delete or overwrite it.

## 4. Preflight — run exactly

Open Windows PowerShell 5.1. Do not run this from a repository directory as a working directory requirement; the script changes only into the dedicated temp path after verifying it is new.

```powershell
$ErrorActionPreference = 'Stop'

$requiredNodeMajor = 20
$requiredNodeMinor = 19
$target = Join-Path $env:TEMP 'llp-phase-b-opfs-20261222'

if ([string]::IsNullOrWhiteSpace($env:TEMP)) {
  throw 'STOP: TEMP is not defined.'
}
if (Test-Path -LiteralPath $target) {
  throw "STOP: scratch directory already exists; preserve it: $target"
}

$nodeCommand = Get-Command node -ErrorAction SilentlyContinue
$npmCommand = Get-Command npm -ErrorAction SilentlyContinue
if (-not $nodeCommand -or -not $npmCommand) {
  throw 'STOP: Node.js and npm must already be installed. No installation is authorized.'
}

$nodeVersionText = (& node --version)
if ($LASTEXITCODE -ne 0) { throw 'STOP: node --version failed.' }
$nodeVersionText = ($nodeVersionText | Out-String).Trim()
if ($nodeVersionText -notmatch '^v(\d+)\.(\d+)\.(\d+)') {
  throw "STOP: cannot parse Node version: $nodeVersionText"
}
$nodeMajor = [int]$Matches[1]
$nodeMinor = [int]$Matches[2]
if (($nodeMajor -lt $requiredNodeMajor) -or
    (($nodeMajor -eq $requiredNodeMajor) -and ($nodeMinor -lt $requiredNodeMinor))) {
  throw "STOP: Node $nodeVersionText is below required v20.19.0. Do not upgrade/install."
}

$npmVersionText = (& npm --version)
if ($LASTEXITCODE -ne 0) { throw 'STOP: npm --version failed.' }

Write-Output "PREFLIGHT_OK"
Write-Output "Node: $nodeVersionText"
Write-Output "npm: $(($npmVersionText | Out-String).Trim())"
Write-Output "Scratch: $target"
```

Expected: `PREFLIGHT_OK` with installed Node/npm versions. If any check fails, stop. Do not create the directory or install anything.

## 5. Create the isolated harness and install the two pinned packages

This step creates files only under the scratch directory. The npm command contacts the public npm registry. No global installation is performed.

```powershell
$ErrorActionPreference = 'Stop'
$target = Join-Path $env:TEMP 'llp-phase-b-opfs-20261222'

if (Test-Path -LiteralPath $target) {
  throw "STOP: scratch directory appeared after preflight; preserve it: $target"
}

New-Item -ItemType Directory -Path $target | Out-Null
Set-Location -LiteralPath $target

@'
{
  "name": "llp-phase-b-opfs-evaluation",
  "private": true,
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite"
  },
  "dependencies": {
    "@powersync/web": "2.7.2",
    "vite": "7.2.2"
  }
}
'@ | Set-Content -LiteralPath 'package.json' -Encoding UTF8

@'
<!doctype html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>LLP Phase B OPFS evaluation</title>
</head>
<body>
  <main>
    <h1>LLP Phase B — OPFS evaluation</h1>
    <p>Local-only synthetic-data test. No sync connection is configured.</p>
    <label for="strategy">Storage strategy</label>
    <select id="strategy">
      <option value="simple">SimpleOpfsVFS</option>
      <option value="coop">OPFSCoopSyncVFS</option>
      <option value="auto">auto</option>
    </select>
    <button id="open">Open database / inspect</button>
    <button id="write">Write next probe</button>
    <button id="verify">Verify rows and hashes</button>
    <button id="opfs">Inspect OPFS root</button>
    <pre id="output" aria-live="polite"></pre>
  </main>
  <script type="module" src="/src/main.js"></script>
</body>
</html>
'@ | Set-Content -LiteralPath 'index.html' -Encoding UTF8

New-Item -ItemType Directory -Path 'src' | Out-Null

@'
import {
  column,
  PowerSyncDatabase,
  Schema,
  Table,
  WASQLiteVFS
} from '@powersync/web';

const output = document.querySelector('#output');
const strategySelect = document.querySelector('#strategy');
const schema = new Schema({
  phase_b_probe: new Table({
    cycle: column.integer,
    digest: column.text,
    created_at: column.text,
    strategy: column.text
  })
});

const strategyConfig = {
  simple: {
    label: 'SimpleOpfsVFS',
    vfs: WASQLiteVFS.SimpleOpfsVFS
  },
  coop: {
    label: 'OPFSCoopSyncVFS',
    vfs: WASQLiteVFS.OPFSCoopSyncVFS
  },
  auto: {
    label: 'auto',
    vfs: 'auto'
  }
};

let db = null;
let openedStrategy = null;
let operationBusy = false;

function log(message, value) {
  const line = value === undefined
    ? String(message)
    : String(message) + '\n' + JSON.stringify(value, null, 2);
  output.textContent += line + '\n';
}

function setBusy(value) {
  operationBusy = value;
  for (const button of document.querySelectorAll('button')) {
    button.disabled = value;
  }
}

function makeDatabase(strategyKey) {
  const selected = strategyConfig[strategyKey];
  if (!selected) throw new Error('Unknown storage strategy.');

  // Unique filename per strategy. Never reuse one database file across VFS types.
  const dbFilename = 'llp-phase-b-' + strategyKey + '-20261222.db';

  return new PowerSyncDatabase({
    schema,
    database: {
      dbFilename,
      vfs: selected.vfs
    }
  });
}

async function ensureOpen() {
  const strategyKey = strategySelect.value;
  if (db && openedStrategy === strategyKey) return db;

  if (db) {
    // Close the previous handle before opening another strategy.
    await db.close();
    db = null;
    openedStrategy = null;
  }

  db = makeDatabase(strategyKey);
  openedStrategy = strategyKey;

  // First query initializes the local database and schema.
  await db.getAll('SELECT id, cycle, digest, created_at, strategy FROM phase_b_probe LIMIT 0');
  log('DATABASE_OPENED', {
    strategy: strategyConfig[strategyKey].label,
    databaseFilename: 'llp-phase-b-' + strategyKey + '-20261222.db',
    connectedToPowerSyncService: false
  });
  return db;
}

async function sha256(text) {
  const bytes = new TextEncoder().encode(text);
  const digest = await crypto.subtle.digest('SHA-256', bytes);
  return Array.from(new Uint8Array(digest))
    .map((byte) => byte.toString(16).padStart(2, '0'))
    .join('');
}

async function writeProbe() {
  const database = await ensureOpen();
  const strategyKey = strategySelect.value;
  const rows = await database.getAll(
    'SELECT cycle FROM phase_b_probe WHERE strategy = ? ORDER BY cycle',
    [strategyKey]
  );
  const cycle = rows.length + 1;
  const payload = [
    'LLP-PHASE-B',
    strategyKey,
    String(cycle),
    'synthetic-record-only'
  ].join('|');
  const digest = await sha256(payload);
  const id = crypto.randomUUID();

  await database.execute(
    'INSERT INTO phase_b_probe (id, cycle, digest, created_at, strategy) VALUES (?, ?, ?, ?, ?)',
    [id, cycle, digest, new Date().toISOString(), strategyKey]
  );

  const stored = await database.get(
    'SELECT id, cycle, digest, created_at, strategy FROM phase_b_probe WHERE id = ?',
    [id]
  );

  if (!stored || stored.digest !== digest || stored.cycle !== cycle) {
    throw new Error('Write verification failed immediately after insert.');
  }

  log('PROBE_WRITTEN', {
    strategy: strategyConfig[strategyKey].label,
    cycle,
    id,
    sha256: digest
  });
}

async function verifyRows() {
  const database = await ensureOpen();
  const strategyKey = strategySelect.value;
  const rows = await database.getAll(
    'SELECT id, cycle, digest, created_at, strategy FROM phase_b_probe WHERE strategy = ? ORDER BY cycle',
    [strategyKey]
  );

  let allValid = true;
  const checks = [];
  for (const row of rows) {
    const payload = [
      'LLP-PHASE-B',
      strategyKey,
      String(row.cycle),
      'synthetic-record-only'
    ].join('|');
    const expected = await sha256(payload);
    const valid = expected === row.digest;
    if (!valid) allValid = false;
    checks.push({
      cycle: row.cycle,
      id: row.id,
      hashValid: valid,
      createdAt: row.created_at
    });
  }

  log('ROW_VERIFICATION', {
    strategy: strategyConfig[strategyKey].label,
    rowCount: rows.length,
    expectedCycles: '1 through 5 for a complete run',
    allHashesValid: allValid,
    cyclesContiguous: rows.every((row, index) => row.cycle === index + 1),
    rows: checks
  });
}

async function inspectOpfs() {
  if (!navigator.storage || typeof navigator.storage.getDirectory !== 'function') {
    log('OPFS_UNAVAILABLE', {
      evidence: 'navigator.storage.getDirectory is not available in this browser context'
    });
    return;
  }

  const root = await navigator.storage.getDirectory();
  const entries = [];
  for await (const [name, handle] of root.entries()) {
    entries.push({ name, kind: handle.kind });
  }

  const selectedKey = strategySelect.value;
  const expectedPrefix = 'llp-phase-b-' + selectedKey + '-20261222';
  const related = entries.filter((entry) => entry.name.includes(expectedPrefix));

  log('OPFS_ROOT_INSPECTION', {
    strategy: strategyConfig[selectedKey].label,
    rootEntryCount: entries.length,
    entries,
    entriesMatchingDatabaseName: related,
    note: 'A matching OPFS entry is useful evidence, but absence or opaque filenames is inconclusive. Do not infer OPFS persistence from SDK initialization alone.'
  });
}

document.querySelector('#open').addEventListener('click', async () => {
  if (operationBusy) return;
  setBusy(true);
  try {
    await ensureOpen();
    await inspectOpfs();
  } catch (error) {
    log('ERROR_OPEN', { name: error?.name, message: error?.message, stack: error?.stack });
  } finally {
    setBusy(false);
  }
});

document.querySelector('#write').addEventListener('click', async () => {
  if (operationBusy) return;
  setBusy(true);
  try {
    await writeProbe();
  } catch (error) {
    log('ERROR_WRITE', { name: error?.name, message: error?.message, stack: error?.stack });
  } finally {
    setBusy(false);
  }
});

document.querySelector('#verify').addEventListener('click', async () => {
  if (operationBusy) return;
  setBusy(true);
  try {
    await verifyRows();
  } catch (error) {
    log('ERROR_VERIFY', { name: error?.name, message: error?.message, stack: error?.stack });
  } finally {
    setBusy(false);
  }
});

document.querySelector('#opfs').addEventListener('click', async () => {
  if (operationBusy) return;
  setBusy(true);
  try {
    await inspectOpfs();
  } catch (error) {
    log('ERROR_OPFS', { name: error?.name, message: error?.message, stack: error?.stack });
  } finally {
    setBusy(false);
  }
});

strategySelect.addEventListener('change', () => {
  log('STRATEGY_CHANGED', strategyConfig[strategySelect.value].label);
});

log('HARNESS_READY', {
  userAgent: navigator.userAgent,
  secureContext: window.isSecureContext,
  origin: window.location.origin,
  opfsApiAvailable: Boolean(navigator.storage && navigator.storage.getDirectory),
  note: 'No connect() call exists in this harness.'
});
'@ | Set-Content -LiteralPath 'src/main.js' -Encoding UTF8

# This is the sole package installation command permitted by the approval.
npm install --save-exact @powersync/web@2.7.2 vite@7.2.2 --cache .npm-cache --no-audit --no-fund
if ($LASTEXITCODE -ne 0) { throw "STOP: approved npm install failed with exit code $LASTEXITCODE" }

$package = Get-Content -LiteralPath 'package.json' -Raw | ConvertFrom-Json
if ($package.dependencies.'@powersync/web' -ne '2.7.2' -or
    $package.dependencies.vite -ne '7.2.2') {
  throw 'STOP: package.json does not contain the exact approved versions.'
}

$installedPowerSync = (& npm ls @powersync/web --depth=0)
if ($LASTEXITCODE -ne 0) { throw 'STOP: cannot verify installed PowerSync package.' }
$installedVite = (& npm ls vite --depth=0)
if ($LASTEXITCODE -ne 0) { throw 'STOP: cannot verify installed Vite package.' }

Write-Output 'HARNESS_CREATED_AND_PINNED_INSTALL_VERIFIED'
Write-Output $installedPowerSync
Write-Output $installedVite
Write-Output "Scratch: $target"
```

If npm reports an install error, unexpected package, version mismatch, or asks to install additional software, stop. Do not attempt a workaround. Keep the scratch directory intact and report the complete output.

## 6. Start the local harness

Run in the same PowerShell session, from the scratch directory:

```powershell
$ErrorActionPreference = 'Stop'
$target = Join-Path $env:TEMP 'llp-phase-b-opfs-20261222'
Set-Location -LiteralPath $target

npm run dev -- --host 127.0.0.1 --port 4179 --strictPort
```

Leave this process running. It must report a loopback URL using port 4179. If the port is occupied, or Vite proposes a different port/address, stop the server and report. Do not change the port or bind address.

Open the displayed loopback URL in an already-installed browser. Do not expose the server to the LAN.

## 7. Browser test protocol

Run the matrix separately in each already-installed desktop browser: Chrome, Edge, and Firefox. Do not install a browser or driver. Record browser name, exact version, OS version, and date/time.

For each browser, test each of the three strategies separately. Use a fresh browser profile only if one already exists and can be used without changing browser configuration; otherwise use the normal profile. Do not clear site data or existing browser storage.

### 7.1 Five persistence cycles per strategy

For each strategy:

1. Select the strategy in the page.
2. Click **Open database / inspect**. Save the output and inspect the OPFS evidence.
3. Click **Write next probe** exactly five times. Confirm cycles 1–5 are reported, each with a SHA-256 digest.
4. Click **Verify rows and hashes**. Confirm 5 rows, all hashes valid, and contiguous cycles.
5. Reload the page normally. Re-select the same strategy, click **Open database / inspect**, then **Verify rows and hashes**. All five records must remain.
6. Close every window of that browser completely. Confirm the browser process has exited using ordinary OS observation; do not kill processes forcibly.
7. Reopen the same browser and same loopback page. Select the same strategy, open, and verify again. All five records must remain.
8. Record OPFS root evidence again. A strategy only qualifies as OPFS-backed if the browser evidence supports that the selected database is actually stored in OPFS. Do not treat IndexedDB, in-memory fallback, SDK initialization, or a successful SQL query alone as proof of OPFS.
9. Repeat for the next strategy, using its own distinct database filename.

If the browser's OPFS filenames are opaque and cannot be associated with the database, mark storage backend evidence **INCONCLUSIVE**. Do not infer a pass.

### 7.2 Offline write check

For each browser/strategy combination that opened successfully:

1. Load the app and open the selected database while online.
2. In DevTools, enable the browser's built-in Offline network condition. Do not change any other setting.
3. Return to the page without reloading.
4. Click **Write next probe** once.
5. Click **Verify rows and hashes**. Confirm the new row and all prior rows are present and hashes valid.
6. Restore the DevTools network condition to Online immediately.
7. Record the result.

Do not reload while offline. If DevTools is unavailable or its offline control is unclear, mark this check NOT RUN. Do not use external websites or network testing services.

### 7.3 Multi-tab observation

Where safe and supported, open the same loopback page in a second tab in the same browser profile, select the same strategy, and verify that both tabs can open and read the same database. Do not run simultaneous writes. Close the second tab normally.

If either tab hangs, reports locking errors, or causes the first tab to fail, record the exact evidence and stop testing that browser/strategy. Do not repeatedly refresh or attempt recovery. If the browser does not support the needed worker/storage behavior, mark NOT RUN with reason.

### 7.4 Private browsing observation

Only if the browser offers private browsing without installing or changing settings, open the loopback page in a private window and attempt **Open database / inspect** once for each strategy. Record whether OPFS is available or denied. Do not write records in private mode. Do not count private-mode behavior as a durable persistence test.

### 7.5 Not tested

- iOS Safari and Android Chrome are explicitly outside this local loopback desktop task.
- Storage quota exhaustion/failure is not simulated.
- Browser crash recovery is not tested.
- No cross-device sync or PowerSync Service behavior is tested.

## 8. Acceptance criteria

Assess each browser/strategy pair independently.

**Persistence PASS requires all of:**
- Five synthetic records are written successfully.
- All five survive a normal page reload.
- All five survive complete browser-process exit and restart.
- All five SHA-256 hashes validate after each restart.
- Cycle sequence remains exactly 1–5 without missing or duplicate rows.
- No unexplained database-open, corruption, locking, worker, or storage errors.

**OPFS backend PASS additionally requires:**
- Evidence supports that the selected database is actually stored in OPFS.
- It is not an IndexedDB or in-memory fallback.
- For `auto`, successful initialization is not enough: it passes OPFS only if OPFS is positively evidenced. If `auto` falls back to memory, classify OPFS persistence as FAIL even if the app can write/read during one page lifetime.

**Offline PASS requires:**
- After initial load and database open, one new write succeeds with DevTools Offline.
- The row and hashes verify before restoring Online.

**Multi-tab** is reported separately; it is not required for the core persistence PASS, but any reproducible failure must be reported.

Overall task result:
- **PASS:** all tested desktop browser/strategy combinations meet persistence and OPFS evidence criteria; offline results are reported; no unexplained errors.
- **CONDITIONAL:** core results are good but one or more browser/strategy combinations are unavailable, inconclusive, or NOT RUN; mobile remains unverified.
- **FAIL:** data loss, corruption, hash mismatch, a false OPFS claim, or an unexplained failure prevents acceptance.

Do not claim broad browser compatibility from a single browser. Mobile Safari and Android Chrome remain unverified regardless of desktop results.

## 9. Stop conditions

Stop the current test immediately and do not continue to another strategy/browser if any of these occurs:

- Any previously committed probe record disappears after reload or browser restart.
- Any SHA-256 mismatch, duplicate/missing cycle, or corrupted record appears.
- A VFS selection fails to open or reports database corruption.
- A worker, lock, or database error leaves the app/browser in an uncertain state.
- The app contacts any non-loopback network endpoint.
- The server binds to anything other than 127.0.0.1:4179.
- npm attempts to install an additional direct dependency, or any package/version not required by the dependency trees of the two approved exact pins.
- Any step requires installing/upgrading Node, npm, a browser, browser driver, global package, paid software, or system component.
- Any step requires changing firewall, browser policy, OS settings, quotas, or unrelated browser configuration.
- The scratch directory unexpectedly exists before creation.
- A command differs from this handoff or produces an unexpected prompt/side effect.
- The execution exceeds 60 minutes of active test time, excluding time waiting for browser restart.

On stop: preserve all files and browser data; do not delete the scratch directory, clear storage, retry, repair, or continue. Capture the exact command/action, full output/error, current browser/strategy, and observed state.

## 10. Cleanup and Git policy

Do not clean up the scratch directory. Leave it intact for inspection.

Do not run any Git command. Do not edit, stage, commit, push, or otherwise modify the repository. Do not publish test results into the repository. Do not run CI or GitHub Actions.

## 11. Required report

Return a concise but complete report containing:

- Task ID: `LLP-POWERSYNC-LOCAL-001`, replacement handoff revision 2.
- Preflight result; Node and npm versions.
- Scratch directory path.
- Exact installed package versions.
- Vite bind address and port.
- Browser name/version and OS version.
- For every browser/strategy pair: open result, write result, reload result, full-process-restart result, row count, hash validity, cycle continuity, and OPFS evidence.
- Offline result for every attempted pair.
- Multi-tab and private-mode observations.
- Any errors with exact messages and relevant console output.
- Checks marked PASS, FAIL, INCONCLUSIVE, or NOT RUN.
- Overall PASS, CONDITIONAL, or FAIL.
- Confirmation that no repository/Git state was changed and no unapproved software was installed.
- Confirmation that the scratch harness remains intact.

## 12. Phase boundary

This task is Phase B only. It does **not** authorize Phase C, authenticated sync, a PowerSync Service connection, backend/API/JWT work, Docker/PostgreSQL work, deployment, or production use. Do not proceed to any of those tasks.
