# Progress and shop
**Purpose:** keep coins, unlocked cars, upgrades, nitro, colors, records and settings.

**How it works:** `Profile` checks the balance and pays in one step. Coins come from the road plus one per 10 m. Cars cost 0, 100 and 200; upgrade levels 40, 80 and 150; nitro 15; colors up to 5. The shop ignores a second purchase tap within 0.6 s.

**Usage:** `ShopPage` and the home screen call `Profile` methods, then `save`.

**Errors:** a failed save shows a message. If saved data cannot be read, the player can retry or reset it.

**Limitations:** coins of the current run are lost if the app is closed during it.
