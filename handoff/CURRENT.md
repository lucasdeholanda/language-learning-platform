protocol_version: "1.13"

turn_id: "LLP-ARCH-001"

next: lucas

repository:
  identity: "lucasdeholanda/language-learning-platform"
  branch: "main"
  expected_base_commit: "430779d8b110cdd6508074988905437c1464c741"

handoff:
  revision: "2.2"
  status: "awaiting_handoff_publication_approval"

execution_policy:
  default_order: "sequential"
  continue_after_failure: false
  network_access: "none"
  ci_execution: "forbidden_without_explicit_approval"

handoff_publication:
  approval:
    status: "pending"
    reference: >
      Lucas must explicitly approve publication of this complete revision
      before Claude applies, commits or pushes it.

  target_file: "handoff/CURRENT.md"
  expected_base_commit: "430779d8b110cdd6508074988905437c1464c741"
  commit_message: "chore: approve LLP-ARCH-001 handoff"
  branch: "main"

  shell: "PowerShell 5.1"

  commands:

    - |
      $ErrorActionPreference = 'Stop'

      $base = '430779d8b110cdd6508074988905437c1464c741'

      $branch = git branch --show-current
      if ($LASTEXITCODE -ne 0) { throw 'Cannot read branch.' }
      if ($branch -ne 'main') { throw "Unexpected branch: $branch" }

      $head = git rev-parse HEAD
      if ($LASTEXITCODE -ne 0) { throw 'Cannot read HEAD.' }
      if ($head -ne $base) { throw "Unexpected HEAD: $head" }

      $status = @(git status --short)
      if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect working tree.' }
      if ($status.Count -ne 0) {
        throw "Working tree must be clean before publication: $($status -join '; ')"
      }

      $target = 'handoff/CURRENT.md'
      if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
        throw "Target file does not exist: $target"
      }

      git diff --check
      if ($LASTEXITCODE -ne 0) { throw 'Whitespace validation failed.' }

      Write-Output "PUBLICATION_PREFLIGHT_OK: $head"

    - |
      $ErrorActionPreference = 'Stop'

      git add -- handoff/CURRENT.md
      if ($LASTEXITCODE -ne 0) { throw 'git add failed.' }

      git diff --cached --check
      if ($LASTEXITCODE -ne 0) { throw 'Staged whitespace validation failed.' }

      $staged = @(git diff --cached --name-only)
      if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect staged paths.' }

      if ($staged.Count -ne 1 -or $staged[0] -ne 'handoff/CURRENT.md') {
        throw "Unexpected staged paths: $($staged -join ', ')"
      }

      git commit -m "chore: approve LLP-ARCH-001 handoff"
      if ($LASTEXITCODE -ne 0) { throw 'Commit failed.' }

      Write-Output 'PUBLICATION_COMMIT_CREATED'

    - |
      $ErrorActionPreference = 'Stop'

      $base = '430779d8b110cdd6508074988905437c1464c741'

      $branch = git branch --show-current
      if ($LASTEXITCODE -ne 0) { throw 'Cannot read branch.' }
      if ($branch -ne 'main') { throw "Unexpected branch: $branch" }

      $head = git rev-parse HEAD
      if ($LASTEXITCODE -ne 0) { throw 'Cannot read HEAD.' }

      $parents = @(git rev-list --parents -n 1 HEAD)
      if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect commit ancestry.' }

      $parts = $parents[0] -split '\s+'
      if ($parts.Count -ne 2 -or $parts[1] -ne $base) {
        throw "HEAD is not exactly one direct child of publication base $base"
      }

      $changed = @(git diff-tree --no-commit-id --name-only -r HEAD)
      if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect publication commit.' }

      if ($changed.Count -ne 1 -or $changed[0] -ne 'handoff/CURRENT.md') {
        throw "Unexpected publication commit contents: $($changed -join ', ')"
      }

      git push origin main
      if ($LASTEXITCODE -ne 0) { throw 'Push failed.' }

      $remote = git ls-remote origin refs/heads/main
      if ($LASTEXITCODE -ne 0) { throw 'Cannot verify origin/main.' }

      $remoteHead = ($remote -split '\s+')[0]
      if ($head -ne $remoteHead) {
        throw "Local/remote mismatch: $head / $remoteHead"
      }

      $status = @(git status --short)
      if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect working tree.' }
      if ($status.Count -ne 0) {
        throw "Working tree is not clean: $($status -join '; ')"
      }

      Write-Output "PUBLICATION_VERIFIED: $head"

  expected_exit_codes:
    - command: 1
      exit_code: 0
    - command: 2
      exit_code: 0
    - command: 3
      exit_code: 0

  timeout:
    seconds: 120

  retry_policy:
    automatic: false
    on_failure: >
      Stop and report exact command, output and exit code.
      Do not retry, repair, amend, force-push or continue.

  permission_category: "external_mutation"

  allowed_paths:
    read:
      - "handoff/CURRENT.md"
    write:
      - "handoff/CURRENT.md"
    forbidden:
      - "All other repository paths"
    external_systems:
      - "origin/main"

  network_requirement: "git push and git ls-remote only"

  expected_side_effects:
    - "Create exactly one commit modifying handoff/CURRENT.md."
    - "Push that commit to origin/main using a normal fast-forward push."
    - "No force-push."
    - "No CI or GitHub Actions execution."

  success_criteria:
    - "Starting branch is main."
    - "Starting HEAD equals the publication base commit."
    - "Working tree was clean before publication."
    - "Only handoff/CURRENT.md is staged and committed."
    - "Publication commit has exactly one parent, the publication base."
    - "Publication commit changes only handoff/CURRENT.md."
    - "origin/main equals local HEAD after push."
    - "Working tree is clean after publication."

  failure_continuation:
    policy: "stop"
    action: >
      Preserve all state. Report exact command, output, exit code,
      current HEAD, origin/main and working-tree status.
      Do not attempt repair or retry without GPT instructions.

tasks:

  - id: "LLP-ARCH-001"
    description: >
      Create the conceptual learner model proposal for the language-learning
      platform. The proposal must establish the conceptual structure,
      terminology, relationships, constraints and unresolved questions
      required by OQ-006.

    approval:
      status: "approved"
      reference: >
        Lucas explicitly approved execution in chat by answering "Sure"
        to: "Do you approve running LLP-ARCH-001 (Conceptual Learner Model,
        OQ-006)?"

    repository: "lucasdeholanda/language-learning-platform"
    expected_branch: "main"

    expected_starting_state:
      publication_base_commit: "430779d8b110cdd6508074988905437c1464c741"
      required_head_relationship: >
        HEAD must be exactly one direct child commit of publication_base_commit.
        That commit must modify only handoff/CURRENT.md.
        origin/main must point to HEAD.
        The working tree must be clean.

    working_directory: >
      C:\Users\lucas\Documents\Projects\language-learning-platform

    shell: "PowerShell 5.1"

    commands:

      - |
        $ErrorActionPreference = 'Stop'

        $base = '430779d8b110cdd6508074988905437c1464c741'

        $branch = git branch --show-current
        if ($LASTEXITCODE -ne 0) { throw 'Cannot read branch.' }
        if ($branch -ne 'main') { throw "Unexpected branch: $branch" }

        $head = git rev-parse HEAD
        if ($LASTEXITCODE -ne 0) { throw 'Cannot read HEAD.' }

        $parents = @(git rev-list --parents -n 1 HEAD)
        if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect commit ancestry.' }

        $parts = $parents[0] -split '\s+'
        if ($parts.Count -ne 2 -or $parts[1] -ne $base) {
          throw "Unexpected HEAD ancestry. Expected exactly one commit above $base"
        }

        $changed = @(git diff-tree --no-commit-id --name-only -r HEAD)
        if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect publication commit.' }

        if ($changed.Count -ne 1 -or $changed[0] -ne 'handoff/CURRENT.md') {
          throw "Unexpected publication commit contents: $($changed -join ', ')"
        }

        $remote = git ls-remote origin refs/heads/main
        if ($LASTEXITCODE -ne 0) { throw 'Cannot verify origin/main.' }

        $remoteHead = ($remote -split '\s+')[0]
        if ($head -ne $remoteHead) {
          throw "Local/remote mismatch: $head / $remoteHead"
        }

        $status = @(git status --short)
        if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect working tree.' }
        if ($status.Count -ne 0) {
          throw "Working tree is not clean: $($status -join '; ')"
        }

        $target = 'docs/pedagogy/learner-model-concept.md'
        if (Test-Path -LiteralPath $target) {
          throw "Target already exists. Preserve it and report to GPT: $target"
        }

        Write-Output "STARTING_STATE_VERIFIED: $head"

      - |
        $ErrorActionPreference = 'Stop'

        $target = 'docs/pedagogy/learner-model-concept.md'

        $content = @'
        # Conceptual Learner Model

        Status: Proposal. Not an approved architectural decision.
        Resolves: OQ-006 (proposed).
        Implementation details: OQ-006b (deferred).

        ## 1. Purpose

        The learner model represents evidence-based estimates of what a
        learner knows and can do in a target language.

        It is the shared conceptual state used by assessment, instruction,
        adaptive review and curriculum progression.

        It must represent uncertainty honestly. It must not equate activity,
        completion or exposure with proficiency.

        ## 2. Conceptual structure

        The proposed model separates four concepts:

        1. Proficiency dimensions and their subskills.
        2. Assessment constructs and modes.
        3. Observed evidence and performance.
        4. Derived estimates and their uncertainty.

        These concepts are related but must not be collapsed into one score.

        ### 2.1 Dimensions and subskills

        The initial proposed dimensions are:

        - Vocabulary
        - Grammar
        - Reading
        - Listening
        - Writing
        - Speaking
        - Pronunciation
        - Fluency
        - Pragmatic competence

        These retain the three existing groups in the proficiency framework:
        linguistic knowledge, language skills, and performance and
        communicative competence.

        Each dimension may contain finer-grained, language-specific subskills.
        Examples include recognition of a grammatical construction,
        comprehension of a phonemic contrast, and production of a particular
        grammatical form.

        The nine dimensions remain subject to approval under OQ-006.
        Subskill inventories are curriculum and language-specific content,
        not hard-coded engine concepts.

        ### 2.2 Assessment modes

        Recognition, recall and contextual application are assessment modes,
        not sequential learning stages.

        A learner may be assessed in any mode without having to pass another
        mode first.

        Evidence must identify the mode used. A successful recognition task
        must not automatically establish recall or communicative application.

        Modes are not themselves proficiency dimensions. They describe how
        evidence about a construct was elicited.

        ### 2.3 Perception and production

        Perception and production must remain distinguishable where relevant.

        Examples include:
        - Hearing a phonemic contrast versus producing it.
        - Understanding a written form versus writing it.
        - Recognizing a grammatical form versus producing it.

        This distinction must not force every dimension into an artificial
        pair. Its applicability depends on the skill and assessment task.

        ## 3. Evidence

        Evidence represents an observed learner response or performance
        under a defined assessment context.

        Conceptually, evidence should identify:

        - The learner and target language context.
        - The assessed dimension and subskill.
        - The assessment mode.
        - The task and content version.
        - The observed response or performance.
        - The scoring method or rubric.
        - The result and relevant qualitative observations.
        - The observation context, including relevant task conditions.
        - The time of observation.

        These are conceptual requirements, not a database schema.

        Evidence must be traceable to its originating assessment. Derived
        estimates must be explainable from the evidence supporting them.

        Practice activity and assessment evidence are distinguishable.
        Completion of an activity alone is not proficiency evidence.

        ## 4. Performance, knowledge and confidence

        Three concepts must remain separate:

        **Observed performance:** What the learner demonstrated in a
        particular task under particular conditions.

        **Estimated knowledge or ability:** What the system infers the
        learner can reliably know or do, based on accumulated evidence.

        **Estimate confidence:** How much confidence the system has in that
        inference, given the quantity, quality, relevance and consistency
        of available evidence.

        A single successful response does not automatically establish
        durable knowledge. A failed response does not automatically establish
        inability.

        Confidence here means confidence in the system's estimate, not the
        learner's subjective self-confidence.

        ## 5. Insufficient evidence

        Insufficient evidence is a distinct state, not a low proficiency
        value.

        A learner with no relevant observations must not be classified as
        weak in that skill.

        The system must distinguish at least conceptually between:
        - Insufficient evidence.
        - Evidence available but inconclusive.
        - An estimate supported by sufficient evidence.

        The thresholds and statistical treatment remain open.

        ## 6. Combining evidence

        Estimates may use multiple observations across tasks and contexts.

        However:
        - Evidence from different dimensions must not be indiscriminately
          combined.
        - Different assessment modes must remain distinguishable.
        - Perception and production evidence must not be silently conflated.
        - Task difficulty must remain separate from learner proficiency.
        - Practice familiarity must be considered when interpreting results.
        - Conflicting observations must remain inspectable.

        A composite or overall score, if introduced, must not hide
        dimension-level or subskill-level weaknesses.

        No particular statistical model, weighting scheme, decay function,
        Bayesian method or aggregation algorithm is selected here.

        ## 7. Evidence freshness

        Evidence is time-dependent. Older observations may become less
        representative of current ability.

        However, evidence age must not automatically be interpreted as
        demonstrated forgetting.

        The system must distinguish the observation history from the
        current estimate.

        The appropriate treatment of evidence age and forgetting remains
        open for detailed design and validation.

        ## 8. Relationship with other systems

        The learner model is shared state.

        Assessment produces evidence and contributes to estimates.

        Instruction and curriculum progression use estimates to select
        appropriate material.

        Adaptive review uses relevant evidence and estimates to determine
        what may need further retrieval practice.

        Feedback explains observed performance and supports learning.

        No subsystem should maintain an independent competing representation
        of what the learner knows.

        ## 9. CEFR reporting

        CEFR is an external reporting framework, not the internal learner
        model.

        Any CEFR mapping must be derived from internal evidence, reported as
        an estimate, and accompanied by its methodology and limitations.

        CEFR levels must not replace finer-grained dimensions and subskills.

        ## 10. Alternatives considered

        **Alternative A: One overall proficiency score.**

        Advantage: simple reporting.

        Disadvantage: conceals uneven abilities and provides insufficient
        diagnostic information for adaptation.

        **Alternative B: Independent scores for each dimension only.**

        Advantage: preserves skill separation.

        Disadvantage: insufficient granularity for targeted instruction
        and adaptive review.

        **Alternative C: Evidence-based estimates by dimension, subskill
        and assessment mode.**

        Advantage: supports diagnosis, traceability and adaptation while
        preserving distinctions between kinds of evidence.

        Disadvantage: greater conceptual and implementation complexity.

        Proposal: Alternative C, with carefully controlled aggregation
        for learner-facing summaries.

        ## 11. Open questions

        The following remain unresolved:

        - Are the nine dimensions the final conceptual set?
        - How should cross-dimensional abilities such as fluency be
          represented?
        - What is the appropriate minimum granularity of a subskill?
        - How should evidence from different tasks be compared?
        - How should conflicting evidence affect an estimate?
        - What constitutes sufficient evidence?
        - How should estimate confidence be calibrated?
        - How should evidence freshness influence estimates?
        - Which composites, if any, are pedagogically valid?

        These questions must be resolved before implementation details
        are finalized.

        ## 12. Scope boundary

        This proposal does not define:

        - Database schemas or storage structures.
        - APIs or event formats.
        - Statistical or machine-learning algorithms.
        - Review scheduling algorithms.
        - Technology or framework choices.
        - CEFR calibration methodology.
        - Implementation-specific performance requirements.

        These belong to subsequent architectural decisions.

        ## 13. Decision status

        This document is an architectural proposal for review.

        It does not independently resolve OQ-006 or authorize application
        implementation.

        Following Lucas's review, the approved conceptual decisions should
        be recorded in docs/decisions/, and OQ-006 should be updated.

        OQ-006b remains deferred until OQ-006 is resolved.
        '@

        $content = $content -replace "`r`n", "`n"

        $encoding = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText(
          (Join-Path (Get-Location) $target),
          $content + "`n",
          $encoding
        )

        if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
          throw 'Document creation failed.'
        }

        Write-Output "CREATED: $target"

      - |
        $ErrorActionPreference = 'Stop'

        $target = 'docs/pedagogy/learner-model-concept.md'
        $path = Join-Path (Get-Location) $target

        $bytes = [System.IO.File]::ReadAllBytes($path)
        if ($bytes.Length -lt 3) { throw 'Document is unexpectedly short.' }

        if ($bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
          throw 'UTF-8 BOM detected.'
        }

        $utf8 = New-Object System.Text.UTF8Encoding($false, $true)
        $content = $utf8.GetString($bytes)

        $requiredHeadings = @(
          '# Conceptual Learner Model',
          '## 1. Purpose',
          '## 2. Conceptual structure',
          '## 3. Evidence',
          '## 4. Performance, knowledge and confidence',
          '## 5. Insufficient evidence',
          '## 6. Combining evidence',
          '## 7. Evidence freshness',
          '## 8. Relationship with other systems',
          '## 9. CEFR reporting',
          '## 10. Alternatives considered',
          '## 11. Open questions',
          '## 12. Scope boundary',
          '## 13. Decision status'
        )

        foreach ($heading in $requiredHeadings) {
          if (-not $content.Contains($heading)) {
            throw "Missing required heading: $heading"
          }
        }

        if ($content -match '(?m)[ \t]+$') {
          throw 'Trailing whitespace detected.'
        }

        if ($content -notmatch '(?m)^Status: Proposal\.') {
          throw 'Proposal status missing.'
        }

        $hash = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash

        Write-Output 'UTF8_NO_BOM_OK'
        Write-Output 'REQUIRED_HEADINGS_OK'
        Write-Output 'TRAILING_WHITESPACE_OK'
        Write-Output 'PROPOSAL_STATUS_OK'
        Write-Output "SHA256: $hash"
        Write-Output 'DOCUMENT_VERIFICATION_OK'

        $status = @(git status --short)
        if ($LASTEXITCODE -ne 0) {
          throw 'Unable to inspect working-tree status.'
        }

        $expected = '?? docs/pedagogy/learner-model-concept.md'
        if ($status.Count -ne 1 -or $status[0] -ne $expected) {
          throw "Unexpected working-tree state: $($status -join '; ')"
        }

        Write-Output 'WORKING_TREE_SCOPE_OK'
        $status

    expected_exit_codes:
      - command: 1
        exit_code: 0
      - command: 2
        exit_code: 0
      - command: 3
        exit_code: 0

    timeout:
      seconds: 120

    retry_policy:
      automatic: false
      on_failure: "Stop and report to GPT. No independent retry."

    permission_category: "project_mutation"

    allowed_paths:
      read:
        - "AGENTS.md"
        - "docs/pedagogy/learning-model.md"
        - "docs/pedagogy/proficiency-framework.md"
        - "docs/decisions/open-questions.md"
      write:
        - "docs/pedagogy/learner-model-concept.md"
      forbidden:
        - "handoff/README.md"
        - "handoff/CURRENT.md"
        - "docs/decisions/"
        - "docs/architecture/"
        - "README.md"
        - "AGENTS.md"
        - "LICENSE"
        - ".github/"
      external_systems: []

    network_requirement: >
      No network access except the git ls-remote origin/main read
      required to verify the published handoff starting state.

    expected_side_effects:
      - >
        Create exactly one new file:
        docs/pedagogy/learner-model-concept.md
      - "No other file modifications."
      - "No staging, committing or pushing."
      - "No CI or GitHub Actions execution."

    success_criteria:
      - "Starting branch is main."
      - >
        Starting HEAD is exactly one direct child of the publication
        base commit, and its only changed path is handoff/CURRENT.md.
      - "origin/main equals starting HEAD."
      - "Working tree is clean before task execution."
      - "Target document did not previously exist."
      - "Exactly the specified document is created."
      - "All required headings are present."
      - "Document is valid UTF-8 without BOM."
      - "No trailing whitespace."
      - "Document explicitly identifies itself as a Proposal."
      - "The working tree contains only the expected new document."

    failure_continuation:
      policy: "stop"
      action: >
        Capture exact command, output, exit code and working-tree status.
        Do not retry, repair, stage, commit or push. Report to GPT.

    expected_report:
      - "Task ID and approval reference."
      - "Starting branch and commit."
      - "Publication base commit and ancestry verification."
      - "Publication commit changed paths."
      - "origin/main verification."
      - "Commands and exact exit codes."
      - "Created file and SHA256 hash."
      - "Document verification output."
      - "Complete git status --short."
      - "Unexpected modifications, if any."
      - "Overall verification status."
