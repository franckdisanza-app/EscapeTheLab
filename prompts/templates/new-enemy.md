# Template: add a new enemy (after the demo, or for extra variety)

Fill in the brackets, then send: "Run `prompts/templates/new-enemy.md` with the details below."

```
Name / id:     [e.g. Hazmat Bruiser / hazmat_bruiser]
Family:        [lab staff / robot / experiment]   (sets the colors, ART_BIBLE §3.1)
Role:          [swarm / ranged / tank / support / disruptor]
Fantasy:       [one sentence: what it is and why it's funny]
Behavior:      [how it moves, what it attacks with, the telegraph, the weak spot]
Numbers:       [HP, speed, damage, reward, first wave — or "propose them"]
Maps/waves:    [where it appears]
```

## Instructions for Claude Code
1. Read `docs/PROGRESS.md`, GDD §6 and §8, TECH_DESIGN §6.4, §7 and §9, and ART_BIBLE §3, §5 and §7. Study an existing enemy that has a similar role.
2. Propose the full design first, as a GDD §6-style entry plus a placeholder design in ART_BIBLE §7 style, including the readability check. Wait for my OK.
3. Add the GDD and ART_BIBLE entries. Build it on the existing enemy framework (data `.tres`, Brain states, a placeholder visual with toon and outline, synced telegraphs). Add it to the wave data if I asked for that.
4. Add unit tests for any new pure logic. Test it solo and in co-op with two instances.
5. Run the headless check and the tests, take a screenshot, update PROGRESS.md, and give me a playtest checklist.
