ICE COUNTER CROSS-FILE TESTS

Install as a separate test mod / keep your original ZIP backed up.

Test cards:
201000026 - Duel.LoadScript("ice_counter_shared.lua")
201000027 - require("ice_counter_shared")
201000028 - dofile("ice_counter_shared.lua")

Card 201000025 (Misty Lake) already exists in your original mod and is unchanged.

Each test card attempts to add 1 Ice Counter when Normal or Special Summoned.
If its loading method works, its ATK should fall from 1000 to 900 and it should
be unable to change battle position while it has that counter.

This is a compatibility test, not a production-ready shared library. A failure
may mean the Lua loader cannot find the file at that path, not necessarily that
cross-file functions are impossible.

Please report for each test:
1. Does the card appear in the card list?
2. Does its script load without an error?
3. After summoning, does it get 1 Ice Counter?
4. Does its ATK become 900?
5. Is battle position change blocked?
6. Any exact error text or log output.

The original card scripts are unchanged.
