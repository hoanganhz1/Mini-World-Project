local CreatorFestivalLotteryView = Class("CreatorFestivalLotteryView", ClassList.UIBaseView)

function CreatorFestivalLotteryView:Create(param)
  return ClassList.CreatorFestivalLotteryView.new(param)
end

function CreatorFestivalLotteryView:Init(param)
  self.define = param.define
  self.define.UIWheel = self:GetChild("Wheel")
  self.define.UIWheelBkg = self:GetChild("Bkg", self.define.UIWheel)
  self.define.UIWheelBase = self:GetChild("Base", self.define.UIWheel)
  self.define.UITaskInfo = self:GetChild("TaskBtnInfo")
  self.define.UITaskTime = self:GetChild("TaskBtnTime")
  self.define.UIBlock = self:GetChild("Block")
  self.define.UIShadowBkg = self:GetChild("ShadowBkg")
  self.define.UITimes = self:GetChild("PlayLotteryBtnTimes")
  self.define.Gifts = {}
  self.define.GiftNames = {}
  for i = 1, self.define.wheelGiftNum do
    table.insert(self.define.Gifts, i, self:GetChild("Gift" .. i, self.define.UIWheel))
    table.insert(self.define.GiftNames, i, self:GetChild("Name" .. i, self.define.UIWheel))
  end
  self.define.wheelRadius = self.define.UIWheelBkg:GetWidth() * 0.26
  self.define.UIMaps = {}
  for i = 1, self.define.MapMax do
    self.define.UIMaps[i] = self:GetChild("Map" .. i)
  end
end

function CreatorFestivalLotteryView:SetGiftName(i, name)
  if i and name then
    self.define.GiftNames[i]:SetText(name)
  end
end

function CreatorFestivalLotteryView:GetUIWheel()
  return self.define.UIWheel
end

function CreatorFestivalLotteryView:SetBlockDraw(flag)
  if flag then
    self.define.UIBlock:Show()
  else
    self.define.UIBlock:Hide()
  end
end

function CreatorFestivalLotteryView:InitLotteryWheel()
  self:InitWheelGiftPositions()
  self:SetGiftsPosition(1)
end

function CreatorFestivalLotteryView:InitWheelGiftPositions()
  local gradulAngle = 0
  for i = 1, self.define.wheelGiftPositionNum do
    gradulAngle = (i - 1) / self.define.wheelGiftPositionNum * 2 * math.pi
    table.insert(self.define.wheelGiftPositions, i, {
      x = math.sin(gradulAngle),
      y = -math.cos(gradulAngle),
      angle = (i - 1) * 360 / self.define.wheelGiftPositionNum
    })
  end
end

function CreatorFestivalLotteryView:SetGiftsPosition(rotateIndex)
  if #self.define.wheelGiftPositions ~= self.define.wheelGiftPositionNum then
    self:InitWheelGiftPositions()
  end
  for i, v in ipairs(self.define.Gifts) do
    local posInd = self.define.wheelGiftPositions[((i - 1) * self.define.giftGapDis + rotateIndex - 1) % self.define.wheelGiftPositionNum + 1]
    self.define.UIWheelBkg:SetAngle(posInd.angle)
    v:SetAngle(posInd.angle)
    v:SetPoint("center", self.define.UIWheel:GetName(), "center", posInd.x * self.define.wheelRadius, posInd.y * self.define.wheelRadius)
    self.define.GiftNames[i]:SetAngle(posInd.angle)
    self.define.GiftNames[i]:SetPoint("center", self.define.UIWheel:GetName(), "center", posInd.x * self.define.wheelRadius * 1.35, posInd.y * self.define.wheelRadius * 1.35)
  end
end

function CreatorFestivalLotteryView:refreshAllMap(mapids)
  if mapids == nil then
    return
  end
  for i = 1, self.define.MapMax do
    local uiMap = self.define.UIMaps[i]
    if uiMap then
      local pic = self:GetChild("Pic", uiMap)
      local name = self:GetChild("Name", uiMap)
      local uiEventPanel = self:GetChild("EventPanel", uiMap)
      uiEventPanel:Hide()
      self:HideDowloadMap(i)
      pic:SetTexture(mapservice.thumbnailDefaultTexture)
      local map = GetInst("CreatorFestivalService"):GetMapInfoByOwid(mapids[i])
      if map then
        standReportEvent("9910", "MAINCONTENT_ACTIVITIES", "Collectionbutton", "view", {
          standby1 = mapids[i],
          standby2 = i
        })
        standReportEvent("9910", "MAINCONTENT_ACTIVITIES", "Map", "view", {
          standby1 = mapids[i],
          standby2 = i
        })
        GetMapThumbnail(map, pic:GetName(), true)
        local maptitle = map.name or ""
        local strlen, bdef = getStringLength(maptitle, 18)
        if bdef then
          maptitle = string.sub(maptitle, 1, strlen) .. "..."
        end
        name:SetText(maptitle)
      else
        name:SetText("")
      end
    end
  end
end

function CreatorFestivalLotteryView:ShowDowloadMap(uiClientId, isBegin)
  if uiClientId == nil then
    return
  end
  local uiMap = self.define.UIMaps[uiClientId]
  if uiMap == nil then
    return
  end
  local uiMask = self:GetChild("Mask", uiMap)
  local uiProgressBkg = self:GetChild("ProgressBarBkg", uiMap)
  local uiProgressTex = self:GetChild("ProgressTex", uiMap)
  local uiEventPanel = self:GetChild("EventPanel", uiMap)
  uiMask:Show()
  uiProgressBkg:Show()
  uiProgressTex:SetTexUV("board_create_downloading")
  if isBegin then
    uiProgressTex:SetWidth(0)
  end
  uiProgressTex:Show()
  uiEventPanel:Show()
end

function CreatorFestivalLotteryView:HideDowloadMap(uiClientId)
  if uiClientId == nil then
    return
  end
  local uiMap = self.define.UIMaps[uiClientId]
  if uiMap == nil then
    return
  end
  local uiMask = self:GetChild("Mask", uiMap)
  local uiProgressBkg = self:GetChild("ProgressBarBkg", uiMap)
  local uiProgressTex = self:GetChild("ProgressTex", uiMap)
  local uiEventPanel = self:GetChild("EventPanel", uiMap)
  uiMask:Hide()
  uiProgressBkg:Hide()
  uiProgressTex:Hide()
  uiEventPanel:Hide()
end

function CreatorFestivalLotteryView:updateMapProgress(uiClientId, state, map)
  if uiClientId == nil or state == nil then
    return
  end
  local uiMap = self.define.UIMaps[uiClientId]
  if uiMap == nil then
    return
  end
  local uiProgressBkg = self:GetChild("ProgressBarBkg", uiMap)
  local uiProgressTex = self:GetChild("ProgressTex", uiMap)
  local width = uiProgressBkg:GetRealWidth2()
  local tex = state.progress == 100 and "board_create_downloading" or "board_create_Finish"
  uiProgressTex:SetTexUV(tex)
  uiProgressTex:SetWidth(width * (state.progress / 100))
end

function CreatorFestivalLotteryView:SetCollectBtnPic(uiClientId, isCollected)
  if uiClientId == nil or isCollected == nil then
    return
  end
  local uiMap = self.define.UIMaps[uiClientId]
  if uiMap == nil then
    return
  end
  local uiNormal = self:GetChild("CollectBtnNormal", uiMap)
  local uiPushBg = self:GetChild("CollectBtnPushedBG", uiMap)
  local img = isCollected and "icon_create_alreadycollection" or "icon_create_collection"
  uiNormal:SetTexUV(img)
  uiPushBg:SetTexUV(img)
end

function CreatorFestivalLotteryView:SetTaskInfoText(text, noPrefix)
  local str = ""
  if noPrefix then
    str = tostring(text)
  else
    str = "#cFFDD00" .. GetS(110006) .. "#n" .. tostring(text)
  end
  self.define.UITaskInfo:SetText(str)
end

function CreatorFestivalLotteryView:SetTaskTimeText(ptext, text)
  self.define.UITaskTime:SetText(tostring(ptext) .. tostring(text))
end

function CreatorFestivalLotteryView:SetTimes(times)
  local str = GetS(110012) .. "\239\188\154" .. tostring(times)
  self.define.UITimes:SetText(str)
end
