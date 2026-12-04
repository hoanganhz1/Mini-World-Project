local MiniContentCtrl = Class("MiniContentCtrl", ClassList.UIBaseCtrl)
local DATE_TIME_ENUM = {
  WITHIN_ONE_DAY = 1,
  WITHIN_TWO_DAY = 2,
  MORE_THAN_TWO_DAY = 3
}

function MiniContentCtrl:Create(param)
  return ClassList.MiniContentCtrl.new(param)
end

function MiniContentCtrl:Init(param)
  self.define.NeedUpdateMyFriendList = false
  self.define.isPullFriends = false
end

function MiniContentCtrl:Start()
  HeadCtrl:LoadAvatarBody()
  standReportEvent("10001", "CONTENT_PAGE_1", nil, "view")
  self:showGuideFinger()
  self:StatisticsLogin()
  self:UploadDeeplinkActEvent()
  self:reportPageShow()
end

function MiniContentCtrl:reportPageShow()
  if gShowLobbyStartTime then
    local showLobbyDuration = os.time() - gShowLobbyStartTime
    standReportEvent("10001", "tech_main_page", "", "page_show", {
      standby1 = {
        millisec_dur = showLobbyDuration,
        ping = AccountManager:getSelfPing(),
        adid = MINIW__GetIDFA and MINIW__GetIDFA() or ""
      }
    })
    gShowLobbyStartTime = nil
  end
end

function MiniContentCtrl:Refresh()
  self:ReqFriendList()
  print("\230\175\143\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156", self.view.root:IsShown())
  GetInst("UIManager"):Open("MapRecommend")
  UpdateUI_WaterMark("MiniContentWaterMarkFrameFont")
end

function MiniContentCtrl:Reset()
  GetInst("UIManager"):Close("MapRecommend")
end

function MiniContentCtrl:MiniContent_OnUpdate()
  if self.define.NeedUpdateMyFriendList then
    self:UpdateFriendsListByInfo()
  end
  UpdateUI_WaterMark("MiniContentWaterMarkFrameFont")
end

function MiniContentCtrl:UpdateFriendsListByInfo()
  self.define.NeedUpdateMyFriendList = false
  table.sort(friendservice.myfriends, MyFriendListSorter)
  EnsureHasMiniCaption()
  getglobal("MiniContentBottomFriendsList"):initData(435, 54, 1, 0)
end

function MiniContentCtrl:FriendsIconBtn_OnClick()
  local index = this:GetClientUserData(0)
  MiniContentHideFingerFrame()
  MiniLobbyFrameBottomBuddy_OnClick()
  if friendservice.myfriends[index] then
    standReportEvent("10001", "CONTENT_PAGE_1", "Friend_Icon", "click")
  else
    standReportEvent("10001", "CONTENT_PAGE_1", "Friend", "click")
  end
  UploadAnyEventToAppFlyer()
end

function MiniContentCtrl:MoreBtn_OnClick()
  MiniContentHideFingerFrame()
  MiniLobbyFrameBottomBuddy_OnClick()
  standReportEvent("10001", "CONTENT_PAGE_1", "Friend", "click")
end

function MiniContentCtrl:AdvertBtn_OnClick()
  MiniContentHideFingerFrame()
  getglobal("MiniContentBottomAdvertBtnRedTag"):Hide()
  getglobal("NewSiftFrame"):Show()
  standReportEvent("10001", "CONTENT_PAGE_1", "Notice", "click")
  UploadAnyEventToAppFlyer()
end

function MiniContentCtrl:SearchBtn_OnClick()
  MiniContentHideFingerFrame()
  standReportEvent("10001", "CONTENT_PAGE_1", "Search", "click")
  HideMiniContent()
  SetMiniWorksCurLabel(6)
  GetInst("UIManager"):Open("MiniWorksFrameSearch", {islobby = true})
  UploadAnyEventToAppFlyer()
end

function MiniContentCtrl:PlayercenterBtn_OnClick()
  self:CloseClicked()
  GetInst("UIManager"):Open("MiniCenter")
  HideMiniContent()
  standReportEvent("10001", "CONTENT_PAGE_1", "Profile", "click")
  UploadAnyEventToAppFlyer()
end

function MiniContentCtrl:CreateBtn_OnClick()
  MiniContentHideFingerFrame()
  MiniContent_CreateCreationMode()
  standReportEvent("10001", "CONTENT_PAGE_1", "Creata", "click")
  UploadAnyEventToAppFlyer()
end

function MiniContentCtrl:MultiBtn_OnClick()
  JumpToMultiplayer()
  standReportEvent("10001", "CONTENT_PAGE_1", "Arcade", "click")
  UploadAnyEventToAppFlyer()
end

function MiniContentCtrl:CloseClicked()
  MiniContentHideFingerFrame()
  print("MiniContentCtrl:CloseClicked")
  GetInst("UIManager"):Close("MapRecommend")
  GetInst("UIManager"):Close("MiniContent")
end

function MiniContentCtrl:UpdateFriendsList(tabview, idx)
  return self.view:UpdateFriendsList(tabview, idx)
end

function MiniContentCtrl:CellCount(tableView, idx)
  return #friendservice.myfriends + 1
end

function MiniContentCtrl:CellSize(tabview, idx)
  return 0, 10, 98, 80
end

function MiniContentCtrl:CellWillRecycle(tableView, cell)
  return self.view:CellWillRecycle(tableView, cell)
end

function MiniContentCtrl:UpdateBottomFriendsList(tabview, idx)
  print("UpdateBottomFriendsList", idx)
  return self.view:UpdateBottomFriendsList(tabview, idx)
end

function MiniContentCtrl:BottomCellCount(tableView, idx)
  print("66666666", #friendservice.myfriends + 1, idx)
  return #friendservice.myfriends + 1
end

function MiniContentCtrl:BottomCellSize(tabview, idx)
  print("BottomCellSize", 54 * idx, idx)
  return 0, 0, 68, 54
end

function MiniContentCtrl:BottomCellWillRecycle(tableView, cell)
  return self.view:BottomCellWillRecycle(tableView, cell)
end

function MiniContentCtrl:UpdateRedtag()
  self.view:UpdateRedtag()
end

function MiniContentCtrl:ReqFriendList()
  self:UpdateFriendsListByInfo()
  if not self.define.isPullFriends then
    threadpool:work(function()
      ReqMyFriendList(false)
      local isLoop = true
      while isLoop do
        if friendservice.myfriendsPulled then
          self:UpdateFriendsListByInfo()
          isLoop = false
          self.define.isPullFriends = true
        end
        threadpool:wait(1)
      end
      if not isLoop then
        for i = 1, 999 do
          local fridData = friendservice.myfriends[i]
          if fridData and fridData.needpull and fridData.needpull < 3 then
            fridData.needpull = fridData.needpull + 1
            local code, ret = BuddyManager:query_friend_info(fridData.uin)
            if code == ErrorCode.OK then
              OnFriendInfo(ret)
            elseif code == ErrorCode.ACCOUNT_DB_NOT_FOUND then
            else
              ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
            end
          end
        end
        self:UpdateFriendsListByInfo()
      end
    end)
  end
end

function MiniContentCtrl:UpdatePlayerModel()
  local actorView = self.view:GetPlayerModelView()
  if actorView and actorView:IsShown() then
    self.view:Show()
  end
end

function MiniContentCtrl:AnimComplete(animID)
  self.view:AnimComplete(animID)
end

function MiniContentActorAnimComplete(animID)
  local miniContentCtr = GetInst("UIManager"):GetCtrl("MiniContent")
  if miniContentCtr then
    miniContentCtr:AnimComplete(animID)
  end
end

function MiniContentFingerOnLoad()
  this:setUpdateTime(0.05)
end

function MiniContentFingerOnUpdate()
end

function MiniContentHideFingerFrame()
  if getglobal("MiniContentFingerFrame"):IsShown() then
    getglobal("MiniContentFingerFrame"):Hide()
    t_autojump_service.deeplink.type = ""
    SetGuideStep(7)
  end
  GetInst("UIManager"):GetCtrl("MapRecommend"):HideGuideFinger()
end

function MiniContentCtrl:showGuideFinger()
  local guideStep = GetGuideStep()
  if guideStep == 3 then
    getglobal("MiniContentFingerFrame"):Show()
    local deepLinkCid = ""
    local isFromDeepLink = false
    if t_autojump_service then
      deepLinkCid = t_autojump_service.deeplink.cid
      isFromDeepLink = deepLinkCid ~= nil
    end
    if t_autojump_service and t_autojump_service.deeplink and t_autojump_service.deeplink.af_status == "Non-organic" then
      ExternalRecommendSetReportPublicParamByDeepLink(t_autojump_service.deeplink)
    end
    standReportEvent("10001", "CONTENT_PAGE_1", "Guide", "view", {
      cid = deepLinkCid,
      standby1 = isFromDeepLink and "true" or "false"
    })
  elseif t_autojump_service and t_autojump_service.deeplink.type == "deeplink" and t_autojump_service.deeplink.cid then
    CheckNeedShowDeepLinkMap()
  else
    t_autojump_service.checkScheme()
    CheckNeedShowDeepLinkMap()
  end
end

function MiniContentCtrl:StatisticsLogin()
  local KEY_NAME = "loginInfo"
  local loginStr = getkv(KEY_NAME)
  if not loginStr then
    local time = os.time()
    local loginCount = 1
    local uploadEventTag = "1"
    local isStartRecrod = "1"
    local saveStr = tostring(time) .. "|" .. tostring(loginCount) .. "|" .. uploadEventTag .. "|" .. isStartRecrod
    setkv(KEY_NAME, saveStr)
    self:UploadEvent(loginCount)
    return
  end
  local splitStr = split(loginStr, "|")
  local curLoginCount = tonumber(splitStr[2]) or 1
  local eventTag = splitStr[3] or 1
  local isStart = splitStr[4] or "0"
  if not splitStr[1] then
    return
  end
  local isResetDays = false
  local dayType = self:GetDateType(tonumber(splitStr[1]), os.time())
  if dayType == DATE_TIME_ENUM.WITHIN_ONE_DAY then
  elseif dayType == DATE_TIME_ENUM.WITHIN_TWO_DAY then
    curLoginCount = curLoginCount + 1
  elseif dayType == DATE_TIME_ENUM.MORE_THAN_TWO_DAY then
    curLoginCount = 1
    isResetDays = true
  end
  local newEventTag = eventTag
  if curLoginCount > tonumber(eventTag) or isResetDays then
    self:UploadEvent(curLoginCount)
    newEventTag = curLoginCount
    if curLoginCount == 2 and isStart == "1" then
      self:UploadSecondDayEvent()
      isStart = "0"
    end
  end
  local newLoginStr = tostring(os.time()) .. "|" .. curLoginCount .. "|" .. newEventTag .. "|" .. isStart
  setkv(KEY_NAME, newLoginStr)
end

function MiniContentCtrl:UploadEvent(loginDayCount)
  print("testStatistics-loginDayCount:", loginDayCount)
  if loginDayCount == 3 then
    StatisticsTools:appsFlyer("Threedays_open")
  end
end

function MiniContentCtrl:UploadSecondDayEvent()
  StatisticsTools:appsFlyer("Secondday_open")
end

function MiniContentCtrl:GetDateType(startTime, endTime)
  if not startTime then
    return
  end
  endTime = endTime or os.time()
  local startTimeZero = os.date("!*t", startTime)
  local endTimeZero = os.date("!*t", endTime)
  if startTimeZero.year == endTimeZero.year then
    local daysInterval = endTimeZero.yday - startTimeZero.yday
    if daysInterval == 0 then
      return DATE_TIME_ENUM.WITHIN_ONE_DAY
    elseif daysInterval == 1 then
      return DATE_TIME_ENUM.WITHIN_TWO_DAY
    elseif 1 < daysInterval then
      return DATE_TIME_ENUM.MORE_THAN_TWO_DAY
    end
  end
  return DATE_TIME_ENUM.MORE_THAN_TWO_DAY
end

function MiniContentCtrl:UploadDeeplinkActEvent()
  if t_autojump_service.deeplink and t_autojump_service.deeplink.uploadMsg then
    local t_scheme = t_autojump_service.deeplink.uploadMsg
    local share_uin = t_scheme.share_uin
    local code = t_scheme.code
    local id = t_scheme.active_id
    UploadEventThirdShare(code, share_uin, id)
    if t_scheme.af_status == "Non-organic" then
      ExternalRecommendSetReportPublicParamByDeepLink(t_scheme)
    end
    t_autojump_service.deeplink.uploadMsg = nil
    t_autojump_service.deeplink.type = nil
  end
end

local isAlreadyReport = false

function UploadAnyEventToAppFlyer()
  print("AppFlyerEvent newLobby homepage_anywhere_click", isAlreadyReport)
  if not isAlreadyReport then
    StatisticsTools:appsFlyer("homepage_anywhere_click")
    isAlreadyReport = true
    print("AppFlyerEvent homepage_anywhere_click report_success")
  end
end
