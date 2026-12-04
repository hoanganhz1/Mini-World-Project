local CloudServerPlayerView = Class("CloudServerPlayerView", ClassList.UIBaseView)

function CloudServerPlayerView:Create(param)
  return ClassList.CloudServerPlayerView.new(param)
end

function CloudServerPlayerView:Init()
  self.playerTabList = getglobal("CloudServerPlayerTabs")
  self.playerOperate = getglobal("CloudServerPlayerOperate")
  self.playerInfoList = getglobal("CloudServerPlayerList")
  self.playerOperatePanel = getglobal("CloudServerPlayerOperatePanel")
  self.blacklistOperatePanel = getglobal("CloudServerPlayerBlacklistOperatePanel")
  self.permissionOperatePanel = getglobal("CloudServerPlayerPermissionOperatePanel")
  self.whitelistOperatePanel = getglobal("CloudServerPlayerWhitelistOperatePanel")
  self.addBlackPanel = getglobal("CloudServerPlayerAddBlackPanel")
  self.searchPlayerEdit = getglobal("CloudServerPlayerTabsSearchEdit")
end

function CloudServerPlayerView:SetPlayerPageDetail(index, param)
  if param == nil then
    return
  end
  local num = self.define.playerTabsCount
  local subIndex = index
  self:ShowPlayerPageSubPanel(subIndex, param)
end

function CloudServerPlayerView:SetPlayerPageTabsState(id)
  local count = self.define.playerTabsCount
  for i = 1, count do
    local tabBtn = self:GetChild("Tab" .. i, self.playerTabList)
    local checkPic = self:GetChild("Checked", tabBtn)
    local name = self:GetChild("Name", tabBtn)
    local offsetX = (self.define.playerTabsOffsetX + self.define.playerTabsWidth) * (i - 1)
    local offsetY = self.define.playerTabsOffsetY
    tabBtn:SetPoint("left", self.playerTabList:GetName(), "left", offsetX, offsetY)
    name:SetText(self.define.playerPageTabsName[i])
    if i == id then
      name:SetTextColor(76, 76, 76)
      checkPic:Show()
    else
      checkPic:Hide()
      name:SetTextColor(191, 228, 227)
    end
  end
end

function CloudServerPlayerView:SetPlayerPageBottomBtnState(id)
  local clearBtn = self:GetChild("ClearBtn", self.playerOperate)
  local copyBtn = self:GetChild("CopyBtn", self.playerOperate)
  local invitationBtn = self:GetChild("InvitationBtn", self.playerOperate)
  local refreshBtn = self:GetChild("RefreshBtn", self.playerOperate)
  local addBlacklistBtn = self:GetChild("AddBlacklistBtn", self.playerOperate)
  local clearManagementBtn = self:GetChild("ClearManagementBtn", self.playerOperate)
  local clearSuperManagementBtn = self:GetChild("ClearSuperManagementBtn", self.playerOperate)
  clearBtn:Hide()
  copyBtn:Hide()
  invitationBtn:Hide()
  refreshBtn:Hide()
  addBlacklistBtn:Hide()
  clearManagementBtn:Hide()
  clearSuperManagementBtn:Hide()
  if id == self.define.playerTabType.PlayerTab then
    refreshBtn:Show()
  elseif id == self.define.playerTabType.WhiteListTab then
    clearBtn:Show()
    copyBtn:Show()
    invitationBtn:Show()
  elseif id == self.define.playerTabType.BlackListTab then
    clearBtn:Show()
    copyBtn:Show()
    addBlacklistBtn:Show()
  elseif id == self.define.playerTabType.PermissionTab then
    clearManagementBtn:Show()
    clearSuperManagementBtn:Show()
    copyBtn:Show()
  elseif id == self.define.playerTabType.SearchTab then
  end
end

function CloudServerPlayerView:ShowPlayerPageSubPanel(id, param)
  self:SetPlayerPageTabsState(id)
  self:SetPlayerPageBottomBtnState(id)
  if id == self.define.playerTabType.PermissionTab then
    self:ShowPermissionPanel(param)
  else
    self:ShowPlayerPagePlayerTabInfo(param)
  end
end

function CloudServerPlayerView:ShowPermissionPanel(param)
  local superManagementNum = #param.superManagementList or 0
  local managementNum = #param.managementList or 0
  for k, v in pairs(param.superManagementList) do
    local selected = false
    if k == param.selectIndex then
      selected = true
    end
    self:ShowPlayerPageSinglePlayerInfo(k, v, selected)
  end
  for i = 1, managementNum do
    local selected = false
    if i + superManagementNum == param.selectIndex then
      selected = true
    end
    self:ShowPlayerPageSinglePlayerInfo(i + superManagementNum, param.managementList[i], selected)
  end
  self:SetPermissionPanelListState(superManagementNum, managementNum)
end

function CloudServerPlayerView:SetPermissionPanelListState(num1, num2)
  self.playerInfoList:Show()
  local ui_titleFrame = self:GetChild("TilePanel", self.playerInfoList)
  local ui_titleFrame1 = self:GetChild("Tile1Panel", self.playerInfoList)
  local ui_title = self:GetChild("Name", ui_titleFrame)
  local ui_title1 = self:GetChild("Name", ui_titleFrame1)
  ui_title:SetLinkTextColor(77, 112, 117)
  ui_title:SetText("#L" .. GetS(9563) .. " (" .. num1 .. "/5)", 77, 112, 117)
  ui_title1:SetLinkTextColor(77, 112, 117)
  ui_title1:SetText("#L" .. GetS(9564) .. " (" .. num2 .. "/5)", 77, 112, 117)
  ui_titleFrame:Show()
  ui_titleFrame1:Show()
  ui_titleFrame:SetPoint("topleft", self.playerInfoList:GetName() .. "Plane", "topleft", 2, 0)
  ui_titleFrame1:SetPoint("topleft", ui_titleFrame:GetName(), "topleft", 2, 35)
  local allUiNum = self.define.playerInfoCount
  for i = 1, allUiNum do
    local ui_playerInfo = self:GetChild("Player" .. i, self.playerInfoList)
    if i > num1 + num2 then
      ui_playerInfo:Hide()
    else
      ui_playerInfo:Show()
    end
    local index = i
    if num1 < index then
      index = index - num1
    end
    local offsetX = 0
    local offsetY = 0
    local rowNum = math.ceil(index / 2)
    local planeHeight = rowNum * (self.define.playerInfoOffsetY + self.define.playerInfoHeight)
    if planeHeight < self.define.playerInfoPlaneHeight then
      planeHeight = self.define.playerInfoPlaneHeight
    end
    offsetY = (self.define.playerInfoOffsetY + self.define.playerInfoHeight) * (rowNum - 1)
    if index % 2 == 1 then
      offsetX = 0
    elseif index % 2 == 0 then
      offsetX = self.define.playerInfoOffsetX + self.define.playerInfoWidth
    end
    if i == num1 + 1 and 0 < num1 then
      local temp
      if num1 % 2 == 1 then
        temp = num1
      elseif num1 % 2 == 0 then
        temp = num1 - 1
      end
      local lastPlayerInfo = self:GetChild("Player" .. temp, self.playerInfoList)
      ui_titleFrame1:SetPoint("topleft", lastPlayerInfo:GetName(), "bottomleft", 0, 10)
    end
    if num1 >= i then
      ui_playerInfo:SetPoint("topleft", ui_titleFrame:GetName(), "topleft", offsetX, offsetY + 35)
    else
      ui_playerInfo:SetPoint("topleft", ui_titleFrame1:GetName(), "topleft", offsetX, offsetY + 35)
    end
  end
  local ui_plane = self:GetChild("Plane", self.playerInfoList)
  local planeHeight = (math.ceil(num1 / 2) + math.ceil(num2 / 2)) * (self.define.playerInfoOffsetY + self.define.playerInfoHeight) + 70
  if planeHeight < self.define.playerInfoPlaneHeight then
    planeHeight = self.define.playerInfoPlaneHeight
  end
  ui_plane:SetHeight(planeHeight)
  self.playerInfoList:setCurOffsetY(1)
end

function CloudServerPlayerView:ShowPlayerPagePlayerTabInfo(param)
  if param == nil then
    return
  end
  local num
  if param.playerList == nil then
    num = 0
  else
    num = #param.playerList
  end
  local isSelected = false
  local ui_titleFrame = self:GetChild("TilePanel", self.playerInfoList)
  local ui_titleFrame1 = self:GetChild("Tile1Panel", self.playerInfoList)
  ui_titleFrame:Hide()
  ui_titleFrame1:Hide()
  self:SetPlayerPagePlayerListState(num)
  for i = 1, num do
    if i == param.selectIndex then
      isSelected = true
    else
      isSelected = false
    end
    self:ShowPlayerPageSinglePlayerInfo(i, param.playerList[i], isSelected)
  end
end

function CloudServerPlayerView:ShowPlayerPageSinglePlayerInfo(index, param, selected)
  local ui_player = self:GetChild("Player" .. index, self.playerInfoList)
  local ui_check = self:GetChild("Check", ui_player)
  local ui_name = self:GetChild("Name", ui_player)
  local ui_icon = self:GetChild("HeadIcon", ui_player)
  local ui_time = self:GetChild("Time", ui_player)
  if param.recentLoginTime then
    ui_time:Show()
    local cur_day = GetDayTime(os.time())
    local time = cur_day * 86400 - param.recentLoginTime
    local day = GetDayTime(time)
    if 0 < time then
      ui_time:SetText(day + 1 .. GetS(514))
      ui_time:SetTextColor(61, 69, 70)
    elseif os.time() - param.recentLoginTime <= 600 then
      ui_time:SetText(GetS(9552))
      ui_time:SetTextColor(1, 194, 16)
    else
      ui_time:SetText(os.date("%H:%M", param.recentLoginTime) .. GetS(516))
      ui_time:SetTextColor(61, 69, 70)
    end
  else
    ui_time:Hide()
  end
  if selected then
    ui_check:Show()
  else
    ui_check:Hide()
  end
  ui_name:SetText(param.name)
  HeadCtrl:SetPlayerHeadByUin(ui_icon:GetName(), param.uin, param.model, param.skinId)
end

function CloudServerPlayerView:SetPlayerPagePlayerListState(num)
  if num <= 0 or num == nil then
    self.playerInfoList:Hide()
    return
  else
    self.playerInfoList:Show()
  end
  local allUiNum = self.define.playerInfoCount
  for i = 1, allUiNum do
    local ui_playerInfo = self:GetChild("Player" .. i, self.playerInfoList)
    if num < i then
      ui_playerInfo:Hide()
    else
      ui_playerInfo:Show()
    end
    local offsetX = 0
    local offsetY = 0
    local rowNum = math.ceil(i / 2)
    local planeHeight = rowNum * (self.define.playerInfoOffsetY + self.define.playerInfoHeight)
    if planeHeight < self.define.playerInfoPlaneHeight then
      planeHeight = self.define.playerInfoPlaneHeight
    end
    offsetY = (self.define.playerInfoOffsetY + self.define.playerInfoHeight) * (rowNum - 1)
    if i % 2 == 1 then
      offsetX = 0
    elseif i % 2 == 0 then
      offsetX = self.define.playerInfoOffsetX + self.define.playerInfoWidth
    end
    ui_playerInfo:SetPoint("topleft", self.playerInfoList:GetName() .. "Plane", "topleft", offsetX, offsetY)
  end
  local ui_plane = self:GetChild("Plane", self.playerInfoList)
  local planeHeight = math.ceil(num / 2) * (self.define.playerInfoOffsetY + self.define.playerInfoHeight)
  if planeHeight < self.define.playerInfoPlaneHeight then
    planeHeight = self.define.playerInfoPlaneHeight
  end
  ui_plane:SetHeight(planeHeight)
end

function CloudServerPlayerView:PlayerPagePlayerInfoSelected(index, lastIndex)
  if index == nil or lastIndex == nil or index == lastIndex then
    return
  end
  local ui_player = self:GetChild("Player" .. index, self.playerInfoList)
  local ui_check = self:GetChild("Check", ui_player)
  ui_check:Show()
  if 0 < lastIndex then
    local ui_lastPlayer = self:GetChild("Player" .. lastIndex, self.playerInfoList)
    local ui_lastCheck = self:GetChild("Check", ui_lastPlayer)
    ui_lastCheck:Hide()
  end
end

function CloudServerPlayerView:PlayerPagePlayerInfoMorePanelShow(index, playerTabIndex, data)
  if index == nil or playerTabIndex == nil then
    return
  end
  if playerTabIndex == self.define.playerTabType.PlayerTab or playerTabIndex == self.define.playerTabType.SearchTab then
    self:PlayerPagePlayerInfoOperateShow(index, data)
  elseif playerTabIndex == self.define.playerTabType.WhiteListTab then
    self:PlayerPageWhitelistInfoOperateShow(index)
  elseif playerTabIndex == self.define.playerTabType.BlackListTab then
    self:PlayerPageBlacklistInfoOperateShow(index)
  elseif playerTabIndex == self.define.playerTabType.PermissionTab then
    self:PlayerPagePermissionInfoOperateShow(index, data)
  end
end

function CloudServerPlayerView:SetOperatePanelPos(ui_player)
  local operateFrame = self:GetChild("Bg", self.playerOperatePanel)
  if not operateFrame:IsShown() then
    return
  end
  if not ui_player then
    return
  end
  local baseBottom = operateFrame:GetBottom()
  local screenHeight = GetScreenHeight()
  local outOfBottom = false
  if baseBottom > screenHeight then
    outOfBottom = true
  end
  if outOfBottom then
    local outBottomHeight = baseBottom - screenHeight + 2
    operateFrame:SetPoint("topright", ui_player:GetName(), "topright", -60, -outBottomHeight)
  end
end

function CloudServerPlayerView:PlayerPagePlayerInfoOperateShow(index, showList)
  self.playerOperatePanel:Show()
  local ui_player = self:GetChild("Player" .. index, self.playerInfoList)
  local ui_bg = self:GetChild("Bg", self.playerOperatePanel)
  local ui_moveWhiteBtn = self:GetChild("MoveWhiteBtn", self.playerOperatePanel)
  local ui_moveBlackBtn = self:GetChild("MoveBlackBtn", self.playerOperatePanel)
  local ui_moveElevationBtn = self:GetChild("MoveElevationBtn", self.playerOperatePanel)
  local ui_moveDemotionBtn = self:GetChild("MoveDemotionBtn", self.playerOperatePanel)
  local ui_moveWhiteBtnPic = self:GetChild("Normal", ui_moveWhiteBtn)
  local ui_moveBlackBtnPic = self:GetChild("Normal", ui_moveBlackBtn)
  local ui_moveElevationBtnPic = self:GetChild("Normal", ui_moveElevationBtn)
  local ui_moveDemotionBtnPic = self:GetChild("Normal", ui_moveDemotionBtn)
  ui_bg:SetPoint("topright", ui_player:GetName(), "topright", -60, 0)
  self:CheckOperatePanelPos(ui_player)
  local btnList = {
    ui_moveWhiteBtn,
    ui_moveBlackBtn,
    ui_moveElevationBtn,
    ui_moveDemotionBtn
  }
  local picList = {
    ui_moveWhiteBtnPic,
    ui_moveBlackBtnPic,
    ui_moveElevationBtnPic,
    ui_moveDemotionBtnPic
  }
  for i = 1, #showList do
    if showList[i] and showList[i] == true then
      btnList[i]:Disable()
    else
      btnList[i]:Enable()
    end
    picList[i]:SetGray(showList[i])
  end
end

function CloudServerPlayerView:CheckOperatePanelPos(ui_player)
  threadpool:work(function()
    threadpool:wait(0.1)
    self:SetOperatePanelPos(ui_player)
  end)
end

function CloudServerPlayerView:PlayerPageWhitelistInfoOperateShow(index)
  self.whitelistOperatePanel:Show()
  local ui_player = self:GetChild("Player" .. index, self.playerInfoList)
  local ui_bg = self:GetChild("Bg", self.whitelistOperatePanel)
  ui_bg:SetPoint("topright", ui_player:GetName(), "topright", -60, 0)
  self:CheckOperatePanelPos(ui_player)
end

function CloudServerPlayerView:PlayerPageBlacklistInfoOperateShow(index)
  self.blacklistOperatePanel:Show()
  local ui_player = self:GetChild("Player" .. index, self.playerInfoList)
  local ui_bg = self:GetChild("Bg", self.blacklistOperatePanel)
  ui_bg:SetPoint("topright", ui_player:GetName(), "topright", -60, 0)
  self:CheckOperatePanelPos(ui_player)
end

function CloudServerPlayerView:PlayerPagePermissionInfoOperateShow(index, data)
  self.permissionOperatePanel:Show()
  local ui_movetoText = self:GetChild("MoveToBtnName", self.permissionOperatePanel)
  local ui_clearText = self:GetChild("ClearBtnName", self.permissionOperatePanel)
  local ui_movetoIcon = self:GetChild("MoveToBtnIcon", self.permissionOperatePanel)
  local ui_clearIcon = self:GetChild("ClearBtnIcon", self.permissionOperatePanel)
  local ui_player = self:GetChild("Player" .. index, self.playerInfoList)
  local ui_bg = self:GetChild("Bg", self.permissionOperatePanel)
  ui_clearIcon:SetTextureHuiresXml("ui/mobile/texture0/friend.xml")
  ui_clearIcon:SetTexUV("icon_no")
  ui_bg:SetPoint("topright", ui_player:GetName(), "topright", -60, 0)
  self:CheckOperatePanelPos(ui_player)
  if data[1] == self.define.playerType.SuperManagement then
    ui_movetoText:SetText(GetS(9557))
    ui_movetoIcon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    ui_movetoIcon:SetTexUV("icon_admin_super")
  elseif data[1] == self.define.playerType.Management then
    ui_movetoText:SetText(GetS(9556))
    ui_movetoIcon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    ui_movetoIcon:SetTexUV("icon_admin_super")
  end
  ui_clearText:SetText(GetS(9569))
end

function CloudServerPlayerView:SetTipsFrameShow(type)
  local ui_tipsFrame = getglobal("CloudServerPlayerTips")
  local ui_text = self:GetChild("Text", ui_tipsFrame)
  local ui_bkgtext = self:GetChild("BkgText", ui_tipsFrame)
  ui_tipsFrame:Show()
  if type == 1 then
    ui_text:SetText(GetS(9726))
    ui_bkgtext:SetText(GetS(9570))
    ui_tipsFrame:SetPoint("topleft", "CloudServerPlayerListTile1PanelName", "topright", -90, 0)
  else
    ui_text:SetText(GetS(9727))
    ui_bkgtext:SetText(GetS(9571))
    ui_tipsFrame:SetPoint("topleft", "CloudServerPlayerListTile1PanelName", "topright", -90, 0)
  end
end

function CloudServerPlayerView:SetTipsFrameHide()
  local ui_tipsFrame = getglobal("CloudServerPlayerTips")
  ui_tipsFrame:Hide()
end
