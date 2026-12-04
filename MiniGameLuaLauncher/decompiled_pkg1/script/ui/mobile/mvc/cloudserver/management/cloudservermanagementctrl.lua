local CloudServerManagementCtrl = Class("CloudServerManagementCtrl", ClassList.UIBaseCtrl)

function CloudServerManagementCtrl:Create(param)
  return ClassList.CloudServerManagementCtrl.new(param)
end

function CloudServerManagementCtrl:Init(param)
  self.define.leftTabsCount = 4
  self.define.leftTabsOffsetX = 0
  self.define.leftTabsOffsetY = 11
  self.define.leftTabsHeight = 61
  self.define.leftTabsNames = {
    [1] = "587",
    [2] = "3817",
    [3] = "4001",
    [4] = "9550"
  }
  self.define.tabType = {
    RoomTab = 1,
    PlayerTab = 2,
    ArchiveTab = 3,
    ServerTab = 4
  }
  self.define.roomInfoType = {
    Name = 1,
    Desc = 2,
    Password = 3,
    FriendPermit = 4,
    WhitelistPermit = 5,
    RoomState = 6,
    Maintain = 7,
    Notice = 8
  }
  self.define.roomInfoStr = {
    [1] = "room_name",
    [2] = "room_memo",
    [3] = "password",
    [4] = "auth_friend",
    [5] = "auth_white_list",
    [6] = "stat",
    [7] = "maintain",
    [8] = "notice"
  }
  self.define.GrayType = {Switch1 = 1, ReStart = 2}
  self.define.Close = {
    [1] = {CloseInter = 5, CloseCountDown = 10},
    [2] = {CloseInter = 5, CloseCountDown = 10}
  }
  self.define.Op_Stat = {
    None = 0,
    Starting = 1,
    Closing = 2
  }
  self.define.t_LevelConfig = {
    [1] = {
      texture = "icon_server_1"
    },
    [2] = {
      texture = "icon_server_2"
    },
    [3] = {
      texture = "icon_server_3"
    },
    [4] = {
      texture = "icon_server_4"
    }
  }
  self.define.StatConfig = {
    Closing = {
      r = 221,
      g = 140,
      b = 0,
      color = "#cDD8C00",
      texture = "icon_server_yellow"
    },
    Open = {
      r = 1,
      g = 194,
      b = 16,
      color = "#c01C210",
      texture = "icon_wifi_green"
    },
    Close = {
      r = 233,
      g = 21,
      b = 21,
      color = "#cE91515",
      texture = "icon_server_red_"
    }
  }
  self.define.operateState = false
  self.define.autoPayFastClick = false
  self.define.limitChangeTimes = 5
end

function CloudServerManagementCtrl:Start()
  getglobal("CloudServerManagement"):setUpdateTime(1)
  self.view:CloseCountDown_UI(0)
end

function CloudServerManagementCtrl:Refresh()
  self.view:ResetPasswordState()
  self.model:SetByKey("ButtonClick", false)
  local incomingdata = self.model:GetIncomingParam()
  local roomDesc = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getCloudServerInfo(incomingdata.key)
  self.view:UpdatePage4DetailAll_UI(roomDesc)
  self.m_autoPayState = roomDesc.auto_pay and roomDesc.auto_pay == 1 or false
  self.view:SetAutoPaySwitch(self.m_autoPayState)
end

function CloudServerManagementCtrl:Reset()
  self.model:SetByKey("ButtonClick", false)
  self.model:SetByKey("setRoomInfoTba", {})
  self.view:CloseCountDown_UI(0)
end

function CloudServerManagementCtrl:SetByCurKey(key, value)
  key = self.model:GetByKey("key") .. key
  self.model:SetByKey(key, value)
end

function CloudServerManagementCtrl:GetByCurKey(key)
  key = self.model:GetByKey("key") .. key
  return self.model:GetByKey(key)
end

function CloudServerManagementCtrl:LeftTabBtnClicked()
  local id = this:GetClientID()
  if id ~= self.define.tabType.RoomTab and self.model.data.isNeedSave then
    MessageBox(24, GetS(9675), function(btn)
      if btn == "right" then
        self:SaveBtnClicked()
      end
    end)
  end
  self.model.data.isNeedSave = false
  self:ShowManagement(id)
end

function CloudServerManagementCtrl:ShowManagement(tabIndex)
  local roomDesc = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getCloudServerInfo(self.model:GetByKey("key"))
  local lefttime = roomDesc.expire_time - getServerTime()
  if lefttime < 0 and tabIndex ~= self.define.tabType.ArchiveTab and tabIndex ~= self.define.tabType.ServerTab then
    ShowGameTips(GetS(9591))
    self:ShowManagement(self.define.tabType.ArchiveTab)
    return
  end
  local id = tabIndex
  local param = self.model:GetRightPageData(id)
  self.model:SetCurLeftTab(id)
  GetInst("UIManager"):Close("CloudServerPlayer")
  GetInst("UIManager"):Close("CloudServerArchive")
  self.view:SetRightPage(id, param, roomDesc)
  if id == 1 then
    local stata = false
    if self.model.data.isNeedSave then
      stata = true
    end
    self.view:SetSaveBtnState(stata)
  elseif id == 2 then
    GetInst("UIManager"):Open("CloudServerPlayer")
    GetInst("UIManager"):GetCtrl("CloudServerPlayer"):SetDataAndShow(self.model:GetCurrRoomId())
  elseif id == 3 then
    GetInst("UIManager"):Open("CloudServerArchive")
  end
  self.view:SetLeftTabState(id)
end

function CloudServerManagementCtrl:SetRoomId(id)
  if id == nil then
    return
  end
  self.model:SetCurrRoomId(id)
end

function CloudServerManagementCtrl:GetRoomId()
  return self.model:GetCurrRoomId()
end

function CloudServerManagementCtrl:SetRoomPartCellIndex(index)
  self.model:SetRoomPartCellIndex(index)
end

function CloudServerManagementCtrl:GetRoomPartCellIndex()
  return self.model:GetRoomPartCellIndex()
end

function CloudServerManagementCtrl:RoomPageName_OnFocusLost()
  local ui_name = self.view:GetRoomPageNameEditText()
  local oldName = self.model.data.pageData[self.define.tabType.RoomTab].name
  if oldName == ui_name then
    return
  end
  local text = self.view:GetRoomPageNameEditText()
  if CheckFilterString(text, false) or FilterMgr.GetFilterScore(text) then
    return
  end
  text = escape(text)
  self:ReqSetRoomInfo(self.define.roomInfoType.Name, text)
end

function CloudServerManagementCtrl:RoomPageName_OnClicked()
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.RENTSEV_NAME, CloudServerManagementCtrl.RoomPageName_OnClicked) then
    self.view:EnabledNameEdit(false)
    return
  end
  self.view:EnabledNameEdit(true)
end

function CloudServerManagementCtrl:RoomPageIntroduction_OnFocusLost()
  local roomDesc = self.view:GetRoomPageDescEditText()
  local oldRoomDesc = self.model.data.pageData[self.define.tabType.RoomTab].introduce
  if roomDesc == oldRoomDesc then
    return
  end
  local text = self.view:GetRoomPageDescEditText()
  if CheckFilterString(text, false) or FilterMgr.GetFilterScore(text) then
    return
  end
  text = escape(text)
  self:ReqSetRoomInfo(self.define.roomInfoType.Desc, text)
end

function CloudServerManagementCtrl:RoomPageIntroduction_OnClicked()
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.RENTSEV_MEMO, CloudServerManagementCtrl.RoomPageIntroduction_OnClicked) then
    self.view:EnabledDescEdit(false)
    return
  end
  self.view:EnabledDescEdit(true)
end

function CloudServerManagementCtrl:RoomPagePassword_OnFocusLost()
  local ui_password = self.view:GetChild("PasswordContent", self.view.roomPage)
  local text = ""
  if ui_password.IsCoderEditMethod and ui_password:IsCoderEditMethod() then
    text = ui_password:GetPassWord()
  else
    text = ui_password:GetText()
  end
  if CheckFilterString(text, false) or FilterMgr.GetFilterScore(text) then
    return
  end
  self:ReqSetRoomInfo(self.define.roomInfoType.Password, text)
end

function CloudServerManagementCtrl:PasswordCoderBtn_OnClick()
  local ui_password = self.view:GetChild("PasswordContent", self.view.roomPage)
  local ui_coderbtn = self.view:GetChild("PasswordCoderBtn", self.view.roomPage)
  TemplateEditBoxCoderBtn_OnClick(ui_password, ui_coderbtn)
end

function CloudServerManagementCtrl:PasswordCoderBtn_OnShow()
  local ui_password = self.view:GetChild("PasswordContent", self.view.roomPage)
  local ui_coderbtn = self.view:GetChild("PasswordCoderBtn", self.view.roomPage)
  TemplateEditBoxCoderBtn_OnShow(ui_password, ui_coderbtn)
end

function CloudServerManagementCtrl:RoomPageFriendEnterBtnClicked()
  local state = 0
  local ui_tick = self.view:GetChild("LimitFirendTick", self.view.roomPage)
  if ui_tick:IsShown() then
    state = 0
    ui_tick:Hide()
  else
    state = 1
    ui_tick:Show()
  end
  self:ReqSetRoomInfo(self.define.roomInfoType.FriendPermit, state)
end

function CloudServerManagementCtrl:RoomPageWhitelistEnterBtnClicked()
  local state = 0
  local ui_tick = self.view:GetChild("LimitWhitelistTick", self.view.roomPage)
  if ui_tick:IsShown() then
    state = 0
    ui_tick:Hide()
  else
    state = 1
    ui_tick:Show()
  end
  self:ReqSetRoomInfo(self.define.roomInfoType.WhitelistPermit, state)
end

function CloudServerManagementCtrl:RoomLimitStartSwitchClicked()
  if self.model:GetByKey("ButtonClick") then
    ShowGameTipsWithoutFilter(GetS(31028))
    return
  end
  self.model:SetByKey("ButtonClick", true)
  local id = this:GetClientID()
  local param = self.model:GetRightPageData(self.define.tabType.ServerTab)
  local switchState = param.serverState[id].state
  local state = 0
  if switchState then
    switchState = false
    state = 0
  else
    switchState = true
    state = 1
  end
  local key = self.model:GetByKey("key")
  if switchState == false then
    if self.define.Op_Stat.Closing == self:GetByCurKey("OperateStat") then
      return ShowGameTips(GetS(9749))
    end
    if self.define.Op_Stat.Starting == self:GetByCurKey("OperateStat") then
      return ShowGameTips(GetS(9764))
    end
  end
  
  local function yes_()
    self.model:SetSwitchState(id, switchState)
    self.view:SetServerPageDetail(self.define.tabType.ServerTab, param)
    if id == 1 then
      self:ReqSetRoomInfo(self.define.roomInfoType.RoomState, state)
    elseif id == 2 then
      self:ReqSetRoomInfo(self.define.roomInfoType.Maintain, state)
    end
    self.view:SetBtnGray_UI(self.define.GrayType.Switch1, state == 1 and true or false)
    if state == 0 then
      self.view:SetBtnGray_UI(self.define.GrayType.ReStart, false)
      self:ReqRoomInfo_Close(key)
    else
      self.view:SetBtnGray_UI(self.define.GrayType.ReStart, false)
      self:ReqRoomInfo_Open(key)
    end
  end
  
  local roomDesc = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getCloudServerInfo(key)
  local playercount = roomDesc.player_count or 0
  local text = GetS(9542, playercount)
  if not switchState then
    MessageBox(5, text, function(btn)
      if btn == "left" then
        yes_()
      end
    end)
  elseif roomDesc and (roomDesc.widblocked == true or IsCSRoomViolation(roomDesc.open_svr)) then
    ShowGameTips(GetS(9807))
  else
    yes_()
  end
end

function CloudServerManagementCtrl:HelpBtnClicked()
  local switch = {
    [self.define.tabType.RoomTab] = {titleId = 9649, contentId = 9650},
    [self.define.tabType.PlayerTab] = {titleId = 9651, contentId = 9652},
    [self.define.tabType.ArchiveTab] = {titleId = 9653, contentId = 9654},
    [self.define.tabType.ServerTab] = {titleId = 9655, contentId = 9656}
  }
  local id = self.model:GetCurLeftTab()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(switch[id].titleId),
    textContent = GetS(switch[id].contentId)
  })
end

function CloudServerManagementCtrl:CloseManagementPanel()
  if self.model.data.isNeedSave then
    MessageBox(24, GetS(9675), function(btn)
      if btn == "right" then
        self:SaveBtnClicked()
      end
    end)
  end
  self.model.data.isNeedSave = false
  GetInst("UIManager"):Close("CloudServerManagement")
  GetInst("UIManager"):Close("CloudServerPlayer")
  GetInst("UIManager"):Close("CloudServerArchive")
end

function CloudServerManagementCtrl:ReqSetRoomInfo(type, arg)
  if type == nil or arg == nil then
    return
  end
  if self.model:GetCurLeftTab() == self.define.tabType.RoomTab then
    self.model.data.isNeedSave = true
    self.model.data.setRoomInfoTba[type] = arg
    self.view:SetSaveBtnState(true)
  else
    local paramStr = self.define.roomInfoStr[type]
    local param = "&" .. paramStr .. "=" .. arg
    if type == self.define.roomInfoType.Notice then
      local noticeonce = RentPermitCtrl.noticeOnlyAShow and 1 or 0
      param = param .. "&notice_once=" .. noticeonce
    end
    local roomId = self.model:GetCurrRoomId()
    
    local function callback(ret, data)
      if type == self.define.roomInfoType.Notice and ret and ret.ret == 0 then
        local incomingParam = self.model:GetIncomingParam()
        local key = "CSChangeNotice_" .. incomingParam.key
        local curDate = os.date("%Y-%m-%d", getServerTime())
        local keyValue = getkv(key) or curDate .. "_0"
        local valueTab = split(keyValue, "_") or {curDate, "0"}
        if curDate == valueTab[1] then
          local num = tonumber(valueTab[2]) + 1
          setkv(key, curDate .. "_" .. num)
        else
          setkv(key, curDate .. "_1")
        end
      end
      self:RespSetRoomInfo(ret, data)
    end
    
    local operateData = {type = type, arg = arg}
    CloudServerNetMgr:SetRoomInfo(roomId, param, callback, operateData)
  end
end

function CloudServerManagementCtrl:RespSetRoomInfo(ret, data)
  if not ret then
    return
  end
  if ret.ret and ret.ret == 0 then
    if data == nil then
      return
    end
    self:SetRoomInfoCache(data.type, ns_http.func.url_decode(data.arg), ret)
  else
    ns_error_msg.show(ret, 3)
  end
end

function CloudServerManagementCtrl:SetRoomInfoCache(type, arg, ret)
  if type == nil or arg == nil then
    return
  end
  type = tonumber(type)
  local key = self.model:GetRoomKey()
  if key == nil then
    return
  end
  local data = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getCloudServerInfo(key)
  if data == nil then
    return
  end
  if type == self.define.roomInfoType.Name then
    data.room_name = unescape(arg)
    data.room_name_stat = 0
    data.room_memo_stat = 0
    self.model:SetRoomName(self.define.tabType.RoomTab, data.room_name)
    local uin, _ = getRoomUinAndRoomID(data._k_)
    self.view:ShowRoomPageNameCheckTips(uin == AccountManager:getUin())
  elseif type == self.define.roomInfoType.Desc then
    data.room_memo = arg
    data.room_name_stat = 0
    data.room_memo_stat = 0
    self.model:SetRoomIntroduction(self.define.tabType.RoomTab, data.room_memo)
    local uin, _ = getRoomUinAndRoomID(data._k_)
    self.view:ShowRoomPageDescCheckTips(uin == AccountManager:getUin())
  elseif type == self.define.roomInfoType.FriendPermit then
    if data.auth == nil then
      data.auth = {}
    end
    data.auth.af = arg
  elseif type == self.define.roomInfoType.WhitelistPermit then
    if data.auth == nil then
      data.auth = {}
    end
    data.auth.awl = arg
  elseif type == self.define.roomInfoType.RoomState then
    data.stat = arg
  elseif type == self.define.roomInfoType.Maintain then
    data.maintain = arg
  elseif type == self.define.roomInfoType.Password then
    data.password = arg ~= nil and arg or 0
  elseif type == self.define.roomInfoType.Notice then
    data.notice = arg == nil and "" or arg
    self.view:SetServerPageNotice(data.notice)
  end
  GetInst("UIManager"):GetCtrl("CloudServerLobby"):setCloudServerInfo(key, data)
end

function CloudServerManagementCtrl:SetRoomInfo(key)
  if key == nil then
    return
  end
  self.model:SetRoomKey(key)
  local data = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getCloudServerInfo(key)
  if data == nil then
    return
  end
  local roomInfo = {}
  roomInfo.name = GetCSRoomNameShow(data)
  roomInfo.room_memo = GetCSRoomMemoShow(data)
  if data.auth then
    roomInfo.friend_enter = data.auth.af or 0
    roomInfo.whitelist_enter = data.auth.awl or 0
  else
    roomInfo.friend_enter = 0
    roomInfo.whitelist_enter = 0
  end
  roomInfo.password = data.password or ""
  roomInfo.stat = data.stat or 0
  roomInfo.maintain = data.maintain or 0
  roomInfo.notice = data.notice or GetS(9648)
  roomInfo.auto_pay = data.auto_pay or 0
  self.model:SetRoomInfo(roomInfo)
  if not self:GetByCurKey("CountDown") then
    self:SetByCurKey("CountDown", 0)
    self:SetByCurKey("CountDownType", 1)
    self:SetByCurKey("OperateStat", 0)
    self:SetByCurKey("ButtonClickStat", 0)
    self:SetByCurKey("RequestInfoTime", 0)
  end
end

function CloudServerManagementCtrl:CloudServerManagementLimit2Maintain(id)
  local index = id == nil and this:GetClientID() or id
  local pagedata = self.model:GetRightPageData(4)
  if pagedata and pagedata.serverState then
    if pagedata.serverState[1].state == false then
      ShowGameTips(GetS(9607))
      return
    end
    if not (index ~= 1 or pagedata.serverState[2].state) or index == 2 and pagedata.serverState[2].state then
      return
    end
    local state = 0
    local maintainState = true
    if index == 1 then
      maintainState = false
    else
      maintainState = true
      state = 1
    end
    
    local function maintaining()
      local param = self.model:GetRightPageData(self.define.tabType.ServerTab)
      self.model:SetSwitchState(2, maintainState)
      local roomDesc = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getCloudServerInfo(self.model:GetByKey("key"))
      self.view:SetServerPageDetail(self.define.tabType.ServerTab, param, roomDesc)
      self:ReqSetRoomInfo(self.define.roomInfoType.Maintain, state)
      self:RefreshCloudServerRoomList()
    end
    
    if index == 2 then
      local roomDesc = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getCloudServerInfo(self.model:GetByKey("key"))
      local playercount = roomDesc.player_count or 0
      local text = GetS(9587, playercount)
      MessageBox(5, text, function(btn)
        if btn == "left" then
          maintaining()
        end
      end)
    else
      maintaining()
    end
  end
end

function CloudServerManagementCtrl:SetServerRoomNoticeBtnClicked()
  local roomDesc = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getCloudServerInfo(self.model:GetByKey("key"))
  if roomDesc then
    if roomDesc.notice_enter_report == 1 then
      ShowGameTips(GetS(9806))
      return
    end
    if IsCSNoticeInLock(roomDesc.notice_lock_time) then
      ShowGameTips(GetS(9788, os.date("%Y-%m-%d %H:%M", roomDesc.notice_lock_time)))
      return
    end
  end
  local id = this:GetClientID()
  local param = self.model:GetRightPageData(self.define.tabType.ServerTab)
  local switchState = param.serverState[id].state
  if not switchState then
    ShowGameTips(GetS(9607))
    return
  end
  local incomingData = self.model:GetIncomingParam()
  self:ShowNoticeEditPanel()
end

function CloudServerManagementCtrl:ShowNoticeEditPanel()
  self.view.ui_notice_edit:Show()
end

function CloudServerManagementCtrl:CloseNoticeEditPanel()
  self.view.ui_notice_edit:Hide()
end

function CloudServerManagementCtrl:ChangeNoticeSureBtnClicked()
  local incomingParam = self.model:GetIncomingParam()
  local key = "CSChangeNotice_" .. incomingParam.key
  local curDate = os.date("%Y-%m-%d", getServerTime())
  local keyValue = getkv(key) or curDate .. "_0"
  local valueTab = split(keyValue, "_") or {curDate, "0"}
  if curDate == valueTab[1] and tonumber(valueTab[2]) >= self.define.limitChangeTimes then
    ShowGameTips(GetS(9791))
    return
  end
  local ui_notice = self.view:GetChild("TextEdit", self.view.ui_notice_edit)
  self.model:SetRoomNotice(self.define.tabType.Notice, ui_notice:GetText())
  local text = ui_notice:GetText()
  if CheckFilterString(text, false) or FilterMgr.GetFilterScore(text) then
    return
  end
  text = escape(text)
  self:ReqSetRoomInfo(self.define.roomInfoType.Notice, text)
  self.view.ui_notice_edit:Hide()
end

function CloudServerManagementCtrl:ShowTips(type)
  self.view:SetTipsFrameShow(type)
end

function CloudServerManagementCtrl:HideTips()
  self.view:SetTipsFrameHide()
end

function CloudServerManagementCtrl:SaveBtnClicked()
  local roomId = self.model:GetCurrRoomId()
  local roomName = self.view:GetRoomPageNameEditText()
  local roomDesc = self.view:GetRoomPageDescEditText()
  local oldRoomName = self.model.data.pageData[self.define.tabType.RoomTab].name
  local oldRoomDesc = self.model.data.pageData[self.define.tabType.RoomTab].introduce
  local key = "CSChangeNameAndDesc_" .. roomId
  local curDate = os.date("%Y-%m-%d", getServerTime())
  local keyValue = getkv(key) or curDate .. "_0"
  local valueTab = split(keyValue, "_") or {curDate, "0"}
  if (roomName ~= oldRoomName or roomDesc ~= oldRoomDesc) and curDate == valueTab[1] and tonumber(valueTab[2]) >= self.define.limitChangeTimes then
    ShowGameTips(GetS(9791))
    return
  end
  
  local function callback(ret, data)
    local csmc = GetInst("UIManager"):GetCtrl("CloudServerManagement")
    local switch = {
      [csmc.define.roomInfoType.Name] = function(param)
        csmc.model:SetRoomName(csmc.define.tabType.RoomTab, param)
      end,
      [csmc.define.roomInfoType.Desc] = function(param)
        csmc.model:SetRoomIntroduction(csmc.define.tabType.RoomTab, param)
      end,
      [csmc.define.roomInfoType.Password] = function(param)
        csmc.model:SetRoomPassword(csmc.define.tabType.RoomTab, param)
      end,
      [csmc.define.roomInfoType.FriendPermit] = function(param)
        csmc.model:SetRoomFriendEnterState(csmc.define.tabType.RoomTab, param)
      end,
      [csmc.define.roomInfoType.WhitelistPermit] = function(param)
        csmc.model:SetRoomWhitelistEnterState(csmc.define.tabType.RoomTab, param)
      end
    }
    if ret and ret.ret == 0 then
      ShowGameTips(GetS(3940))
      for k, v in pairs(data) do
        local operateData = {
          type = ns_http.func.url_decode(k),
          arg = ns_http.func.url_decode(v)
        }
        self:RespSetRoomInfo(ret, operateData)
      end
      if roomName ~= oldRoomName or roomDesc ~= oldRoomDesc then
        if curDate == valueTab[1] then
          local num = tonumber(valueTab[2]) + 1
          setkv(key, curDate .. "_" .. num)
        else
          setkv(key, curDate .. "_1")
        end
        local index = self:GetRoomPartCellIndex()
        if index and GetInst("UIManager"):GetCtrl("CloudServerLobby") then
          GetInst("UIManager"):GetCtrl("CloudServerLobby"):RefreshPartCellName(index)
        end
      end
    end
  end
  
  local paramStr = ""
  local setRoomInfo = ""
  for k, v in pairs(self.model.data.setRoomInfoTba) do
    paramStr = self.define.roomInfoStr[k]
    setRoomInfo = setRoomInfo .. "&" .. paramStr .. "=" .. v
  end
  CloudServerNetMgr:SetRoomInfo(roomId, setRoomInfo, callback, self.model.data.setRoomInfoTba)
  self.model.data.isNeedSave = false
end

function CloudServerManagementCtrl:CSRoomReStart_OnClick()
  if self.model:GetByKey("ButtonClick") then
    ShowGameTipsWithoutFilter(GetS(31028))
    return
  end
  self.model:SetByKey("ButtonClick", true)
  local incomingdata = self.model:GetIncomingParam()
  
  local function callback(btn, callback_data)
    if btn == "left" then
      self:ReqRoomReStart(callback_data)
    end
  end
  
  local _, roomid = getRoomUinAndRoomID(self.model:GetByKey("key"))
  local text = GetS(9738, incomingdata.player_count == nil and 0 or incomingdata.player_count)
  MessageBox(5, text, callback, {roomid = roomid})
end

function CloudServerManagementCtrl:ReqRoomReStart(data)
  self:SetByCurKey("CountDownType", self.define.GrayType.ReStart)
  local timedata = self.define.Close[self:GetByCurKey("CountDownType")]
  local closetime = AccountManager:getSvrTime() + timedata.CloseCountDown + timedata.CloseInter
  self:SetByCurKey("CountDown", closetime)
  self:RefreshCloudServerRoomList()
  self:SetByCurKey("OperateStat", self.define.Op_Stat.Closing)
  self.view:SetBtnGray_UI(self.define.GrayType.Switch1, false)
  self.view:SetBtnGray_UI(self.define.GrayType.ReStart, false)
  self.view:UpdatePage4DetailState_UI(self:GetByCurKey("OperateStat"))
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=setting_room&op=restart&room_id=" .. data.roomid .. "&" .. http_getS1Map()
    ns_http.func.rpc(url, nil, nil, nil, true)
  end
end

function CloudServerManagementCtrl:SetBackupBtnState(state)
  self.view:SetBackupBtnState(state)
end

function CloudServerManagementCtrl:ReqRoomInfo_Open(key)
  self:SetByCurKey("CountDownType", self.define.GrayType.Switch1)
  local timedata = self.define.Close[self:GetByCurKey("CountDownType")]
  local closetime = AccountManager:getSvrTime() + timedata.CloseInter
  self:SetByCurKey("CountDown", closetime)
  self:RefreshCloudServerRoomList()
  self:SetByCurKey("OperateStat", self.define.Op_Stat.Starting)
  self.view:UpdatePage4DetailState_UI(self:GetByCurKey("OperateStat"))
end

function CloudServerManagementCtrl:ReqRoomInfo_Close(key)
  self:SetByCurKey("CountDownType", self.define.GrayType.Switch1)
  local timedata = self.define.Close[self:GetByCurKey("CountDownType")]
  local closetime = AccountManager:getSvrTime() + timedata.CloseCountDown + timedata.CloseInter
  self:SetByCurKey("CountDown", closetime)
  self:RefreshCloudServerRoomList()
  self:SetByCurKey("OperateStat", self.define.Op_Stat.Closing)
  self.view:UpdatePage4DetailState_UI(self:GetByCurKey("OperateStat"))
end

function CloudServerManagementCtrl:UpdateManagementPanel()
  local current_time = AccountManager:getSvrTime()
  if self:GetByCurKey("CountDown") > 0 then
    self.view:CloseCountDown_UI(self:GetByCurKey("CountDown") - current_time, self:GetByCurKey("CountDownType"))
    if current_time > self:GetByCurKey("CountDown") then
      self:SetByCurKey("CountDown", 0)
      self:SetByCurKey("OperateStat", self.define.Op_Stat.Closing)
      self:SetByCurKey("RequestInfoTime", current_time)
      self:RequestRoomInfoCloseStat()
    end
    if current_time > self:GetByCurKey("RequestInfoTime") then
      self:SetByCurKey("RequestInfoTime", current_time + 3)
      self:RequestRoomInfoCloseStat()
    end
  end
  if self.model:GetByKey("ButtonClick") then
    self.model:SetByKey("ButtonClick", false)
  end
end

function CloudServerManagementCtrl:RequestRoomInfoCloseStat()
  local key = self.model:GetByKey("key")
  threadpool:work(function()
    local rent_server = GetRentServerByCountryCode()
    if rent_server then
      local function callback(ret)
        self:RespRoomInfoCloseStat(ret)
      end
      
      local url = rent_server .. "/miniw/rent_server?act=getRoomByList&list=" .. key .. "&" .. http_getS1Map()
      ns_http.func.rpc(url, callback, nil, nil, true)
    end
  end)
end

function CloudServerManagementCtrl:RespRoomInfoCloseStat(ret)
  if ret and ret.ret == 0 and next(ret.list) ~= nil then
    local roominfo = ret.list[1]
    if roominfo and roominfo.op_stat then
    else
      if 0 < self:GetByCurKey("CountDown") then
        self.view:CloseCountDown_UI(0, self:GetByCurKey("CountDownType"))
        self:SetByCurKey("CountDown", 0)
      end
      self:SetByCurKey("OperateStat", self.define.Op_Stat.None)
      self:SetByCurKey("RequestInfoTime", AccountManager:getSvrTime())
      self.view:UpdatePage4DetailAll_UI(roominfo)
    end
  end
end

function CloudServerManagementCtrl:RefreshCloudServerRoomList()
  self.define.operateState = true
  threadpool:work(function()
    threadpool:wait(1)
    if self:GetByCurKey("CountDown") > 0 then
      self:RefreshCloudServerRoomList()
    else
      self.define.operateState = false
      if GetInst("UIManager"):GetCtrl("CloudServerLobby") then
        GetInst("UIManager"):GetCtrl("CloudServerLobby"):ReqCloudServerRoom(1, 0)
      end
    end
  end)
end

function CloudServerManagementCtrl:GetCloudServerStat()
  if self.define.operateState then
    return self:GetByCurKey("OperateStat") or 0
  end
  return 0
end

function CloudServerManagementCtrl:AutoPaySwitchClicked()
  if self.define.autoPayFastClick then
    ShowGameTipsWithoutFilter(GetS(31028))
    return
  end
  local autoPayState = not self.m_autoPayState
  
  local function yes_()
    local rent_server = GetRentServerByCountryCode()
    if rent_server then
      self.define.autoPayFastClick = true
      local state = autoPayState and 1 or 0
      local _, roomId = getRoomUinAndRoomID(self.model:GetByKey("key"))
      local url = rent_server .. "/miniw/rent_server?act=setting_room&op=info&room_id=" .. roomId .. "&auto_pay=" .. state .. "&" .. http_getS1Map()
      
      local function callback(result)
        if result.ret == 0 then
          self.m_autoPayState = autoPayState
          self.view:SetAutoPaySwitch(self.m_autoPayState)
          if GetInst("UIManager"):GetCtrl("CloudServerLobby") then
            GetInst("UIManager"):GetCtrl("CloudServerLobby"):ReqCloudServerRoom(1, 0)
          end
        else
          ShowGameTips(result.msg)
        end
      end
      
      ns_http.func.rpc(url, callback, nil, nil, true)
      threadpool:work(function()
        threadpool:wait(1)
        self.define.autoPayFastClick = false
      end)
    end
  end
  
  local text = GetS(9769)
  if not autoPayState then
    MessageBox(5, text, function(btn)
      if btn == "left" then
        yes_()
      end
    end)
  else
    yes_()
  end
end

function CloudServerManagementCtrl:RefreshClicked()
  if self.define.fastClick then
    ShowGameTipsWithoutFilter(GetS(31028))
    return
  end
  self:RequestRoomInfoCloseStat()
  self.define.fastClick = true
  threadpool:work(function()
    threadpool:wait(1)
    self.define.fastClick = false
  end)
end
