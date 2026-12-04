local IceFieldHomePageCtrl = Class("IceFieldHomePageCtrl", ClassList.UIBaseCtrl)

function IceFieldHomePageCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function IceFieldHomePageCtrl:Create(param)
  return ClassList.IceFieldHomePageCtrl.new(param)
end

function IceFieldHomePageCtrl:Init(param)
  self.super:Init(param)
  self.subscribeEventKey = nil
  self.Load3DRoate = {
    start_pos = {x = 0, y = 0},
    yawAngle = 0
  }
  self.curBuyItemNum = 0
end

function IceFieldHomePageCtrl:Start()
  self.super:Start()
  self.view:InitView()
  GetInst("UIEvtHook"):RegisterEventEqualHook("GIE_RSCONNECT_RESULT", "IceFieldHomePageCtrl")
  AccountManager:loginRoomServer(false, 0, "IceFieldHomePageCtrl")
  local evt = GetInst("NewArchiveLobbyDataManager").Def_DataChangeEvt
  local callBack = SandboxLua.eventDispatcher:SubscribeEvent(nil, evt, function()
    if GetInst("MiniUIManager"):IsShown("IceFieldHomePage") then
      local archives = GetInst("IceFieldHomePageData"):GetIceFieldArchives()
      self.model:SetArchives(archives)
      self:RefreshArchivesView(archives)
    end
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "ENTER_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ENTER_WORLD", function(context)
    GetInst("MiniUIManager"):CloseUI("IceFieldHomePageAutoGen")
  end)
  g_LuaEvent:addEvent(ET.PROFILE_DATA_COMPLETE, handler(self, self.OnProfileComplete))
  SandboxLua.eventDispatcher:CreateEvent(nil, "GAMEHALLMAIN_OPEN")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "GAMEHALLMAIN_OPEN", function(context)
    GetInst("MiniUIManager"):CloseUI("IceFieldAnchorPlayAutoGen")
    GetInst("MiniUIManager"):CloseUI("IceFieldGetPageAutoGen")
    GetInst("MiniUIManager"):CloseUI("IceFieldHomePageAutoGen", true)
  end)
  self:InitPlayGuideEnter()
  g_LuaEvent:addEvent(ET.RECRUIT_DATA_LIST, handler(self, self.OnGetRecruitRoomList))
end

function IceFieldHomePageCtrl:OnProfileComplete(playerInfo)
  self.view:UpdateRoomList(playerInfo)
end

function IceFieldHomePageCtrl:Refresh()
  self.super:Refresh()
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "-", "view")
  if ClientCurGame and ClientCurGame:isInGame() then
    GetInst("MiniUIManager"):CloseUI("IceFieldHomePageAutoGen")
  end
  threadpool:delay(1.5, function()
    if GetInst("MiniUIManager"):GetCtrl("GameHallMain") then
      GetInst("MiniUIManager"):GetCtrl("GameHallMain"):CloseHallMain()
    end
    if ClientCurGame and ClientCurGame:isInGame() then
      GetInst("MiniUIManager"):CloseUI("IceFieldHomePageAutoGen")
    end
  end)
  local archives = GetInst("IceFieldHomePageData"):GetIceFieldArchives()
  self.model:SetArchives(archives)
  self.view:ResetAsyncTk()
  GetInst("IceFieldHomePageService"):ReqUserInfo(self:handler(self, self.ReqUserInfoCallback))
  self:RefreshArchivesView(archives)
  if self.subscribeEventKey then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, GetInst("NewArchiveLobbyDataManager").Def_DataChangeEvt, self.subscribeEventKey)
  end
  self.view:RefreshTaskTagButtons(#self.model.taskTagCfg)
end

function IceFieldHomePageCtrl:GetRoomList()
  GetInst("RecruitDataService"):ReqGetRecruitHallList(3)
end

function IceFieldHomePageCtrl:RefreshRoomList(rooms)
  if not GetInst("MiniUIManager"):IsShown("IceFieldHomePage") and not self.view:IsRoomListShow() then
    return
  end
  local filterRooms = {}
  local isMax = true
  while #filterRooms < 10 do
    isMax = true
    local rs = rooms
    if 0 < #rs then
      local rindex = math.random(1, #rs)
      if rs[rindex] then
        if rs[rindex].subType == 2 then
          table.insert(filterRooms, rs[rindex])
        end
        table.remove(rs, rindex)
        if 10 <= #filterRooms then
          break
        end
        isMax = false
      end
    end
    if isMax then
      break
    end
  end
  table.sort(filterRooms, function(a, b)
    if a.xkzy_flag and b.xkzy_flag then
      return a.xkzy_flag > b.xkzy_flag
    elseif a.xkzy_flag then
      return true
    elseif b.xkzy_flag then
      return false
    end
  end)
  MiniLog("IceFieldHomePageCtrl:RefreshRoomList #filterRooms", #filterRooms)
  self.model:SetMulRoom(filterRooms)
  self.view.widgets.list_mapMaplist2:setNumItems(#filterRooms)
  self:RefreshMuiltGameView(filterRooms)
  self.isRequstingMapList = false
  self:StopReqMapListTimer()
end

function IceFieldHomePageCtrl:OnGetRecruitRoomList(data)
  MiniLog("IceFieldHomePageCtrl:RefreshRoomList", table.tostring(data))
  local listType = data and data.listType
  local list = data and data.list
  if list and type(list) == "table" then
    self:RefreshRoomList(list)
  end
end

function IceFieldHomePageCtrl:StopReqMapListTimer()
  if self.reqMapListTimer then
    GetInst("MiniUIScheduler"):unreg(self.reqMapListTimer)
    self.reqMapListTimer = nil
  end
end

function IceFieldHomePageCtrl:StartReqMapListTimer()
  self.reqMapListTimer = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
    self.isRequstingMapList = false
    self.reqMapListTimer = nil
    MiniLog("self.isRequstingMapList = false bbbb")
    self:StopReqMapListTimer()
  end, 30, 0, 0)
end

function IceFieldHomePageCtrl:ReqUserInfoCallback(msg)
  if not GetInst("MiniUIManager"):IsShown("IceFieldHomePageAutoGen") then
    return
  end
  self.view:RefreshView()
  self:RefreshAllRedPoint()
end

function IceFieldHomePageCtrl:Reset()
  self.super:Reset()
  GetInst("IceFieldHomePageRedPointCtrl"):CheckAllActivityRed()
  self.view:ResetAsyncTk()
  if self.subscribeEventKey then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, GetInst("NewArchiveLobbyDataManager").Def_DataChangeEvt, self.subscribeEventKey)
  end
  GetInst("ReportGameDataManager"):ClearExtTraceId()
end

function IceFieldHomePageCtrl:Remove()
  self.super:Reset()
  GetInst("IceFieldHomePageRedPointCtrl"):CheckAllActivityRed()
  GetInst("IceFieldHomePageInterface"):CheckActRedPointCanShow(66, true)
  g_LuaEvent:removeEvent(ET.RECRUIT_DATA_LIST)
  GetInst("ReportGameDataManager"):ClearExtTraceId()
  if GetInst("GameWorksFrameManager"):GetWorksFrameBackState() then
    GetInst("GameWorksFrameManager"):OpenWorksFrameView(true)
  end
end

function IceFieldHomePageCtrl:FGUIHandleEvent(eventName)
end

function IceFieldHomePageCtrl:Btn_howClick(obj, context)
  self.view.root:getController("c1"):setSelectedIndex(0)
  local bigTabRed1 = GetInst("IceFieldHomePageRedPointCtrl"):CheckBigTabRed(1)
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "GameModeTab", "click", {
    button_state = bigTabRed1 and 1 or 0
  })
end

function IceFieldHomePageCtrl:Btn_taskClick(obj, context)
  self.view.root:getController("c1"):setSelectedIndex(1)
  local bigTabRed2 = GetInst("IceFieldHomePageRedPointCtrl"):CheckBigTabRed(2)
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "TaskTab", "click", {
    button_state = bigTabRed2 and 1 or 0
  })
  local sel = self.view.widgets.list_taskTaskTab:getSelectedIndex() or 0
  local index = sel + 1
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_TASK", "-", "view", {standby1 = index})
  self:RefreshTaskList(index)
end

function IceFieldHomePageCtrl:Btn_awardClick(obj, context)
  self.view.root:getController("c1"):setSelectedIndex(2)
  self:AutoSelectAward(1)
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "RewardTab", "click", {button_state = 0})
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_REWARDS", "-", "view")
end

function IceFieldHomePageCtrl:List_mapBtn_archiveClick(obj, context)
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "Archived", "click")
  self:ShowArchiveListView()
end

function IceFieldHomePageCtrl:ShowArchiveListView()
  local archives = GetInst("IceFieldHomePageData"):GetIceFieldArchives()
  self:RefreshArchivesView(archives)
  local standby1 = 0 < #archives and 1 or 2
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "ArchivedPage", "view", {standby1 = standby1})
  if #archives == 0 then
    standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "QuicklyPlay", "view", {})
  end
end

function IceFieldHomePageCtrl:List_mapBtn_moreClick(obj, context)
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "MultiplePlayers", "click")
  self:GetRoomList()
end

function IceFieldHomePageCtrl:List_mapMaplist2ClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  GetInst("ReportGameDataManager"):NewGameJoinParam("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "MultiRoom", "activity#VoidNight")
  local TabList = self.view.widgets.list_mapMaplist2
  local index = TabList:getChildIndex(item) + 1
  self:TryJoinRoom(index, 2)
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "MultiRoom", "click")
end

function IceFieldHomePageCtrl:List_mapMaplist2ItemRenderer(comp, idx, obj)
  idx = idx + 1
  local mulRooms = self.model:GetMulRoom()
  local playerInfo = self.model:GetPlayerInfoByuin(mulRooms[idx].hostUin)
  self.view:List_mapMaplist2ItemRenderer(comp, idx, obj, mulRooms[idx], playerInfo)
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "MultiRoom", "view", {
    cid = mulRooms[idx].map_id
  })
end

function IceFieldHomePageCtrl:List_taskTagButtonsItemRenderer(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local cfg = self.model.taskTagCfg
  if cfg[idx] then
    local title = item:getChild("title")
    title:setText(cfg[idx].name)
    local red = item:getChild("red")
    local bigTabRed2 = GetInst("IceFieldHomePageRedPointCtrl"):CheckTaskRedByTab(idx)
    red:setVisible(bigTabRed2)
  end
end

function IceFieldHomePageCtrl:List_taskTasklistItemRenderer(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local msg = GetInst("IceFieldHomePageData"):GetUserDatas()
  local iconBg = item:getChild("bg2")
  iconBg:setCustomData(idx)
  local cfgtaskList = GetInst("IceFieldHomePageInterface"):GetTaskCfg()
  local tagType = self.model.curTaskListType
  if not cfgtaskList[tagType] then
    return
  end
  local cfgtask = cfgtaskList[tagType]
  local oneTask = cfgtask[idx]
  local task = GetInst("IceFieldHomePageData"):GetTaskDataFromUserData(oneTask.task_id)
  self.view:List_taskTasklistItemRenderer(comp, idx, obj, task, oneTask)
  local btn = item:getChild("btn")
  if btn.eventKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.eventKey)
    btn.eventKey = nil
  end
  btn.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    if btn:getController("c1"):getSelectedIndex() == 1 then
      self.view.root:getController("c1"):setSelectedIndex(0)
      self.view.root:getChildByPath("list_map"):getController("tab"):setSelectedIndex(0)
      self:ShowArchiveListView()
      if self.view.widgets.list_mapMaplist1:getNumItems() == 0 then
        self.view:MapModulePlayShake()
      end
      standReportEvent("9837", "VOID_NIGHT_ADVENTURE_TASK", "GoGame", "click", {
        standby1 = task.task_id
      })
    else
      if btn:getController("c1"):getSelectedIndex() == 0 then
        GetInst("IceFieldHomePageService"):ReqGetAward(task.task_id, function()
          if GetInst("MiniUIManager"):IsShown("IceFieldHomePageAutoGen") then
            local cfgs = GetInst("IceFieldHomePageInterface"):GetTaskCfgById(task.task_id)
            if cfgs then
              GetInst("IceFieldHomePageInterface"):OpenAwardGetUI({
                {
                  num = cfgs.items[1].num
                }
              })
            end
            local num = cfgs.items[1].num
            ShowGameTips(GetS(9320002) .. tostring(num) .. GetS(9320001))
            standReportEvent("9837", "VOID_NIGHT_ADVENTURE_TASK", "GetReward", "click", {
              standby1 = task.task_id
            })
            local tagType = self.model.curTaskListType
            self:RefreshTaskList(tagType)
            self.view:RefreshCoin()
            self:RefreshAllRedPoint()
          end
        end)
      else
      end
    end
  end)
  if not GetInst("MiniUIEventDispatcher"):hasGameEventListener(iconBg, UIEventType_Click) then
    GetInst("MiniUIEventDispatcher"):addEventListener(iconBg, UIEventType_Click, function(obj, context)
      local bgIndex = obj:getCustomData()
      MiniLog("IceFieldHomePageCtrl bgIndex", bgIndex)
      self.view:SetCoinDescShow(true, bgIndex, obj, "\232\153\154\231\169\186\229\184\129\239\188\140\228\187\133\229\143\175\231\148\168\228\186\142\230\180\187\229\138\168\229\134\133\229\133\145\230\141\162\229\165\150\229\138\177")
    end)
  end
end

function IceFieldHomePageCtrl:List_awardAwardListItemRenderer(comp, idx, obj)
  idx = idx + 1
  local itemNode = tolua.cast(obj, "miniui.GComponent")
  itemNode:setCustomData(idx)
  local loader_icon = itemNode:getChild("loader_icon")
  local msg = GetInst("IceFieldHomePageData"):GetUserDatas()
  self.view:List_awardAwardListItemRenderer(comp, idx, obj, msg.exchange_data[idx])
end

function IceFieldHomePageCtrl:OnClickBtnBuy()
  local index = self.view.widgets.list_awardAwardList:getSelectedIndex()
  local luaIdx = index + 1
  local awardCfg = GetInst("IceFieldHomePageInterface"):GetExchangeCfgById(luaIdx)
  MiniLog("OnClickBtnBuy btn_buy refresh awardCfg=", awardCfg)
  if awardCfg then
    MiniLog("OnClickBtnBuy btn_buy UIEventType_Click")
    local data = awardCfg.items[1]
    local datas = GetInst("IceFieldHomePageData"):GetUserDatas()
    local exchange_times = datas.exchange_data and datas.exchange_data[luaIdx] or 0
    local curBuyCount = self:GetCurBuyNum()
    local needPrice = curBuyCount * awardCfg.score
    if needPrice <= datas.exchange_num and 0 < exchange_times then
      GetInst("IceFieldHomePageService"):ReqScoreExchange(luaIdx, data.id, awardCfg.score, data.num, data.type, curBuyCount, function(rspItems)
        local awards = {}
        awards[1] = {
          num = rspItems.num,
          id = rspItems.id
        }
        GetInst("IceFieldHomePageInterface"):OpenAwardGetUI(awards)
        self.view:RefreshView()
        self:SelectAwardByIndex(luaIdx)
        self:RefreshAllRedPoint()
      end)
      standReportEvent("9837", "VOID_NIGHT_ADVENTURE_REWARDS", "ExchangeButton", "click", {
        standby1 = data.id,
        standby2 = curBuyCount
      })
    elseif needPrice > datas.exchange_num then
      ShowGameTipsWithoutFilter("\232\153\154\231\169\186\229\184\129\228\184\141\232\182\179\239\188\140\229\174\140\230\136\144\230\155\180\229\164\154\228\187\187\229\138\161\229\144\142\229\134\141\230\157\165\229\133\145\230\141\162\229\144\167\239\188\129")
    else
      ShowGameTipsWithoutFilter("\229\183\178\232\190\190\229\136\176\229\133\145\230\141\162\230\172\161\230\149\176\228\184\138\233\153\144")
    end
  end
end

function IceFieldHomePageCtrl:ShowNativeArchiveDetail(data)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/c_hpm_common",
    "miniui/miniworld/c_hpm_common_big0",
    "miniui/miniworld/c_miniwork"
  })
  if data.worldid and data.worldid > 0 then
    local param = {
      worldid = data.worldid,
      lastTime = data.lastTime,
      trace_id = "ARCHIVE#MINE",
      keep = true,
      openFrom = "icefield"
    }
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/GameHallCommon",
      "miniui/miniworld/c_hpm_common_big0"
    })
    GetInst("MiniUIManager"):OpenUI("NewNativeArchiveDetailCard", "miniui/miniworld/ArchiveLobbySimpleArchive_V2", "NativeArchiveDetailCardAutoGen", param)
  elseif data.fromowid and 0 < data.fromowid then
    if data.svrBakBindEx then
      local param = {
        lastTime = data.lastTime,
        svrBakBindInfo = data.svrBakBindEx,
        trace_id = "ARCHIVE#MINE"
      }
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/GameHallCommon",
        "miniui/miniworld/c_hpm_common_big0"
      })
      GetInst("MiniUIManager"):OpenUI("NewSvrBakArchiveDetailCard", "miniui/miniworld/ArchiveLobbySimpleArchive_V2", "SvrBakArchiveDetailCardAutoGen", param)
    else
      ReqMapInfo({
        data.fromowid
      }, function(maps)
        if maps and 0 < #maps then
          local map = maps[1]
          if map.open ~= 1 and map.author_uin ~= AccountManager:getUin() then
            ShowGameTips(GetS(9170))
          else
            local param = {
              lastTime = data.lastTime,
              mapInfo = map,
              trace_id = "ARCHIVE#MINE",
              keep = true,
              openFrom = "icefield"
            }
            GetInst("MiniUIManager"):AddPackage({
              "miniui/miniworld/common",
              "miniui/miniworld/GameHallCommon",
              "miniui/miniworld/c_hpm_common_big0"
            })
            GetInst("MiniUIManager"):OpenUI("NewNativeArchiveDetailCard", "miniui/miniworld/ArchiveLobbySimpleArchive_V2", "NativeArchiveDetailCardAutoGen", param)
          end
        else
          ShowGameTipsWithoutFilter(GetS(28990))
        end
      end)
    end
  end
end

function IceFieldHomePageCtrl:ShowCloudDetail(data)
  if data.mapOwid and data.mapOwid > 0 then
    ShowMiniWorksMapDetailByMapID(data.mapOwid, {
      trace_id = "ARCHIVE#MINE"
    })
  end
end

function IceFieldHomePageCtrl:List_mapMaplist1ItemRenderer(comp, idx, obj)
  local luaidx = idx + 1
  local oneArchives = self.model:GetOneArchiveData(luaidx)
  self.view:List_mapMaplist1ItemRenderer(comp, luaidx, obj, oneArchives)
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "ArchivedMap", "view", {
    cid = oneArchives.worldid
  })
end

function IceFieldHomePageCtrl:List_mapMaplist1ClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local TabList = self.view.widgets.list_mapMaplist1
  local index = TabList:getChildIndex(item) + 1
  local archives = self.model:GetArchives()
  local data = archives[index]
  if data then
    local dataMgrInst = GetInst("NewArchiveLobbyDataManager")
    if data.oriType == dataMgrInst.dataType.native_others or data.oriType == dataMgrInst.dataType.native_myself then
      self:ShowNativeArchiveDetail(data)
    end
    standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "ArchivedMapStart", "click", {
      cid = data.worldid
    })
    GetInst("ReportGameDataManager"):NewGameLoadParam("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "ArchivedMapStart", "activity#VoidNight")
    GetInst("ReportGameDataManager"):AddExtTraceId("activity#VoidNight#")
  end
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "ArchivedMap", "click", {
    cid = data.worldid
  })
end

function IceFieldHomePageCtrl:Btn_playClick(obj, context)
  GetInst("IceFieldHomePageInterface"):OpenAnchorPlayUI()
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "WithLiveStreamer", "click")
end

function IceFieldHomePageCtrl:List_mapBtn_beginClick(obj, context, from)
  local archiveListShowIndex = self.view:GetCurArchivesViewShowIndex()
  local standby1 = archiveListShowIndex + 1
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "CreateNew", "click", {standby1 = standby1})
  GetInst("ReportGameDataManager"):NewGameLoadParam("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "CreateNewStart", "activity#VoidNight")
  GetInst("ReportGameDataManager"):AddExtTraceId("activity#VoidNight#")
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/GameHallCommon",
    "miniui/miniworld/CreateWorld"
  })
  GetInst("MiniUIManager"):OpenUI("CreateWorldRuleFrame", "miniui/miniworld/CreateWorld", "CreateWorldAutoGen", {showPage = "adventure", singleMode = true})
end

function IceFieldHomePageCtrl:List_TaskItemBeginClick(obj, context, from)
  self.view.root:getController("c1"):setSelectedIndex(0)
  self.view:MapModulePlayShake()
end

function IceFieldHomePageCtrl:List_mapBtn_moreRoomClick(obj, context, from)
  global_jump_ui(4201, "{\"RptCompID\": \"SandBoxRoomTab\"}")
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "MoreMultiRoom", "click")
end

function IceFieldHomePageCtrl:QuickJoinMap(idx, from)
  local mulRooms = self.model:GetMulRoom()
  local data = mulRooms[idx]
  if data.cur_player >= data.max_player then
    ShowGameTips("\230\136\191\233\151\180\228\186\186\230\149\176\229\183\178\230\187\161\239\188\140\232\175\183\233\128\137\230\139\169\229\133\182\228\187\150\230\136\191\233\151\180")
    self:GetRoomList()
    return
  end
  if data then
    local teamupSer = GetInst("TeamupService")
    if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
      ShowGameTips(GetS(26045))
      return
    end
    threadpool:work(function()
      if data.isCaptain then
        local ret, tips = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(data.owid, {forceQuickUpCSRoom = true})
        if not ret then
          ShowGameTips(tips or GetS(35888))
        else
          GetInst("IceFieldHomePageData"):SetEnterMapFrom(from)
        end
      else
        GetInst("IceFieldHomePageData"):SetEnterMapFrom(from)
        GetInst("GameHallToolInterface"):CommonRoomJoinClickCall(data.roomID, {
          slot = tostring(idx + 1)
        })
      end
    end)
  end
end

function IceFieldHomePageCtrl:TryJoinRoom(idx)
  local mulRooms = self.model:GetMulRoom()
  local recruitData = mulRooms[idx]
  local teamId = 1
  local bolTeam = true
  if recruitData.type == 1 then
    teamId = tonumber(recruitData.dataTeamId)
  else
    teamId = tonumber(recruitData.room_id)
    bolTeam = false
  end
  local type = 3
  if recruitData.type == 1 then
    threadpool:work(function()
      local param = {team_id = teamId}
      GetInst("TeamupPreSetService"):ReqJoinTeamSync(param, type)
    end)
  elseif ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(111358), 3)
  else
    threadpool:work(function()
      local function callBack(ret)
        if ret and ret == -1 then
          self.ctrl:RefreshNewList(teamId)
          
          GetInst("RecruitDataService"):ReportInvalidRecruit(recruitData.recruit_id, recruitData.type)
        end
      end
      
      if FriendTraceMgr.CommReqTrace then
        recruitData.roomID = recruitData.room_id
        recruitData.canFriendTrace = true
        recruitData.roomEnter = 1
        recruitData.canConfirmTrace = false
        FriendTraceMgr:CommReqTrace(recruitData.uin, recruitData, nil, callBack)
      end
    end)
  end
end

function IceFieldHomePageCtrl:Btn_guideClick(obj, context)
  self.view.root:getController("c1"):setSelectedIndex(0)
end

function IceFieldHomePageCtrl:Btn_closeClick(obj, context)
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "CloseButton", "click")
  GetInst("MiniUIManager"):CloseUI("IceFieldHomePageAutoGen", true)
end

function IceFieldHomePageCtrl:List_awardAwardListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = item:getCustomData()
  MiniLog("IceFieldHomePageCtrl:List_awardAwardListClickItem index", index)
  self:SelectAwardByIndex(index)
end

function IceFieldHomePageCtrl:SelectAwardByIndex(index)
  self.curSelectAwardIndex = index
  local awardCfg = GetInst("IceFieldHomePageInterface"):GetExchangeCfgById(index)
  if awardCfg then
    local itemData = awardCfg.items[1]
    MiniLog("List_awardAwardListClickItem", table.tostring(itemData))
    local itemDef = ItemDefCsv:get(itemData.id)
    if itemDef then
      local datas = GetInst("IceFieldHomePageData"):GetUserDatas()
      local exchange_num = datas.exchange_data and datas.exchange_data[index] or 0
      local buyLimit = awardCfg.limit
      local limitStr = GetS(21816) .. ": " .. tostring(buyLimit - exchange_num) .. "/" .. tostring(buyLimit)
      self.view:UpdateAwardItemInfo(itemDef, awardCfg, itemData, limitStr, status)
      self.curAwardScore = awardCfg.score
      self:UpdateAwardTotalPrice(self.curAwardScore, self.curBuyItemNum or 1)
      local canBuyMax = exchange_num
      if status == 1 then
        canBuyMax = 0
      end
      self:InitMaxBuyCount(canBuyMax)
    end
  end
end

function IceFieldHomePageCtrl:GetAwardStatus(index, buyNum)
  local awardCfg = GetInst("IceFieldHomePageInterface"):GetExchangeCfgById(index)
  local status = 0
  if awardCfg then
    local itemData = awardCfg.items[1]
    local selectItemId = itemData.id
    local itemDef = ItemDefCsv:get(selectItemId)
    if itemDef then
      local datas = GetInst("IceFieldHomePageData"):GetUserDatas()
      local ownPrice = datas.exchange_num
      local exchange_num = datas.exchange_data and datas.exchange_data[index] or 0
      local buyLimit = awardCfg.limit
      if itemDef.ShowType == 3 and (IsItemOwned(selectItemId) or exchange_num < buyLimit) and buyLimit == 1 then
        status = 1
      elseif exchange_num <= 0 then
        status = 2
      else
        local score = awardCfg.score or 0
        self.view:UpdateAwardTotalPrice(score * buyNum)
        if ownPrice < score * buyNum then
          status = 3
        else
          status = 0
        end
      end
    end
  end
  return status
end

function IceFieldHomePageCtrl:AutoSelectAward(index)
  index = index or 1
  self.view.widgets.list_awardAwardList:setSelectedIndex(0)
  self:SelectAwardByIndex(index)
end

function IceFieldHomePageCtrl:List_taskTabButtonsClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local TabList = self.view.widgets.list_taskTaskTab
  local index = TabList:getChildIndex(item) + 1
  MiniLog("IceFieldHomePageCtrl:List_awardAwardListClickItem index", index)
  local moduleName = ""
  if index == 1 then
    moduleName = "VoidNight"
  elseif index == 2 then
    moduleName = "CombatCeiling"
  elseif index == 3 then
    moduleName = "AllSpeciesMutate"
  end
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_TASK", moduleName, "click", {})
  self:RefreshTaskList(index)
end

function IceFieldHomePageCtrl:RefreshTaskList(tagType)
  self.model:SetCurTaskListType(tagType)
  local cfgtaskList = GetInst("IceFieldHomePageInterface"):GetTaskCfg()
  if not cfgtaskList[tagType] then
    return
  end
  local cfgtask = cfgtaskList[tagType]
  self.view:SetTaskListNum(#cfgtask)
end

function IceFieldHomePageCtrl:OnPlayGuideClick(idx)
  MiniLog("IceFieldHomePageCtrl:OnPlayGuideClick ibtn_playGuide click", idx)
  local cfgList = GetInst("IceFieldHomePageInterface"):GetPlayGuideCfg()
  local oneCfg = cfgList[idx]
  if oneCfg then
    GetInst("IceFieldHomePageInterface"):OpenPlayGuideUI({guideCfg = oneCfg})
    GetInst("IceFieldHomePageRedPointCtrl"):SaveGuideNodeMd5(idx)
    self:RefreshAllRedPoint()
    local redShow = GetInst("IceFieldHomePageRedPointCtrl"):CheckGuideNodeRed(1)
    standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "PlayingMethods", "click", {
      button_state = redShow and 1 or 0,
      standby1 = oneCfg.desc
    })
  else
    MiniLog("IceFieldHomePageCtrl:OnPlayGuideClick no PlayGuideCfg idx", idx)
  end
end

function IceFieldHomePageCtrl:OnClickTaskCoinDescMask(obj, context)
  self.view:SetCoinDescShow(false)
end

function IceFieldHomePageCtrl:Loader3DTouchBegin(obj, context)
  local modelView = self.view.widgets.Model3D:getOrInitModelView()
  if not modelView then
    return
  end
  self.Load3DRoate.yawAngle = modelView:getCameraYaw()
  self.Load3DRoate.start_pos = context:getInput():getPosition()
  context:captureTouch()
end

function IceFieldHomePageCtrl:Loader3DTouchMove(obj, context)
  local cur_pos = context:getInput():getPosition()
  local modelView = self.view.widgets.Model3D:getOrInitModelView()
  if not modelView then
    return
  end
  local deltaX = cur_pos.x - self.Load3DRoate.start_pos.x
  local angleX = self.Load3DRoate.yawAngle + deltaX
  modelView:setRotateAngle(-angleX)
end

function IceFieldHomePageCtrl:ChangeBuyNum(adjust)
  self.curBuyItemNum = self.curBuyItemNum + adjust
  self:UpdateMaxBuyText()
end

function IceFieldHomePageCtrl:SetBuyNum(adjust)
  self.curBuyItemNum = adjust or 0
  self:UpdateMaxBuyText()
end

function IceFieldHomePageCtrl:SetBuyNumMax()
  self.curBuyItemNum = self.maxBuyItemNum
  self:UpdateMaxBuyText()
end

function IceFieldHomePageCtrl:GetCurBuyNum()
  return self.curBuyItemNum
end

function IceFieldHomePageCtrl:InitMaxBuyCount(maxBuy)
  self.curBuyItemNum = 1
  if maxBuy <= 0 then
    self.curBuyItemNum = 0
  end
  self.maxBuyItemNum = maxBuy
  self:UpdateMaxBuyText()
end

function IceFieldHomePageCtrl:UpdateMaxBuyText()
  local minNum = 1
  if self.maxBuyItemNum <= 0 then
    minNum = 0
  end
  self.curBuyItemNum = clamp(self.curBuyItemNum, minNum, self.maxBuyItemNum)
  self.view:UpdateMaxBuyText(self.curBuyItemNum, self.maxBuyItemNum)
  self:UpdateAwardTotalPrice(self.curAwardScore, self.curBuyItemNum)
end

function IceFieldHomePageCtrl:UpdateAwardTotalPrice(score, buyNum)
  score = score or 0
  buyNum = buyNum or 0
  self.view:UpdateAwardTotalPrice(score * buyNum)
  local status = self:GetAwardStatus(self.curSelectAwardIndex, buyNum)
  self.view:UpdateAwardBuyButtonStatus(status)
end

function IceFieldHomePageCtrl:InitPlayGuideEnter()
  local cfgList = GetInst("IceFieldHomePageInterface"):GetPlayGuideCfg()
  for i = 1, 3 do
    local oneCfg = cfgList[i]
    if oneCfg then
      local guideRed = GetInst("IceFieldHomePageRedPointCtrl"):CheckGuideNodeRed(i)
      self.view:SetPlayGuideNodeName(i, oneCfg.name, guideRed)
    end
  end
end

function IceFieldHomePageCtrl:OnClickFastTaste(obj, context)
  local tipsString = "\229\143\175\229\191\171\233\128\159\228\189\147\233\170\140\230\150\176\231\142\169\230\179\149\229\134\133\229\174\185\239\188\140\228\189\134\230\137\128\230\156\137\230\184\184\230\136\143\232\161\140\228\184\186\228\184\141\228\188\154\232\174\161\229\133\165\228\187\187\229\138\161\231\187\159\232\174\161\227\128\130"
  local tMapid = GetInst("IceFieldHomePageInterface"):GetFastTasteMapId()
  GetInst("MiniUIManager"):OpenUI("IceFieldDoubleConfirm", "miniui/miniworld/act_66_IceField", "IceFieldDoubleConfirmAutoGen", {
    tipsString = tipsString,
    cancelFn = function()
      standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "CancelButton", "click", {})
    end,
    enterFn = function()
      standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "ConfirmButton", "click", {cid = tMapid})
      self:EnterFastTasteMapNew()
    end
  })
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "QuicklyPlay", "click", {cid = tMapid})
end

function IceFieldHomePageCtrl:EnterFastTasteMap()
  local worldType = 0
  local worldName = AccountManager:getNickName() .. GetS(59)
  local terraitType = 1
  local seedName = GetInst("IceFieldHomePageInterface"):GetTerrainCodeRandomCfgs()
  local needCopyMod = false
  
  local function createWorld()
    if AccountManager:requestCreateWorld(worldType, worldName, terraitType, seedName, AccountManager:getRoleModel(), 0, 0, 0, 0, needCopyMod) then
      ShowLoadingFrame()
      if not AccountManager:getNoviceGuideState("createworld") then
        AccountManager:setNoviceGuideState("createworld", true)
      end
      StatisticsWorldCreationEvent(worldType)
      if CreateMapGuideStep == 4 then
        CreateMapGuideStep = 0
      end
      if not obj and from then
        GetInst("IceFieldHomePageData"):SetEnterMapFrom(from)
      else
        GetInst("IceFieldHomePageData"):SetEnterMapFrom(1)
      end
    end
  end
end

function IceFieldHomePageCtrl:EnterFastTasteMapNew()
  local tMapid = GetInst("IceFieldHomePageInterface"):GetFastTasteMapId()
  NewReqMapInfo({tMapid}, nil, function()
    local packRptInfo = {
      sceneid = "9837",
      cardid = "VOID_NIGHT_ADVENTURE_HOMEPAGE",
      compid = "ConfirmButton",
      ctype = G_CType_Def.Recreation
    }
    local owid = tonumber(tMapid)
    local mapInfo = GetMapInfoFromCache(owid, G_CType_Def.Recreation)
    if mapInfo then
      GetInst("RecreationEnterMapService"):EnterSinglePlayerMap(owid, G_CType_Def.Recreation, {
        AppendReportInfo = packRptInfo,
        CurArchiveMapOptions = {},
        tryEnterExist = true
      })
    else
      MiniLog("IceFieldHomePageCtrl:EnterFastTasteMapNew no mapInfo", owid)
    end
  end)
end

function IceFieldHomePageCtrl:RefreshAllRedPoint()
  self.view:RefreshMainRedPoint()
  self:InitPlayGuideEnter()
  self.view:RefreshTaskTagButtons(#self.model.taskTagCfg, true)
end

function IceFieldHomePageCtrl:TryGetRoomListAndRefresh()
  self:GetRoomList()
end

function IceFieldHomePageCtrl:RefreshArchivesView(archives)
  self.view:RefreshArchivesView(archives)
  self.view:SetMapEnterBtnStatus(1)
  self.view:ShowNoRoomTips(false)
  if #archives == 0 then
    local isShow = true
    local tMapid = GetInst("IceFieldHomePageInterface"):GetFastTasteMapId()
    if tMapid == nil or tMapid == "" then
      isShow = false
    end
    self.view:SetFastTasteBtnShow(isShow)
  end
end

function IceFieldHomePageCtrl:RefreshMuiltGameView(archives)
  local standby1 = 0 < #archives and 1 or 2
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "MultiplePlayersPage", "view", {standby1 = standby1})
  if 0 < #archives then
    self.view:SetMapEnterBtnStatus(0)
    self.view:ShowNoRoomTips(false)
  else
    self.view:SetMapEnterBtnStatus(1)
    self.view:ShowNoRoomTips(true)
  end
end

function IceFieldHomePageCtrl:OnClickCoinArea(obj, context)
  local curIdx = self.view.root:getController("c1"):getSelectedIndex() or 0
  if curIdx ~= 2 then
    self.view.root:getController("c1"):setSelectedIndex(2)
    self:AutoSelectAward(1)
  end
  standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "GameCoin", "click")
end
