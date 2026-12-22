-- Alt Self Cast: Alt-click an action button to use it on yourself and keep
-- your target.
--
-- The client already does this for Alt+1 to Alt+= on the main bar (the
-- SELFACTIONBUTTON bindings), but its buttons ignore Alt when clicked.
-- Clicks pass checkCursor = 1 and key presses pass 0, so only clicks change
-- here: a key bound with Alt still casts on the target.
--
-- Hooked as the file loads, before boss mods (DBM) add and remove their own
-- UseAction hooks, so theirs wrap this one.

local originalUseAction = UseAction

function UseAction(slot, checkCursor, onSelf)
	if checkCursor == 1 and IsAltKeyDown() then
		onSelf = 1
	end
	return originalUseAction(slot, checkCursor, onSelf)
end
