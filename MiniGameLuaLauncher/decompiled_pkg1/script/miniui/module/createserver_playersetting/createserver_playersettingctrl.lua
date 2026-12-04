local CreateServer_PlayerSettingCtrl = Class("CreateServer_PlayerSettingCtrl", ClassList.UIBaseCtrl)

function CreateServer_PlayerSettingCtrl:Create(param)
  return ClassList.CreateServer_PlayerSettingCtrl.new(param)
end

function CreateServer_PlayerSettingCtrl:Init(param)
  self.super:Init(param)
  self.define.playerTabType = {
    PlayerTab = 1,
    WhiteListTab = 2,
    BlackListTab = 3,
    PermissionTab = 4,
    SearchTab = 5
  }
  self.define.playerType = {
    Normal = 1,
    White = 2,
    Black = 3,
    SuperManagement = 4,
    Management = 5
  }
  self.define.tab_contr = "tabplayer"
  self.define.operate_contr = "memberType"
  self.define.ManagementNum = 5
end

function CreateServer_PlayerSettingCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function CreateServer_PlayerSettingCtrl:Refresh()
  self.super:Refresh()
  self.model:ResetAllData()
  self:ReqGetAllPlayerList()
  standReportEvent("6606", "CREATE_SERVER_PLAYER", "-", "view")
end

function CreateServer_PlayerSettingCtrl:Reset()
  self.super:Reset()
  self.view:HideOperateFrame()
end

function CreateServer_PlayerSettingCtrl:ReqGetAllPlayerList()
  threadpool:work(function()
    local function callback(ret)
      ShowLoadLoopFrame2(false)
      
      self:RespGetAllPlayerList(ret)
    end
    
    local roomId = GetInst("CreateServerManager"):GetROOMID()
    ShowLoadLoopFrame2(true, "ReqAllPlayerList")
    GetInst("CreateServer_Server"):ReqAllPlayerList(roomId, callback)
  end)
end

function CreateServer_PlayerSettingCtrl:RespGetAllPlayerList(ret)
  if ret and ret.ret == 0 and ret.data then
    self:SetPlayerListData(ret.data)
    self:GetPlayersProfile(ret.data)
    self.view:ShowPlayerPageSubPanel(self.model:GetCurPlayerTabIndex(), self.model:GetPlayerSubPageData())
  end
end

function CreateServer_PlayerSettingCtrl:GetPlayersProfile(data)
  local uins = {}
  
  function getUins()
    local uins = {}
    for k, v in pairs(data) do
      if k == "b" then
        for i = 1, #v do
          table.insert(uins, tonumber(k[i]))
        end
      elseif k == "recent" then
        for i = 1, #v do
          table.insert(uins, tonumber(v[i].uin))
        end
      elseif k == "w" then
        for i = 1, #v do
          table.insert(uins, tonumber(v.uin))
        end
      elseif k == "master" then
        for p, q in pairs(v) do
          table.insert(uins, tonumber(p))
        end
      end
    end
    return uins
  end
  
  uins = getUins()
  GetInst("CreateServerManager"):AddReqQueue(uins)
  self:UpdataPlayerView()
end

function CreateServer_PlayerSettingCtrl:UpdataPlayerView()
  if GetInst("CreateServerManager"):GetReqState() then
    GetInst("CreateServerManager"):SetReqState(false)
    GetInst("CreateServerManager"):ClearQueue()
  end
  threadpool:work(function()
    while true do
      threadpool:wait(1.5)
      local curTabIndex = self.model:GetCurPlayerTabIndex()
      local param = self.model:GetPlayerSubPageData()
      self.view:ShowPlayerPageSubPanel(curTabIndex, param)
      local isNeedUp = false
      if param then
        local pl, pl2
        if curTabIndex == self.define.playerTabType.PermissionTab then
          pl = param.superManagementList
          if param.managementList and #param.managementList > 0 then
            pl2 = param.managementList
          end
        else
          pl = param.playerList
        end
        for i = 1, #pl do
          if pl[i].name == "???" then
            local uin = tonumber(pl[i].uin)
            local profile = GetInst("CreateServerManager"):GetProfileUinAdd(uin)
            if profile then
              if profile.profile and profile.profile.RoleInfo then
                self.model:SetPlayerDetailInfo(tonumber(pl[i].uin), profile.profile.RoleInfo)
                isNeedUp = true
              end
            else
              GetInst("CreateServerManager"):AddReqQueue(uin)
              isNeedUp = true
            end
          end
        end
        if pl2 then
          for i = 1, #pl2 do
            if pl2[i].name == "???" then
              local uin = tonumber(pl2[i].uin)
              local profile = GetInst("CreateServerManager"):GetProfileUinAdd(uin)
              if profile then
                if profile.profile and profile.profile.RoleInfo then
                  self.model:SetPlayerDetailInfo(tonumber(pl2[i].uin), profile.profile.RoleInfo)
                  isNeedUp = true
                end
              else
                GetInst("CreateServerManager"):AddReqQueue(uin)
                isNeedUp = true
              end
            end
          end
        end
      else
        break
      end
      if not isNeedUp then
        break
      end
    end
  end)
end

function CreateServer_PlayerSettingCtrl:SetPlayerListData(playerList)
  if playerList == nil then
    return
  end
  if playerList.recent and playerList.recent ~= nil then
    self.model:SetPlayerListInfo(self.define.playerType.Normal, playerList.recent)
  end
  if playerList.w and playerList.w ~= nil then
    self.model:SetPlayerListInfo(self.define.playerType.White, playerList.w)
  end
  if playerList.b and playerList.b ~= nil then
    self.model:SetPlayerListInfo(self.define.playerType.Black, playerList.b)
  end
  if playerList.master and playerList.master ~= nil then
    local m1 = {}
    local m2 = {}
    for k, v in pairs(playerList.master) do
      if v == "m1" then
        table.insert(m1, k)
      elseif v == "m2" then
        table.insert(m2, k)
      end
    end
    self.model:SetPlayerListInfo(self.define.playerType.SuperManagement, m1)
    self.model:SetPlayerListInfo(self.define.playerType.Management, m2)
  end
end

function CreateServer_PlayerSettingCtrl:Btn_TabClick(index)
  self.model:SetPlayerPageSubTabIndex(index)
  local param = self.model:GetPlayerSubPageData(index)
  self.view:ShowPlayerPageSubPanel(index, param)
  self:UpdataPlayerView()
end

function CreateServer_PlayerSettingCtrl:Tab1Click(obj, context)
  self:Btn_TabClick(self.define.playerTabType.PlayerTab)
  standReportEvent("6606", "CREATE_SERVER_PLAYER", "PlayerTab", "click")
  standReportEvent("6606", "CREATE_SETTING_PLAYER", "PlayerCard", "view")
end

function CreateServer_PlayerSettingCtrl:Tab2Click(obj, context)
  self:Btn_TabClick(self.define.playerTabType.WhiteListTab)
  standReportEvent("6606", "CREATE_SERVER_PLAYER", "WhitelistTab", "click")
  standReportEvent("6606", "CREATE_SETTING_WHITELIST", "PlayerCard", "view")
end

function CreateServer_PlayerSettingCtrl:Tab3Click(obj, context)
  self:Btn_TabClick(self.define.playerTabType.BlackListTab)
  standReportEvent("6606", "CREATE_SERVER_PLAYER", "BlacklistTab", "click")
  standReportEvent("6606", "CREATE_SETTING_BLACKLIST", "PlayerCard", "view")
end

function CreateServer_PlayerSettingCtrl:Tab4Click(obj, context)
  self:Btn_TabClick(self.define.playerTabType.PermissionTab)
  standReportEvent("6606", "CREATE_SERVER_PLAYER", "AdminTab", "click")
  standReportEvent("6606", "CREATE_SETTING_ADMIN", "-", "view")
  standReportEvent("6606", "CREATE_SETTING_ADMIN", "SuperAdminCard", "view")
  standReportEvent("6606", "CREATE_SETTING_ADMIN", "AdminCard", "view")
end

function CreateServer_PlayerSettingCtrl:Btn_searchClick(obj, context)
  standReportEvent("6606", "CREATE_SERVER_PLAYER", "UinInput", "click")
  local uin = tonumber(self.view.widgets.input_uin:getText())
  if uin == nil or string.len(uin) < 4 or string.len(uin) > 15 then
    return
  end
  uin = getLongUin(uin)
  local uins = {}
  table.insert(uins, uin)
  ShowLoadLoopFrame2(true, "Btn_searchClick")
  GetInst("CreateServer_Server"):ReqPlayerProfile(uins, true, function(ret)
    ShowLoadLoopFrame2(false)
    if ret and ret[1].profile and ret[1].profile.RoleInfo then
      local curTabIndex = self.define.playerTabType.SearchTab
      local roleInfo = ret[1].profile.RoleInfo
      local param = {
        playerList = {
          {
            uin = uin,
            type = curTabIndex,
            name = roleInfo.NickName or "???",
            model = roleInfo.Model,
            skinId = roleInfo.SkinID,
            headId = roleInfo.head_id
          }
        },
        selectIndex = 1
      }
      self.view:SetSelectedIndex(curTabIndex)
      self.model:SetPlayerDetailInfo(uin, roleInfo)
      self.model:SetSearchPlayerInfo(param.playerList)
      self.model:SetPlayerPageSubTabIndex(curTabIndex)
      self.view:ShowPlayerPageSubPanel(curTabIndex, param)
    end
  end)
end

function CreateServer_PlayerSettingCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.eventKey)
  end
end

function CreateServer_PlayerSettingCtrl:PlayerlistItemRenderer(comp, idx, obj)
  local curTabIndex = self.model:GetCurPlayerTabIndex()
  local param = self.model:GetPlayerSubPageData()
  local data = param.playerList
  local playerIndex = idx + 1
  self:ListItemClick(curTabIndex, data, obj, playerIndex)
end

function CreateServer_PlayerSettingCtrl:PlayergrouplistN86ListItemRenderer(comp, idx, obj)
  local curTabIndex = self.model:GetCurPlayerTabIndex()
  local param = self.model:GetPlayerSubPageData()
  local data = param.superManagementList
  local playerIndex = idx + 1
  self:ListItemClick(curTabIndex, data, obj, playerIndex, true)
end

function CreateServer_PlayerSettingCtrl:PlayergrouplistN87ListItemRenderer(comp, idx, obj)
  local curTabIndex = self.model:GetCurPlayerTabIndex()
  local param = self.model:GetPlayerSubPageData()
  local superdata = param.superManagementList
  local data = param.managementList
  local playerIndex = idx + 1 + #superdata
  self:ListItemClick(curTabIndex, data, obj, playerIndex, false)
end

function CreateServer_PlayerSettingCtrl:ListItemClick(curTabIndex, data, obj, playerIndex, isSuperManagement)
  local count = #data
  if 0 < count then
    obj = tolua.cast(obj, "miniui.GComponent")
    local btn_operate = obj:getChild("btn_operate")
    self:RemoveListener(btn_operate)
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_operate, UIEventType_Click, function(obj, context)
      if self.btn_operate_Click then
        self:btn_operate_Click(obj, curTabIndex, isSuperManagement, playerIndex)
      end
    end)
    btn_operate:setCustomData({
      eventKey = tonumber(key)
    })
  end
end

function CreateServer_PlayerSettingCtrl:btn_operate_Click(btn, tabIndex, isSuperManagement, playerIndex)
  if tolua.isnull(btn) then
    return
  end
  local incomingParam = self.model:GetIncomingParam()
  self.model:SetPlayerPagePlayerInfoSelected(playerIndex, tabIndex)
  local btnState
  if playerIndex ~= nil and (tabIndex == self.define.playerTabType.PlayerTab or tabIndex == self.define.playerTabType.SearchTab) then
    btnState = self:GetPlayerOptionBtnState(playerIndex)
  end
  self.view:ShowOperateFrame(btn, tabIndex, incomingParam, isSuperManagement, btnState)
  local curSelectPlayerIndex = self.model:GetPlayerPageSubPageCurSelectedIndex()
  local uin = self.model:GetPlayerInfoByData(curSelectPlayerIndex).uin or 0
  local card_id = ""
  local comp_id = ""
  if tabIndex == self.define.playerTabType.PlayerTab then
    card_id = "CREATE_SETTING_PLAYER"
    comp_id = "PlayerCard"
  elseif tabIndex == self.define.playerTabType.WhiteListTab then
    card_id = "CREATE_SETTING_WHITELIST"
    comp_id = "PlayerCard"
  elseif tabIndex == self.define.playerTabType.BlackListTab then
    card_id = "CREATE_SETTING_BLACKLIST"
    comp_id = "PlayerCard"
  elseif tabIndex == self.define.playerTabType.PermissionTab then
    card_id = "CREATE_SETTING_ADMIN"
    comp_id = isSuperManagement and "SuperAdminCard" or "AdminCard"
  end
  standReportEvent("6606", card_id, comp_id, "click", {object_uin = uin})
end

function CreateServer_PlayerSettingCtrl:Btn_maskClick(obj, context)
  self.view:HideOperateFrame()
end

function CreateServer_PlayerSettingCtrl:GetPlayerOptionBtnState(playerIndex)
  if playerIndex <= 0 then
    return
  end
  local btnStateList
  local playerTabIndex = self.model:GetCurPlayerTabIndex()
  local uin = self.model:GetPlayerInfoByData(playerIndex).uin
  if uin == nil then
    return
  end
  if playerTabIndex == self.define.playerTabType.PlayerTab or playerTabIndex == self.define.playerTabType.SearchTab then
    btnStateList = {
      [1] = self.model:JudgePlayerState(uin, self.define.playerType.Black),
      [2] = self.model:JudgePlayerState(uin, self.define.playerType.White),
      [3] = self.model:JudgePlayerState(uin, self.define.playerType.SuperManagement),
      [4] = self.model:JudgePlayerState(uin, self.define.playerType.Management)
    }
  end
  return btnStateList
end

function CreateServer_PlayerSettingCtrl:OperateBtn_Click(playerType, isremove)
  local curTabIndex = self.model:GetCurPlayerTabIndex()
  local curSelectPlayerIndex = self.model:GetPlayerPageSubPageCurSelectedIndex()
  local uin = self.model:GetPlayerInfoByData(curSelectPlayerIndex).uin
  local data = {
    curTabIndex = curTabIndex,
    type = playerType,
    isremove = isremove,
    uin = uin
  }
  if uin == nil then
    return
  end
  if playerType == self.define.playerType.Black then
    self.view:HideOperateFrame()
    if isremove then
      self:ReqAddBlackPlayer(uin, true, data)
    else
      self:ReqAddBlackPlayer(uin, false, data)
    end
    if curTabIndex == self.define.playerTabType.PlayerTab then
      standReportEvent("6606", "CREATE_SETTING_PLAYER", "AddBlacklist", "click", {object_uin = uin})
    elseif curTabIndex == self.define.playerTabType.BlackListTab then
      standReportEvent("6606", "CREATE_SETTING_BLACKLIST", "RemoveBlacklist", "click", {object_uin = uin})
    end
  elseif playerType == self.define.playerType.White then
    self.view:HideOperateFrame()
    if isremove then
      self:ReqAddWhitePlayer(uin, true, data)
    else
      self:ReqAddWhitePlayer(uin, false, data)
    end
    if curTabIndex == self.define.playerTabType.PlayerTab then
      standReportEvent("6606", "CREATE_SETTING_PLAYER", "AddWhitelist", "click", {object_uin = uin})
    elseif curTabIndex == self.define.playerTabType.WhiteListTab then
      standReportEvent("6606", "CREATE_SETTING_WHITELIST", "RemoveWhitelist", "click", {object_uin = uin})
    end
  elseif playerType == self.define.playerType.Management then
    self.view:HideOperateFrame()
    if isremove then
      self:ReqSetMasterPlayer(uin, "m1", data, true)
    else
      self:ReqSetMasterPlayer(uin, "m2", data)
    end
    if curTabIndex == self.define.playerTabType.PlayerTab then
      standReportEvent("6606", "CREATE_SETTING_PLAYER", "AddAdmin", "click", {object_uin = uin})
    elseif curTabIndex == self.define.playerTabType.PermissionTab then
      if isremove then
        standReportEvent("6606", "CREATE_SETTING_ADMIN", "CancelAdmin", "click", {object_uin = uin})
      else
        standReportEvent("6606", "CREATE_SETTING_ADMIN", "SetAdmin", "click", {object_uin = uin})
      end
    end
  elseif playerType == self.define.playerType.SuperManagement then
    self.view:HideOperateFrame()
    if isremove then
      self:ReqSetMasterPlayer(uin, "m2", data, true)
    else
      self:ReqSetMasterPlayer(uin, "m1", data)
    end
    if curTabIndex == self.define.playerTabType.PlayerTab then
      standReportEvent("6606", "CREATE_SETTING_PLAYER", "AddSuperAdmin", "click", {object_uin = uin})
    elseif curTabIndex == self.define.playerTabType.PermissionTab then
      if isremove then
        standReportEvent("6606", "CREATE_SETTING_ADMIN", "CancelSuperAdmin", "click", {object_uin = uin})
      else
        standReportEvent("6606", "CREATE_SETTING_ADMIN", "SetSuperAdmin", "click", {object_uin = uin})
      end
    end
  end
end

function CreateServer_PlayerSettingCtrl:Btn_tosupperClick(obj, context)
  self:OperateBtn_Click(self.define.playerType.SuperManagement, false)
end

function CreateServer_PlayerSettingCtrl:Btn_toadminClick(obj, context)
  self:OperateBtn_Click(self.define.playerType.Management, false)
end

function CreateServer_PlayerSettingCtrl:Btn_addwhiteClick(obj, context)
  self:OperateBtn_Click(self.define.playerType.White, false)
end

function CreateServer_PlayerSettingCtrl:Btn_addblackClick(obj, context)
  self:OperateBtn_Click(self.define.playerType.Black, false)
end

function CreateServer_PlayerSettingCtrl:ReqSetMasterPlayer(op_uin, level, data, isCancel)
  if op_uin == nil or level == nil then
    return
  end
  local js = self.model:JudgePlayerState(op_uin, self.define.playerType.Black)
  if js and not isCancel then
    ShowGameTips(GetS(9699))
    return
  end
  
  local function callback(ret, data)
    ShowLoadLoopFrame2(false)
    self:RespSetMasterPlayer(ret, data)
  end
  
  local roomId = GetInst("CreateServerManager"):GetROOMID()
  ShowLoadLoopFrame2(true, "ReqSetMasterPlayer")
  GetInst("CreateServer_Server"):ReqServerSetMasterPlayer(roomId, op_uin, level, callback, data, isCancel)
end

function CreateServer_PlayerSettingCtrl:RespSetMasterPlayer(ret, data)
  if not ret then
    return
  end
  if ret.ret == 0 then
    self:OperateBtnClickSuccess(data)
    ShowGameTips(GetS(20527))
  elseif ret.ret == 10 then
    ShowGameTips(GetS(9760))
  else
    ShowGameTips(GetS(9708))
  end
end

function CreateServer_PlayerSettingCtrl:ReqAddBlackPlayer(uin, isCancel, data)
  if uin == nil or uin == AccountManager:getUin() then
    return
  end
  local js = self.model:JudgePlayerState(uin, self.define.playerType.Black)
  if js and not isCancel then
    ShowGameTips(GetS(9620))
    return
  end
  
  local function callback(ret, data)
    ShowLoadLoopFrame2(false)
    self:RespAddBlackPlayer(ret, data)
  end
  
  local isSpMg = self.model:JudgePlayerState(uin, self.define.playerType.SuperManagement)
  local isMg = self.model:JudgePlayerState(uin, self.define.playerType.Management)
  if (isMg or isSpMg) and not isCancel then
    MessageBox(5, GetS(9627), function(btn)
      if btn and btn == "left" then
        local level = "m1"
        local playerType
        if isSpMg then
          level = "m1"
          playerType = self.define.playerType.SuperManagement
        elseif isMg then
          level = "m2"
          playerType = self.define.playerType.Management
        end
        local param = {
          curTabIndex = self.define.playerTabType.PermissionTab,
          type = playerType,
          isremove = true,
          uin = uin
        }
        self:ReqSetMasterPlayer(uin, level, param, true)
        self:ReqServerAddBlackPlayer(uin, isCancel, callback, data)
      end
    end)
  else
    self:ReqServerAddBlackPlayer(uin, isCancel, callback, data)
  end
end

function CreateServer_PlayerSettingCtrl:ReqServerAddBlackPlayer(uin, isCancel, callback, data)
  if uin == nil or uin == AccountManager:getUin() then
    return
  end
  local roomId = GetInst("CreateServerManager"):GetROOMID()
  ShowLoadLoopFrame2(true, "ReqAddBlackPlayer")
  GetInst("CreateServer_Server"):ReqServerAddBlackPlayer(roomId, uin, isCancel, callback, data)
end

function CreateServer_PlayerSettingCtrl:RespAddBlackPlayer(ret, data)
  if not ret then
    return
  end
  if ret.ret == 0 then
    self:OperateBtnClickSuccess(data)
    ShowGameTips(GetS(20527))
  else
    ShowGameTips(GetS(9708))
  end
end

function CreateServer_PlayerSettingCtrl:ReqAddWhitePlayer(uin, isCancel, data)
  if uin == nil or uin == AccountManager:getUin() then
    return
  end
  
  local function callback(ret, data)
    ShowLoadLoopFrame2(false)
    self:RespAddWhitePlayer(ret, data)
  end
  
  local js = self.model:JudgePlayerState(uin, self.define.playerType.White)
  if js and not isCancel then
    ShowGameTips(GetS(9619))
    return
  end
  local roomId = GetInst("CreateServerManager"):GetROOMID()
  ShowLoadLoopFrame2(true, "ReqAddWhitePlayer")
  GetInst("CreateServer_Server"):ReqServerAddWhitePlayer(roomId, uin, isCancel, callback, data)
end

function CreateServer_PlayerSettingCtrl:RespAddWhitePlayer(ret, data)
  if not ret then
    return
  end
  if ret.ret == 0 then
    self:OperateBtnClickSuccess(data)
    ShowGameTips(GetS(20527))
  else
    ShowGameTips(GetS(9708))
  end
end

function CreateServer_PlayerSettingCtrl:Btn_rmwhiteClick(obj, context)
  self:OperateBtn_Click(self.define.playerType.White, true)
end

function CreateServer_PlayerSettingCtrl:Btn_rmblackClick(obj, context)
  self:OperateBtn_Click(self.define.playerType.Black, true)
end

function CreateServer_PlayerSettingCtrl:Btn_revokeClick(obj, context)
  local index = self.view:GetOperateControl()
  if index == 0 then
    self:OperateBtn_Click(self.define.playerType.Management, true)
  elseif index == 1 then
    self:OperateBtn_Click(self.define.playerType.SuperManagement, true)
  end
end

function CreateServer_PlayerSettingCtrl:OperateBtnClickSuccess(data)
  if data == nil then
    return
  end
  if data.type == nil then
    return
  end
  if data.isremove then
    self.model:ClearPlayerByUin(data.type, data.curTabIndex, data.uin)
  elseif data.curTabIndex == self.define.playerTabType.PermissionTab then
    if data.type == self.define.playerType.SuperManagement then
      self.model:ClearPlayerByUin(self.define.playerType.Management, self.define.playerTabType.PermissionTab, data.uin)
      self.model:AddPlayerByUin(self.define.playerType.SuperManagement, self.define.playerTabType.PermissionTab, data.uin)
    elseif data.type == self.define.playerType.Management then
      self.model:ClearPlayerByUin(self.define.playerType.SuperManagement, self.define.playerTabType.PermissionTab, data.uin)
      self.model:AddPlayerByUin(self.define.playerType.Management, self.define.playerTabType.PermissionTab, data.uin)
    end
  elseif data.curTabIndex == self.define.playerTabType.PlayerTab then
    if data.type == self.define.playerType.SuperManagement then
      self.model:ClearPlayerByUin(self.define.playerType.Management, self.define.playerTabType.PermissionTab, data.uin)
      self.model:AddPlayerByUin(self.define.playerType.SuperManagement, self.define.playerTabType.PlayerTab, data.uin)
    elseif data.type == self.define.playerType.Management then
      self.model:ClearPlayerByUin(self.define.playerType.SuperManagement, self.define.playerTabType.PermissionTab, data.uin)
      self.model:AddPlayerByUin(self.define.playerType.Management, self.define.playerTabType.PlayerTab, data.uin)
    else
      self.model:AddPlayerByUin(data.type, data.curTabIndex, data.uin)
    end
  elseif data.curTabIndex == self.define.playerTabType.SearchTab then
    if data.type == self.define.playerType.SuperManagement then
      self.model:ClearPlayerByUin(self.define.playerType.Management, self.define.playerTabType.PermissionTab, data.uin)
      self.model:AddPlayerByUin(self.define.playerType.SuperManagement, self.define.playerTabType.SearchTab, data.uin)
    elseif data.type == self.define.playerType.Management then
      self.model:ClearPlayerByUin(self.define.playerType.SuperManagement, self.define.playerTabType.PermissionTab, data.uin)
      self.model:AddPlayerByUin(self.define.playerType.Management, self.define.playerTabType.SearchTab, data.uin)
    end
  else
    self.model:AddPlayerByUin(data.type, data.curTabIndex, data.uin)
  end
  local curTabIndex = self.model:GetCurPlayerTabIndex()
  local param = self.model:GetPlayerSubPageData()
  self.view:ShowPlayerPageSubPanel(curTabIndex, param)
end

function CreateServer_PlayerSettingCtrl:Btn_clearmanagerClick(obj, context)
  self:ReqCleanMasterPlayerList(self.define.playerType.Management)
  standReportEvent("6606", "CREATE_SETTING_ADMIN", "ClearAdmin", "click")
end

function CreateServer_PlayerSettingCtrl:Btn_clear_supermanagerClick(obj, context)
  self:ReqCleanMasterPlayerList(self.define.playerType.SuperManagement)
  standReportEvent("6606", "CREATE_SETTING_ADMIN", "ClearSuperAdmin", "click")
end

function CreateServer_PlayerSettingCtrl:ReqCleanMasterPlayerList(player_type)
  local function callback(ret)
    ShowLoadLoopFrame2(false)
    
    if ret and ret.ret == 0 then
      self.model:ClearData(self.define.playerTabType.PermissionTab, player_type)
      local curTabIndex = self.model:GetCurPlayerTabIndex()
      local param = self.model:GetPlayerSubPageData()
      self.view:ShowPlayerPageSubPanel(curTabIndex, param)
    end
  end
  
  local roomId = GetInst("CreateServerManager"):GetROOMID()
  ShowLoadLoopFrame2(true, "ReqCleanMasterPlayerList")
  GetInst("CreateServer_Server"):ReqCleanMasterPlayerList(player_type, roomId, callback)
end

function CreateServer_PlayerSettingCtrl:RespCleanMasterPlayerList(ret, player_type)
  if ret and ret.ret == 0 then
    self:ClearDataSuccess(player_type)
  end
end

function CreateServer_PlayerSettingCtrl:Btn_clearwhitelistClick(obj, context)
  self:ReqCleanPlayerList(self.define.playerTabType.WhiteListTab)
  standReportEvent("6606", "CREATE_SETTING_WHITELIST", "ClearWhitelist", "click")
end

function CreateServer_PlayerSettingCtrl:Btn_clearblacklistClick(obj, context)
  self:ReqCleanPlayerList(self.define.playerTabType.BlackListTab)
  standReportEvent("6606", "CREATE_SETTING_BLACKLIST", "ClearBlacklist", "click")
end

function CreateServer_PlayerSettingCtrl:ReqCleanPlayerList(tabIndex)
  local function callback(ret)
    ShowLoadLoopFrame2(false)
    
    if ret and ret.ret == 0 then
      self.model:ClearData(tabIndex)
      local curTabIndex = self.model:GetCurPlayerTabIndex()
      local param = self.model:GetPlayerSubPageData()
      self.view:ShowPlayerPageSubPanel(curTabIndex, param)
    end
  end
  
  local roomId = GetInst("CreateServerManager"):GetROOMID()
  ShowLoadLoopFrame2(true, "ReqCleanPlayerList")
  GetInst("CreateServer_Server"):ReqCleanPlayerList(tabIndex, roomId, callback)
end
