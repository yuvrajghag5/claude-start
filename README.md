# /start

A [Claude Code](https://claude.com/claude-code) skill that sets up the right working files for a
session, based on what kind of session it is, and keeps a short handoff file current so the next
session can pick up where this one stopped.

One fixed rule like "every project gets these seven docs" goes wrong as soon as a session is not a
build: a research or analysis session ends up with build docs nobody needs. `/start` decides the
session type first, then creates only the files that type needs.

## What it does

You type `/start` (with your prompt, or on its own mid-session). It takes no arguments: Claude reads
the prompt or the conversation so far, states its reading in one line ("Reading this as research:
creating findings.md and handoff.md"), and then creates the files.

| Session type | Covers | Files |
|---|---|---|
| Build | making something new that runs | the 7 standard files + `handoff.md` |
| Research | research, analysis, learning, planning | `findings.md` + `handoff.md` |
| Fixing | fixing, debugging | `changes.md` (one entry per fix) + `handoff.md` |
| Default | writing, admin, maintenance, operations | `handoff.md` only |

The 7 standard build files are `README.md`, `requirements.txt`, `phase.md`, `tech.md`, `changes.md`,
`design.md` and `architecture.md`.

### Where the files go

```
your-project/
├── README.md            (stays in the root)
├── requirements.txt     (stays in the root)
└── docs/
    └── knowledge/
        ├── handoff.md
        ├── findings.md
        ├── changes.md
        ├── phase.md
        ├── tech.md
        ├── design.md
        └── architecture.md
```

If a project already has these docs in its root or in `docs/`, `/start` moves them into
`docs/knowledge/` and repairs the links and paths that pointed to them.

### handoff.md

A one-page snapshot of the current state, rewritten each time (never appended):

- **Header:** last updated + session type
- **Goal**
- **Where things stand** (done / in progress / not started, with real numbers)
- **Files involved**
- **What changed** since the last handoff
- **What failed and why**: every entry starts with `FAILED:` and is carried forward on each rewrite,
  so later sessions don't retry a dead end
- **What to do next**: ordered, with who does each step
- **Waiting on the user**: decisions only the user can make

If `docs/knowledge/handoff.md` already exists, `/start` reads it and resumes instead of creating files.

### Other rules

- **Never overwrites.** It only creates missing files. Running `/start` again mid-session (when a
  research session turns into a build, say) adds the new type's files and leaves the rest alone.
- **Git:** `handoff.md` is added to `.gitignore` by default. For `findings.md`, it asks each time.
- **Personal sources:** analysing your own mail, connected apps, logged-in websites or personal
  documents writes nothing personal to files. A session that only does that creates no files at all;
  in a mixed session, `findings.md` keeps only non-personal findings and `handoff.md` notes only that
  the analysis happened.
- **No real folder** (a temporary workspace): no files, the work stays in chat.
- **Never commits or pushes**, and never runs the project's code to check something.

## The Stop hook (optional)

A skill's instructions can fade in a long session, so `hooks/start-handoff.ps1` makes the handoff
update reliable. It runs after each Claude reply and, only when the folder has
`docs/knowledge/handoff.md` and Claude edited a file in the project that turn, sends Claude back
once to rewrite `handoff.md`. It checks Claude Code's `stop_hook_active` flag so it never loops, and
on any error it does nothing.

Limit: it sees edits made with Claude's file-editing tools (Edit, Write, NotebookEdit), not changes
made through shell commands.

## Install

Requires Claude Code. The hook is a PowerShell script and needs PowerShell 7 (`pwsh`).

1. Clone this repository.
2. Make the skill visible to Claude Code by putting the `skill` folder at `~/.claude/skills/start`,
   either as a copy or as a link so edits in the clone apply directly. On Windows:

   ```powershell
   New-Item -ItemType Junction -Path "$env:USERPROFILE\.claude\skills\start" -Target "<path-to-clone>\skill"
   ```

3. (Optional) Register the hook in `~/.claude/settings.json`, merged into any `hooks` you already have:

   ```json
   {
     "hooks": {
       "Stop": [
         {
           "hooks": [
             {
               "type": "command",
               "command": "& \"<path-to-clone>\\hooks\\start-handoff.ps1\"",
               "shell": "powershell",
               "timeout": 30
             }
           ]
         }
       ]
     }
   }
   ```

4. Start a new session (skills and hooks load at session start) and type `/start`.

The skill is manual-only (`disable-model-invocation: true`): Claude never runs it on its own.

## Files

| Path | What it is |
|---|---|
| `skill/SKILL.md` | The skill: the whole behaviour, templates included, in one file |
| `hooks/start-handoff.ps1` | The optional Stop hook that keeps `handoff.md` current |

## License

MIT, see [LICENSE](LICENSE).
