TipElapseTick = 0
ElapseTotalTick = 20
StayElapseTick = 0
StayTotalTick = 80
HomelandFarmShowTip = true
HomelandFarmTipParalist = {}

function HomelandFarmTipFrame_OnLoad()
  this:setUpdateTime(0.05)
  HomelandFarmShowTip = true
  HomelandFarmTipParalist = {}
  getglobal("HomelandFarmTipFrame"):SetClientString("")
end

function HomelandFarmTipFrame_OnShow()
  local function StringToTable(str)
    local _result = loadstring("return " .. str)
    
    return _result()
  end
  
  HomelandFarmTipParalist = split(getglobal("HomelandFarmTipFrame"):GetClientString(), ":")
  if HomelandFarmTipParalist[1] == "" then
    table.remove(HomelandFarmTipParalist, 1)
  end
  for i = 1, #HomelandFarmTipParalist do
    HomelandFarmTipParalist[i] = StringToTable(HomelandFarmTipParalist[i])
  end
  if #HomelandFarmTipParalist > 1 then
    table.sort(HomelandFarmTipParalist, function(a, b)
      return a.sortid > b.sortid
    end)
  end
  HomelandFarmTipFrame_SetIconText(1)
end

function HomelandFarmTipFrame_OnHide()
  TipElapseTick = 0
  StayElapseTick = 0
  HomelandFarmShowTip = true
  HomelandFarmTipParalist = {}
  getglobal("HomelandFarmTipFrame"):SetClientString("")
end

function HomelandFarmTipFrame_OnUpdate()
  TipElapseTick = TipElapseTick + 1
  if HomelandFarmShowTip == false then
    HomelandFarmTipFrame_PosAdjust(TipElapseTick)
    if TipElapseTick >= ElapseTotalTick then
      TipElapseTick = 0
      HomelandFarmShowTip = true
      if #HomelandFarmTipParalist == 1 then
        HomelandFarmTipParalist = {}
        getglobal("HomelandFarmTipFrame"):Hide()
        getglobal("HomelandFarmTipFrame"):SetClientString("")
      else
        table.remove(HomelandFarmTipParalist, 1)
        HomelandFarmTipFrame_SetIconText(1)
      end
    end
  else
    HomelandFarmTipFrame_PosAdjust(TipElapseTick)
    StayElapseTick = StayElapseTick + 1
    if TipElapseTick >= ElapseTotalTick and StayElapseTick >= StayTotalTick then
      TipElapseTick = 0
      StayElapseTick = 0
      HomelandFarmShowTip = false
    end
  end
  if TipElapseTick > ElapseTotalTick then
    TipElapseTick = ElapseTotalTick
  end
  HomelandFarmTipFrame_PosAdjust(TipElapseTick)
  if getglobal("HomeChatContentFrame"):IsShown() then
    HomelandFarmTipParalist = {}
    getglobal("HomelandFarmTipFrame"):Hide()
    getglobal("HomelandFarmTipFrame"):SetClientString("")
    return
  end
end

function HomelandFarmTipFrame_PosAdjust(nElapseTick)
  if HomelandFarmTipParalist and next(HomelandFarmTipParalist) then
    local index = 1
    local FarmTipBkg = getglobal("HomelandFarmTipFrameBkg")
    local FarmTipBkgWidth = HomelandFarmTipParalist[index].tipBkgWidth + -HomelandFarmTipParalist[index].offsetW
    if HomelandFarmShowTip == false then
      FarmTipBkg:SetPoint("right", FarmTipBkg:GetParent(), "right", FarmTipBkgWidth / ElapseTotalTick * nElapseTick, 0)
    else
      FarmTipBkg:SetPoint("right", FarmTipBkg:GetParent(), "right", FarmTipBkgWidth - FarmTipBkgWidth / ElapseTotalTick * nElapseTick, 0)
    end
  end
end

function HomelandFarmTipFrame_SetIconText(index)
  local FarmTipBkg = getglobal("HomelandFarmTipFrameBkg")
  local FarmTipIcon = getglobal("HomelandFarmTipFrameIcon")
  local TotalBkgWidth = HomelandFarmTipParalist[index].tipBkgWidth + -HomelandFarmTipParalist[index].offsetW
  FarmTipBkg:SetWidth(HomelandFarmTipParalist[index].tipBkgWidth)
  FarmTipIcon:SetWidth(HomelandFarmTipParalist[index].iconWidth)
  FarmTipIcon:SetPoint("left", FarmTipBkg:GetName(), "left", HomelandFarmTipParalist[index].offsetW, -5)
  FarmTipBkg:SetPoint("right", FarmTipBkg:GetParent(), "right", TotalBkgWidth, 0)
  for i = 1, #HomelandFarmTipParalist do
    if HomelandFarmTipParalist[i] ~= "" and i == index then
      local iconPath = "ui/roleicons/" .. HomelandFarmTipParalist[i].npcid .. ".png"
      getglobal("HomelandFarmTipFrameIcon"):SetTexture(iconPath, true)
      if not HomelandFarmTipParalist[i].addlandcount then
        getglobal("HomelandFarmTipFrameText"):SetText(GetS(HomelandFarmTipParalist[i].stringid))
      else
        getglobal("HomelandFarmTipFrameText"):SetText(GetS(HomelandFarmTipParalist[i].stringid, HomelandFarmTipParalist[i].addlandcount))
      end
    end
  end
end
