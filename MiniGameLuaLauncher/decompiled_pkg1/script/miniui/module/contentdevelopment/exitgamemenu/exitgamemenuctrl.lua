local ExitGameMenuCtrl = Class("ExitGameMenuCtrl", ClassList.UIBaseCtrl)

function ExitGameMenuCtrl:Create(param)
  return ClassList.ExitGameMenuCtrl.new(param)
end

function ExitGameMenuCtrl:Init(param)
  self.super:Init(param)
  self.define.playmateSwitch = param.playmateSwitch
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function ExitGameMenuCtrl:Start()
  self.super:Start()
  self.view:InitView(self.model.data.incomingParam.isshownew)
  self.view:SetReportFun(handler(self, self.Report))
  self.model:SetCall(function(param)
    self:Report("-", "view")
    if param then
      if param.maptype < 4 or param.maptype == 12 then
        MapRewardClass.RequestRewardCallBack = handler(self, self.UpdateWorksArchiveInfoReward)
        if param.mapinfo and param.mapinfo.total then
          local total = MapRewardClass:GetMapTotlaScore(param.mapinfo.owid)
          local curTotal = total > param.mapinfo.total and total or param.mapinfo.total
          MapRewardClass:SetMapTotlaScore(curTotal, param.mapinfo.owid)
        end
        MapRewardClass:SetMapsReward(param.owid, param.ArchiveWorldDesc.realowneruin, param.ArchiveWorldDesc.realNickName, param.ArchiveWorldDesc.ownerIconFrame)
        local collect_count = FindCollectCount(param.mapinfo.owid)
        self.view:InitCollectBtnState(param.mapinfo, collect_count)
        local like_count, dislike_count = FindLikeCount(param.mapinfo.owid)
        self.view:InitLikeBtnState(param.mapinfo, like_count, dislike_count)
        local share_count = FindShareCount(param.mapinfo.owid)
        self.view:InitShareBtnState(param.mapinfo, share_count)
      end
      self.view:SetMapInfo(param)
    else
      self.view:SetNiliMapInfo(self.model.authorUin, self.model:GetOwid())
    end
  end)
  self:RegEvent()
  self.model:MapInitParam()
end

function ExitGameMenuCtrl:RegEvent()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root, UIEventType_Click, function(obj, context)
    if not self.moreclik then
      self.view:SetMenuVisible(false)
    else
      self.moreclik = false
    end
  end)
  self.cancelLikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "CANCEL_LIKE", function(context)
    local paramData = context:GetParamData()
    self:CancelLikeMap(paramData.like_count, paramData.dislike_count)
  end)
  self.addDislikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "ADD_DISLIKE", function(context)
    local paramData = context:GetParamData()
    self:AddDislikeMap(paramData.like_count, paramData.dislike_count)
  end)
  self.cancelDislikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "CANCEL_DISLIKE", function(context)
    local paramData = context:GetParamData()
    self:CancelDislikeMap(paramData.like_count, paramData.dislike_count)
  end)
  self.initlikeStateCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "INIT_LIKESTATE", function(context)
    local paramData = context:GetParamData()
    self:InitArchiveInfoLikeBtnIconState(paramData.like, paramData.dislike)
  end)
  self.addLikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "ADD_LIKE", function(context)
    local paramData = context:GetParamData()
    self:AddLikeMap(paramData.like_count, paramData.dislike_count)
  end)
  self.updatecollectCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "UPDATE_COLLECT", function(context)
    local paramData = context:GetParamData()
    self:UpdateArchiveInfoCollectBtnState(paramData.isCollect, paramData.count)
  end)
  self.updaterewardCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "UPDATE_REWARD", function(context)
    self:UpdateWorksArchiveInfoReward()
  end)
  self.focusStateCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "UPDATE_FOCUSSTATE", function(context)
    local paramData = context:GetParamData()
    self:SetFocusState(paramData.bIsCancel)
  end)
  if self.define.playmateSwitch then
    GetInst("MiniUIComponents"):setCallback(self.view.widgets.playmatelist, "GList.itemRenderer", function(comp, idx, obj)
      idx = idx + 1
      local info = GetInst("BattleEndFriendListGData"):GetPlayMateInfo(idx)
      self.view:RenderPlaymateListItemNode(obj, idx, info)
    end)
    SandboxLua.eventDispatcher:CreateEvent(nil, "ADD_FRIEND_CALL")
    self.addFriendCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "ADD_FRIEND_CALL", function(context)
      local paramData = context:GetParamData()
      local info = GetInst("BattleEndFriendListGData"):GetPlayMateInfo(paramData.idx)
      GetInst("BattleEndFriendListGData"):AddFriend(info.uin)
    end)
    SandboxLua.eventDispatcher:CreateEvent(nil, "OPEN_CHAT_CALL")
    self.openChatCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "OPEN_CHAT_CALL", function(context)
      local paramData = context:GetParamData()
      local info = GetInst("BattleEndFriendListGData"):GetPlayMateInfo(paramData.idx)
      FriendChat_OpenFrame(3002)
      FriendChat_EnterChat({
        uin = info.uin
      })
    end)
  end
end

function ExitGameMenuCtrl:RmoveEvent()
  if self.cancelLikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "CANCEL_LIKE", self.cancelLikeCall)
  end
  if self.addDislikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "ADD_DISLIKE", self.addDislikeCall)
  end
  if self.cancelDislikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "CANCEL_DISLIKE", self.cancelDislikeCall)
  end
  if self.initlikeStateCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "INIT_LIKESTATE", self.initlikeStateCall)
  end
  if self.addLikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "ADD_LIKE", self.addLikeCall)
  end
  if self.updatecollectCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "UPDATE_COLLECT", self.updatecollectCall)
  end
  if self.focusStateCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "UPDATE_FOCUSSTATE", self.focusStateCall)
  end
  if self.define.playmateSwitch then
    if self.updaterewardCall then
      SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "UPDATE_REWARD", self.updaterewardCall)
    end
    if self.addFriendCall then
      SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "ADD_FRIEND_CALL", self.addFriendCall)
    end
    if self.openChatCall then
      SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "OPEN_CHAT_CALL", self.openChatCall)
    end
  end
end

function ExitGameMenuCtrl:Refresh()
  self.super:Refresh()
  if ClientCurGame then
    ClientCurGame:setInSetting(true)
  end
  if self.define.playmateSwitch then
    self.view:UpdateFriendListNum(GetInst("BattleEndFriendListGData"):GetPlayMateNum())
    standReportEvent("20", "MINI_SETTINGEXIT_WINDOW_1\t", "-", "view", {
      standby3 = string.format("\230\136\191\233\151\180\230\136\144\229\145\152\228\186\186\230\149\176%d#\233\157\158\229\165\189\229\143\139\228\186\186\230\149\176%d", GetInst("BattleEndFriendListGData"):GetPlayMateNum(), GetInst("BattleEndFriendListGData"):GetNotFriendNum())
    })
  end
end

function ExitGameMenuCtrl:Reset()
  self.super:Reset()
  self:CloseClick()
end

function ExitGameMenuCtrl:Remove()
  self.super:Reset()
  if ClientCurGame then
    ClientCurGame:setInSetting(false)
  end
  self:RmoveEvent()
end

function ExitGameMenuCtrl:FGUIHandleEvent(eventName)
end

function ExitGameMenuCtrl:MorebtnClick(obj, context)
  self.moreclik = true
  local visble = self.view:GetMenuVisible()
  visble = not visble
  self.view:SetMenuVisible(visble)
  if visble then
    if self.view.widgets.menutype:getSelectedIndex() == 0 then
      self:Report("Report", "view")
      self:Report("Suggest", "view")
    else
      self:Report("Suggest", "view")
    end
  end
end

function ExitGameMenuCtrl:VideoClick(obj, context)
  self:Report("Record", "click")
  local stopTexture = getglobal("GongNengFrameStartRecordBtnStop")
  local startTexture = getglobal("GongNengFrameStartRecordBtnStart")
  local bkgTexture = getglobal("GongNengFrameStartRecordBtnBk")
  local timeRecord = getglobal("GongNengFrameStartRecordBtnRecordTime")
  local state = AccountManager:getCurWorldRecordButton()
  local index = 0
  local btn = getglobal("GongNengFrameStartRecordBtn")
  if state == true then
    if stopTexture:IsShown() then
      VideoRecordStop()
    end
    AccountManager:setCurWorldRecordButton(false)
    index = 0
    ShowGameTips(GetS(7537))
  else
    AccountManager:setCurWorldRecordButton(true)
    index = 1
    ShowGameTips(GetS(7538))
  end
  if index == 0 then
    statisticsGameEvent(40004, "%d", 0)
  end
  ShowVideoRecordBtn()
  RefreshLobbyMiniBaseDrainageBt()
end

function ExitGameMenuCtrl:CaneraClick(obj, context)
  self:Report("Capture", "click")
  if sa_ImagePackerManager:HasCover(CurWorld:getOWID()) then
    MessageBox(28, GetS(25769), function(btn)
      if btn == "left" then
        GameSnapshot()
        GetMusicManager():PlaySound2D("sounds/ui/button/camera.ogg", 1)
        sa_ImagePackerManager:ScreenShot(CurWorld:getOWID())
        self:ReshPic()
      elseif btn == "right" then
      end
    end)
  else
    GameSnapshot()
    GetMusicManager():PlaySound2D("sounds/ui/button/camera.ogg", 1)
    self:ReshPic()
  end
end

function ExitGameMenuCtrl:ReshPic()
  threadpool:work(function()
    local i = 1
    while i < 10 do
      if i == 4 then
        self.view:UpdateImage(self.model.worldid)
        break
      end
      i = i + 1
      threadpool:wait(0.1)
    end
  end)
end

function ExitGameMenuCtrl:CloseClick(obj, context)
  self.close = true
  GetInst("MiniUIManager"):CloseUI("ExitGameMenuAutoGen")
  if obj then
    self:Report("Close", "click")
  end
end

function ExitGameMenuCtrl:N0NewLikeLikeClick(obj, context)
  self:LikeClick(obj, context)
end

function ExitGameMenuCtrl:N0NewLikeNlikeClick(obj, context)
  self:NlikeClick(obj, context)
end

function ExitGameMenuCtrl:N0NewLikeRewardClick(obj, context)
  self:RewardClick(obj, context)
end

function ExitGameMenuCtrl:N0NewLikeShareClick(obj, context)
  self:ShareClick(obj, context)
end

function ExitGameMenuCtrl:N0NewLikeSupportClick(obj, context)
  self:SupportClick(obj, context)
end

function ExitGameMenuCtrl:TopClickPassMaskClick(obj, context)
  self.view:HideAllTips()
end

function ExitGameMenuCtrl:FocusClick(obj, context)
  local uin = getShortUin(self.model.authorUin)
  self:Report("Follow", "click")
  TakeOrCancleSubscribeCommonHandle(self.view:GetFocusState() + 1, uin)
end

function ExitGameMenuCtrl:SupportClick(obj, context)
  local CurArchiveMap = self.model.mapinfo
  local cid = CurArchiveMap and CurArchiveMap.owid and tostring(CurArchiveMap.owid) or 0
  if CurArchiveMap then
    if IsMapCollected(CurArchiveMap.owid) then
      self:Report("FavoriteCancel", "click")
      ReqRemoveCollectMap(CurArchiveMap)
    else
      self:Report("Favorite", "click")
      ReqAddCollectMap(CurArchiveMap)
    end
  end
end

function ExitGameMenuCtrl:ShareClick(obj, context)
  self:Report("Share", "click")
  local MiniWorksMapShare_CurrentWid = GetMiniWorksInfo("MiniWorksMapShare_CurrentWid")
  local MiniWorksMapShare_CurrentUserUin = GetMiniWorksInfo("MiniWorksMapShare_CurrentUserUin")
  local MiniWorksMapShare_CurrentMap = self.model.mapinfo
  
  local function share()
    Log("MiniWorksMapShare_CurrentUserUin\239\188\154" .. MiniWorksMapShare_CurrentUserUin)
    if AccountManager:getUin() == MiniWorksMapShare_CurrentUserUin then
      SetShareScene("map|1")
    else
      SetShareScene("map|2")
    end
    local worldDesc = AccountManager:findWorldDesc(MiniWorksMapShare_CurrentWid)
    local map = MiniWorksMapShare_CurrentMap
    local pic_name = map.download_thumb_md5 .. ".png_"
    if type(map.download_thumb_url) == "string" and #map.download_thumb_url >= 10 then
      pic_name = ns_advert.func.trimUrlFile(map.download_thumb_url) .. "_"
    end
    local imgPath = GetClientInfo():getDataDir() .. "data/http/thumbs/" .. pic_name
    local url = "http://www.miniworldgame.com/openMiniWorld.html?type=m&i=" .. tostring(map.owid)
    local title = ""
    local connoisseurCount = tonumber(map.push_up3)
    local content = ""
    if 0 < connoisseurCount then
      content = GetS(1501, map.name, map.download_count, map.push_up3)
    else
      content = GetS(1500, map.name, map.download_count)
    end
    connoisseurCount = nil
    SetShareData(imgPath, url, title, content)
    local tShareParams = {}
    tShareParams.shareType = t_share_data.ShareType.MAP
    tShareParams.fromowid = MiniWorksMapShare_CurrentWid
    t_share_data:SetMiniShareParameters(tShareParams)
    local para = {}
    para.BackIco = ""
    para.mapid = map.name
    para.author = map.author_name
    para.authorid = getShortUin(map.author_uin)
    para.map = map
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_miniwork",
      "miniui/miniworld/c_minilobby"
    })
    GetInst("MiniUIManager"):OpenUI("MapDescShare", "miniui/miniworld/share", "MapDescShareAutoGen", para)
    ShareToDynamic:SetActionParameter(25, map.owid)
  end
  
  local worldDesc = AccountManager:findWorldDesc(MiniWorksMapShare_CurrentWid)
  if worldDesc then
    local mapOwnerUin = AccountManager:findWorldDesc(MiniWorksMapShare_CurrentWid).owneruin
    local selfUin = AccountManager:getUin()
    if mapOwnerUin == selfUin then
      if ShareArchiveInfoFrameCanShare(true, GetS(344)) then
        share()
      end
    else
      share()
    end
  else
    share()
  end
end

function ExitGameMenuCtrl:NlikeClick(obj, context)
  local CurArchiveMap = self.model.mapinfo
  local cid = CurArchiveMap and CurArchiveMap.owid and tostring(CurArchiveMap.owid) or 0
  if CurArchiveMap then
    if not self.model:GetDislike() then
      self:Report("Unlike", "click")
      if not self.model:GetLike() then
        ReqAddDislikeMap(CurArchiveMap)
      else
        ReqAddDislikeMap(CurArchiveMap)
      end
    else
      self:Report("UnlikeCancel", "click")
      ReqCancelDislikeMap(CurArchiveMap)
    end
  end
end

function ExitGameMenuCtrl:LikeClick(obj, context)
  local CurArchiveMap = self.model.mapinfo
  local cid = CurArchiveMap and CurArchiveMap.owid and tostring(CurArchiveMap.owid) or 0
  if CurArchiveMap then
    if not self.model:GetLike() then
      self:Report("Like", "click")
      if not self.model:GetDislike() then
        ReqAddLikeMap(CurArchiveMap)
      else
        ReqAddLikeMap(CurArchiveMap)
      end
    else
      self:Report("LikeCancel", "click")
      ReqCancelLikeMap(CurArchiveMap)
    end
  end
end

function ExitGameMenuCtrl:RewardClick(obj, context)
  self:Report("Block", "click")
  local ArchiveWorldDesc = self.model.ArchiveWorldDesc
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  local MiniWorksMapShare_CurrentWid = GetMiniWorksInfo("MiniWorksMapShare_CurrentWid")
  local MiniWorksMapShare_CurrentUserUin = GetMiniWorksInfo("MiniWorksMapShare_CurrentUserUin")
  local state = MapRewardClass:GetRewardState(ArchiveWorldDesc.worldid)
  if state == 0 then
    MapRewardClass:SetMapsReward(MiniWorksMapShare_CurrentWid, MiniWorksMapShare_CurrentUserUin, ArchiveWorldDesc.realNickName, ArchiveWorldDesc.ownerIconFrame)
    threadpool:work(function()
      ArchiveGradeFrameRewardBtnClicked()
    end)
  elseif state == 1 then
    ShowGameTips(GetS(21784))
  end
end

function ExitGameMenuCtrl:SetbtnClick(obj, context)
  self:Report("Setting", "click")
  self:CloseClick()
  getglobal("GameSetFrame"):Show()
end

function ExitGameMenuCtrl:ExitbtnClick(obj, context)
  threadpool:work(function()
    self:Report("Exit", "click")
    GetInst("BattleEndFriendListGData"):CacheGamePlayMates()
    if type(close_room_vox_busy) == "function" then
      close_room_vox_busy()
    end
    local isInTeam = false
    if ClientCurGame and ClientCurGame:isInGame() then
      local teamupSer = GetInst("TeamupService")
      if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
        isInTeam = true
      end
    end
    local worldDesc = AccountManager:getCurWorldDesc()
    local ownMap = 0
    if worldDesc and worldDesc.realowneruin == AccountManager:getUin() then
      ownMap = 1
    end
    local cid = 0
    if worldDesc then
      if worldDesc.fromowid and 0 < worldDesc.fromowid then
        cid = tostring(worldDesc.fromowid)
      elseif worldDesc.owid and 0 < worldDesc.owid then
        cid = tostring(worldDesc.owid)
      elseif worldDesc.wid and 0 < worldDesc.wid then
        cid = tostring(worldDesc.wid)
      elseif worldDesc.map_type then
        cid = worldDesc.map_type
      end
    end
    if isEducationalVersion and not GetClientInfo():isPC() then
      if MCodeMgr then
        local tParam = {0, "go_home"}
        MCodeMgr:miniCodeCallBack(-1001, JSON:encode(tParam))
        self:CloseClick()
      end
      return
    end
    local firstMapId = getkv("firstMapId", "statisticsDataFile")
    if CurWorld and CurWorld:getOWID() == NewbieWorldId then
      GuideSkipConfirm()
      statisticsGameEventNew(963, GetClientInfo():getDeviceID(), 2, not (not IsFirstEnterNoviceGuide or enterGuideAgain) and 1 or 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
      StatisticsTools:send(true, true)
      IsSkipFromGuideOrFirstMap = true
    else
      if CurWorld and firstMapId and firstMapId == CurWorld:getOWID() then
        if not getkv("alreadyUp963", "statisticsDataFile") then
          statisticsGameEventNew(963, GetClientInfo():getDeviceID(), 1, not (not IsFirstEnterNoviceGuide or enterGuideAgain) and 1 or 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
          StatisticsTools:send(true, true)
          setkv("alreadyUp963", true, "statisticsDataFile")
        end
        IsSkipFromGuideOrFirstMap = true
      else
        IsSkipFromGuideOrFirstMap = false
      end
      g_IsFirstOpenDeveloperStore = true
      g_IsFirstOpenDeveloperstash = true
      if GetRecordPkgManager():isRecordPlaying() then
        GoToMainMenu()
        self:CloseClick()
        return
      end
      print("MainMenuBtn_OnClick", IsRoomOwner())
      if IsRoomOwner() then
        self:CloseClick()
        if isInTeam then
          MessageBox(31, GetS(26074))
          getglobal("MessageBoxFrame"):SetClientString("\228\184\187\230\156\186\229\133\179\233\151\173\230\136\191\233\151\180Right")
        else
          MessageBox(31, GetS(220))
          getglobal("MessageBoxFrame"):SetClientString("\228\184\187\230\156\186\229\133\179\233\151\173\230\136\191\233\151\180Right")
        end
        self:ExistGameReport("view")
      else
        if not isInTeam then
          self:ExistGameReport("click")
          GoToMainMenu()
        else
          MessageBox(31, GetS(26075), function(btn)
            if btn == "right" then
              GoToMainMenu()
            end
          end)
        end
        local guideStep = GetGuideStep()
        if guideStep and guideStep == 3 then
          EnterMainMenuInfo.DelNoviceMap = true
          SetEnterMainMenuBy("NewbieWorld")
          SetGuideStep(3)
        end
      end
    end
    self:CloseClick()
  end)
end

function ExitGameMenuCtrl:LeftBlueBtnClick(obj, context)
  GameVmInterface:StopGameVibrate()
  if type(close_room_vox_busy) == "function" then
    close_room_vox_busy()
  end
  local data = obj:getCustomData()
  if data == 1 or data == 2 then
    if 2 == self.model.maptype or 10 == self.model.maptype then
      self:Report(1 == data and "PrivateSeverSwitch" or "OpenServerSwitch", "click")
    else
      self:Report(1 == data and "PrivateRoomSwitch" or "OpenRoomSwitch", "click")
    end
    if RoomUIFrames_HostSwitchPublicType() then
      self:CloseClick()
    end
    return
  end
  if self.view:IsUpload(self.model.worldid) then
    self:Report("OpenRoom", "click")
  else
    self:Report("FriendRoom", "click")
  end
  self:CloseClick()
  InGameCreateRoomBtn_OnClick()
end

function ExitGameMenuCtrl:LeftYellowBtnClick(obj, context)
  if type(close_room_vox_busy) == "function" then
    close_room_vox_busy()
  end
  local data = obj:getCustomData()
  if data == 1 or data == 2 then
    if 2 == self.model.maptype or 10 == self.model.maptype then
      self:Report(1 == data and "PrivateSeverSwitch" or "OpenServerSwitch", "click")
    else
      self:Report(1 == data and "PrivateRoomSwitch" or "OpenRoomSwitch", "click")
    end
    if RoomUIFrames_HostSwitchPublicType() then
      self:CloseClick()
    end
    return
  elseif data == 3 then
    self:Report("OpenPrivateServer", "click")
    InsertStandReportGameJoinParamArg({
      sceneid = "20",
      cardid = "MINI_SETTINGEXIT_WINDOW_1",
      compid = "OpenPrivateServer"
    })
    self:CreatCloudRoom()
    return
  end
  if 3 == self.model.maptype then
    self:ChangeTempMap()
  elseif 2 == self.model.maptype or 10 == self.model.maptype then
  else
    self:ChangeGameMode()
  end
  self:CloseClick()
  GameVmInterface:StopGameVibrate()
end

function ExitGameMenuCtrl:FeedbtnClick(obj, context)
  self:Report("Suggest", "click")
  self.view:SetMenuVisible(false)
  GetInst("UIManager"):Open("Feedback")
  self:CloseClick()
end

function ExitGameMenuCtrl:ReportbtnClick(obj, context)
  self:Report("Report", "click")
  self.view:SetMenuVisible(false)
  local uin = 0
  local wid = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc == nil then
      return
    end
    uin = wdesc.realowneruin
    wid = wdesc.fromowid
    InformControl:AddInformInfo(101, uin, "", wid, GetS(10517) .. "#c1ec832" .. GetS(10556)):Enqueue()
  else
    local roomDesc = AccountManager:getCurHostRoom()
    if roomDesc and not roomDesc.isServer then
      local title1 = GetS(10517)
      local title2 = "#c1ec832" .. GetS(10569)
      local title = title1 .. title2
      InformControl:AddInformInfo(106, roomDesc.owneruin, nil, roomDesc.map_type, title):Enqueue()
      return
    end
    wid = DeveloperFromOwid
    local roomid
    uin, roomid = getRoomUinAndRoomID(CloudServerRoomAuthorityMgr.CurrentKey)
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() and (not uin or not roomid) then
      uin = uin or 0
      roomid = RentPermitCtrl:GetRentRoomID()
    end
    if uin then
      GetInst("UIManager"):Open("CloudServerReportingSys", {
        tid = 110,
        opUin = uin,
        nickname = "",
        wid = wid,
        roomId = roomid,
        title = GetS(10517) .. "#c1ec832" .. GetS(10569),
        showScreenShot = true
      })
    else
      uin = getFromOwid(wid)
      InformControl:AddInformInfo(101, uin, "", wid, GetS(10517) .. "#c1ec832" .. GetS(10569)):Enqueue()
    end
  end
  self:CloseClick()
end

function ExitGameMenuCtrl:ChangeTempMap()
  self:Report("CreateDevide", "click")
  local _owid = CurWorld:getOWID()
  local worlddesc = AccountManager:getMyWorldList():findWorldDesc(_owid)
  if worlddesc then
    GetInst("TempMapInterface"):statisticsUseTempBegin(1, worlddesc.gwid, worlddesc.pwid, worlddesc.fromowid)
  end
  
  local function callback(wid, wid2, ts, sign)
    EnterMainMenuInfo.CreateTempMapInGameOwid = _owid
    EnterMainMenuInfo.CreateTempMapInGameNewWid = wid2
    EnterMainMenuInfo.ts = ts
    EnterMainMenuInfo.sign = sign
    GoToMainMenu()
  end
  
  GetInst("TempMapInterface"):CheckCreateTempCondition(_owid, callback)
end

function ExitGameMenuCtrl:ChangeGameMode()
  local preGameMode = WorldMgr:getGameMode()
  local compid = ""
  if 5 == self.model.maptype then
    compid = "PlayMode"
  elseif 6 == self.model.maptype then
    compid = "AdventureMode"
  elseif 7 == self.model.maptype then
    compid = "CreationMode"
  elseif 11 == self.model.maptype then
    ClientCurGame:changePlayerTeam(AccountManager:getUin(), 0)
    compid = "EditMode"
  end
  self:Report(compid, "click")
  if CurWorld:isCreateRunMode() and CurMainPlayer:getSneaking() then
    CurMainPlayer:setSneaking(false)
    getglobal("PlayMainFrameSneak"):DisChecked()
    BPReportSneaking(false)
  end
  if CurWorld:isCreativeMode() and CurMainPlayer:isFlying() then
    CurMainPlayer:setFlying(false)
    getglobal("PlayMainFrameFly"):DisChecked()
  end
  CurMainPlayer:closeContainer()
  CurMainPlayer:changeGameMode(if_open_scene_fallback())
  if CurWorld:isGodMode() then
    LoadCreateBackpackDef()
  end
  if CurWorld:isGameMakerRunMode() then
    if CurMainPlayer:getCurToolID() == ITEM_COLORED_GUN or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG_SMALL then
      local curOpId = 0
      local val = 0
      curOpId, val = CurWorld:getRuleOptionID(33, curOpId, val)
      if val ~= 0 and CurMainPlayer:getTeam() ~= 0 then
        CurMainPlayer:setSelectedColor(GetTeamColor(CurMainPlayer:getTeam()))
        SetGunMagazine(0, 0)
      end
    end
    g_TriggerDebugBtnEventManager:converBtn_OnClick()
  end
  local hp = MainPlayerAttrib:getHP()
  if CurWorld:isGodMode() and 0 > MainPlayerAttrib:getHP() then
    print("kekeke ChangeGameMode revive")
    ClientCurGame:getMainPlayer():revive(0)
  else
    print("kekeke ChangeGameMode revive hp:" .. hp)
  end
  getglobal("SetMenuFrame"):Hide()
  if getglobal("BattleCountDownFrame"):IsShown() then
    getglobal("BattleCountDownFrame"):Hide()
  end
  UpdateAdvert25Btn()
  if GetInst("QQMusicTriggerManager") then
    GetInst("QQMusicTriggerManager"):StopQQMusic()
  end
  if CurWorld:isGameMakerRunMode() and GetInst("MiniClubPlayerManager") then
    GetInst("MiniClubPlayerManager"):QuitUI()
  end
  if WorldMgr:getGameMode() ~= preGameMode and not HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorldById", G_GetFromMapid()) then
    reportGameOpenNativeCall(G_GetFromMapid(), true)
  end
end

function ExitGameMenuCtrl:UpdateWorksArchiveInfoReward()
  if not self.view:IsRewardExit() then
    return
  end
  local ArchiveWorldDesc = self.model.ArchiveWorldDesc
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  local state = MapRewardClass:GetRewardState(ArchiveWorldDesc.worldid)
  if ArchiveWorldDesc.realowneruin ~= AccountManager:getUin() then
    self.view:SetRewardState(state)
  else
  end
  if MapRewardClass:GetMapTotlaScore() then
    local score_str = self.view:GetCountStr(MapRewardClass:GetMapTotlaScore())
    if score_str then
      self.view:SetRewardText(score_str, true)
    else
      self.view:SetRewardText(GetS(21780))
    end
    self.view:SetRewardVisible(true)
  else
    self.view:SetRewardText(GetS(21780))
  end
  if not MapRewardClass:IsOpen() then
    self.view:SetRewardVisible(false)
  end
end

function ExitGameMenuCtrl:TakeBtnClicked(index)
  self:StandReport("48", "MINI_MAP_DETAIL_1", "Subscribe", "click")
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  local uin = getShortUin(ArchiveWorldDesc.realowneruin)
  TakeOrCancleSubscribeCommonHandle(index, uin)
end

function ExitGameMenuCtrl:UpdateArchiveInfoCollectBtnState(isCollect, count)
  self.view:UpdateCollectBtnState(isCollect, count)
  if isCollect then
    threadpool:work(function()
      GetInst("UserTaskInterface"):UserTaskEventReport("MapCollect", 1)
    end)
  end
end

function ExitGameMenuCtrl:UpdateArchiveInfoLickBtnState(isLick, isDislike, like_count, dislike_count)
  if isLick and not isDislike then
    if self.model:GetLike() then
      self.view:UpdateLickBtnState(false, isDislike, like_count, dislike_count)
      self.model:SetLike(false)
    else
      self.view:UpdateLickBtnState(true, isDislike, like_count, dislike_count)
      self.model:SetLike(true)
    end
  elseif not isLick and isDislike then
    if self.model:GetDislike() then
      self.view:UpdateLickBtnState(isLick, false, like_count, dislike_count)
      self.model:SetDislike(false)
    else
      self.view:UpdateLickBtnState(isLick, true, like_count, dislike_count)
      self.model:SetDislike(true)
    end
  end
end

function ExitGameMenuCtrl:AddLikeMap(like_count, dislike_count)
  self.view:AddLikeMap(like_count, dislike_count)
  self.model:SetLike(true)
  if self.model:GetDislike() then
    self.view:CancelDislikeMap(like_count, dislike_count)
    self.model:SetDislike(false)
  end
end

function ExitGameMenuCtrl:CancelLikeMap(like_count, dislike_count)
  self.view:CancelLikeMap(like_count, dislike_count)
  self.model:SetLike(false)
end

function ExitGameMenuCtrl:AddDislikeMap(like_count, dislike_count)
  self.view:AddDislikeMap(like_count, dislike_count)
  self.model:SetDislike(true)
  if self.model:GetLike() then
    self.view:CancelLikeMap(like_count, dislike_count)
    self.model:SetLike(false)
  end
end

function ExitGameMenuCtrl:CancelDislikeMap(like_count, dislike_count)
  self.view:CancelDislikeMap(like_count, dislike_count)
  self.model:SetDislike(false)
end

function ExitGameMenuCtrl:UpdataShareCountMap(share_count)
  self.view:UpdataShareCountMap(share_count)
end

function ExitGameMenuCtrl:InitArchiveInfoLikeBtnIconState(isLick, isDislike)
  self.view:InitArchiveInfoLikeBtnIconState(isLick, isDislike)
  self.model:SetLike(isLick)
  self.model:SetDislike(isDislike)
end

function ExitGameMenuCtrl:UpdateLikeState(isLick, isDislike)
  self.model:SetLike(isLick)
  self.model:SetDislike(isDislike)
end

function ExitGameMenuCtrl:ShareSuccess()
  local CurArchiveMap = self.model.mapinfo
  if CurArchiveMap then
    ReqShareCountMap(CurArchiveMap)
  end
end

function ExitGameMenuCtrl:SetFocusState(state)
  self.view:SetFocusState(state)
end

function ExitGameMenuCtrl:CreatCloudRoom()
  self:Report("NewRoom", "click")
  local owid = self.model.owid
  GetInst("MessageBoxInterface"):dualBtnBox(GetS(28968), nil, nil, function(_, type)
    if 1 == type then
      GetInst("ExitGameMenuInterface"):SetMapInfo(self.model.owid)
      GetInst("ExitGameMenuInterface"):StartCreateCloud()
      self:CloseClick()
    end
    return true
  end, nil, true)
end

function ExitGameMenuCtrl:Report(button, Action)
  local reportParam = {}
  reportParam.cid = self.model.reportParam.cid
  local standby13 = self.model.reportParam.standby13 or 0
  local standby12 = self.model.reportParam.standby12 or 1
  local standby11 = self.model.reportParam.standby11 or 1
  reportParam.standby1 = standby11 .. standby12 .. standby13
  reportParam.standby2 = self.model.reportParam.standby2
  reportParam.standby3 = G_GetCurWorldRptDev(self.model.owid)
  standReportEvent(20, "MINI_SETTINGEXIT_WINDOW_1", button, Action, reportParam)
end

function ExitGameMenuCtrl:ExistGameReport(eventType)
  local cid = self.model.reportParam.cid
  local sceneid = "20"
  local cardid = "MINI_GAMEOPEN_GAME_1"
  local compid = "Exit"
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    standReportEvent(sceneid, cardid, compid, eventType, {
      cid = tostring(cid)
    })
  else
    sceneid = "20"
    cardid = "MINI_GAMEROOM_GAME_1"
    compid = "Exit"
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      standReportEvent("20", "MINI_GAMEROOM_GAME_1", "Exit", eventType, {
        cid = tostring(cid)
      })
    elseif not IsStandAloneMode() then
      standReportEvent("20", "MINI_GAMEROOM_GAME_1", "Exit", eventType, {
        cid = tostring(cid)
      })
    end
  end
  if eventType == "click" then
    standReportGameExitParam = standReportGameExitParam or {}
    standReportGameExitParam.sceneid = sceneid
    standReportGameExitParam.cardid = cardid
    standReportGameExitParam.compid = compid
  end
  if GetInst("DeathFrameManager").DeathFrameChangeDeathClick then
    GetInst("DeathFrameManager"):DeathFrameChangeDeathClick(4)
  end
end
