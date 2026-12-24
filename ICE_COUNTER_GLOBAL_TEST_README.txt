TOUHOU GLOBAL ICE COUNTER TEST

This ZIP is based on your newest touhou-mod-1.0.0.zip.

CHANGES
- run.json loads rules/ice.lua at duel_start.
- rules/ice.lua registers global summon effects.
- Face-up Normal, Special, and Flip Summoned monsters on either field
  receive 1 Ice Counter (ID 0x101).
- Each Ice Counter reduces ATK by 100.
- A monster with at least 1 Ice Counter cannot change battle position.
- The old Duel.Recover(0,500,REASON_EFFECT) experiment was removed.

IMPORTANT
This is experimental and not engine-verified. The global mechanic is written
directly in rules/ice.lua. It does not use Duel.LoadScript, require, or dofile.
The existing Cirno card script is otherwise unchanged. The rule applies to
every duel because it has no conditions.

TEST
1. Import/install this ZIP as a test mod; keep your previous ZIP backed up.
2. Start a duel. Check whether the error popup appears at duel start.
3. Normal Summon a monster: check for 1 Ice Counter and -100 ATK.
4. Special Summon a monster: check the same.
5. Try changing battle position while it has an Ice Counter.
6. Check whether Cirno's existing effects still work.

REPORT
Tell me whether duel start works, whether Normal/Special Summons get counters,
whether ATK changes, whether position is locked, and whether any error appears.
Send a screenshot if an error occurs.
