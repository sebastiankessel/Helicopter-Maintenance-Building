Hi there!

I'll go straight to the point: with Station Builder: Rail & Road (rev. 4) and SJ Vehicle UI 2.5 both active, entity windows with an action button bar (stations, vehicles, lines) can fail with a red screen. It's a one-line fix on your side, details below.

**The error** (build 40444, clicking any station):

```
Error message: attempt to call field '?' (a nil value)
In context: dynamic react::recipeFn StationGroupWindowContent
Stack trace:
=[C] (-1): ?
::/gui/main/react.lua (464): ?
::/gui/entity_window/station_group/station_group.tl (1066): fn
::/gui/main/react.lua (272): ?
```

**What happens**

1) SJ Vehicle UI replaces the field `entity_window_util.ActionButtonBar` with a plain function of its own (avw.script.lua:1664). React can't find a recipe id for it, so SJ also patches `react.CallOriginalRecipe` so that calls get sent through to the real recipe.
2) Station Builder replaces the ActionButtonBar recipe with `actionButtonBarSpy` (tsb_station.tl:415). The spy ends with `return callOriginalRecipe(entity_window_util.ActionButtonBar, ...)` (tsb_station.tl:403).
3) But `callOriginalRecipe` is a copy saved when the module loads (tsb_station.tl:381), before SJ's patch is installed. So it gets SJ's plain function, finds no recipe id, and `react.lua:464` calls nil.

Manage Line from Vehicle replaces the same recipe. When it is the one that runs last, the windows work, because it looks up `react.CallOriginalRecipe` each time it draws the bar. The game sorts replacement configs by `order` with an unstable sort, and Station Builder and Manage Line from Vehicle both have order 0. So whether the crash shows up depends on the rest of the player's mod list. That's why it comes and goes when an unrelated mod is added or removed.

**The fix**

In tsb_station.tl, look up `react.CallOriginalRecipe` each time the bar is drawn instead of keeping the copy from load time:

```lua
-- line 381: remove
-- local callOriginalRecipe = react.CallOriginalRecipe as function(IRecipe, ...: any) : TreeNodeId

-- line 403:
return (react.CallOriginalRecipe as function(IRecipe, ...: any) : TreeNodeId)(entity_window_util.ActionButtonBar as IRecipe, ...)
```

If you'd rather keep a saved reference, save the recipe itself in `install()` before other mods change the field (`local bar = entity_window_util.ActionButtonBar`) and pass that to `CallOriginalRecipe`. That way SJ's plain function never reaches the lookup.

Workaround for players until then: disable Station Builder or SJ Vehicle UI. Disabling Manage Line from Vehicle makes it worse, because then Station Builder always holds the bar.

I can send the full logs if that helps. Thanks for the mod!

Sebastian
