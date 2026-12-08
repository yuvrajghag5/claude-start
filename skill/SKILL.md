---
name: start
description: Sets up the working files for a session based on what kind of session it is (build, research, fixing or other), keeps them in docs/knowledge/, and resumes from docs/knowledge/handoff.md when one exists. Run it with /start on the first prompt of a session, or again mid-session when the work changes type.
disable-model-invocation: true
---

# /start

Set up the right working files for this session, in `docs/knowledge/`, and keep them honest while the
work happens. The user runs `/start` by hand. It takes **no arguments**: work out the session type
yourself.

## Step 1: Is there a real project folder?

The project folder is the session's working directory (or a folder the user named in the prompt).

If the session has **no real folder**, for example the working directory is the app's temporary
workspace (a path under `AppData\Local\Claude-Data\...\scratch-workspaces\`), **create no files**. Say
in one line that `/start` skips the files here because they would be deleted with the session, then
get on with the task in chat. Stop here.

## Step 2: Resume if there is a handoff

If `docs/knowledge/handoff.md` exists, this is a continuing project:

1. Read `handoff.md` first. Its header gives the session type and how old it is.
2. Read whatever else it points to (`changes.md`, `findings.md`, `phase.md`) only as far as the task needs.
3. Say in one or two lines where things stand and what you will do next (its "What to do next" list),
   then carry on. **Don't recreate files.**
4. If the work has clearly changed type since the handoff (e.g. research has turned into a build), go
   to Step 4 and add only the files the new type needs.

## Step 3: Move existing docs into docs/knowledge/

If any of `phase.md`, `tech.md`, `changes.md`, `design.md`, `architecture.md`, `findings.md` or
`handoff.md` exist in the project root or in `docs/` (outside `docs/knowledge/`):

1. Move them into `docs/knowledge/`. In a git repo use `git mv` so history follows the file.
2. **Repair every reference** to them: search the project's text files (README, other docs, scripts,
   notebooks, configs) for the old paths and update them, including relative links between the moved
   docs. Report what you changed.
3. `README.md` and `requirements.txt` **always stay in the root**. Never move them.
4. If a file with the same name already exists in `docs/knowledge/`, don't overwrite: stop and ask.

Guards that always apply:
- **Don't commit or push.** The move is a working-tree change; committing needs the user's OK, every time.
- If memory says the project is under a "don't change" hold (e.g. a submitted project waiting for review),
  **ask before moving anything**.
- Never write into someone else's repo (a teammate's or a third-party clone): ask where the files go.

## Step 3b: Personal sources write nothing personal to files

Decide by **where the material comes from**, not by the topic. Personal sources are the user's own
accounts and private data: Gmail and other connected apps (Drive, Keep, calendar, messages), LinkedIn
or any website seen while logged in, and personal documents (IDs, certificates, contracts, the
a personal documents folder). "Analyse my inbox" is personal; "research email security practices" is not.

- **Personal-only session** (it starts with, or consists only of, analysing personal sources, e.g. a
  new session opened with "analyse my Gmail"): **create no files at all**, not even `handoff.md`. Say
  so in one line, then do the analysis in chat. The results stay in the chat.
- **Mixed session** (there is also other work, or the folder already has `/start` files, and personal
  sources come into it):
  - `findings.md` keeps **only findings from non-personal sources**. Nothing from the user's
    accounts or private documents goes in it.
  - `handoff.md` records only **that** the personal analysis happened and where its result went, e.g.
    "Analysed the inbox for onboarding mails; results given in chat". No names, addresses, message
    text, numbers or quotes from personal sources.
  - Results from personal sources stay in the chat.

## Step 4: Decide the session type, say it, create the files

Read the prompt (or, mid-session, the conversation so far) and pick one type:

| Type | Covers | Files to have |
|---|---|---|
| **Build** | making something new that runs | the 7 standard files + `handoff.md` |
| **Research** | research, analysis, learning, planning | `findings.md` + `handoff.md` |
| **Fixing** | fixing, debugging | `changes.md` + `handoff.md` |
| **Default** | writing, admin, maintenance, operations | `handoff.md` only |

Before creating anything, **state your reading in one line**, e.g. "Reading this as research:
creating `docs/knowledge/findings.md` and `handoff.md`." If the type is genuinely unclear, ask and
wait. Otherwise go ahead; the line is there so the user can correct you.

Then create **only the files that are missing**. Never overwrite an existing file. A second `/start`
in the same session adds what the new type needs and leaves everything else as it is; update the
session type in the `handoff.md` header.

**Where files go:** everything in `docs/knowledge/`, except `README.md` and `requirements.txt`, which
go in the project root.

**Git:** if the project is a git repo:
- Add `docs/knowledge/handoff.md` to `.gitignore` (create `.gitignore` if needed). Always, no question.
- When you create `findings.md`, **ask** whether it should be gitignored too, and do what the user says.

**Other scaffolding skills:** if another skill is already building this project and creates its own
build docs, don't duplicate them; just make sure `handoff.md` exists.

## The files

### Build: the 7 standard files

Create all seven early, even when most are thin. They are written **as the work happens**, not at the end.

| File | Where | Holds |
|---|---|---|
| `README.md` | root | What it is, how to set it up, how to run it. The front door. |
| `requirements.txt` | root | Pinned dependencies (Python). For another stack, its own manifest (e.g. `package.json`) does this job. |
| `phase.md` | docs/knowledge | The project broken into phases: what each produces, what "done" means, a status table. |
| `tech.md` | docs/knowledge | Every technology choice **with the reason**, and a table of what was deliberately *not* used and why. |
| `changes.md` | docs/knowledge | Build log **per phase: 1. initial build, 2. issues faced, 3. how it was solved.** |
| `design.md` | docs/knowledge | What is being built and for whom; the problem, the key decisions and trade-offs. The *why*. |
| `architecture.md` | docs/knowledge | Components, data flow, file layout, interfaces. The *how*. |

Keep `tech.md`, `design.md` and `architecture.md` distinct: **tech = which tools, design = what and
why, architecture = how the pieces fit.**

Why this matters: projects often end in a written report or write-up, and `changes.md` is the most
important file. The honest record of what broke and how it was fixed is the hardest part of
that report to rebuild afterwards. Written live, the report is half-written by the time the code works.

### Research: findings.md

```
# Findings
## Question
What we are trying to find out.
## Sources
Each source: what it is, link or path, how much to trust it.
## Findings
What we found, each with its source. Numbers where they exist.
## Conflicts
Where sources disagree, and which one we trust and why.
## Open questions
What is still unknown.
```

Add to it as findings are made. It grows over time; it is the research's history.

### Fixing: changes.md entries

One entry per fix, added when the fix is made:

```
### <date> - <short title>
- Symptom: what went wrong, as observed
- Cause: why it happened
- Fix: what was changed
- Files: the files touched
```

If the project already has a build-style `changes.md`, add the entry under the current phase's
"issues faced / how it was solved".

### handoff.md

```
# Handoff
Last updated: <date> · Session type: <build | research | fixing | default>

## Goal
What this project or session is trying to achieve, in 1-3 lines.

## Where things stand
Done / in progress / not started, with real numbers where they exist
("31 of 37 regions downloaded", not "mostly working").

## Files involved
Path (from the project root) + one line on what each is and its state.

## What changed
Only what changed since the last handoff. Full history lives in changes.md / findings.md.

## What failed and why
FAILED: <approach> - <why it failed> - <what that rules out>

## What to do next
Ordered list. The first item is concrete enough to start on straight away,
and says who does it (the user or Claude).

## Waiting on the user
Decisions or actions only the user can make. Leave the section out when empty.
```

Rules:
- **Rewrite it each time; never append.** It holds the current state only.
- **Except "What failed and why": carry every entry forward** on each rewrite, and drop one only when
  it no longer matters. Each entry starts with `FAILED:` so it can be searched. The full story also
  goes in `changes.md` or `findings.md`.
- **About one page.** Long detail goes in `changes.md` / `findings.md`; the handoff points there.
- If the project has a memory note, the note points to this file rather than repeating it.

## Keeping the files current

| File | Update when |
|---|---|
| `handoff.md` | After any turn that changed something. A Stop hook enforces this: if it sends you back, rewrite `handoff.md` and stop, changing nothing else. |
| `changes.md` | A fix is made, or a problem is hit and solved, at that moment, while the detail is accurate. |
| `findings.md` | A finding is made. |
| `phase.md` | A phase starts or closes. |
| `tech.md`, `design.md`, `architecture.md` | A choice or the structure changes. |
| `README.md` | Setup or run steps change. |

**Keep status honest.** Every status says what is *done* versus *planned*, with real counts where they
exist ("36 composites", not "working"). Stale status is worse than none, because it is believed. Never
let the docs claim more than is built.

## What /start never does

- Commit or push. The user's OK is needed every time.
- Overwrite an existing file.
- Run the project's code to check something: the user runs the code.
- Write files without being asked: `/start` is the user's opt-in. In sessions where it was not run,
  "analyse" still means no file edits.
- Put personal process notes into a public repo: that is why `handoff.md` is gitignored.
- Copy content from the user's personal sources (mail, messages, accounts, private documents) into
  any file (Step 3b).
