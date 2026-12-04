local main_addfriendsCtrl = Class("main_addfriendsCtrl", ClassList.UIBaseCtrl)

function main_addfriendsCtrl:Create(param)
  return ClassList.main_addfriendsCtrl.new(param)
end

function main_addfriendsCtrl:Init(param)
  self.super:Init(param)
  self.mapId = nil
end

function main_addfriendsCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_addfriendsCtrl:Refresh()
  self.super:Refresh()
  self.roomDesc = nil
  self.roomRet = nil
  self.mapId = nil
  self:RefreshView()
end

function main_addfriendsCtrl:RefreshView()
  local param = self.model:GetIncomingParam()
  local c_index = param.c_index or 0
  self.view.root:getController("c1"):setSelectedIndex(c_index)
  if c_index == 0 then
    local nickName = AccountManager:getNickName()
    GetInst("ActivityAddFriendsService"):ReqQueryFtoken(nickName, function(ftoken_attrs)
      if ftoken_attrs then
        self:RefreshTokenView(ftoken_attrs)
      end
    end)
    standReportEvent("9929", "FRIEND_ADDFRIENDS_LINK", "-", "view")
  elseif c_index == 4 then
    local ftoken = param.code
    local ret = param.ret
    threadpool:delay(1, function()
      if not tolua.isnull(self.view.root) then
        if ret.result == 0 then
          if ret.ftoken_attrs.auto_make_friend == 1 then
            self:GetAttrsByFtoken(ftoken)
          end
        elseif ret.result == GetInst("ActivityAddFriendsManager").ret_code.is_friend then
          self:GetAttrsByFtoken(ftoken)
        end
      end
    end)
    standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLSearch", "view")
  end
end

function main_addfriendsCtrl:GetAttrsByFtoken(ftoken)
  GetInst("ActivityAddFriendsService"):ReqGetAttrsByFtoken(ftoken, function(ret)
    if not tolua.isnull(self.view.root) then
      if ret then
        if ret.result == GetInst("ActivityAddFriendsManager").ret_code.success then
          local uin = ret.ftoken_attrs.ftoken_uin
          GetProductionPageIntroduce(uin, function(ret)
            self:RefreshHeadNameInfo(ret)
          end)
        else
          self.view.root:getController("c1"):setSelectedIndex(3)
          standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLSearchDefeat", "view")
          self.view.widgets.title_info03_00:setText(GetS(104010))
        end
      else
        self.view.root:getController("c1"):setSelectedIndex(3)
        self.view.widgets.title_info03_00:setText(GetS(104029))
        standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLSearchOvertime", "view")
      end
    end
  end)
end

function main_addfriendsCtrl:RefreshTokenView(ftoken_attrs)
  if not tolua.isnull(self.view.widgets.title_info00_01) then
    self.view.widgets.title_info00_01:setText(ftoken_attrs.ftoken)
    if ftoken_attrs.auto_make_friend == 1 then
      self.view.widgets.checkBox:setSelected(true)
    else
      self.view.widgets.checkBox:setSelected(false)
    end
  end
end

function main_addfriendsCtrl:RefreshHeadNameInfo(ret)
  local function failFunc()
    if not tolua.isnull(self.view.root) then
      self.view.root:getController("c1"):setSelectedIndex(2)
      
      standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLBackFlow", "view")
      standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLOfflineBackFlow", "view")
    end
  end
  
  if not tolua.isnull(self.view.widgets.title_info01_02) then
    if ret.ret == 0 and ret.profile and ret.profile.RoleInfo then
      local name = ret.profile.RoleInfo.NickName or ""
      local model = ret.profile.RoleInfo.Model or 0
      local skinid = ret.profile.RoleInfo.SkinID or 0
      local uin = ret.profile.uin
      self.friendUin = uin
      self.view.widgets.title_info01_02:setText(string.format(GetS(104005), name))
      self.view.widgets.loader_head01:setURL("ui/roleicons/" .. GetHeadIconIndex(model, skinid) .. ".png")
      self.view.widgets.loader_head02:setURL("ui/roleicons/" .. GetHeadIconIndex(model, skinid) .. ".png")
      self.view.widgets.loader_headframe02:setURL(HeadFrameCtrl:getTexPath(ret.profile.head_frame_id or 1))
      self.view.widgets.title_info02_00:setText(string.format(GetS(104008), name))
      GetInst("UIEvtHook"):RegisterEventEqualHook("GIE_RSCONNECT_RESULT", "main_addfriendsCtrl")
      AccountManager:loginRoomServer(false, 0, "main_addfriendsCtrl")
      threadpool:work(function()
        local ret = GetInst("RoomService"):ReqQueryFriendRoom(uin, {outtime = 15, showLoadLoop = true})
        if ret and ret.result == 0 then
          local map_type = ret.map_type
          local owner_uin = ret.owner_uin
          local roomDesc
          local roomlist, loginSuc = GetInst("RoomService"):ReqRoomListByUinSync(owner_uin, -1, true, {connect_mode = "any", forceQuickUpCSRoom = true})
          roomlist = roomlist or {}
          if not loginSuc then
            failFunc()
          else
            roomDesc = roomlist[1]
          end
          if roomDesc then
            self.roomDesc = roomDesc
            self.roomRet = ret
            self.roomRet.queryUin = uin
            self:RefreshMapView1(roomDesc)
          else
            failFunc()
          end
        else
          GetInst("ActivityAddFriendsService"):ReqPlayerRoomInfo(uin, function(roomDesc)
            self:RefreshMapView2(roomDesc)
          end)
        end
      end)
    else
      self.view.root:getController("c1"):setSelectedIndex(3)
    end
  end
end

function main_addfriendsCtrl:RefreshMapView2(roomDesc)
  if tolua.isnull(self.view.widgets.loader_map01) then
    return
  end
  if roomDesc then
    local mapId = roomDesc.aid
    self.view.root:getController("c1"):setSelectedIndex(1)
    self.mapId = mapId
    GetInst("RoomService"):ReqMapSupportQuickupRent(mapId)
    
    local function func(maps, userdata)
      if not tolua.isnull(self.view.widgets.loader_map01) then
        local map = maps[1]
        if not map then
          return
        end
        local gameLabel = tonumber(map.label) or 0
        if gameLabel == 0 then
          gameLabel = GetLabel2Owtype(map.worldtype or 0)
        end
        SetRoomTag(nil, self.view.widgets.txt_type, gameLabel)
        self.view.widgets.txt_mapname:setText(map.name or "")
        self.view.widgets.title_info01_01:setText(map.name or "")
        local url_list = {}
        for i = 1, #mapservice.thumbnailServers do
          local server_url = mapservice.thumbnailServers[i]
          local url = ServerUrlReplaceNode(server_url, map.download_node) .. tostring(map.download_node) .. "/" .. map.download_dir .. "/" .. map.download_thumb_md5 .. ".png"
          table.insert(url_list, url)
        end
        local cache_file_path = mapservice.downloadThumbnailRoot .. map.download_thumb_md5 .. ".png_"
        local check_md5 = map.download_thumb_md5
        DownloadThumbnail(url_list, cache_file_path, nil, check_md5, nil, nil, function(errCode, file_path)
          if not tolua.isnull(self.view.widgets.loader_map01) then
            self.view.widgets.loader_map01:setIcon(file_path)
          end
        end)
      end
    end
    
    ReqMapInfo({mapId}, func)
    standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLBackFlow", "view")
    standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLOnlineBackFlow", "view")
  else
    self.view.root:getController("c1"):setSelectedIndex(2)
    standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLBackFlow", "view")
    standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLOfflineBackFlow", "view")
  end
end

function main_addfriendsCtrl:RefreshMapView1(roomDesc)
  if tolua.isnull(self.view.widgets.loader_map01) then
    return
  end
  if roomDesc then
    self.view.root:getController("c1"):setSelectedIndex(1)
    if not tolua.isnull(self.view.widgets.loader_map01) then
      if self.view.widgets.loader_map01.buttonkey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.loader_map01, self.view.widgets.loader_map01.buttonkey)
        self.view.widgets.loader_map01.buttonkey = nil
      end
      local gameLabel = roomDesc.gamelabel
      SetRoomTag(nil, self.view.widgets.txt_type, gameLabel)
      self.view.widgets.txt_mapname:setText(roomDesc.roomname or "")
      self.view.widgets.title_info01_01:setText(roomDesc.roomname or "")
      if roomDesc.thumbnail_url ~= "" and roomDesc.thumbnail_md5 ~= "" then
        local url_list = {
          roomDesc.thumbnail_url
        }
        local cache_file_path = AllRoomManager.RoomThumbnailDir .. roomDesc.thumbnail_md5 .. roomDesc.thumbnail_ext
        DownloadThumbnail(url_list, cache_file_path, nil, roomDesc.thumbnail_md5, nil, nil, function(errCode, file_path)
          if not tolua.isnull(self.view.widgets.loader_map01) then
            self.view.widgets.loader_map01:setIcon(file_path)
          end
        end)
      end
    end
    standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLBackFlow", "view")
    standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLOnlineBackFlow", "view")
  else
    self.view.root:getController("c1"):setSelectedIndex(2)
    standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLBackFlow", "view")
    standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLOfflineBackFlow", "view")
  end
end

function main_addfriendsCtrl:Reset()
  self.super:Reset()
end

function main_addfriendsCtrl:FGUIHandleEvent(eventName)
end

function main_addfriendsCtrl:CheckBoxClick(obj, context)
  if not self.view.widgets.checkBox:isSelected() then
    standReportEvent("9929", "FRIEND_ADDFRIENDS_LINK", "AFLCancelCheck", "click")
  end
  local auto_make_friend = 0
  if self.view.widgets.checkBox:isSelected() then
    auto_make_friend = 1
  end
  self.view.widgets.checkBox:setTouchable(false)
  GetInst("ActivityAddFriendsService"):ReqSetFtokenAttrs(auto_make_friend, function(ret)
    if ret.result == 0 then
      print("ReqSetFtokenAttrs suc:")
      GetInst("ActivityAddFriendsManager"):SetFtokenAttrs(ret.ftoken_attrs)
    else
      print("ReqSetFtokenAttrs fail:" .. tostring(ret.result))
    end
  end)
  GetInst("MiniUIScheduler"):regGloabel(function()
    self.view.widgets.checkBox:setTouchable(true)
  end, 0.5, 0, nil, false)
end

function main_addfriendsCtrl:WxBtnClick(obj, context)
  local share_str = GetInst("ActivityAddFriendsManager"):GetShareCodePrefix()
  local code = self.view.widgets.title_info00_01:getText()
  if code and code ~= "" then
    local codeStr = share_str .. tostring(code)
    if GetClientInfo() then
      if GetClientInfo():isPC() then
        GetClientInfo():clickCopy(codeStr)
        ShowGameTipsWithoutFilter(GetS(104013))
      elseif GetClientInfo():isAndroid() or GetClientInfo():isApple() then
        GetClientInfo():clickCopy(codeStr)
        if GetClientInfo():CheckAppInstall(NewShareMainButtonType.FxWx) then
          GetInst("ActivityUtil"):openWeixin()
          ShowGameTipsWithoutFilter(GetS(104014))
        else
          ShowGameTipsWithoutFilter(GetS(104016))
        end
      end
    end
  else
    ShowGameTipsWithoutFilter(GetS(104019))
  end
  standReportEvent("9929", "FRIEND_ADDFRIENDS_LINK", "AFLWechat", "click")
end

function main_addfriendsCtrl:QqBtnClick(obj, context)
  local share_str = GetInst("ActivityAddFriendsManager"):GetShareCodePrefix()
  local code = self.view.widgets.title_info00_01:getText()
  if code and code ~= "" then
    local codeStr = share_str .. tostring(code)
    if GetClientInfo() then
      if GetClientInfo():isPC() then
        GetClientInfo():clickCopy(codeStr)
        ShowGameTipsWithoutFilter(GetS(104013))
      elseif GetClientInfo():isAndroid() or GetClientInfo():isApple() then
        GetClientInfo():clickCopy(codeStr)
        if GetClientInfo():CheckAppInstall(NewShareMainButtonType.FxQQ) then
          GetInst("ActivityUtil"):openQq()
          ShowGameTipsWithoutFilter(GetS(104015))
        else
          ShowGameTipsWithoutFilter(GetS(104017))
        end
      end
    end
  else
    ShowGameTipsWithoutFilter(GetS(104019))
  end
  standReportEvent("9929", "FRIEND_ADDFRIENDS_LINK", "AFLQQ", "click")
end

function main_addfriendsCtrl:CopyInputBtnClick(obj, context)
  local share_str = GetInst("ActivityAddFriendsManager"):GetShareCodePrefix()
  local code = self.view.widgets.title_info00_01:getText()
  if code and code ~= "" then
    local codeStr = share_str .. tostring(code)
    GetClientInfo():clickCopy(codeStr)
    ShowGameTipsWithoutFilter(GetS(104013))
  end
  standReportEvent("9929", "FRIEND_ADDFRIENDS_LINK", "AFLInputBox", "click")
end

function main_addfriendsCtrl:goChat()
  JumpToChat()
  InteractiveBtn_OnClick()
  ShowLoadLoopFrame(true, "main_addfriendsCtrl:goChat")
  local friendUin = self.friendUin
  GetInst("MiniUIScheduler"):regGloabel(function()
    local index = 1
    for i, v in ipairs(friendservice.myfriends) do
      if v.uin == friendUin then
        index = i
        break
      end
    end
    MyFriendEntryTemplateChatBtn_OnClick(index)
    ShowLoadLoopFrame(false)
  end, 0.5, 0, nil, false)
  self:closeView()
end

function main_addfriendsCtrl:Btn_green01Click(obj, context)
  self:goChat()
  standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLOnlineBackFlow", "click", {standby1 = 0})
end

function main_addfriendsCtrl:Btn_yellow01Click(obj, context)
  if self.roomDesc and self.roomRet then
    local map_type = self.roomRet.map_type
    local owner_uin = self.roomRet.owner_uin
    local friendCanTraceValue = RoomInteractiveData.RoomInfoMgr:getFridTraceVale(self.roomRet.can_trace)
    self.roomDesc.can_trace = self.roomRet.can_trace or 0
    if friendCanTraceValue == 1 and owner_uin ~= self.roomRet.queryUin then
      local ownerRet = GetInst("RoomService"):ReqQueryFriendRoom(owner_uin, {outtime = 15, showLoadLoop = true})
      if ownerRet and ownerRet.result == 0 then
        self.roomDesc.can_trace = ownerRet.can_trace or 0
      end
    end
    local ingame_exdata = RoomInteractiveData.RoomInfoMgr:parseRoomDescToShare(self.roomDesc, owner_uin == self.roomRet.queryUin)
    if ingame_exdata.canFriendTrace then
      GetInst("RoomService"):EnterRoomByDesc(0, false, self.roomDesc)
    else
      ShowGameTips(GetS(9319), 3)
    end
  elseif self.mapId then
    threadpool:work(function()
      local ret, tips = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(self.mapId, {forceQuickUpCSRoom = true}, nil, nil)
      if not ret then
        ShowGameTips(tips or GetS(35888))
      else
        self:closeView()
      end
    end)
  end
  standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLOnlineBackFlow", "click", {standby1 = 1})
  self:closeView()
end

function main_addfriendsCtrl:Btn_green02Click(obj, context)
  self:goChat()
  standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLOfflineBackFlow", "click", {standby1 = 0})
end

function main_addfriendsCtrl:closeView()
  GetInst("MiniUIManager"):CloseUI("main_addfriendsAutoGen", true)
end

function main_addfriendsCtrl:Btn_yellow03Click(obj, context)
  self:closeView()
end

function main_addfriendsCtrl:standReport()
  if self.view.root:getController("c1"):getSelectedIndex() == 0 then
    standReportEvent("9929", "FRIEND_ADDFRIENDS_LINK", "AFLClose", "click")
  elseif self.view.root:getController("c1"):getSelectedIndex() == 1 then
    standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLOnlineBackFlow", "click", {standby1 = 2})
  elseif self.view.root:getController("c1"):getSelectedIndex() == 2 then
    standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLOfflineBackFlow", "click", {standby1 = 1})
  end
end

function main_addfriendsCtrl:Frame_boardCloseBtnClick(obj, context)
  self:standReport()
  self:closeView()
end

function main_addfriendsCtrl:Frame_board_backflowCloseBtnClick(obj, context)
  self:standReport()
  self:closeView()
end

function main_addfriendsCtrl:Frame_board_stateCloseBtnClick(obj, context)
  self:standReport()
  self:closeView()
end
