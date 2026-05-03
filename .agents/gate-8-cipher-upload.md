# Gate 8: Session Context & Knowledge Persistence

## Purpose

Automatically capture development session context, persist spec files, and upload knowledge to Cipher memory. This eliminates repeated manual searches for specs, ensures context survives across sessions, and builds a queryable knowledge base.

---

## Two Subsystems

### 1. Spec Persistence (`sync-specs.ps1`)

**Problem:** Qoder stores spec/plan files in its AppData cache (`%APPDATA%/Qoder/SharedClientCache/cli/specs/`). These are ephemeral — lost on cache clear, invisible to git, and require manual searching to locate.

**Solution:** Sync specs from Qoder's cache into `docs/specs/` in the project repo.

**Script:** `.agents/sync-specs.ps1`

```powershell
# Sync all specs to project
powershell -ExecutionPolicy Bypass -File .agents/sync-specs.ps1

# Preview without copying
powershell -ExecutionPolicy Bypass -File .agents/sync-specs.ps1 -DryRun
```

**Behavior:**
- Scans `%APPDATA%/Qoder/SharedClientCache/cli/specs/*.md`
- Copies new or updated files to `docs/specs/`
- Skips unchanged files (compares LastWriteTime)
- Creates `docs/specs/` if missing

**When to run:**
- After creating or updating any spec/plan in Qoder
- At the start of `upload-to-cipher.ps1` (auto-invoked)
- Before committing if you've been in spec/plan mode

---

### 2. Cipher Memory Upload (`upload-to-cipher.ps1`)

**Problem:** Development context (architecture decisions, bug fixes, patterns used) is lost between sessions. AI assistants start from zero each time. Manual uploads are inconsistent.

**Solution:** Automated context extraction and Cipher upload preparation.

**Script:** `.agents/upload-to-cipher.ps1`

```powershell
# Auto-detect phase, gather context, prepare upload
powershell -ExecutionPolicy Bypass -File .agents/upload-to-cipher.ps1

# Specify phase explicitly
powershell -ExecutionPolicy Bypass -File .agents/upload-to-cipher.ps1 -Phase "D3"

# Preview without writing
powershell -ExecutionPolicy Bypass -File .agents/upload-to-cipher.ps1 -DryRun
```

**What it does (6 steps):**
1. Auto-detects current phase from `project-state-and-phases.md`
2. Runs `sync-specs.ps1` to capture any new specs
3. Extracts git commits since last upload
4. Gathers changed files and test results
5. Reads all relevant documentation (phase docs, specs, project state)
6. Builds `cipher-upload-latest.md` — ready for Cipher ingestion

**Output:** `.agents/cipher-upload-latest.md` — the complete session context document.

---

## Trigger Conditions

### Automatic (integrated into workflow)
1. All enforcement gates (1-7) pass
2. Test suite ≥95% pass rate
3. Phase milestone reached or significant feature complete
4. Git commits exist since last upload

### Manual
Run anytime context should be preserved:
```powershell
powershell -ExecutionPolicy Bypass -File .agents/upload-to-cipher.ps1
```

### Agent-Triggered
When an AI agent completes a phase or significant work:
1. Agent runs upload script
2. Agent reads `cipher-upload-latest.md`
3. Agent calls `cipher_extract_and_operate_memory` with the content

---

## What Gets Captured

| Category | Examples |
|----------|----------|
| Feature implementations | New files, APIs, integration points |
| Architecture decisions | Pattern choices, trade-offs, constraints |
| Bug fixes | Root cause, solution, prevention |
| Test results | Pass counts, coverage, new test files |
| Specs & plans | Implementation plans, pivot documents |
| Phase status | Progress, completion dates, blockers |

---

## File Locations

| File | Purpose |
|------|---------|
| `.agents/sync-specs.ps1` | Copies specs from Qoder cache → `docs/specs/` |
| `.agents/upload-to-cipher.ps1` | Builds session context for Cipher upload |
| `.agents/cipher-upload-latest.md` | Most recent upload content (auto-generated) |
| `.agents/.last-cipher-upload` | Timestamp of last upload (tracks delta) |
| `docs/specs/*.md` | All persisted spec/plan files |
| `.agents/project-state-and-phases.md` | Master project state (always included) |

---

## Agent Instructions

When completing a development phase or significant milestone:

1. **Run the upload script:**
   ```
   powershell -ExecutionPolicy Bypass -File .agents/upload-to-cipher.ps1
   ```

2. **Read the output:**
   ```
   Read .agents/cipher-upload-latest.md
   ```

3. **Upload to Cipher:**
   Use `cipher_extract_and_operate_memory` MCP tool with the content.

4. **Verify:** Search Cipher memory to confirm the upload succeeded.

---

## Spec Management Rules

1. **All specs live in `docs/specs/`** — never rely on Qoder's cache as the source of truth
2. **Sync early, sync often** — run `sync-specs.ps1` after any spec/plan session
3. **Git-track specs** — they're project documentation, commit them
4. **Name descriptively** — `desktop-first-modular-pivot.md` not `plan-1.md`
5. **Reference in AGENTS.md** — if a spec drives implementation, link it

---

## Query Examples

After upload, query Cipher memory for:

```
"What architecture decisions were made in Phase D2?"
"How does session recording work in TimerNotifier?"
"What patterns does PULSE use for tier gating?"
"Where are the breathing exercise specs?"
"What bugs were fixed in the analytics feature?"
```
