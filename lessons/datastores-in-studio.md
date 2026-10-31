# DataStores don't work in an unpublished place

**What happened:** progress didn't save in Studio tests.

**Fix:** publish the place, then Game Settings > Security > "Enable Studio Access to API
Services". Without it, ProfileStore uses a memory-only mock, and `modules/PlayerData` warns once.

**Rule:** tell the user this when saving is first built.
