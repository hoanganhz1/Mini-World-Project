local DeepLinkQueueDispatcher = {}
local m_kuaishouIntentState = {state = 0, t_scheme}

function SetKuaishouIntentState(state, scheme)
  m_kuaishouIntentState.state = state
  m_kuaishouIntentState.t_scheme = scheme
end

function GetKuaishouIntentState()
  return m_kuaishouIntentState.state, m_kuaishouIntentState.t_scheme
end

local function ExternalRecommendSetReportPublicParam(t_scheme)
  if t_scheme and t_scheme.partner_type and t_scheme.co_type then
    local partner_type = t_scheme.partner_type or ""
    local co_type = t_scheme.co_type or ""
    local zb_acc = t_scheme.zb_acc or 0
    local check_code = t_scheme.check_code or "-"
    local strData = partner_type .. "#" .. co_type .. "#" .. zb_acc .. "#" .. check_code
    if ReportMgr and ReportMgr.setReferrer then
      print("SetReport    externalrecommend:", strData)
      ReportMgr:setReferrer(strData)
    end
  elseif ReportMgr and ReportMgr.setReferrer then
    print("ReSetReport    externalrecommend:2")
    ReportMgr:setReferrer("")
  end
end

function PEC_GetSingleMapInfo(owidStr, call_back)
  if owidStr == nil then
    return
  end
  local uin = AccountManager:getUin()
  local url = mapservice.getserver() .. "/miniw/map/?act=search_maps_list&fn_list=" .. owidStr .. "&get_memo2=1" .. "&op_uin=" .. uin
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, call_back, nil, nil, true)
end

function externalrecommend_func(t_scheme)
  local param = {
    data = {t_scheme = t_scheme, map_info_list = false},
    origin = "kuaishou",
    isNormal = false
  }
  if t_scheme and tostring(t_scheme.co_type) == "broadcast" then
    if t_scheme and t_scheme.zb_acc and t_scheme.zb_wid then
      print("\229\164\150\233\131\168\232\176\131\232\181\183 externalrecommend(): zb_acc = ", t_scheme.zb_acc, " ,zb_wid = ", t_scheme.zb_wid)
      PEC_GetSingleMapInfo(t_scheme.zb_wid, function(ret)
        if ret and ret.map_info_list then
          param.isNormal = true
          param.data.map_info_list = ret.map_info_list
          GetInst("UIManager"):Open("ExternalRecommend", param)
        else
          GetInst("UIManager"):Open("ExternalRecommend", param)
        end
      end)
    else
      print("externalrecommend():    2")
      GetInst("UIManager"):Open("ExternalRecommend", param)
    end
  elseif t_scheme and tostring(t_scheme.co_type) == "activities" then
    print("\232\191\153\230\152\175\229\164\150\233\131\168\232\176\131\232\181\183\228\189\134\230\152\175\228\184\141\230\137\147\229\188\128\230\142\168\232\141\144\233\161\181\233\157\162\231\154\132\230\131\133\229\134\181 ", t_scheme.partner_type)
  end
end

function ExternalRecommendEnterGameReport(scheme, callback)
  print("ExternalRecommendEnterGameReport")
  if scheme and scheme.partner_type and scheme.token then
    local url = mapservice.getserver() .. "/miniw/map/?act=reportZbStartGame"
    local partner_type = scheme.partner_type
    local zb_wid = scheme.zb_wid or 0
    local zb_acc = scheme.zb_acc or 0
    local zb_time = scheme.zb_time or 0
    local videoid = scheme.videoid or 0
    local liveid = scheme.liveid or 0
    local co_type = scheme.co_type or "broadcast"
    local check_code = scheme.check_code or 0
    url = url .. "&zb_wid=" .. zb_wid
    url = url .. "&partner_type=" .. partner_type
    url = url .. "&zb_acc=" .. zb_acc
    url = url .. "&zb_time=" .. zb_time
    url = url .. "&videoid=" .. videoid
    url = url .. "&liveid=" .. liveid
    url = url .. "&co_type=" .. co_type
    url = url .. "&check_code=" .. check_code
    url = UrlAddAuth(url)
    local token = scheme.token
    url = url .. "&token=" .. token
    print("srcMd5String = ", srcMd5String)
    print("token = ", token)
    print("url = ", url)
    
    local function respond(ret)
      print("ExternalRecommendEnterGameReport:callback:")
      print(ret)
      if ret and ret.ret == 0 and callback then
        callback(true)
      end
    end
    
    ns_http.func.rpc(url, respond, nil, nil, true)
  end
end

function DeepLinkQueueDispatcher:externalrecommend(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 externalrecommend()    1")
  ExternalRecommendEnterGameReport(t_scheme, function(bValid)
    if bValid then
      ExternalRecommendSetReportPublicParam(t_scheme)
      externalrecommend_func(t_scheme)
    end
  end)
end

function DeepLinkQueueDispatcher:open_workshop(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 open_workshop()  t_scheme.posId=, t_scheme.id=", t_scheme.posid, t_scheme.id)
  if AccountManager:isLogin() then
    local posId = t_scheme.posid
    local id = t_scheme.id
    if posId and posId ~= "" then
      if posId == "5" then
        ShowMiniWorksMapDetailByMapID(id, {trace_id = "H5"})
      else
        GoToPageByPosId(posId, id)
      end
    end
  end
end

function DeepLinkQueueDispatcher:open_maproom_desc(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 open_maproom_desc()  t_scheme.zb_wid=", t_scheme.zb_wid)
  if AccountManager:isLogin() then
    GetInst("UIManager"):Open("OpenMapRoomDetail", {
      owid = t_scheme.zb_wid
    })
  end
end

function DeepLinkQueueDispatcher:mobpush_open_maproom_desc(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_open_maproom_desc  t_scheme.zb_wid=", t_scheme.zb_wid)
  if AccountManager:isLogin() and t_scheme.type == "mobpush_open_maproom_desc" then
    ShowMiniWorksMapDetailByMapID(t_scheme.zb_wid or 0, {standby1 = 3})
    standReportEvent("9923", "BACKFLOW", "Map_Detail", "view", {
      standby1 = 0,
      standby2 = t_scheme.zb_wid
    })
  end
end

function DeepLinkQueueDispatcher:mobpush_birthday_homepage(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_birthday_homepage  t_scheme=", t_scheme)
  if AccountManager:isLogin() and t_scheme.type == "mobpush_birthday_homepage" then
    threadpool:delay(1, function()
      BirthdayPartyMgr:StartShowBirthdayLetter("mobpush")
    end)
    standReportEvent("9923", "BACKFLOW", "Birthday_Party", "view", {standby1 = 0, standby2 = 0})
  end
end

function DeepLinkQueueDispatcher:mobpush_birthday_happy(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_birthday_happy  t_scheme=", t_scheme)
  if AccountManager:isLogin() and t_scheme.type == "mobpush_birthday_happy" then
    threadpool:delay(1, function()
      local bShowGiftBox = BirthdayPartyMgr:CheckBirthdayActivityPeroid(BirthdayPartyMgr.data.svrTimeStamp)
      if bShowGiftBox then
        BirthdayPartyMgr:StartShowBirthdayGiftBox("mobpush")
      end
    end)
    standReportEvent("9923", "BACKFLOW", "Birthday_Party", "view", {standby1 = 0, standby2 = 1})
  end
end

function DeepLinkQueueDispatcher:mobpush_birthday_party(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_birthday_party  t_scheme=", t_scheme)
  if AccountManager:isLogin() and t_scheme.type == "mobpush_birthday_party" then
    threadpool:delay(1, function()
      BirthdayPartyMgr:ShowRightView("mobpush")
    end)
  end
end

function DeepLinkQueueDispatcher:share_birthday_party(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 share_birthday_party  t_scheme=", t_scheme)
  if AccountManager:isLogin() and t_scheme.type == "share_birthday_party" then
    threadpool:delay(1, function()
      BirthdayPartyMgr:ShowRightView("share")
    end)
  end
end

function DeepLinkQueueDispatcher:mobpush_fruit_interface(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_fruit_interface  t_scheme=", t_scheme)
  local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
  if chestTreeInfo == nil then
    return
  end
  local chestInfosNum = HomeChestMgr:getChestInfosNum()
  local canHarvest = 0
  for index = 1, chestInfosNum do
    local chestInfo = HomeChestMgr:getChestInfo(index - 1)
    if chestInfo.state == 2 then
      canHarvest = 1
      break
    end
  end
  if AccountManager:isLogin() and not ClientCurGame:isInGame() and t_scheme.type == "mobpush_fruit_interface" and JumpToHomeChest() then
    standReportEvent("9923", "BACKFLOW", "Fruit", "view", {standby1 = 1, standby2 = canHarvest})
  end
  standReportEvent("9923", "BACKFLOW", "Fruit", "view", {standby1 = 0, standby2 = canHarvest})
end

function DeepLinkQueueDispatcher:mobpush_friend_interface(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_friend_interface  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Friend", "view", {standby1 = 0, standby2 = 0})
  if AccountManager:isLogin() and t_scheme.type == "mobpush_friend_interface" then
    threadpool:delay(3, function()
      InteractiveBtn_OnClick("mobpush_friend_interface")
    end)
  end
end

function DeepLinkQueueDispatcher:mobpush_friend_chat(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_friend_chat  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Friend", "view", {standby1 = 0, standby2 = 1})
  if AccountManager:isLogin() and t_scheme.type == "mobpush_friend_chat" and t_scheme.uin then
    threadpool:delay(3, function()
      InteractiveBtn_OnClick()
      local fridsData = friendservice.myfriends
      for k, v in pairs(fridsData) do
        if v.uin == tonumber(t_scheme.uin) then
          FriendChat_OpenFrame()
          FriendChat_EnterChat(v)
          standReportEvent("9923", "BACKFLOW", "Friend", "view", {standby1 = 1, standby2 = 1})
          break
        end
      end
    end)
  end
end

function DeepLinkQueueDispatcher:mobpush_friend_group(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_friend_group  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Friend", "view", {standby1 = 0, standby2 = 2})
  if AccountManager:isLogin() and t_scheme.type == "mobpush_friend_group" then
    threadpool:wait(3)
    InteractiveBtn_OnClick()
    FriendSwitchTabs(2)
    standReportEvent("9923", "BACKFLOW", "Friend", "view", {standby1 = 1, standby2 = 2})
  end
end

function DeepLinkQueueDispatcher:mobpush_friend_recentfriend(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_friend_recentfriend  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Friend", "view", {standby1 = 0, standby2 = 3})
  if AccountManager:isLogin() and t_scheme.type == "mobpush_friend_recentfriend" then
    threadpool:wait(3)
    InteractiveBtn_OnClick()
    FriendSwitchTabs(3)
    standReportEvent("9923", "BACKFLOW", "Friend", "view", {standby1 = 1, standby2 = 3})
  end
end

function DeepLinkQueueDispatcher:mobpush_friend_myfollow(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_friend_myfollow  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Friend", "view", {standby1 = 0, standby2 = 4})
  if AccountManager:isLogin() and t_scheme.type == "mobpush_friend_myfollow" then
    threadpool:wait(3)
    InteractiveBtn_OnClick()
    FriendSwitchTabs(5)
    standReportEvent("9923", "BACKFLOW", "Friend", "view", {standby1 = 1, standby2 = 4})
  end
end

function DeepLinkQueueDispatcher:mobpush_friend_blacklist(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_friend_blacklist  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Friend", "view", {standby1 = 0, standby2 = 5})
  if AccountManager:isLogin() and t_scheme.type == "mobpush_friend_blacklist" then
    threadpool:wait(3)
    InteractiveBtn_OnClick()
    FriendSwitchTabs(6)
    standReportEvent("9923", "BACKFLOW", "Friend", "view", {standby1 = 1, standby2 = 5})
  end
end

function DeepLinkQueueDispatcher:mobpush_friend_checkapplication(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_friend_checkapplication  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Friend", "view", {standby1 = 0, standby2 = 6})
  if AccountManager:isLogin() and t_scheme.type == "mobpush_friend_checkapplication" then
    threadpool:delay(3, function()
      InteractiveBtn_OnClick()
      threadpool:delay(1, function()
        getglobal("ApplyAddFrame"):Show()
        FriendMgr:UpdateAddingFriendListView()
        standReportEvent("9923", "BACKFLOW", "Friend", "view", {standby1 = 1, standby2 = 6})
      end)
    end)
  end
end

function DeepLinkQueueDispatcher:mobpush_shop_homepage_interface(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_shop_homepage_interface  t_scheme=", t_scheme)
  if AccountManager:isLogin() and t_scheme.type == "mobpush_shop_homepage_interface" then
    threadpool:delay(1, function()
      local shoptabDta = GetInst("ShopDataManager"):getTabData()
      ShopJumpTabView(shoptabDta.commend, 11)
    end)
  end
  standReportEvent("9923", "BACKFLOW", "Shop", "view", {standby1 = 0, standby2 = 0})
end

function DeepLinkQueueDispatcher:mobpush_shop_preference_interface(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_shop_preference_interface  t_scheme=", t_scheme)
  if AccountManager:isLogin() and t_scheme.type == "mobpush_shop_preference_interface" then
    threadpool:delay(1, function()
      local shoptabDta = GetInst("ShopDataManager"):getTabData()
      ShopJumpTabView(shoptabDta.gift, 11)
    end)
  end
  standReportEvent("9923", "BACKFLOW", "Shop", "view", {standby1 = 0, standby2 = 1})
end

function DeepLinkQueueDispatcher:mobpush_commodity_detailpage(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_commodity_detailpage  t_scheme=", t_scheme)
  if AccountManager:isLogin() and t_scheme.type == "mobpush_commodity_detailpage" and t_scheme.skinId and tonumber(t_scheme.skinId) > 0 then
    threadpool:delay(1, function()
      local shoptabDta = GetInst("ShopDataManager"):getTabData()
      ShopJumpTabView(shoptabDta.skinLib)
      GetInst("UIManager"):Open("ShopSkinDisplay", {
        skinId = t_scheme.skinId,
        tabType = 2,
        from = "mobpush"
      })
    end)
    standReportEvent("9923", "BACKFLOW", "Shop", "view", {
      standby1 = 0,
      standby2 = t_scheme.skinId
    })
  end
end

function DeepLinkQueueDispatcher:mobpush_personal_interface(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_personal_interface  t_scheme=", t_scheme)
  if AccountManager:isLogin() and t_scheme.type == "mobpush_personal_interface" then
    threadpool:delay(1, function()
      JumpToPlayerCenter("mobpush")
    end)
    standReportEvent("9923", "BACKFLOW", "Personal", "view", {standby1 = 0, standby2 = 0})
  end
end

function DeepLinkQueueDispatcher:mobpush_miniworld(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_miniworld  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Miniworld", "view")
end

function DeepLinkQueueDispatcher:mobpush_novice_mission(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_novice_mission  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Novice_Mission", "view", {standby1 = 0})
  if AccountManager:isLogin() and not ClientCurGame:isInGame() and t_scheme.type == "mobpush_novice_mission" then
    local times = 0
    while not GetInst("UserTaskDataManager").data.NewNoviceTaskData.init do
      times = times + 1
      if 5 <= times then
        return
      end
      threadpool:wait(1)
    end
    MiniLobbyNewNoviceTaskBtn_OnClick()
    standReportEvent("9923", "BACKFLOW", "Novice_Mission", "view", {standby1 = 1})
  end
end

function DeepLinkQueueDispatcher:mobpush_backflow_mission(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_backflow_mission  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Backflow_Mission", "view", {standby1 = 0})
  if AccountManager:isLogin() and not ClientCurGame:isInGame() and t_scheme.type == "mobpush_backflow_mission" then
    local times = 0
    local NewComeBackMissions = GetInst("UserTaskDataManager").NewComeBackMissions
    while not NewComeBackMissions do
      times = times + 1
      if 5 <= times then
        return
      end
      threadpool:wait(1)
      NewComeBackMissions = GetInst("UserTaskDataManager").NewComeBackMissions
    end
    JumpToComeBack(true)
    local isLong = NewComeBackMissions.msg and NewComeBackMissions.msg.type == 3
    standReportEvent("9923", "BACKFLOW", "Backflow_Mission", "view", {
      standby1 = 1,
      standby2 = isLong and 1 or 0
    })
  end
end

function DeepLinkQueueDispatcher:mobpush_homeland(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_homeland  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Homeland", "view", {standby1 = 0})
  if AccountManager:isLogin() and not ClientCurGame:isInGame() and t_scheme.type == "mobpush_homeland" then
    EnterOwnHomeLand({
      from = "mobpush_homeland"
    })
  end
end

function DeepLinkQueueDispatcher:mobpush_battlepass_interface(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_battlepass_interface  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Battlepass", "view", {standby1 = 0, standby2 = 0})
  if AccountManager:isLogin() and not ClientCurGame:isInGame() and t_scheme.type == "mobpush_battlepass_interface" then
    JumpToBattlePass(true, {
      from = "mobpush_battlepass_interface"
    })
  end
end

function DeepLinkQueueDispatcher:mobpush_welfarecenter_benefit(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_welfarecenter_benefit  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Welfarecenter", "view", {standby1 = 0, standby2 = 5})
  if AccountManager:isLogin() and not ClientCurGame:isInGame() and t_scheme.type == "mobpush_welfarecenter_benefit" then
    getglobal("ActivityMainFrame"):Show()
    ActivityMainFrame:TypeBtnOnClick(3)
    standReportEvent("9923", "BACKFLOW", "Welfarecenter", "view", {standby1 = 1, standby2 = 5})
  end
end

function DeepLinkQueueDispatcher:mobpush_welfarecenter_hot(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_welfarecenter_hot  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Welfarecenter", "view", {standby1 = 0, standby2 = 6})
  if AccountManager:isLogin() and not ClientCurGame:isInGame() and t_scheme.type == "mobpush_welfarecenter_hot" then
    getglobal("ActivityMainFrame"):Show()
    ActivityMainFrame:TypeBtnOnClick(4)
    standReportEvent("9923", "BACKFLOW", "Welfarecenter", "view", {standby1 = 1, standby2 = 6})
  end
end

function DeepLinkQueueDispatcher:mobpush_welfarecenter_activities_signin(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_welfarecenter_activities_signin  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Welfarecenter", "view", {standby1 = 0, standby2 = 1})
  if AccountManager:isLogin() and not ClientCurGame:isInGame() and t_scheme.type == "mobpush_welfarecenter_activities_signin" then
    getglobal("ActivityMainFrame"):Show()
    ActivityMainFrame:TypeBtnOnClick(2)
    local btnName = "LoginRewardBtn"
    local frame_name = "LoginReward"
    if not getglobal(btnName):IsChecked() then
      ActivitBtnFunc(frame_name, true)
      standReportEvent("9923", "BACKFLOW", "Welfarecenter", "view", {standby1 = 1, standby2 = 1})
    end
  end
end

function DeepLinkQueueDispatcher:mobpush_welfarecenter_activities_luckybox(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_welfarecenter_activities_luckybox  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Welfarecenter", "view", {standby1 = 0, standby2 = 2})
  if AccountManager:isLogin() and not ClientCurGame:isInGame() and t_scheme.type == "mobpush_welfarecenter_activities_luckybox" then
    getglobal("ActivityMainFrame"):Show()
    ActivityMainFrame:TypeBtnOnClick(2)
    local btnName = "LuckSquareBtn"
    local frame_name = "LuckSquare"
    if not getglobal(btnName):IsChecked() then
      ActivitBtnFunc(frame_name, true)
      standReportEvent("9923", "BACKFLOW", "Welfarecenter", "view", {standby1 = 1, standby2 = 2})
    end
  end
end

function DeepLinkQueueDispatcher:mobpush_welfarecenter_activities_minibean(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_welfarecenter_activities_minibean  t_scheme=", t_scheme)
  standReportEvent("9923", "BACKFLOW", "Welfarecenter", "view", {standby1 = 0, standby2 = 3})
  if AccountManager:isLogin() and not ClientCurGame:isInGame() and t_scheme.type == "mobpush_welfarecenter_activities_minibean" then
    getglobal("ActivityMainFrame"):Show()
    ActivityMainFrame:TypeBtnOnClick(2)
    local btnName = "GetMiniBeanRewardBtn"
    local frame_name = "GetMiniBeanReward"
    if not getglobal(btnName):IsChecked() then
      ActivitBtnFunc(frame_name, true)
      standReportEvent("9923", "BACKFLOW", "Welfarecenter", "view", {standby1 = 1, standby2 = 3})
    end
  end
end

function DeepLinkQueueDispatcher:mobpush_welfarecenter_activities_weekendgift(t_scheme)
  getglobal("ActivityMainFrame"):Show()
  ActivityMainFrame:TypeBtnOnClick(2)
  local btnName = "WeekendGiftBtn"
  local frame_name = "WeekendGift"
  getglobal("MItemTipsFrame"):Hide()
  if not getglobal(btnName):IsChecked() then
    threadpool:work(function()
      ActivitBtnFunc(frame_name, true)
    end)
    getglobal(btnName .. "Name"):SetTextColor(55, 54, 49)
  end
  local btnList = t_ActivityTypeBtnList
  for i = 1, #btnList do
    local itemBtnName = btnList[i].Name .. "Btn"
    if itemBtnName ~= btnName then
      getglobal(itemBtnName):Enable(false)
      if HasUIFrame(itemBtnName .. "Name") then
        getglobal(itemBtnName .. "Name"):SetTextColor(55, 54, 48)
      else
      end
    end
  end
end

function DeepLinkQueueDispatcher:open_center(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 open_center ()  t_scheme.zb_wid=")
  ShowLobby()
  HideMiniLobby()
end

function DeepLinkQueueDispatcher:open_minibeans(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 open_minibeans")
  JumpToActivityFrame()
  ActivityMainFrame:TypeBtnOnClick(2)
  ActivitBtnFunc("GetMiniBeanReward")
  press_btn("GetMiniBeanRewardBtn")
end

function DeepLinkQueueDispatcher:standalone_game(t_scheme)
  local print = Android:Localize(Android.SITUATION.DEEP_LINK)
  local multiPlayMode = AccountManager:getMultiPlayer()
  print("standalone_game(): multiPlayMode = ", multiPlayMode)
  local isInGame = GetGameInfo():IsInGame()
  print("standalone_game(): isInGame = ", isInGame)
  if isInGame then
    GetClientGameManagerPtr():gotoGame("MainMenuStage")
    threadpool:wait(4)
    threadpool:work(self.post_standalone_game, self, t_scheme)
  else
    self:post_standalone_game(t_scheme)
  end
end

function DeepLinkQueueDispatcher:post_standalone_game(t_scheme)
  local print = Android:Localize(Android.SITUATION.DEEP_LINK)
  local owid = GetClientInfo():getWorldidByIntentFromowid(t_scheme.fromowid)
  print("post_standalone_game(): owid = ", owid)
  if not owid then
    return
  end
  owid = tonumber(owid)
  if not owid then
    return
  end
  local loadmodflags = LuaInterface:band(LMF_Default, LuaInterface:bnot(LMF_ParseComponents))
  if not loadmodflags then
    return
  end
  loadmodflags = tonumber(loadmodflags)
  if not loadmodflags then
    return
  end
  ModMgr:loadWorldMods(owid, loadmodflags)
  HideMiniLobby()
  HideLobby()
  CloseRoomFrame()
  getglobal("HomeChestFrame"):Hide()
  getglobal("MiniWorksFrame"):Hide()
  HideLobby()
  getglobal("PlayerExhibitionCenter"):Hide()
  getglobal("FriendFrame"):Hide()
  getglobal("Shop"):Hide()
  getglobal("FriendFrame"):Hide()
  ShowLoadingFrame()
  print("post_standalone_game(): loading")
  AccountManager:requestEnterWorld(owid, false)
end

function DeepLinkQueueDispatcher:join_quickup_room(t_scheme)
  print("deeplink join_quickup_room t_scheme", t_scheme)
  if not ClientCurGame:isInGame() and t_scheme and t_scheme.zb_wid then
    GetInst("RoomService"):ReqMapSupportQuickupRent(tonumber(t_scheme.zb_wid))
    threadpool:delay(1, function()
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_share_upgrade",
        "miniui/miniworld/share_upgrade"
      })
      GetInst("MiniUIManager"):OpenUI("main_postcard", "miniui/miniworld/share_upgrade", "main_postcardAutoGen", t_scheme)
    end)
  end
end

function DeepLinkQueueDispatcher:join_room(t_scheme)
  t_autojump_service.play_together.type = t_scheme.type
  statisticsGameEvent(1805, "%s", t_scheme.type)
  if not ClientCurGame:isInGame() then
    t_autojump_service.play_together.anchorUin = tonumber(t_scheme.uin)
    t_autojump_service.play_together.password = t_scheme.password
    t_autojump_service.play_together.worldId = tonumber(t_scheme.owid or 0)
    if t_autojump_service.play_together.anchorUin > 0 then
      ShowLoadLoopFrame3(true, "file:DeepLink -- func:DeepLinkQueueDispatcher['join_room']")
      ShowGameTips(GetS(1103), 3)
      if AccountManager:isLogin() then
        Log("kekeke AutoJoinRoom login roomserver")
        t_autojump_service.play_together.LoginRoomServer()
      else
        t_autojump_service.play_together.OnRespPlayTogether("login_fail")
      end
    end
  else
    statisticsGameEvent(1806, "%s", "gotoRoomFrame")
    MessageBox(4, GetS(1528))
  end
end

DeepLinkQueueDispatcher.invite_offline_friend = DeepLinkQueueDispatcher.join_room

function DeepLinkQueueDispatcher:auz()
  threadpool:work(function()
    Log("kekeke t_autojump_service.auz.Login")
    t_autojump_service.auz.Login(false)
  end)
end

function DeepLinkQueueDispatcher:m(t_scheme)
  JumpToMiniWorks()
  ShowMiniWorksMapDetailByMapID(t_scheme.i)
end

function DeepLinkQueueDispatcher:_m(t_scheme)
  if t_scheme.luaString then
    local funcLuaString = loadstring(t_scheme.luaString)
    funcLuaString()
  end
end

function DeepLinkQueueDispatcher.skin()
end

DeepLinkQueueDispatcher.ride = DeepLinkQueueDispatcher.skin
DeepLinkQueueDispatcher.role = DeepLinkQueueDispatcher.skin
DeepLinkQueueDispatcher.avatar = DeepLinkQueueDispatcher.skin

function DeepLinkQueueDispatcher:open_SkinARCamera(t_scheme)
  if AccountManager:isFreeze() then
    ShowGameTips(GetS(762), 3)
    return
  end
  if IsIosPlatform() then
    if not getglobal("LoginScreenFrame"):IsShown() then
      UIFrameMgr:hideAllFrame()
    end
  else
    UIFrameMgr:hideAllFrame()
  end
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.commend)
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(20226))
    return
  end
  GetClientInfo():showARCameraQRScannerforSkin()
end

function DeepLinkQueueDispatcher:qutoutiao(t_scheme)
  local from = t_scheme.from
  if from == "gift" then
    statisticsGameEventNew(62005, 1)
  elseif from == "banner" then
    statisticsGameEventNew(62005, 2)
  else
    statisticsGameEventNew(62005)
  end
end

function DeepLinkQueueDispatcher:ar_dress_drawing(t_scheme)
  if not if_open_ar_factory() then
    ShowGameTips(GetS(100264))
    return
  end
  GetInst("ShopDataManager"):InitSkinPartDefs()
  GetInst("ShopDataManager"):InitSkinSeatInfos()
  local shopCustomSkinLibParam = {tabType = 2}
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.customSkinLib, 0, shopCustomSkinLibParam)
  GetInst("UIManager"):Open("ShopARFactory")
  local ShopARFactoryCtrl = GetInst("UIManager"):GetCtrl("ShopARFactory")
  ShopARFactoryCtrl:DeepLink()
end

function DeepLinkQueueDispatcher:weekendgift(t_scheme)
  ReqGetWeekendGiftStatus(true, {from = "deeplink"})
end

function DeepLinkQueueDispatcher:treasure(t_scheme)
  GetInst("countryTreasureDataMgr"):InitPlayerData()
end

function DeepLinkQueueDispatcher:redbag(t_scheme)
end

function GetDeepLinkQueueDispatcher()
  return DeepLinkQueueDispatcher
end

local DeepLinkQueue = {
  m_aFuncQueue = {},
  t_scheme = nil
}
_G.DeepLinkQueue = DeepLinkQueue

function DeepLinkQueue:empty()
  local aFuncQueue = self.m_aFuncQueue
  if not aFuncQueue then
    aFuncQueue = {}
    self.m_aFuncQueue = aFuncQueue
  end
  return #aFuncQueue <= 0
end

function DeepLinkQueue:enqueue(t_scheme)
  self.t_scheme = t_scheme
  if not t_scheme then
    return false
  end
  if not t_scheme.type then
    return false
  end
  local aFuncQueue = self.m_aFuncQueue
  if not aFuncQueue then
    aFuncQueue = {}
    self.m_aFuncQueue = aFuncQueue
  end
  local func = DeepLinkQueueDispatcher[t_scheme.type]
  if not func then
    return false
  end
  for i = 1, #aFuncQueue do
    if aFuncQueue[i] == func then
      return true
    end
  end
  aFuncQueue[#aFuncQueue + 1] = func
  return true
end

function DeepLinkQueue:dequeue()
  local sasa = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  sasa("DeepLinkQueue:dequeue(): ")
  local aFuncQueue = self.m_aFuncQueue
  if not aFuncQueue then
    aFuncQueue = {}
    self.m_aFuncQueue = aFuncQueue
  end
  if #aFuncQueue <= 0 then
    return false
  end
  sasa("DeepLinkQueue:dequeue(): #aFuncQueue = " + #aFuncQueue)
  local func = aFuncQueue[1]
  if not func then
    return false
  end
  aFuncQueue[1] = nil
  for i = 2, #aFuncQueue do
    if aFuncQueue[i] then
      aFuncQueue[i - 1] = aFuncQueue[i]
      aFuncQueue[i] = nil
    end
  end
  sasa("DeepLinkQueue:dequeue(): t_scheme = " + self.t_scheme)
  threadpool:work(function()
    func(DeepLinkQueueDispatcher, self.t_scheme)
  end)
  return true
end

function sharebackBuryPoint(t_scheme)
  if not t_scheme then
    return
  end
  if t_scheme.type == "open_maproom_desc" then
    standReportEvent("9912", "BACKFLOW", "Bfdetailsmap", "view")
  elseif t_scheme.type == "open_center" then
    standReportEvent("9912", "BACKFLOW", "Bfsinglemap", "view")
  elseif t_scheme.type == "open_homeland" then
    standReportEvent("9912", "BACKFLOW", "Bfhomemap", "view")
  elseif t_scheme.type == "open_minibeans" then
    standReportEvent("9912", "BACKFLOW", "Bfminibean", "view")
  elseif t_scheme.type == "weekendgift" then
    standReportEvent("9912", "BACKFLOW", "Bfweekendgift", "view")
  elseif t_scheme.type == "treasure" then
    standReportEvent("9912", "BACKFLOW", "Bfguobao", "view")
  elseif t_scheme.type == "join_quickup_room" then
    local standby1 = 1
    if t_scheme.zb_time then
      standby1 = 2
    end
    standReportEvent("9912", "BACKFLOW", "Bfonlinemap", "view", {standby1 = standby1})
  end
end

function GameNewIntent(schemejson)
  local print = Android:Localize(Android.SITUATION.DEEP_LINK)
  local t_scheme = JSON:decode(schemejson)
  sharebackBuryPoint(t_scheme)
  if (getglobal("LoginScreenFrame"):IsShown() or getglobal("SelectRoleFrame"):IsShown()) and t_scheme and t_scheme.type and t_scheme.type == "externalrecommend" then
    SetKuaishouIntentState(1, t_scheme)
    ExternalRecommendSetReportPublicParam(t_scheme)
    return
  end
  if GameEnum.eModuleSwitch.eNewDeepLinkJump then
    GetInst("jumpMgr"):reportReferrer(t_scheme)
    GetInst("jumpMgr"):parseDeepLink(t_scheme)
    GetInst("jumpMgr"):tryExecuteAllDeepLink()
    return
  end
  DeepLinkQueue:enqueue(t_scheme)
  local s2, s2t = get_login_sign()
  local hasLogined = s2t and 10 < #s2t and true or false
  hasLogined = hasLogined and isShouQPlatform() and not isIOSShouQ() and isShouQAuthorize() or hasLogined
  if isLoadFinish and hasLogined then
    DeepLinkQueue:dequeue()
  end
end
