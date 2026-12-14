### Version 1.7.3 [Release]

Additions:

- Add an option to show both mana value and percentage in either order
- Add Liquid Luster item and timer presets in Midnight
- Add race and spell known load conditions for Cooldown Manager icons
- Add Faerie Fire to active swipes in Forever
- Add an option to move the Group Loot window when ElvUI is disabled
- Add a minimum width option for Cooldown Manager anchors
- Use shared profile settings by default for new Cooldown Manager and buff bar anchors
- Add the Usable (Spell) and Stance/Form states
- Add a Color effect to icon state rules
- Add a Show Out Of Resources option for custom spell icons

Fixes:

- Fix selected active swipes in Forever and Midnight
- Improve active state, cooldown and charge tracking for Cooldown Manager and custom icons
- Fix icons staying desaturated after cooldowns end
- Fix GCD swipe positioning and layering on custom icons
- Fix GCD tracking in Forever and reduce swipe delays
- Improve layout updates when Blizzard recreates Cooldown Manager icons
- Fix Cooldown Manager updates after switching specs in Forever
- Fix state effects after reordering or removing rules
- Fix remaining anchors losing their settings when deleting an anchor
- Keep UIParent available as an anchor when the main UI is hidden
- Keep the Group Loot window on screen
- Fix the swing timer resetting when hidden in Forever
- Fix the missing custom arrow texture for the mana tick spark in Forever
- Fix Lua errors when tracking cooldowns in Midnight or after abandoning a Mythic+ key
- Improve performance for custom icons, buff bars and Death Knight rune tracking
