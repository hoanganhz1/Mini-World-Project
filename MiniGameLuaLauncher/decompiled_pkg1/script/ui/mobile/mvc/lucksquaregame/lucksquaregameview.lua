local LuckSquareGameView = Class("LuckSquareGameView", ClassList.UIBaseView)

function LuckSquareGameView:Create(param)
  return ClassList.LuckSquareGameView.new(param)
end

function LuckSquareGameView:Init()
  self.mask = getglobal("LuckSquareGameMask")
  self.rewardList = getglobal("LuckSquareGameRewardList")
end

function LuckSquareGameView:ShowMask()
  self.mask:Show()
end

function LuckSquareGameView:HideMask()
  self.mask:Hide()
end

function LuckSquareGameView:getRewardList()
  return self.rewardList
end

function LuckSquareGameView:HideTip()
  for i = 1, 8 do
    local lineItem = getglobal("LuckSquareGameLevelLayerLine" .. i)
    local content = self:GetChild("Content", lineItem)
    local content2 = self:GetChild("Content2", lineItem)
    local restLevelNum = self:GetChild("RestLevelNum", lineItem)
    content:Hide()
    content2:Hide()
    restLevelNum:Hide()
  end
end

function LuckSquareGameView:UpdateLayer(nLayer)
  local bAreadyShowStar = false
  for i = 1, 8 do
    local lineItem = getglobal("LuckSquareGameLevelLayerLine" .. i)
    local num = self:GetChild("Num", lineItem)
    local selIcon = self:GetChild("SelIcon", lineItem)
    local starIcon = self:GetChild("StarIcon", lineItem)
    local line = self:GetChild("Line", lineItem)
    local content = self:GetChild("Content", lineItem)
    local content2 = self:GetChild("Content2", lineItem)
    local restLevelNum = self:GetChild("RestLevelNum", lineItem)
    if i == 1 and nLayer == 1 then
      lineItem:Hide()
    else
      local curLayer = nLayer + i - 2
      num:SetText(curLayer)
      num:SetTextColor(220, 145, 79)
      if i == 1 then
        lineItem:Show()
        num:SetTextColor(160, 212, 228)
        line:SetTexUV("img_point_blueline_mh.png")
      end
      if i == 2 then
        selIcon:Show()
        num:SetTextColor(255, 255, 255)
      else
        selIcon:Hide()
      end
      if nLayer < curLayer and curLayer % 5 == 0 and not bAreadyShowStar then
        num:Hide()
        starIcon:Show()
        content:Show()
        content2:Show()
        restLevelNum:Show()
        restLevelNum:SetText(GetS(70665, curLayer - nLayer))
        bAreadyShowStar = true
      else
        num:Show()
        starIcon:Hide()
        content:Hide()
        content2:Hide()
        restLevelNum:Hide()
      end
      if i == 8 or curLayer == ns_luck_square_config.max_layer then
        line:Hide()
      else
        line:Show()
      end
      if curLayer > ns_luck_square_config.max_layer then
        lineItem:Hide()
      else
        lineItem:Show()
      end
    end
  end
end

function LuckSquareGameView:UpdateCell(cell, itemdata)
  local iconBtn = self:GetChild("IconBtn", cell)
  local icon = self:GetChild("IconBtnIcon", cell)
  local num = self:GetChild("IconBtnNum", cell)
  local name = self:GetChild("IconBtnName", cell)
  iconBtn:SetClientUserData(0, itemdata.id)
  SetItemIcon(icon, itemdata.id)
  num:SetText("x" .. itemdata.num)
end

function LuckSquareGameView:ResetAllBox(boxPosTbl, nLayer)
  local center = getglobal("LuckSquareGameCenter")
  local boxPicTbl = {
    {
      normal = "img_blind_box02_mh.png",
      reward = "img_blind_box04_mh.png"
    },
    {
      normal = "img_blind_box01_mh.png",
      reward = "img_blind_box03_mh.png"
    },
    {
      normal = "img_blind_box01_mh.png",
      reward = "img_blind_box03_mh.png"
    },
    {
      normal = "img_blind_box02_mh.png",
      reward = "img_blind_box04_mh.png"
    }
  }
  for i = 1, 4 do
    local icon = self:GetChild("BoxBtn" .. i .. "Icon", center)
    icon:SetSize(91, 123)
    icon:SetTexUV("img_question_mh.png")
    local num = self:GetChild("BoxBtn" .. i .. "Num", center)
    num:SetText("")
    local boxBtn = self:GetChild("BoxBtn" .. i, center)
    boxBtn:SetPoint("center", center:GetName(), "center", boxPosTbl[i].x, boxPosTbl[i].y)
    boxBtn:SetAngle(0)
    local bg = self:GetChild("BoxBtn" .. i .. "Bg", center)
    if nLayer % 5 == 0 then
      bg:SetTexUV(boxPicTbl[i].reward)
      icon:SetTexUV("img_question02_mh.png")
    else
      bg:SetTexUV(boxPicTbl[i].normal)
    end
  end
  self:HideBoxLight()
  self:HideBoxOpenLight()
  self:HideDownLight()
end

function LuckSquareGameView:UpdateIcon(allRandomItemData, idx)
  local center = getglobal("LuckSquareGameCenter")
  local icon = self:GetChild("BoxBtn" .. idx .. "Icon", center)
  icon:SetSize(120, 120)
  SetItemIcon(icon, allRandomItemData[idx].id)
  local num = self:GetChild("BoxBtn" .. idx .. "Num", center)
  num:SetText(allRandomItemData[idx].num)
  num:Hide()
end

function LuckSquareGameView:ShowSelBoxLight(curSelBoxIdx)
  local light = getglobal("LuckSquareGameCenterLight")
  if light then
    light:Show()
    light:SetUVAnimation(60, true)
    light:SetPoint("center", "LuckSquareGameCenterBoxBtn" .. curSelBoxIdx, "center", 0, 0)
  end
end

function LuckSquareGameView:HideBoxLight()
  local light = getglobal("LuckSquareGameCenterLight")
  if light then
    light:Hide()
    light:StopUVAnim()
  end
end

function LuckSquareGameView:ShowSelBoxOpenLight(curSelBoxIdx)
  local light = getglobal("LuckSquareGameLevelLayerOpenLight")
  if light then
    light:Show()
    light:SetUVAnimation(70, false)
    light:SetPoint("center", "LuckSquareGameCenterBoxBtn" .. curSelBoxIdx .. "Icon", "center", 0, -8)
  end
end

function LuckSquareGameView:HideBoxOpenLight()
  local light = getglobal("LuckSquareGameLevelLayerOpenLight")
  if light then
    light:Hide()
    light:StopUVAnim()
  end
end

function LuckSquareGameView:ShowDownLight(curSelBoxIdx)
  local light = getglobal("LuckSquareGameLevelLayerDownLight")
  if light then
    light:Show()
    light:SetUVAnimation(30, false)
    light:SetPoint("top", "LuckSquareGameCenterBoxBtn" .. curSelBoxIdx .. "Icon", "center", 0, 0)
  end
end

function LuckSquareGameView:HideDownLight()
  local light = getglobal("LuckSquareGameLevelLayerDownLight")
  if light then
    light:Hide()
    light:StopUVAnim()
  end
end

function LuckSquareGameView:ShowSelBox(allRandomItemData, curSelBoxIdx)
  self:UpdateIcon(allRandomItemData, curSelBoxIdx)
end

function LuckSquareGameView:ShowOtherBox(allRandomItemData, curSelBoxIdx)
  for i = 1, 4 do
    if i ~= curSelBoxIdx then
      self:UpdateIcon(allRandomItemData, i)
    end
  end
end

function LuckSquareGameView:UpdateBoxPos(idx, posTbl)
  local center = getglobal("LuckSquareGameCenter")
  local boxBtn = self:GetChild("BoxBtn" .. idx, center)
  boxBtn:SetPoint("center", center:GetName(), "center", posTbl.x, posTbl.y)
end

function LuckSquareGameView:UpdateBoxAngle(idx, angle)
  local center = getglobal("LuckSquareGameCenter")
  local boxBtn = self:GetChild("BoxBtn" .. idx, center)
  boxBtn:SetAngle(angle)
end

function LuckSquareGameView:ShowBuff(buffdata)
  if buffdata then
    local count = table.num_pairs(buffdata)
    local buffID = {}
    for key, value in pairs(buffdata) do
      table.insert(buffID, key)
    end
    local buffNum = #self.define.buffID
    if 0 < count then
      for i = 1, buffNum do
        local btn = getglobal("LuckSquareGameBuffBtn" .. i)
        local icon1 = getglobal("LuckSquareGameBuffBtn" .. i .. "Normal")
        local icon2 = getglobal("LuckSquareGameBuffBtn" .. i .. "PushedBG")
        if i <= count then
          local id = buffID[i] or 0
          btn:Show()
          btn:SetClientUserData(0, id)
          icon1:SetTextureHuiresXml("ui/mobile/texture0/blindbox.xml")
          icon1:SetTexUV("skill_" .. id .. ".png")
          icon2:SetTextureHuiresXml("ui/mobile/texture0/blindbox.xml")
          icon2:SetTexUV("skill_" .. id .. ".png")
        else
          btn:Hide()
        end
      end
    else
      for i = 1, buffNum do
        local btn = getglobal("LuckSquareGameBuffBtn" .. i)
        btn:Hide()
      end
    end
  end
end

return LuckSquareGameView
