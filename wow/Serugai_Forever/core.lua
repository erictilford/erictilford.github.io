local window = CreateFrame("Frame", "SerugaiForeverWindow", UIParent, "BasicFrameTemplateWithInset")
window:SetSize(320, 180)
window:SetPoint("CENTER")
window:SetMovable(true)
window:EnableMouse(true)
window:RegisterForDrag("LeftButton")
window:SetScript("OnDragStart", window.StartMoving)
window:SetScript("OnDragStop", window.StopMovingOrSizing)
window:Hide()

window.TitleText:SetText("Serugai Forever")

local message = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
message:SetPoint("CENTER", 0, 0)
message:SetText("Hello World!")

SLASH_SERUGAIFOREVER1 = "/sf"
SlashCmdList["SERUGAIFOREVER"] = function()
    if window:IsShown() then
        window:Hide()
    else
        window:Show()
    end
end
