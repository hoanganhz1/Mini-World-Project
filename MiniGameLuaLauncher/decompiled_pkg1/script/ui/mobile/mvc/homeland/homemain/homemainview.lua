local HomeMainView = Class("HomeMainView", ClassList.UIBaseView)

function HomeMainView:Create(param)
  return ClassList.HomeMainView.new(param)
end

function HomeMainView:Init()
  self.HomeMain = getglobal("HomeMain")
  self.Top = self:GetChild("Top", self.HomeMain)
  self.TopRightBkg = self:GetChild("RightBkg", self.Top)
  self.MorePanel = self:GetChild("MorePanel", self.HomeMain)
  self.NoticeFrame = self:GetChild("NoticeFrame", self.HomeMain)
  self.NoticeText = self:GetChild("NoticeFrameNoticeText", self.HomeMain)
  self.WaterMarkFrame = self:GetChild("WaterMarkFrame", self.HomeMain)
  self.EditModeTip = self:GetChild("EditModeTip", self.Top)
  self.RoleInfo = self:GetChild("RoleInfo", self.Top)
  self.RoleInfoName = self:GetChild("Name", self.RoleInfo)
  self.RoleInfoUin = self:GetChild("Uin", self.RoleInfo)
  self.RoleInfoSex = self:GetChild("Sex", self.RoleInfo)
  self.RoleInfoHead = self:GetChild("Head", self.RoleInfo)
  self.RoleInfoHeadIcon = self:GetChild("HeadIcon", self.RoleInfo)
  self.RoleInfoHomeLevel = self:GetChild("HomeLevelBtnLevel", self.RoleInfo)
  self.HomeLevel = self:GetChild("HomeLevel", self.HomeMain)
  self.HomeLevelTips = self:GetChild("Tips", self.HomeLevel)
  self.HomeLevelBkg = self:GetChild("Bkg", self.HomeLevel)
  self.HomeLevelDescBkg = self:GetChild("DescBkg", self.HomeLevel)
  self.HomeLevelLine = self:GetChild("Line", self.HomeLevel)
  self.CurLevelDesc = self:GetChild("LevelDesc", self.HomeLevel)
  self.CurLevelDescValue = self:GetChild("LevelDescValue", self.HomeLevel)
  self.NextLevelDesc = self:GetChild("NextLevelDesc", self.HomeLevel)
  self.NextLevelDescValue = self:GetChild("NextLevelDescValue", self.HomeLevel)
  self.ProcessBar = self:GetChild("ProcessBar", self.RoleInfo)
  self.ProcessValue = self:GetChild("Process", self.ProcessBar)
  self.FriendBtn = self:GetChild("FriendBtn", self.HomeMain)
  self.Guide = self:GetChild("Guide", self.HomeMain)
  local ui, key, value
  self.BtnGroup = {}
  self.BtnRedTagGroup = {}
  for parent, info in pairs(self.define.BtnDefine) do
    for i = 1, #info do
      value = info[i]
      key = value.btnName
      self.BtnGroup[key] = {}
      self.BtnGroup[key].Btn = self:GetChild(parent .. key, self.HomeMain)
      ui = self:GetChild("Name", self.BtnGroup[key].Btn)
      if ui and value.name then
        ui:SetText(GetS(value.name))
        self.BtnGroup[key].Name = ui
      end
      ui = self:GetChild("Icon", self.BtnGroup[key].Btn)
      if ui then
        if value.xmlName and value.iconName then
          ui:SetTextureHuiresXml(string.format("ui/mobile/texture2/%s.xml", value.xmlName))
          ui:SetTexUV(value.iconName)
        end
        self.BtnGroup[key].Icon = ui
      end
      ui = self:GetChild("RedTag", self.BtnGroup[key].Btn)
      if ui then
        ui:Hide()
        self.BtnRedTagGroup[key] = ui
      end
    end
  end
  self.backpackIcon = getglobal("PlayMainFrameBackpack")
  self.harvestAnimLayer = getglobal("HomeMainHarvestAnim")
end

function HomeMainView:SetHomeMainVisible(isVisible)
  if isVisible then
    self.HomeMain:Show()
  else
    self.HomeMain:Hide()
  end
end

function HomeMainView:UpdateUI(isMaster, isModify, friendUin, friendProfile, isNeedReport)
  local cid = isModify and "MAP" or "CONTAINER"
  self:UpdateRoleInfo(isMaster, friendUin, friendProfile)
  if isModify then
    self.FriendBtn:Hide()
    self.EditModeTip:Show()
  else
    if isNeedReport then
      Homeland_StandReportSingleEvent(cid, "HomelandFriendsList", "view")
    end
    self.FriendBtn:Show()
    self.EditModeTip:Hide()
  end
  self:UpdateTopAreaBtns(isMaster, isModify, cid, isNeedReport)
  self:UpdateMorePanel(isMaster)
end

function HomeMainView:UpdateLevelProgress(value, level)
  value = 1 < value and 1 or value
  value = value < 0 and 0 or value
  self.ProcessBar:SetValue(value * 100)
  self.ProcessValue:SetWidth(140 * value)
  self.RoleInfoHomeLevel:SetText(GetS(41183, level))
end

function HomeMainView:UpdateRoleInfo(isMaster, friendUin, profile)
  self.RoleInfoName:SetPoint("topleft", self.RoleInfo:GetName(), "topleft", isMaster and 138 or 108, isMaster and 17 or 30)
  if isMaster then
    local nickname = ReplaceFilterString(AccountManager:getNickName())
    self.RoleInfoUin:SetText(GetS(359) .. " " .. GetMyUin())
    G_VipNamePreFixEntrency(self.RoleInfoName, AccountManager:getUin(), nickname, {
      r = 255,
      g = 255,
      b = 255
    })
    HeadCtrl:CurrentHeadIcon(self.RoleInfoHeadIcon:GetName())
    HeadFrameCtrl:CurrentHeadFrame(self.RoleInfoHead:GetName())
    self.RoleInfoUin:Show()
    self.RoleInfoSex:Show()
  elseif friendUin and 0 < friendUin then
    self.RoleInfoUin:SetText(GetS(359) .. " " .. friendUin)
    if profile then
      local RoleInfo = profile.RoleInfo
      if RoleInfo and RoleInfo.NickName then
        G_VipNamePreFixEntrency(self.RoleInfoName, friendUin, RoleInfo.NickName or "", {
          r = 255,
          g = 255,
          b = 255
        })
        HeadCtrl:SetPlayerHeadByUin(self.RoleInfoHeadIcon:GetName(), friendUin, RoleInfo.head_id, RoleInfo.SkinID, RoleInfo.HasAvatar)
      end
      self.RoleInfoHead:SetTexture(HeadFrameCtrl:getTexPath(profile.head_frame_id or 1))
    end
    self.RoleInfoUin:Hide()
    self.RoleInfoSex:Hide()
  end
  if profile then
    if profile.gender == nil or profile.gender == 0 then
      self.RoleInfoSex:SetSize(28, 10)
      self.RoleInfoSex:SetTexUV("icon_sex")
    elseif profile.gender == 1 then
      self.RoleInfoSex:SetSize(25, 25)
      self.RoleInfoSex:SetTexUV("icon_male")
    elseif profile.gender == 2 then
      self.RoleInfoSex:SetSize(25, 25)
      self.RoleInfoSex:SetTexUV("icon_female")
    end
  end
end

function HomeMainView:UpdateTopAreaBtns(isMaster, isModify, cid, isNeedReport)
  local count, spaceX = 0, 95
  local isShow, key, value
  local parentName = self.Top:GetName()
  for i = 1, #self.define.BtnDefine.Top do
    isShow = true
    value = self.define.BtnDefine.Top[i]
    key = value.btnName
    if isMaster then
      if isModify and value.isModifyShow then
        self.BtnGroup[key].Btn:Show()
      elseif not isModify and value.isMasterShow then
        self.BtnGroup[key].Btn:Show()
      else
        isShow = false
        self.BtnGroup[key].Btn:Hide()
      end
    elseif value.isNotMasterShow then
      self.BtnGroup[key].Btn:Show()
    else
      isShow = false
      self.BtnGroup[key].Btn:Hide()
    end
    if isShow then
      count = count + 1
      self.BtnGroup[key].Btn:SetPoint("right", parentName, "right", (count - 1) * spaceX * -1 - 12, 0)
      if isNeedReport then
        Homeland_StandReportSingleEvent(cid, value.reportEvent, "view")
      end
    end
  end
  self.TopRightBkg:SetWidth(count * spaceX + 168)
end

function HomeMainView:UpdateMorePanel(isMaster)
  local spaceX, spaceY = 130, 130
  local row, col = 0, 0
  local value, key
  local parentName = self.MorePanel:GetName()
  for i = 1, #self.define.BtnDefine.MorePanel do
    value = self.define.BtnDefine.MorePanel[i]
    key = value.btnName
    if isMaster and value.isMasterShow or not isMaster and value.isNotMasterShow then
      if key == "PeopleSetting" and 0 >= AccountManager:getMultiPlayer() then
        self.BtnGroup[key].Btn:Hide()
      else
        self.BtnGroup[key].Btn:Show()
        self.BtnGroup[key].Btn:SetPoint("topleft", parentName .. "Bkg", "topleft", col * spaceX, row * spaceY + 20)
        col = col + 1
        if col == 3 then
          row = row + 1
          col = 0
        end
      end
    else
      self.BtnGroup[key].Btn:Hide()
    end
  end
end

function HomeMainView:SetMorePanelVisible(isVisible)
  if isVisible then
    if not self.MorePanel:IsShown() then
      self.MorePanel:Show()
      local value, key
      for i = 1, #self.define.BtnDefine.MorePanel do
        value = self.define.BtnDefine.MorePanel[i]
        key = value.btnName
        if self.BtnGroup[key].Btn:IsShown() then
          Homeland_StandReportSingleEvent("SETTING", value.reportEvent, "view")
        end
      end
      Homeland_StandReportSingleEvent("SETTING", "Close", "view")
    end
  elseif self.MorePanel:IsShown() then
    self.MorePanel:Hide()
  end
end

function HomeMainView:UpdateHomeLevelTips(isMaster)
  if self.HomeLevel:IsShown() then
    self.HomeLevel:Hide()
  else
    self.HomeLevelTips:SetText(GetS(41105), 224, 220, 202)
    local TipsHeight = self.HomeLevelTips:GetTotalHeight()
    local level = 0
    if isMaster then
      level = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
    else
      level = GetInst("HomeLandDataManager"):GetFriendHomeLevel()
    end
    local curLevelInfo = GetInst("HomeLandConfig"):GetHomeLevelDefByLevel(level)
    self.CurLevelDesc:SetText(GetS(41109), 224, 220, 202)
    self.CurLevelDescValue:SetText(GetS(41110, level), 10, 186, 29)
    self.CurLevelDesc:AddText(GetS(curLevelInfo.StringID), 224, 220, 202)
    local CurLevelDescHeight = self.CurLevelDesc:GetTotalHeight()
    local CurLevelDescValueHeight = self.CurLevelDescValue:GetTotalHeight()
    self.CurLevelDesc:SetHeight(CurLevelDescHeight)
    self.CurLevelDescValue:SetHeight(CurLevelDescValueHeight)
    local curLevelDescHeight = math.max(CurLevelDescHeight, CurLevelDescValueHeight)
    local nextLevelDescHeight = 0
    local nextLevelInfo = GetInst("HomeLandConfig"):GetHomeLevelDefByLevel(level + 1)
    if nextLevelInfo then
      self.NextLevelDesc:Show()
      self.NextLevelDesc:SetText(GetS(41111), 224, 220, 202)
      self.NextLevelDescValue:SetText(GetS(41110, level + 1), 250, 122, 15)
      local NextLevelDescHeight = self.NextLevelDesc:GetTotalHeight()
      local NextLevelDescValueHeight = self.NextLevelDescValue:GetTotalHeight()
      self.NextLevelDesc:SetHeight(NextLevelDescHeight)
      self.NextLevelDescValue:SetHeight(NextLevelDescValueHeight)
      nextLevelDescHeight = math.max(self.NextLevelDesc:GetTotalHeight(), self.NextLevelDescValue:GetTotalHeight())
    else
      self.NextLevelDesc:Hide()
    end
    self.HomeLevelLine:SetPoint("top", self.HomeLevelDescBkg:GetName(), "top", 0, curLevelDescHeight + 25)
    local totalHeight = curLevelDescHeight + nextLevelDescHeight + 55
    self.HomeLevelBkg:SetHeight(totalHeight + TipsHeight + 70)
    self.HomeLevelDescBkg:SetHeight(totalHeight)
    self.HomeLevel:Show()
  end
end

function HomeMainView:GetBtnUIByName(btnName)
  return self.BtnGroup[btnName]
end

function HomeMainView:SetBtnVisibleByBtnName(btnName, isVisible)
  if self.BtnGroup[btnName] ~= nil and isVisible ~= nil then
    if isVisible then
      self.BtnGroup[btnName]:Show()
    else
      self.BtnGroup[btnName]:Hide()
    end
  end
end

function HomeMainView:GetBtnRedTagUIByName(btnName)
  return self.BtnRedTagGroup[btnName]
end

function HomeMainView:SetRedTagVisibleByBtnName(btnName, isVisible)
  if self.BtnRedTagGroup[btnName] ~= nil and isVisible ~= nil then
    if isVisible then
      self.BtnRedTagGroup[btnName]:Show()
    else
      self.BtnRedTagGroup[btnName]:Hide()
    end
  end
end

function HomeMainView:SetHarvestItemData(index, itemID, num)
  local item = getglobal("HomeMainHarvestAnimItem" .. index)
  if item then
    local icon = self:GetChild("Icon", item)
    SetItemIcon(icon, itemID)
    icon:SetGray(false)
    local numText = self:GetChild("Num", item)
    numText:SetText(num)
    return item
  end
end
