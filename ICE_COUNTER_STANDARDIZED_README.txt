TOUHOU ICE COUNTER STANDARDIZED BUILD

- Ice Counter ID is 0x101 across all Ice Counter cards.
- Card effects use IceCounter.Add / IceCounter.Apply from rules/ice.lua.
- Shared mechanics: -100 ATK per counter and no battle-position changes
  while a monster has at least one Ice Counter.
- No automatic counters are given on Normal, Special, or Flip Summon.
- Cirno Lv3 (287450003) and Cirno Lv7/Fusion (287450008) use the shared
  counter-application helper. Their other existing effects are preserved.
- Removed temporary test cards 287450026, 287450027, 287450028 and scripts.

Please test all four Ice Counter-applying cards and confirm the same counter
uses the shared ATK reduction and battle-position lock.
