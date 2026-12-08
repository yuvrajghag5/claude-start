# Stop hook for the /start skill: keeps docs/knowledge/handoff.md current.
#
# Runs after every Claude reply. It acts only when ALL of these hold:
#   - the session folder has docs/knowledge/handoff.md (i.e. /start set it up),
#   - this is not already a hook-forced continuation (stop_hook_active),
#   - the last file Claude edited this turn (Edit/Write/MultiEdit/NotebookEdit)
#     is inside the project and is not handoff.md itself.
# Then it blocks the stop once and sends Claude back to rewrite handoff.md.
# Edits made through shell commands are not seen; the skill's own rules cover those.
# Any error means "do nothing", so a bug here never breaks a session.

try {
    [Console]::InputEncoding = [System.Text.Encoding]::UTF8
    $raw = [Console]::In.ReadToEnd()
    if (-not $raw) { exit 0 }
    $hookInput = $raw | ConvertFrom-Json

    if ($hookInput.stop_hook_active) { exit 0 }

    $cwd = $hookInput.cwd
    if (-not $cwd) { exit 0 }
    $cwdFull = [System.IO.Path]::GetFullPath($cwd).TrimEnd('\')
    $handoffFull = [System.IO.Path]::GetFullPath((Join-Path $cwdFull 'docs\knowledge\handoff.md'))
    if (-not (Test-Path -LiteralPath $handoffFull)) { exit 0 }

    $transcript = $hookInput.transcript_path
    if (-not $transcript -or -not (Test-Path -LiteralPath $transcript)) { exit 0 }

    $editTools = @('Edit', 'Write', 'MultiEdit', 'NotebookEdit')
    $lines = [System.IO.File]::ReadAllLines($transcript, [System.Text.Encoding]::UTF8)

    # Walk back from the end to the start of this turn (the last real user prompt)
    # and find the most recent file edit.
    $lastEdit = $null
    for ($i = $lines.Count - 1; $i -ge 0 -and -not $lastEdit; $i--) {
        $line = $lines[$i]
        if (-not $line) { continue }
        try { $entry = $line | ConvertFrom-Json } catch { continue }

        if ($entry.type -eq 'user') {
            $content = $entry.message.content
            $isPrompt = $false
            if ($content -is [string]) {
                $isPrompt = $true
            } elseif ($content) {
                $toolResults = @($content | Where-Object { $_.type -eq 'tool_result' })
                $isPrompt = ($toolResults.Count -eq 0)
            }
            if ($isPrompt -and -not $entry.isMeta) { break }
            continue
        }

        if ($entry.type -ne 'assistant' -or -not $entry.message.content) { continue }
        $blocks = @($entry.message.content)
        for ($j = $blocks.Count - 1; $j -ge 0; $j--) {
            $b = $blocks[$j]
            if ($b.type -ne 'tool_use' -or $editTools -notcontains $b.name) { continue }
            $p = $b.input.file_path
            if (-not $p) { $p = $b.input.notebook_path }
            if (-not $p) { continue }
            $full = [System.IO.Path]::GetFullPath($p)
            # Ignore edits outside the project (e.g. memory notes, settings).
            if (-not $full.StartsWith($cwdFull + '\', [System.StringComparison]::OrdinalIgnoreCase)) { continue }
            $lastEdit = $full
            break
        }
    }

    if (-not $lastEdit) { exit 0 }
    if ([string]::Equals($lastEdit, $handoffFull, [System.StringComparison]::OrdinalIgnoreCase)) { exit 0 }

    $reason = @(
        'Files in this project changed this turn, so docs/knowledge/handoff.md is out of date.'
        'Rewrite it now, then stop. Change nothing else.'
        'Keep the structure: header line (Last updated: <date> - Session type: <type>), Goal, Where things stand,'
        'Files involved, What changed, What failed and why, What to do next, Waiting on the user (omit if empty).'
        'Rewrite it fresh with the current state only, but carry every existing "FAILED:" entry forward.'
        'About one page; long detail belongs in changes.md or findings.md.'
        'Never copy anything from the user''s personal sources (mail, messages, accounts, private documents) into it:'
        'only note that such an analysis happened and that its results stayed in the chat.'
    ) -join ' '

    @{ decision = 'block'; reason = $reason } | ConvertTo-Json -Compress
    exit 0
}
catch {
    exit 0
}
