local CloudServerPlayerCtrl = Class("CloudServerPlayerCtrl", ClassList.UIBaseCtrl)

function CloudServerPlayerCtrl:Create(param)
  return ClassList.CloudServerPlayerCtrl.new(param)
end

function CloudServerPlayerCtrl:Init(param)
  self.define.playerTabsOffsetX = 10
  self.define.playerTabsOffsetY = -3
  self.define.playerTabsWidth = 115
  self.define.playerTabsCount = 4
  self.define.playerPageTabsName = {
    [1] = GetS(3817),
    [2] = GetS(9551),
    [3] = GetS(9325),
    [4] = GetS(9553)
  }
  self.define.playerTabType = {
    PlayerTab = 1,
    WhiteListTab = 2,
    BlackListTab = 3,
    PermissionTab = 4,
    SearchTab = 5
  }
  self.define.playerType = {
    Normal = 1,
    Black = 2,
    White = 3,
    SuperManagement = 4,
    Management = 5
  }
  self.define.playerInfoCount = 100
  self.define.playerInfoOffsetX = 10
  self.define.playerInfoOffsetY = 10
  self.define.playerInfoWidth = 407
  self.define.playerInfoHeight = 78
  self.define.playerInfoPlaneHeight = 359
end

function CloudServerPlayerCtrl:Start()
end

function CloudServerPlayerCtrl:Refresh()
  print("\229\138\160\232\189\189\231\142\169\229\174\182\230\149\176\230\141\174")
end

function CloudServerPlayerCtrl:Reset()
end

function CloudServerPlayerCtrl:SetDataAndShow(roomId)
  self.model:SetCurrRoomId(roomId)
  self.model:ResetAllData()
  self:ReqGetAllPlayerList()
  self.view:ShowPlayerPageSubPanel(self.model:GetCurPlayerTabIndex(), self.model:GetPlayerSubPageData())
end

function CloudServerPlayerCtrl:ShowCurPageView()
  local curTabIndex = self.model:GetCurPlayerTabIndex()
  local param = self.model:GetPlayerSubPageData()
  self.view:SetPlayerPageDetail(curTabIndex, param)
end

function CloudServerPlayerCtrl:PlayerPageTabBtnClicked()
  local id = this:GetClientID()
  self.model:SetPlayerPageSubTabIndex(id)
  local param = self.model:GetPlayerSubPageData(id)
  self.view:ShowPlayerPageSubPanel(id, param)
  self:UpdataPlayerView()
end

function CloudServerPlayerCtrl:PlayerPagePlayerInfoBtnClicked()
  local id = this:GetClientID()
  local lastIndex = self.model:GetPlayerPageSubPageCurSelectedIndex()
  self.model:SetPlayerPagePlayerInfoSelected(id)
  self.view:PlayerPagePlayerInfoSelected(id, lastIndex)
end

function CloudServerPlayerCtrl:PlayerPagePlayerInfoOptionBtnClicked()
  local id = this:GetParentFrame():GetClientID()
  local playerTabIndex = self.model:GetCurPlayerTabIndex()
  local btnStateList = self:GetPlayerOptionBtnState(id)
  self.view:PlayerPagePlayerInfoMorePanelShow(id, playerTabIndex, btnStateList)
  local lastIndex = self.model:GetPlayerPageSubPageCurSelectedIndex()
  self.model:SetPlayerPagePlayerInfoSelected(id)
  self.view:PlayerPagePlayerInfoSelected(id, lastIndex)
end

function CloudServerPlayerCtrl:PlayerHeadBtnClicked()
  local id = this:GetParentFrame():GetClientID()
  local player_data = self.model:GetPlayerInfoByData(id)
  print(player_data.uin)
  if player_data.uin then
    OpenNewPlayerCenter(tonumber(player_data.uin))
    CloudServerRoomAuthorityMgr:MgrPanelJump(1000)
  end
  local lastIndex = self.model:GetPlayerPageSubPageCurSelectedIndex()
  self.model:SetPlayerPagePlayerInfoSelected(id)
  self.view:PlayerPagePlayerInfoSelected(id, lastIndex)
end

function CloudServerPlayerCtrl:GetPlayerOptionBtnState(playerIndex)
  if playerIndex <= 0 then
    return
  end
  local btnStateList
  local playerTabIndex = self.model:GetCurPlayerTabIndex()
  local playerData = self.model:GetPlayerInfoByData(playerIndex)
  if playerData == nil then
    return
  end
  if playerTabIndex == self.define.playerTabType.PlayerTab or playerTabIndex == self.define.playerTabType.SearchTab then
    btnStateList = {
      [1] = self.model:JudgePlayerState(playerData.uin, self.define.playerType.Black),
      [2] = self.model:JudgePlayerState(playerData.uin, self.define.playerType.White),
      [3] = self.model:JudgePlayerState(playerData.uin, self.define.playerType.SuperManagement),
      [4] = self.model:JudgePlayerState(playerData.uin, self.define.playerType.Management)
    }
  elseif playerTabIndex == self.define.playerTabType.PermissionTab then
    local data = self.model:GetPlayerSubPageData()
    local superManagementNum = #data.superManagementList or 0
    if playerIndex <= superManagementNum then
      btnStateList = {
        [1] = self.define.playerType.SuperManagement
      }
    else
      btnStateList = {
        [1] = self.define.playerType.Management
      }
    end
  end
  return btnStateList
end

function CloudServerPlayerCtrl:CloseOperatePanel()
  self.view.playerOperatePanel:Hide()
  self.view.blacklistOperatePanel:Hide()
  self.view.whitelistOperatePanel:Hide()
  self.view.permissionOperatePanel:Hide()
end

function CloudServerPlayerCtrl:ShowAddBlackPanel()
  self.view.addBlackPanel:Show()
end

function CloudServerPlayerCtrl:OperatePlayerToOther(id)
  if id == nil then
    return
  end
  local curTabIndex = self.model:GetCurPlayerTabIndex()
  local param = self.model:GetPlayerSubPageData()
  self.view:SetPlayerPageDetail(curTabIndex, param)
  local formType = curTabIndex
  local data = {curTabIndex = formType, id = id}
  local curSelectPlayerIndex = self.model:GetPlayerPageSubPageCurSelectedIndex()
  local uin = self.model:GetPlayerInfoByData(curSelectPlayerIndex).uin
  if uin == nil then
    return
  end
  if id == self.define.playerType.Black then
    self:ReqAddBlackPlayer(uin, false, data)
  elseif id == self.define.playerType.White then
    self:ReqAddWhitePlayer(uin, false, data)
  elseif id == self.define.playerType.SuperManagement then
    self:ReqSetMasterPlayer(uin, "m1", data)
  elseif id == self.define.playerType.Management then
    self:ReqSetMasterPlayer(uin, "m2", data)
  end
end

function CloudServerPlayerCtrl:SearchPlayerToOtherSuccess(data)
  if data.curTabIndex ~= self.define.playerTabType.SearchTab then
    return
  end
  self.model:SetSearchPlayerToOther(data)
  self:CloseOperatePanel()
  local curTabIndex = self.model:GetCurPlayerTabIndex()
  local param = self.model:GetPlayerSubPageData()
  self.view:SetPlayerPageDetail(curTabIndex, param)
end

function CloudServerPlayerCtrl:OperatePlayerToOtherSuccess(data)
  if data == nil then
    return
  end
  if data.curTabIndex ~= self.define.playerTabType.PlayerTab then
    return
  end
  if data.id == nil then
    return
  end
  local id = data.id
  local formType = self.define.playerTabType.PlayerTab
  if id == self.define.playerType.Black then
    self.model:SetPlayerToBlackOrWhiteList(formType, self.define.playerTabType.BlackListTab)
  elseif id == self.define.playerType.White then
    self.model:SetPlayerToBlackOrWhiteList(formType, self.define.playerTabType.WhiteListTab)
  elseif id == self.define.playerType.SuperManagement then
    self.model:SetPlayerToManagement(formType, self.define.playerType.SuperManagement)
  elseif id == self.define.playerType.Management then
    self.model:SetPlayerToManagement(formType, self.define.playerType.Management)
  end
  self:CloseOperatePanel()
end

function CloudServerPlayerCtrl:BlackListOperateBtnClick(index)
  local id = self.model:GetPlayerPageSubPageCurSelectedIndex()
  local data = {
    id = id,
    index = index,
    curTabIndex = self.define.playerTabType.BlackListTab
  }
  local curSelectPlayerIndex = self.model:GetPlayerPageSubPageCurSelectedIndex()
  local uin = self.model:GetPlayerInfoByData(curSelectPlayerIndex).uin
  if uin == nil then
    return
  end
  if index == 1 then
    self:ReqAddWhitePlayer(uin, false, data)
  elseif index == 2 then
    self:ReqAddBlackPlayer(uin, true, data)
  end
  self:CloseOperatePanel()
end

function CloudServerPlayerCtrl:BlackListOperateBtnClickSuccess(data)
  if data == nil then
    return
  end
  if data.curTabIndex ~= self.define.playerTabType.BlackListTab then
    return
  end
  local id = data.id
  local index = data.index
  if index == 1 then
    self.model:SetPlayerToBlackOrWhiteList(self.define.playerTabType.BlackListTab, self.define.playerTabType.WhiteListTab, false)
  elseif index == 2 then
    self.model:ClearPlayerByIndex(nil, id)
  end
  local curTabIndex = self.model:GetCurPlayerTabIndex()
  local param = self.model:GetPlayerSubPageData()
  self.view:SetPlayerPageDetail(curTabIndex, param)
end

function CloudServerPlayerCtrl:WhiteListOperateBtnClick(index)
  local id = self.model:GetPlayerPageSubPageCurSelectedIndex()
  local data = {
    id = id,
    index = index,
    curTabIndex = self.define.playerTabType.WhiteListTab
  }
  local curSelectPlayerIndex = self.model:GetPlayerPageSubPageCurSelectedIndex()
  local uin = self.model:GetPlayerInfoByData(curSelectPlayerIndex).uin
  if uin == nil then
    return
  end
  if index == 1 then
    self:ReqAddBlackPlayer(uin, false, data)
  elseif index == 2 then
    self:ReqAddWhitePlayer(uin, true, data)
  end
  self:CloseOperatePanel()
end

function CloudServerPlayerCtrl:WhiteListOperateBtnClickSuccess(data)
  if data == nil then
    return
  end
  if data.curTabIndex ~= self.define.playerTabType.WhiteListTab then
    return
  end
  local id = data.id
  local index = data.index
  if index == 1 then
    self.model:SetPlayerToBlackOrWhiteList(self.define.playerTabType.WhiteListTab, self.define.playerTabType.BlackListTab, false)
  elseif index == 2 then
    self.model:ClearPlayerByIndex(nil, id)
  end
  local curTabIndex = self.model:GetCurPlayerTabIndex()
  local param = self.model:GetPlayerSubPageData()
  self.view:SetPlayerPageDetail(curTabIndex, param)
end

function CloudServerPlayerCtrl:PermissionOperateBtnClick(index)
  local id = self.model:GetPlayerPageSubPageCurSelectedIndex()
  local formType, toType
  local level = "m1"
  local isCancel = false
  local curSelectPlayerIndex = self.model:GetPlayerPageSubPageCurSelectedIndex()
  local uin = self.model:GetPlayerInfoByData(curSelectPlayerIndex).uin
  if uin == nil then
    return
  end
  local data = self.model:GetPlayerSubPageData()
  local superManagementNum = #data.superManagementList or 0
  if id <= superManagementNum then
    formType = self.define.playerType.SuperManagement
    toType = self.define.playerType.Management
    if index == 0 then
      level = "m1"
      isCancel = true
    elseif index == 1 then
      level = "m2"
    end
  else
    formType = self.define.playerType.Management
    toType = self.define.playerType.SuperManagement
    if index == 0 then
      level = "m2"
      isCancel = true
    elseif index == 1 then
      level = "m1"
    end
  end
  local param = {
    index = index,
    curTabIndex = self.define.playerTabType.PermissionTab
  }
  if index == 0 then
    self:ReqSetMasterPlayer(uin, level, param, true)
  elseif index == 1 then
    self:ReqSetMasterPlayer(uin, level, param)
  end
  self:CloseOperatePanel()
end

function CloudServerPlayerCtrl:PermissionOperateBtnClickSuccess(data)
  if data == nil then
    return
  end
  local id = self.model:GetPlayerPageSubPageCurSelectedIndex()
  if data.curTabIndex ~= self.define.playerTabType.PermissionTab then
    return
  end
  local formType, toType
  local index = data.index
  local data = self.model:GetPlayerSubPageData(self.define.playerTabType.PermissionTab)
  local superManagementNum = data and data.superManagementList and #data.superManagementList or 0
  if id <= superManagementNum then
    formType = self.define.playerType.SuperManagement
    toType = self.define.playerType.Management
  else
    formType = self.define.playerType.Management
    toType = self.define.playerType.SuperManagement
  end
  if index == 0 then
    self.model:ClearPlayerByIndex(nil, id)
  elseif index == 1 then
    self.model:SetPlayerToManagement(formType, toType, false)
  end
  local curTabIndex = self.model:GetCurPlayerTabIndex()
  local param = self.model:GetPlayerSubPageData()
  self.view:SetPlayerPageDetail(curTabIndex, param)
end

function CloudServerPlayerCtrl:ClearData()
  local tabIndex = self.model:GetCurPlayerTabIndex()
  self:ReqCleanPlayerList(tabIndex)
end

function CloudServerPlayerCtrl:ClearPermitData(type)
  self:ReqCleanMasterPlayerList(type)
end

function CloudServerPlayerCtrl:ClearDataSuccess(player_type)
  self.model:ClearData(nil, player_type)
  local curTabIndex = self.model:GetCurPlayerTabIndex()
  local param = self.model:GetPlayerSubPageData()
  self.view:SetPlayerPageDetail(curTabIndex, param)
end

function CloudServerPlayerCtrl:RefreshPlayerListDataClicked()
  self:ReqGetAllPlayerList()
end

function CloudServerPlayerCtrl:ReqGetAllPlayerList()
  local roomId = self.model:GetCurrRoomId()
  
  local function callback(ret)
    print("CloudServerPlayerCtrl:ReqGetAllPlayerList", ret)
    self:RespGetAllPlayerList(ret)
  end
  
  CloudServerNetMgr:GetAllPlayerList(roomId, callback)
end

function CloudServerPlayerCtrl:RespGetAllPlayerList(ret)
  if ret and ret.ret == 0 then
    local data = ret.data
    if data == nil then
    else
      self:SetPlayerListData(data)
      self:GetPlayersProfile(data)
    end
  end
end

function CloudServerPlayerCtrl:SetPlayerListData(playerList)
  if playerList == nil then
    return -1
  end
  local fuseUinList = {}
  if playerList.b and playerList.b ~= nil then
    self.model:SetPlayerListInfo(self.define.playerType.Black, playerList.b)
  end
  if playerList.recent and playerList.recent ~= nil then
    self.model:SetPlayerListInfo(self.define.playerType.Normal, playerList.recent)
  end
  if playerList.w and playerList.w ~= nil then
    self.model:SetPlayerListInfo(self.define.playerType.White, playerList.w)
  end
  if playerList.master and playerList.master ~= nil then
    local m1 = {}
    local m2 = {}
    print("CloudServerPlayerCtrl:SetPlayerListData", playerList.master)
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
  return 0
end

function CloudServerPlayerCtrl:ReqAddBlackPlayer(uin, isCancel, data)
  if uin == nil or uin == AccountManager:getUin() then
    return
  end
  local js = self.model:JudgePlayerState(uin, self.define.playerType.Black)
  if js and not isCancel then
    ShowGameTips(GetS(9620))
    return
  end
  
  local function callback(ret, data)
    self:RespAddBlackPlayer(ret, data)
  end
  
  local isSpMg = self.model:JudgePlayerState(uin, self.define.playerType.SuperManagement)
  local isMg = self.model:JudgePlayerState(uin, self.define.playerType.Management)
  if (isMg or isSpMg) and not isCancel then
    MessageBox(5, GetS(9627), function(btn)
      if btn and btn == "left" then
        local level = "m1"
        if isSpMg == 1 then
          level = "m1"
        elseif isMg == 2 then
          level = "m2"
        end
        local param = {
          index = 0,
          curTabIndex = self.model:GetCurPlayerTabIndex()
        }
        self:ReqSetMasterPlayer(uin, level, param, true)
        self:ReqServerAddBlackPlayer(uin, isCancel, callback, data)
      end
    end)
  else
    self:ReqServerAddBlackPlayer(uin, isCancel, callback, data)
  end
end

function CloudServerPlayerCtrl:ReqServerAddBlackPlayer(uin, isCancel, callback, data)
  if uin == nil or uin == AccountManager:getUin() then
    return
  end
  local roomId = self.model:GetCurrRoomId()
  CloudServerNetMgr:ServerAddBlackPlayer(roomId, uin, isCancel, callback, data)
end

function CloudServerPlayerCtrl:RespAddBlackPlayer(ret, data)
  print(ret)
  if not ret then
    return
  end
  if ret.ret == 0 then
    self:SearchPlayerToOtherSuccess(data)
    self:OperatePlayerToOtherSuccess(data)
    self:WhiteListOperateBtnClickSuccess(data)
    self:BlackListOperateBtnClickSuccess(data)
    ShowGameTips(GetS(20527))
  elseif ret.ret == 10 then
    ShowGameTips(GetS(9760))
  else
    ShowGameTips(GetS(9708))
  end
end

function CloudServerPlayerCtrl:ReqAddWhitePlayer(uin, isCancel, data)
  if uin == nil or uin == AccountManager:getUin() then
    return
  end
  
  local function callback(ret, data)
    self:RespAddWhitePlayer(ret, data)
  end
  
  self:ReqServerAddWhitePlayer(uin, isCancel, callback, data)
end

function CloudServerPlayerCtrl:ReqServerAddWhitePlayer(uin, isCancel, callback, data)
  if uin == nil or uin == AccountManager:getUin() then
    return
  end
  local js = self.model:JudgePlayerState(uin, self.define.playerType.White)
  if js and not isCancel then
    ShowGameTips(GetS(9619))
    return
  end
  local roomId = self.model:GetCurrRoomId()
  CloudServerNetMgr:ServerAddWhitePlayer(roomId, uin, isCancel, callback, data)
end

function CloudServerPlayerCtrl:RespAddWhitePlayer(ret, data)
  if not ret then
    return
  end
  if ret.ret == 0 then
    self:SearchPlayerToOtherSuccess(data)
    self:OperatePlayerToOtherSuccess(data)
    self:WhiteListOperateBtnClickSuccess(data)
    self:BlackListOperateBtnClickSuccess(data)
    ShowGameTips(GetS(20527))
  elseif ret.ret == 10 then
    ShowGameTips(GetS(9760))
  else
    ShowGameTips(GetS(9708))
  end
end

function CloudServerPlayerCtrl:ReqCleanPlayerList(type)
  if type ~= self.define.playerTabType.WhiteListTab and type ~= self.define.playerTabType.BlackListTab then
    return
  end
  local roomId = self.model:GetCurrRoomId()
  
  local function callback(ret)
    self:RespCleanPlayerList(ret)
  end
  
  CloudServerNetMgr:CleanPlayerList(type, roomId, callback)
end

function CloudServerPlayerCtrl:RespCleanPlayerList(ret)
  print(ret)
  if ret and ret.ret == 0 then
    self:ClearDataSuccess()
  end
end

function CloudServerPlayerCtrl:ReqCleanMasterPlayerList(type)
  if type ~= self.define.playerType.SuperManagement and type ~= self.define.playerType.Management then
    return
  end
  local roomId = self.model:GetCurrRoomId()
  
  local function callback(ret, data)
    self:RespCleanMasterPlayerList(ret, data)
  end
  
  CloudServerNetMgr:CleanMasterPlayerList(type, roomId, callback, type)
end

function CloudServerPlayerCtrl:RespCleanMasterPlayerList(ret, player_type)
  print(ret)
  if ret and ret.ret == 0 then
    self:ClearDataSuccess(player_type)
  end
end

function CloudServerPlayerCtrl:ReqSetMasterPlayer(op_uin, level, data, isCancel)
  if op_uin == nil or level == nil then
    return
  end
  local js = self.model:JudgePlayerState(op_uin, self.define.playerType.Black)
  print("CloudServerPlayerCtrl:ReqSetMasterPlayer", op_uin, isCancel, js)
  if js and not isCancel then
    ShowGameTips(GetS(9699))
    return
  end
  
  local function callback(ret, data)
    self:RespSetMasterPlayer(ret, data)
    if ret and ret.ret == 0 and isCancel and data.curTabIndex ~= self.define.playerTabType.PermissionTab then
      self.model:ClearPermissionPlayerByIndexUin(op_uin)
    end
  end
  
  local roomId = self.model:GetCurrRoomId()
  CloudServerNetMgr:ServerSetMasterPlayer(roomId, op_uin, level, callback, data, isCancel)
end

function CloudServerPlayerCtrl:RespSetMasterPlayer(ret, data)
  if not ret then
    return
  end
  if ret.ret == 0 then
    self:SearchPlayerToOtherSuccess(data)
    self:OperatePlayerToOtherSuccess(data)
    self:PermissionOperateBtnClickSuccess(data)
    ShowGameTips(GetS(20527))
  elseif ret.ret == 10 then
    ShowGameTips(GetS(9760))
  else
    ShowGameTips(GetS(9708))
  end
end

function CloudServerPlayerCtrl:GetPlayersProfile(data)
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
  print("CloudServerPlayerCtrl:GetPlayersProfile", #uins)
  PlayerProfileCtrl:AddReqQueue(uins)
  self:UpdataPlayerView()
end

function CloudServerPlayerCtrl:UpdataPlayerView()
  if PlayerProfileCtrl.ReqState then
    PlayerProfileCtrl.ReqState = false
    PlayerProfileCtrl:ClearQueue()
  end
  threadpool:work(function()
    while true do
      threadpool:wait(1.5)
      local curTabIndex = self.model:GetCurPlayerTabIndex()
      local param = self.model:GetPlayerSubPageData()
      self.view:SetPlayerPageDetail(curTabIndex, param)
      local isNeedUp = false
      if param then
        local pl, pl2
        print("CloudServerPlayerCtrl:UpdataPlayerView1", id, param)
        if curTabIndex == self.define.playerTabType.PermissionTab then
          pl = param.superManagementList
          if param.managementList and #param.managementList > 0 then
            pl2 = param.managementList
          end
        else
          pl = param.playerList
        end
        print("CloudServerPlayerCtrl:UpdataPlayerView1-1", pl)
        for i = 1, #pl do
          if pl[i].name == "???" then
            local uin = tonumber(pl[i].uin)
            local profile = PlayerProfileCtrl:GetProfileUinAdd(uin)
            if profile then
              if profile.profile and profile.profile.RoleInfo then
                self.model:SetPlayerDetailInfo(tonumber(pl[i].uin), profile.profile.RoleInfo)
                isNeedUp = true
              end
            else
              PlayerProfileCtrl:AddReqQueue(uin)
              isNeedUp = true
            end
          end
        end
        if pl2 then
          for i = 1, #pl2 do
            if pl2[i].name == "???" then
              local uin = tonumber(pl2[i].uin)
              local profile = PlayerProfileCtrl:GetProfileUinAdd(uin)
              if profile then
                if profile.profile and profile.profile.RoleInfo then
                  self.model:SetPlayerDetailInfo(tonumber(pl2[i].uin), profile.profile.RoleInfo)
                  isNeedUp = true
                end
              else
                PlayerProfileCtrl:AddReqQueue(uin)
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

function CloudServerPlayerCtrl:ReqPlayerProfileByUinList(uins, callback)
  if uins == nil then
    return
  end
  local uinlist = table.concat(uins, ",")
  local myuin = AccountManager:getUin()
  local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(myuin)
  ShowLoadLoopFrame(true, "file:CloudServerPlayerCtrl -- func:ReqPlayerProfileByUinList")
  ns_http.func.rpc(url, callback, nil, nil, true)
end

function CloudServerPlayerCtrl:RespPlayersProfile(ret)
  print(ret)
  if ret then
    for k, v in pairs(ret) do
      self.model:SetPlayerDetailInfo(v.uin, v.profile.RoleInfo)
    end
  end
  self:ShowCurPageView()
end

function CloudServerPlayerCtrl:CloudServerPlayerSearchClick()
  local uin = tonumber(self.view.searchPlayerEdit:GetText())
  if uin == nil or string.len(uin) < 4 or string.len(uin) > 15 then
    return
  end
  local uins = {}
  table.insert(uins, uin)
  CloudServerNetMgr:ReqPlayerProfileByUinList(uins, function(ret_)
    ShowLoadLoopFrame(false)
    if ret_ and ret_[1].profile then
      if ret_[1].profile.RoleInfo then
        local curTabIndex = self.define.playerTabType.SearchTab
        local roleInfo = ret_[1].profile.RoleInfo
        local param = {
          playerList = {
            {
              uin = uin,
              icon = "ui/roleicons/2.png",
              type = curTabIndex,
              name = roleInfo.NickName,
              online = false,
              model = roleInfo.Model,
              skinId = roleInfo.SkinID,
              headId = roleInfo.head_id
            }
          },
          selectIndex = 1
        }
        self.model:SetPlayerDetailInfo(uin, roleInfo)
        self.model:SetSearchPlayerInfo(param.playerList)
        self.model:SetPlayerPageSubTabIndex(curTabIndex)
        self.view:SetPlayerPageDetail(curTabIndex, param)
      end
    else
      ShowGameTips("\231\142\169\229\174\182\228\184\141\229\173\152\229\156\168")
    end
  end)
end

function CloudServerPlayerCtrl:AddFriendToWhiteListClick()
  local data = friendservice.myfriends
  local param = {type = 1}
  GetInst("UIManager"):Open("CloudServerAdd")
  GetInst("UIManager"):GetCtrl("CloudServerAdd"):SetCurrType(1)
  GetInst("UIManager"):GetCtrl("CloudServerAdd"):SetShowData(data)
  GetInst("UIManager"):GetCtrl("CloudServerAdd"):ShowAddPanel()
end

function CloudServerPlayerCtrl:AddFriendToBlackListClick()
  local data = friendservice.blacklist
  local param = {type = 2}
  GetInst("UIManager"):Open("CloudServerAdd")
  GetInst("UIManager"):GetCtrl("CloudServerAdd"):SetCurrType(2)
  GetInst("UIManager"):GetCtrl("CloudServerAdd"):SetShowData(data)
  GetInst("UIManager"):GetCtrl("CloudServerAdd"):ShowAddPanel()
end

function CloudServerPlayerCtrl:SaveFriendPlayerData(data, type)
  self.model:ClearDataByUin(data.uin)
  self.model:SetPlayerData(data, type)
end

function CloudServerPlayerCtrl:ReqServerBatchAdditionWhiteList(uins, callback, isCancel, data)
  if uins == nil then
    return
  end
  local roomId = self.model:GetCurrRoomId()
  CloudServerNetMgr:ServerBatchAdditionWhiteList(uins, roomId, callback, isCancel, data)
end

function CloudServerPlayerCtrl:ReqServerBatchAdditionBlackList(uins, callback, isCancel, data)
  if uins == nil then
    return
  end
  local roomId = self.model:GetCurrRoomId()
  CloudServerNetMgr:ServerBatchAdditionBlackList(uins, roomId, callback, isCancel, data)
end

function CloudServerPlayerCtrl:SetRoomId(id)
  if id == nil then
    return
  end
  self.model:SetCurrRoomId(id)
end

function CloudServerPlayerCtrl:OpenCopyPanel()
  local data = {}
  local tab = self.model:GetCurPlayerTabIndex()
  if tab == self.define.playerTabType.WhiteListTab then
    data.type = "w"
  elseif tab == self.define.playerTabType.BlackListTab then
    data.type = "b"
  elseif tab == self.define.playerTabType.PermissionTab then
    data.type = "m"
  end
  data.roomId = self.model:GetCurrRoomId()
  GetInst("UIManager"):Open("CloudServerCopy", data)
end

function CloudServerPlayerCtrl:ShowTips(type)
  self.view:SetTipsFrameShow(type)
end

function CloudServerPlayerCtrl:HideTips()
  self.view:SetTipsFrameHide()
end
