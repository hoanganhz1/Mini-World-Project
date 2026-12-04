local titleText = {
  GetS(35408),
  GetS(35409),
  GetS(35410)
}
local GuideCount = 3

function AdventureGuideFrame_OnShow()
  InitGuideTitles()
end

function InitGuideTitles()
  print("InitGuideTitles")
  for i = 1, 3 do
    local title = getglobal("AdventureGuideFrameGuide" .. i .. "Title")
    print("InitGuideTitles", titleText[i])
    title:SetText(titleText[i])
  end
end

function AdventureGuideFrameCloseBtn_OnClick()
  getglobal("AdventureGuideFrame"):Hide()
end
