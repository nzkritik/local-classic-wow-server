-- Realm Defaults: interface options a new account should start with.
--
-- The client keeps these two per account (WTF/Account/<name>/SavedVariables.lua),
-- both off, and the server can't set them:
--   QUEST_FADING_DISABLE   Interface Options > Instant Quest Text
--   ALWAYS_SHOW_MULTIBARS  Interface Options > Always Show ActionBars. The realm
--                          turns the four extra bars on for new characters
--                          (StartPlayerActionBars), but empty slots stay hidden
--                          without this, so the bars look missing.
--
-- Applied once per account: whatever the player picks afterwards is kept.

local function IsOn(value)
	return value == 1 or value == "1"
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")		-- after the saved options are loaded
frame:SetScript("OnEvent", function()
	if RealmDefaults_Applied then return end
	RealmDefaults_Applied = 1

	-- The quest frame compares with the string "1".
	QUEST_FADING_DISABLE = "1"
	local option = UIOptionsFrameCheckButtons["SHOW_QUEST_FADING_TEXT"]
	if option then
		option.value = "1"
		local button = getglobal("UIOptionsFrameCheckButton"..option.index)
		if button then button:SetChecked(1) end
	end

	-- Grids are counted, so only show them if the client hasn't already.
	if not IsOn(ALWAYS_SHOW_MULTIBARS) then
		ALWAYS_SHOW_MULTIBARS = "1"
		MultiActionBar_ShowAllGrids()
	end
end)
