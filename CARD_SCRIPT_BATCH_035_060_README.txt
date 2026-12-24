EDOPRO CARD SCRIPT BATCH: 201000035-201000060

SCRIPTS
- Updated 201000035 and added scripts for every described card from 201000037 through 201000060.
- 201000036 was skipped because its card record has no written "desc" effect text.
- There are no further card records after 201000060 in this archive; the requested written-effect range ends there.
- Two helper token records were added: 201000061 for Sakuya's Knife Trick and 201000062 for Flandre's Vengeance.

IMPORTANT TEXT/IMPLEMENTATION ASSUMPTIONS
- 201000035 has no Fusion Materials line in cards.json. Its effects are scripted, but no Fusion Summon recipe was invented. It currently cannot be Fusion Summoned by a standard material recipe until materials are specified.
- 201000035 uses existing token 201000034 as its temporary copy and adjusts that token to match this Fusion monster's current ATK/DEF.
- 201000036 has an empty desc field but a structured "effects" record: a battled condition with a banish-battle-participants action. It was still skipped because the request said to skip cards without written effect text. That structured effect is not a readable card effect-text line.
- 201000037 interprets “put 1 Gensokyo Spell from my GY” as adding it to the hand after milling up to three cards; the Equip Spell is banished only if that retrieval succeeds.
- 201000041 is interpreted as: when the equipped monster is destroyed by battle, banish this Equip Spell and return the monster that battled it to its owner's hand.
- 201000043 is interpreted as an effect that applies when the Equip Spell becomes equipped: if equipped to an opponent's monster, discard 1 as cost and banish both; if equipped to your monster, that monster loses 500 ATK and you draw 2.
- 201000046 is interpreted as: after the equipped monster destroys an opponent's monster by battle, target a different monster and destroy both the equipped monster and that target.
- 201000047 returns 1-3 cards from your hand to the Deck, shuffles, draws the same number, then inflicts 500 damage for each Incident card among those drawn.
- 201000048 returns any targeted "Scarlet" monster(s) that were successfully destroyed to the activating player's hand.
- 201000049 requires two available Gensokyo monsters and two open Monster Zones; both are returned to the Deck during the activating player's End Phase.
- 201000053's temporary Spellcaster is Special Summoned from the hand, then returned to the hand during your End Phase. The text did not state a source location.
- 201000055 destroys all Fairy monsters on both fields when this card leaves the field, then Special Summons a Level 4 or lower monster from your Deck.
- 201000058 creates a 2500/0 Rock/EARTH token based on the original 2000/0 monster plus 500 ATK.
- 201000060 creates a 1500/1000 Fiend/DARK token matching its original stats. If the opponent Special Summons the milled monster, it is destroyed during the activating player's End Phase.

VALIDATION
- All expected script files and referenced card/token IDs were checked.
- Lua block structure was checked for balanced function/if/loop/end blocks. A Lua interpreter/parser and EDOPro engine were not available in this environment, so this is not a full Lua syntax or duel-engine test.
- EDOPro in-game testing is still required, especially for Equip timing, battle-event timing, skipped Draw Phases, token behavior, and the delayed return/destruction effects.
