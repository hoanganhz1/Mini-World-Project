local CreateServer_PlayerSettingView = Class("CreateServer_PlayerSettingView", ClassList.UIBaseView)

function CreateServer_PlayerSettingView:Create(param)
  return ClassList.CreateServer_PlayerSettingView.new(param)
end

function CreateServer_PlayerSettingView:Init(param)
  self.super:Init(param)
end

function CreateServer_PlayerSettingView:InitView()
  self.widgets.input_uin:setKeyboardType(4)
  self.tab_contr = self.root:getController(self.define.tab_contr)
  self.widgets.playergrouplistN86Title = self.root:getChildByPath("playergrouplist.n86.n3")
  self.widgets.playergrouplistN87Title = self.root:getChildByPath("playergrouplist.n87.n3")
  self.widgets.playergrouplistN86Title:setText(GetS(9563))
  self.widgets.playergrouplistN87Title:setText(GetS(9564))
  self.widgets.opframe = self.root:getChild("operate_frame_left")
  self.operate_contr = self.widgets.opframe:getController(self.define.operate_contr)
  self:HideOperateFrame()
end

function CreateServer_PlayerSettingView:SetSelectedIndex(idx)
  local index = idx - 1
  if index < 0 then
    return
  end
  self.tab_contr:setSelectedIndex(index)
end

function CreateServer_PlayerSettingView:ShowPlayerPageSubPanel(index, data)
  if data == nil then
    return
  end
  if index == self.define.playerTabType.PermissionTab then
    if tolua.isnull(self.widgets.playergrouplistN86List) then
      return
    end
    if tolua.isnull(self.widgets.playergrouplistN87List) then
      return
    end
    local superManagementNum = #data.superManagementList or 0
    local managementNum = #data.managementList or 0
    self.widgets.playergrouplistN86List:setNumItems(superManagementNum)
    self.widgets.playergrouplistN87List:setNumItems(managementNum)
    local superManagementNumText = string.format("[color=#74959C] (%d/%d)[/color]", superManagementNum, self.define.ManagementNum) or GetS(9563)
    local managementNumText = string.format("[color=#74959C] (%d/%d)[/color]", managementNum, self.define.ManagementNum) or GetS(9564)
    self.widgets.playergrouplistN86Title:setText(GetS(9563) .. superManagementNumText)
    self.widgets.playergrouplistN87Title:setText(GetS(9564) .. managementNumText)
    local lineNum = math.ceil(superManagementNum / 2)
    self.widgets.playergrouplistN86List:setHeight(lineNum * 93)
    lineNum = math.ceil(managementNum / 2)
    self.widgets.playergrouplistN87List:setHeight(lineNum * 93)
    for i = 1, superManagementNum do
      local nodeItem = self.widgets.playergrouplistN86List:getChildAt(i - 1)
      self:ShowPlayerPageSinglePlayerInfo(nodeItem, data.superManagementList[i])
    end
    for i = 1, managementNum do
      local nodeItem = self.widgets.playergrouplistN87List:getChildAt(i - 1)
      self:ShowPlayerPageSinglePlayerInfo(nodeItem, data.managementList[i])
    end
  else
    if tolua.isnull(self.widgets.playerlist) then
      return
    end
    local count = #data.playerList or 0
    self.widgets.playerlist:setNumItems(count)
    for i = 1, count do
      local nodeItem = self.widgets.playerlist:getChildAt(i - 1)
      self:ShowPlayerPageSinglePlayerInfo(nodeItem, data.playerList[i])
    end
  end
end

function CreateServer_PlayerSettingView:ShowPlayerPageSinglePlayerInfo(obj, data)
  if data == nil then
    return
  end
  if tolua.isnull(obj) then
    return
  end
  local ui_name = obj:getChild("name")
  local ui_uin = obj:getChild("uin")
  local ui_headicon = obj:getChildByPath("n5.headicon")
  local ui_headframe = obj:getChildByPath("n5.headframe")
  local ui_time = obj:getChild("time")
  local uin = data.uin or 0
  local nickname = data.name or ""
  local nameStr = ReplaceFilterString(nickname)
  nameStr = GetInst("GameHallToolInterface"):CutStringByWord(nameStr, 7)
  G_VipNamePreFixEntrency(ui_name, uin, nameStr, ui_name:getColor())
  ui_uin:setText(getShortUin(uin))
  HeadCtrl:SetPlayerHeadByUin(ui_headicon, data.uin, data.model, data.skinId, data.HasAvatar)
  ui_headframe:setURL(HeadFrameCtrl:getTexPath(1))
  if data.recentLoginTime then
    ui_time:setVisible(true)
    local cur_day = GetDayTime(os.time())
    local time = cur_day * 86400 - data.recentLoginTime
    local day = GetDayTime(time)
    if 0 < time then
      ui_time:setText(day + 1 .. GetS(514))
      ui_time:setColor({
        r = 61,
        g = 69,
        b = 70
      })
    elseif os.time() - data.recentLoginTime <= 600 then
      ui_time:setText(GetS(9552))
      ui_time:setColor({
        r = 1,
        g = 194,
        b = 16
      })
    else
      ui_time:setText(os.date("%H:%M", data.recentLoginTime) .. GetS(516))
      ui_time:setColor({
        r = 61,
        g = 69,
        b = 70
      })
    end
  else
    ui_time:setVisible(false)
  end
end

function CreateServer_PlayerSettingView:ShowOperateFrame(btn, tabIndex, param, isSuperManagement, btnState)
  self.widgets.opframe:setVisible(true)
  self.widgets.btn_mask:setVisible(true)
  local btnList = {
    self.widgets.operate_frame_leftBtn_addwhite,
    self.widgets.operate_frame_leftBtn_addblack,
    self.widgets.operate_frame_leftBtn_tosupper,
    self.widgets.operate_frame_leftBtn_toadmin
  }
  for i = 1, #btnList do
    local icon = btnList[i]:getChild("n3")
    local text = btnList[i]:getChild("n4")
    icon:setColor({
      r = 255,
      g = 255,
      b = 255
    })
    text:setColor({
      r = 255,
      g = 255,
      b = 255
    })
    btnList[i]:setTouchable(true)
  end
  if tabIndex == self.define.playerTabType.PlayerTab or tabIndex == self.define.playerTabType.SearchTab then
    self.operate_contr:setSelectedIndex(4)
    if tabIndex == self.define.playerTabType.PlayerTab then
      standReportEvent("6606", "CREATE_SETTING_PLAYER", "-", "view")
      standReportEvent("6606", "CREATE_SETTING_PLAYER", "AddWhitelist", "view")
      standReportEvent("6606", "CREATE_SETTING_PLAYER", "AddBlacklist", "view")
      standReportEvent("6606", "CREATE_SETTING_PLAYER", "AddSuperAdmin", "view")
      standReportEvent("6606", "CREATE_SETTING_PLAYER", "AddAdmin", "view")
    end
    if btnState then
      for i = 1, #btnState do
        local icon = btnList[i]:getChild("n3")
        local text = btnList[i]:getChild("n4")
        if btnState[i] then
          icon:setColor({
            r = 185,
            g = 185,
            b = 185
          })
          text:setColor({
            r = 185,
            g = 185,
            b = 185
          })
        else
          icon:setColor({
            r = 255,
            g = 255,
            b = 255
          })
          text:setColor({
            r = 255,
            g = 255,
            b = 255
          })
        end
        btnList[i]:setTouchable(not btnState[i])
      end
    end
  elseif tabIndex == self.define.playerTabType.WhiteListTab then
    self.operate_contr:setSelectedIndex(2)
    standReportEvent("6606", "CREATE_SETTING_WHITELIST", "-", "view")
    standReportEvent("6606", "CREATE_SETTING_WHITELIST", "RemoveWhitelist", "view")
  elseif tabIndex == self.define.playerTabType.BlackListTab then
    self.operate_contr:setSelectedIndex(3)
    standReportEvent("6606", "CREATE_SETTING_BLACKLIST", "-", "view")
    standReportEvent("6606", "CREATE_SETTING_BLACKLIST", "RemoveBlacklist", "view")
  elseif tabIndex == self.define.playerTabType.PermissionTab then
    if isSuperManagement then
      self.operate_contr:setSelectedIndex(1)
      standReportEvent("6606", "CREATE_SETTING_ADMIN", "SetAdmin", "view")
      standReportEvent("6606", "CREATE_SETTING_ADMIN", "CancelSuperAdmin", "view")
    else
      self.operate_contr:setSelectedIndex(0)
      standReportEvent("6606", "CREATE_SETTING_ADMIN", "SetSuperAdmin", "view")
      standReportEvent("6606", "CREATE_SETTING_ADMIN", "CancelAdmin", "view")
    end
  end
  local operate_width = self.widgets.opframe:getWidth()
  local operate_height = self.widgets.opframe:getHeight()
  local btn_worldpos = btn:localToGlobal({0, 0})
  local parent_worldpos = self.root:getParent():localToGlobal({0, 0})
  local x = btn_worldpos.x - (parent_worldpos.x + operate_width)
  local y = btn_worldpos.y - (parent_worldpos.y + 5)
  local pos_y = param.pos_y or 0
  if pos_y < btn_worldpos.y + operate_height then
    y = pos_y - operate_height - (parent_worldpos.y + 5)
  end
  self.widgets.opframe:setPosition(x, y)
end

function CreateServer_PlayerSettingView:HideOperateFrame()
  self.widgets.opframe:setVisible(false)
  self.widgets.btn_mask:setVisible(false)
end

function CreateServer_PlayerSettingView:GetOperateControl()
  return self.operate_contr:getSelectedIndex()
end
