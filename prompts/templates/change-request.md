# Template: bug fix or tweak

Use it for anything that comes up between prompts. Start a fresh session, fill in the brackets, then send:
"Run `prompts/templates/change-request.md` with the details below."

```
Type:        [bug / tweak / small feature]
What I did:  [steps, solo or co-op (host or client?)]
What happened: [...]
What I expected: [...]
Logs/screens: [paste errors from the Godot output, or attach screenshots]
Priority:    [blocker / annoying / nice to have]
```

## Instructions for Claude Code
1. Read `docs/PROGRESS.md` and only the doc sections and code related to the issue.
2. **Bugs:** reproduce first. Use a unit test, a test scene, two instances or `--bot` if it's co-op. Find the root cause and explain it in 2–3 sentences before you fix anything.
3. **Tweaks:** if it's a number, change the data file and update the matching GDD value. If it's a design change, say which docs change and confirm with me first.
4. Make the smallest fix that solves the root cause. Add a regression test where one is practical.
5. Run the headless check and the tests, update `docs/PROGRESS.md` (known issues), and give me a 2–3 step check to confirm the fix.
