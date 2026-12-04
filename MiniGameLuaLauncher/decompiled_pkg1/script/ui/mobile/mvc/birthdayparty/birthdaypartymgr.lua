local BirthdayPartyMgr = Class("BirthdayPartyMgr")
_G.BirthdayPartyMgr = nil

function BirthdayPartyMgr:GetInst()
  if not _G.BirthdayPartyMgr then
    _G.BirthdayPartyMgr = ClassList.BirthdayPartyMgr.instance()
  end
  return _G.BirthdayPartyMgr
end

function BirthdayPartyMgr:Init()
  print("=======BirthdayPartyMgr:Init()=======")
  self.data = {}
  self.data.defaultBirth = 101
  self.data.party_config = {}
  self.data.Gift_Dlg_Pop_Flag = "Birthday_Party_Gift_Dlg_Pop_%s_%s"
  self.data.Icon_Red_Dot_Time = "Birthday_Icon_Red_Dot_Time_%s"
  self:ResetData()
  self.define = {}
  self.define.ERROR_REPEATE_JOIN = 6000006
end

function BirthdayPartyMgr:SetSwitch(bSwitch)
  bSwitch = bSwitch or false
  self.data.switch = bSwitch
end

function BirthdayPartyMgr:IsSwitch()
  return self.data.switch
end

function BirthdayPartyMgr:SetPartyConfig(cfg)
  cfg = cfg or {}
  self.data.party_config = cfg
end

function BirthdayPartyMgr:GetPartyConfig()
  return self.data.party_config
end

function BirthdayPartyMgr:SetPlayerData(data)
  data = data or {}
  self.data.player_data = data
  local birthMon, birthDay = self:Number2MonthDay(self.data.player_data.birthday)
  self.data.player_data.birthMon = birthMon
  self.data.player_data.birthDay = birthDay
  _, self.data.player_data.constellation = self:GetConstellationByMonDay(birthMon, birthDay)
  local finishIndex = self.data.player_data.finish or 1
  local giftLen = 1
  if self.data.party_config.gift and type(self.data.party_config.gift) == "table" then
    giftLen = #self.data.party_config.gift
  end
  finishIndex = math.min(finishIndex, giftLen)
  print("giftFinishIndex", finishIndex)
  self.data.player_data.giftFinishIndex = finishIndex
end

function BirthdayPartyMgr:GetPlayerData()
  return self.data.player_data
end

function BirthdayPartyMgr:SetIconRedTagShow(bShow)
  self.data.iconRedTagShow = bShow
end

function BirthdayPartyMgr:GetIconRedTagShow()
  return self.data.iconRedTagShow
end

function BirthdayPartyMgr:GetCurPeriodsCakeFriends()
  if self.data.player_data.share_cake then
    local shareCake = self.data.player_data.share_cake[self.data.player_data.finish or 1]
    if shareCake and shareCake.cake_friend then
      return shareCake.cake_friend
    end
  end
  return {}
end

function BirthdayPartyMgr:ParseCfgForSwitch()
  print("self.data.party_config", self.data.party_config)
  local onshow = self.data.party_config.onshow or 0
  if onshow ~= 1 then
    return false
  end
  local apiids = self.data.party_config.apiids or ""
  local apiidsTb = StringSplit(apiids, ",") or {}
  local apiids_no = self.data.party_config.apiids_no or ""
  local apiids_noTb = StringSplit(apiids_no, ",") or {}
  local version_min = self.data.party_config.version_min
  local version_max = self.data.party_config.version_max
  if next(apiidsTb) then
    local bFind = false
    for _, value in pairs(apiidsTb) do
      if value == tostring(GetClientInfo():GetAppId()) then
        bFind = true
        break
      end
    end
    if not bFind then
      return false
    end
  end
  if next(apiids_noTb) then
    for _, value in pairs(apiids_noTb) do
      if value == tostring(GetClientInfo():GetAppId()) then
        return false
      end
    end
  end
  local curVersion = GetClientInfo():GetClientVersion()
  local targetVersion = 0
  if version_min then
    targetVersion = GetClientInfo():clientVersionFromStr(version_min)
    if curVersion < targetVersion then
      return false
    end
  end
  if version_max then
    targetVersion = GetClientInfo():clientVersionFromStr(version_max)
    if curVersion > targetVersion then
      return false
    end
  end
  return true
end

function BirthdayPartyMgr:ResetData()
  self.data.svrTimeStamp = AccountManager:getSvrTime()
  self.data.player_data = {}
  self.data.switch = false
  self.data.iconRedTagShow = true
  self.data.thread_timer_id = {0, 0}
  self:ResetPlayersData()
end

function BirthdayPartyMgr:ResetPlayersData()
  self.data.playerCaches = {}
  self.data.unFriends = {}
end

function BirthdayPartyMgr:RemoveThreadDelay(index)
  if self.data.thread_timer_id[index] and self.data.thread_timer_id[index] > 0 then
    threadpool:kick(self.data.thread_timer_id[index])
    self.data.thread_timer_id[index] = 0
  end
end

function BirthdayPartyMgr:SetThreadDelayID(index, gid)
  self.data.thread_timer_id[index] = gid
end

function BirthdayPartyMgr:ParsePlayerDataForSwitch()
  local bSwitch = false
  if not self:CheckIsInActivityPeroid(self.data.svrTimeStamp) then
    print("ParsePlayerDataForSwitch not in actitity time!")
    return bSwitch
  end
  local state = AccountSafetyCheck:MiniAutonymCheckState()
  if state then
    if self.data.player_data.IsJoin then
      if self:CheckBirthdayActivityPeroid(self.data.svrTimeStamp) then
        bSwitch = true
      end
      bSwitch = true
    else
      bSwitch = true
    end
  else
    bSwitch = true
  end
  return bSwitch
end

function BirthdayPartyMgr:SetJoinStatus()
  self.data.player_data.IsJoin = self.data.player_data.birthday and self.data.player_data.birthday > 0
end

function BirthdayPartyMgr:ParsePlayerData(msg)
  if msg and msg.data and type(msg.data) == "table" then
    self:SetPlayerData(msg.data)
    self:SetJoinStatus()
  end
end

function BirthdayPartyMgr:CheckBirthdayActivityPeroid(timeStamp)
  local isInTime = false
  local durCfg = self:GetPartyConfig().duration or {}
  local preDur = durCfg.stime or 0
  local nextDur = durCfg.etime or 0
  if timeStamp and 0 < timeStamp and self.data.player_data.birthday and 0 < self.data.player_data.birthday then
    local svrYear = os.date("%Y", timeStamp)
    local birthMon, birthDay = self:Number2MonthDay(self.data.player_data.birthday)
    local birthTimeStamp = os.time({
      day = birthDay,
      month = birthMon,
      year = svrYear,
      hour = 0,
      minute = 0,
      second = 0
    })
    local preTimeStamp = birthTimeStamp - preDur * 24 * 60 * 60
    local nextTimeStamp = birthTimeStamp + nextDur * 24 * 60 * 60 + 86400
    if timeStamp >= preTimeStamp and timeStamp < nextTimeStamp then
      isInTime = true
    end
  end
  return isInTime
end

function BirthdayPartyMgr:CheckIsInActivityPeroid(timeStamp)
  local isInTime = false
  if timeStamp and 0 < timeStamp then
    local preTimeStamp = self:ConvertTimeStamp(self.data.party_config.start_time)
    local nextTimeStamp = self:ConvertTimeStamp(self.data.party_config.end_time)
    if timeStamp >= preTimeStamp and timeStamp <= nextTimeStamp then
      isInTime = true
    end
  end
  return isInTime
end

function BirthdayPartyMgr:CheckBirthdayDay()
  local isInTime = false
  if self.data.player_data.birthday and self.data.player_data.birthday > 0 then
    local birthMon, birthDay = self:Number2MonthDay(self.data.player_data.birthday)
    print("self.data.player_data.birthday", self.data.player_data.birthday)
    local currectTime = os.date("*t", self.data.svrTimeStamp)
    print("CheckBirthdayDay currectTime", currectTime)
    if birthMon == currectTime.month and birthDay == currectTime.day then
      isInTime = true
    end
  end
  return isInTime
end

function BirthdayPartyMgr:ConvertTimeStamp(timeStr)
  if not timeStr then
    return 0
  end
  local _, _, n_year, n_month, n_day, n_hour, n_min, n_sec = string.find(timeStr, "(%d+)%p(%d+)%p(%d+)%p*%s*(%d*)%p*(%d*)%p*(%d*)")
  return os.time({
    year = tonumber(n_year or 1970),
    month = tonumber(n_month or 1),
    day = tonumber(n_day or 1),
    hour = tonumber(n_hour or 0),
    min = tonumber(n_min or 0),
    sec = tonumber(n_sec or 0)
  })
end

function BirthdayPartyMgr:StartTimerCount()
  self:RefreshIconEvent()
  self:CheckBirhDayPopEvent()
  local currectTime = os.date("*t", self.data.svrTimeStamp)
  local nextDayTime = os.time({
    year = currectTime.year,
    month = currectTime.month,
    day = currectTime.day,
    hour = 23,
    min = 59,
    sec = 59
  })
  local leftTime = nextDayTime + 1 - self.data.svrTimeStamp
  print("StartTimerCount leftTime", leftTime)
  self:RemoveThreadDelay(2)
  local gid = threadpool:delay(leftTime, function()
    self.data.svrTimeStamp = self.data.svrTimeStamp + leftTime
    self:StartTimerCount()
  end)
  self:SetThreadDelayID(2, gid)
end

function BirthdayPartyMgr:RefreshIconEvent()
  local curSwitch = self:ParsePlayerDataForSwitch()
  self:SetSwitch(curSwitch)
  self:CheckBirhDayIconRedShow()
  if RefreshActivityAllIcons then
    RefreshActivityAllIcons()
  end
end

function BirthdayPartyMgr:CheckBirhDayPopEvent()
  if self:IsSwitch() and self:IsCanGetBirthdayGift() and not self:GetBirhDayPopFlag() then
    self:StartShowBirthdayGiftBox()
    self:SetBirhDayPopFlag()
  end
end

function BirthdayPartyMgr:CheckBirhDayIconRedShow()
  if self:IsSwitch() then
    local preTime = tonumber(self:GetBirhDayIconRedTime() or 0)
    if self.data.svrTimeStamp >= (preTime + self:GetPartyConfig().red_day or 0) then
      self:SetIconRedTagShow(true)
    else
      self:SetIconRedTagShow(false)
    end
  end
end

function BirthdayPartyMgr:SetBirhDayPopFlag()
  setkv(string.format(self.data.Gift_Dlg_Pop_Flag, tostring(AccountManager:getUin()), tostring(self.data.player_data.finish or 1)), true)
end

function BirthdayPartyMgr:GetBirhDayPopFlag()
  return getkv(string.format(self.data.Gift_Dlg_Pop_Flag, tostring(AccountManager:getUin()), tostring(self.data.player_data.finish or 1)))
end

function BirthdayPartyMgr:SetBirhDayIconRedTime()
  setkv(string.format(self.data.Icon_Red_Dot_Time, tostring(AccountManager:getUin())), self.data.svrTimeStamp)
end

function BirthdayPartyMgr:GetBirhDayIconRedTime()
  return getkv(string.format(self.data.Icon_Red_Dot_Time, tostring(AccountManager:getUin())))
end

function BirthdayPartyMgr:MonthDay2Number(month, day)
  month = month or 1
  day = day or 1
  return month * 100 + day
end

function BirthdayPartyMgr:Number2MonthDay(timeNum)
  timeNum = timeNum or self.data.defaultBirth
  local month = math.floor(timeNum / 100)
  local day = timeNum % 100
  return month, day
end

function BirthdayPartyMgr:Time2MonthDay(time)
  time = time or AccountManager:getSvrTime()
  local month = tonumber(os.date("%m", time))
  local day = tonumber(os.date("%d", time))
  return month, day
end

function BirthdayPartyMgr:ShowRightView(from)
  local bShow = false
  if self:IsSwitch() then
    local isJoin = self.data.player_data.IsJoin
    local bShowGiftBox = self:CheckBirthdayActivityPeroid(self.data.svrTimeStamp)
    if not isJoin then
      self:StartShowBirthdayLetter(from)
      bShow = true
    elseif bShowGiftBox then
      self:StartShowBirthdayGiftBox(from)
      bShow = true
    elseif self.data and self.data.player_data and self.data.player_data.leaving_time_day then
      self:StartShowBirthdayCountDown(from)
      bShow = true
    end
  end
  return bShow
end

function BirthdayPartyMgr:IsCanGetBirthdayGift()
  return self.data.player_data.IsJoin and self:CheckBirthdayActivityPeroid(self.data.svrTimeStamp)
end

function BirthdayPartyMgr:StartShowBirthdayLetter(from)
  local bShow = true
  print("=======BirthdayPartyMgr:StartShowBirthdayLetter()=======")
  GetInst("UIManager"):Open("BirthdayPartyLetter", {
    from = from,
    cfg = self.data.party_config or {},
    result = self.data.player_data or {},
    selectResultCallback = function(resultTb)
      print("StartShowBirthdayLetter resultTb", resultTb)
      self:JoinBirthPartyData(resultTb)
    end,
    selectConstellationCallback = function(mon, day)
      local _, desc = self:GetConstellationByMonDay(mon, day)
      GetInst("UIManager"):GetCtrl("BirthdayPartyLetter"):RefreshConstellation(desc)
    end,
    refreshIconCallback = function()
      self:RefreshIconEvent()
      self:CheckBirhDayPopEvent()
    end
  })
  return bShow
end

function BirthdayPartyMgr:StartShowBirthdayGiftBox(from)
  local bShow = true
  print("=======BirthdayPartyMgr:StartShowBirthdayGiftBox()=======")
  GetInst("UIManager"):Open("BirthdayPartyGiftBox", {
    from = from,
    cfg = self.data.party_config or {},
    result = self.data.player_data or {},
    sendCakeCallback = function(uin, num)
      local paras = {fri_uin = uin, num = num}
      self:SendPlayerCake(paras)
    end,
    awardGiftCallback = function(awardCfgs)
      if awardCfgs and next(awardCfgs) ~= nil then
        local paras = {}
        for key, value in pairs(awardCfgs) do
          paras["itemID" .. key] = value.itemID
          paras["num" .. key] = value.num
        end
        self:AwardBirthdayGift(paras)
      end
    end,
    openGiftAwardCallback = function()
      local preFinishIndex = self.data.player_data.finish or 1
      self:QueryPlayerBirthData(true)
      if GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox") then
        GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox"):RefreshPlayerData(self:GetPlayerData() or {})
        GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox"):RefreshGiftAwardLeftView()
        if preFinishIndex ~= self.data.player_data.finish then
          self:ResetPlayersData()
        end
        self:ReqPlayerListData()
      end
    end
  })
  return bShow
end

function BirthdayPartyMgr:StartShowBirthdayCountDown(from)
  GetInst("MiniUIManager"):OpenUI("main_birthday_party_countdown", "miniui/miniworld/birthday_party_countdown", "main_birthday_party_countdownAutoGen", {
    fullScreen = {Type = "Normal", bkgName = "loader_bg"},
    from = from
  })
end

function BirthdayPartyMgr:QueryPlayerBirthData(showTips)
  if showTips then
    ShowLoadLoopFrame(true, "BirthdayPartyMgr:QueryPlayerBirthData")
  end
  threadpool:work(function()
    local code, ret = self:CommonReqInterface("get_birthday_info")
    if code == ErrorCode.OK then
      print("get_birthday_info", ret)
      if ret and ret.ret == 0 and ret.msg and type(ret.msg) == "table" then
        self:ParsePlayerData(ret.msg)
        self.data.svrTimeStamp = ret.msg.servertime or AccountManager:getSvrTime()
      elseif showTips and ret and ret.msg and type(ret.msg) == "string" then
        ShowGameTips(ret.msg)
      end
    end
    if showTips then
      ShowLoadLoopFrame(false)
    end
  end)
end

function BirthdayPartyMgr:SyncPlayerBirthData(showTips)
  self:ResetData()
  self:QueryPlayerBirthData(showTips)
  self:StartTimerCount()
end

function BirthdayPartyMgr:SendPlayerCake(paras)
  ShowLoadLoopFrame(true, "BirthdayPartyMgr:SendPlayerCake")
  local code, ret = self:CommonReqInterface("share_birthday_cake", paras)
  if code == ErrorCode.OK then
    print("share_birthday_cake", ret)
    if ret and ret.ret == 0 then
      if ret.msg and type(ret.msg) == "table" and self.data.player_data.share_cake then
        self.data.player_data.share_cake[self.data.player_data.finish or 1].num = ret.msg.cakecount
        self.data.player_data.share_cake[self.data.player_data.finish or 1].cake_friend = ret.msg.cakefriend
        if GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox") then
          GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox"):RefreshPlayerData(self:GetPlayerData() or {})
          GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox"):RefreshCakeNum()
        end
        self:RefreshPlayerListDlg()
      end
    elseif ret and ret.msg and type(ret.msg) == "string" then
      ShowGameTips(ret.msg)
    else
      ShowGameTips(GetS(759))
    end
  else
    ShowGameTips(GetS(759))
  end
  ShowLoadLoopFrame(false)
end

function BirthdayPartyMgr:AwardBirthdayGift(paras)
  ShowLoadLoopFrame(true, "BirthdayPartyMgr:AwardBirthdayGift")
  local code, ret = self:CommonReqInterface("collect_birthday_gift", paras)
  if code == ErrorCode.OK then
    print("collect_birthday_gift", ret)
    if ret and ret.ret == 0 and ret.msg and type(ret.msg) == "table" then
      self.data.player_data.gift[self.data.player_data.finish or 1] = ret.msg
      SetGameRewardFrameInfo(GetS(3160), ret.msg, "")
      if GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox") then
        GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox"):RefreshPlayerData(self:GetPlayerData() or {})
        GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox"):RefreshAwardBtStatus()
      end
    elseif ret and ret.msg and type(ret.msg) == "string" then
      ShowGameTips(ret.msg)
    else
      ShowGameTips(GetS(759))
    end
  else
    ShowGameTips(GetS(759))
  end
  ShowLoadLoopFrame(false)
end

function BirthdayPartyMgr:JoinBirthPartyData(data)
  ShowLoadLoopFrame(true, "BirthdayPartyMgr:JoinBirthPartyData")
  
  local function setSuccessFlag(bSuccess)
    if GetInst("UIManager"):GetCtrl("BirthdayPartyLetter") then
      GetInst("UIManager"):GetCtrl("BirthdayPartyLetter"):SetAwardBtStatus(not bSuccess)
      if bSuccess then
        GetInst("UIManager"):GetCtrl("BirthdayPartyLetter"):HideSureContainerView()
      end
    end
  end
  
  local resultData = data
  local passData = {
    month = resultData.month or 1,
    day = resultData.day or 1,
    itemID = 0,
    num = 0
  }
  local skinCfgs = self.data.party_config.show_skin or {}
  local skinId = 0
  if skinCfgs[resultData.dress] and skinCfgs[resultData.dress].itemID then
    passData.itemID = skinCfgs[resultData.dress].itemID
    skinId = skinCfgs[resultData.dress].skinID
    passData.num = skinCfgs[resultData.dress].num
  end
  print("passData", passData)
  local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  local isHadSkin = skinTime ~= 0
  if isHadSkin then
    passData.num = 0
  end
  local code, ret = self:CommonReqInterface("join_birthday_party", passData)
  if code == ErrorCode.OK then
    print("join_birthday_party", ret)
    if ret and ret.ret and ret.ret == 0 then
      self:ParsePlayerData(ret.msg)
      
      local function refreshJoinSuccessStatus()
        if GetInst("UIManager"):GetCtrl("BirthdayPartyLetter") then
          GetInst("UIManager"):GetCtrl("BirthdayPartyLetter"):RefreshPlayerData(self:GetPlayerData() or {})
          GetInst("UIManager"):GetCtrl("BirthdayPartyLetter"):RefreshAwardBtStatus()
          GetInst("UIManager"):GetCtrl("BirthdayPartyLetter"):OpenInviteDlg()
        end
      end
      
      if isHadSkin then
        refreshJoinSuccessStatus()
      else
        GetInst("UIManager"):Open("ShopGain", {
          gainType = 3,
          id = skinId,
          call = function()
            refreshJoinSuccessStatus()
          end,
          shareCallback = function()
            refreshJoinSuccessStatus()
          end
        })
      end
      setSuccessFlag(true)
    elseif ret and ret.ret and ret.ret == self.define.ERROR_REPEATE_JOIN then
      ShowGameTips(GetS(110094))
      setSuccessFlag(true)
      self:QueryPlayerBirthData(false)
    elseif ret and ret.msg and type(ret.msg) == "string" then
      ShowGameTips(ret.msg)
      setSuccessFlag(false)
    else
      ShowGameTips(GetS(759))
      setSuccessFlag(false)
    end
  else
    ShowGameTips(GetS(759))
    setSuccessFlag(false)
  end
  ShowLoadLoopFrame(false)
end

function BirthdayPartyMgr:ReqPlayerListData()
  ShowLoadLoopFrame(true, "BirthdayPartyMgr:ReqPlayerListData")
  local cacheEmpty = next(self.data.playerCaches) == nil
  local paras = {
    noreal = cacheEmpty and 1 or 0
  }
  local friendsCaches = self:GetFriendsData()
  if paras.noreal == 1 then
    self.data.unFriends = {}
    local code, ret = self:CommonReqInterface("get_friend_list", paras)
    if code == ErrorCode.OK then
      print("get_friend_list", ret)
      if ret and ret.ret == 0 then
        if ret.msg and type(ret.msg) == "table" and ret.msg.friendlist and type(ret.msg.friendlist) == "table" then
          local reqPlayerList = self:CheckReqPlayerData(ret.msg.friendlist, friendsCaches)
          if 0 < #reqPlayerList and ReqPlayerDatas then
            ReqPlayerDatas(reqPlayerList, function(uin_datas, userdata)
              for key, value in pairs(uin_datas) do
                self.data.playerCaches[key] = value
                self.data.playerCaches[key].relation = DecodeRelation(0)
              end
              self:UpdateFriendDatas(friendsCaches)
              self:RefreshPlayerListDlg()
              ShowLoadLoopFrame(false)
            end)
          else
            self:UpdateFriendDatas(friendsCaches)
            self:RefreshPlayerListDlg()
            ShowLoadLoopFrame(false)
          end
        else
          ShowGameTips(GetS(759))
          ShowLoadLoopFrame(false)
        end
      elseif ret.msg and type(ret.msg) == "string" then
        ShowGameTips(ret.msg)
        ShowLoadLoopFrame(false)
      else
        ShowGameTips(GetS(759))
        ShowLoadLoopFrame(false)
      end
    else
      ShowGameTips(GetS(759))
      ShowLoadLoopFrame(false)
    end
  else
    self:UpdateFriendDatas(friendsCaches)
    self:RefreshPlayerListDlg()
    ShowLoadLoopFrame(false)
  end
end

function BirthdayPartyMgr:GetFriendsData()
  local friendsCaches = {}
  if not friendservice.myfriendsPulled then
    ReqMyFriendList(false)
  end
  local miniCaptainUin = GetMiniCaptainUin()
  for index = 1, #friendservice.myfriends do
    if friendservice.myfriends[index].uin ~= miniCaptainUin then
      friendsCaches[friendservice.myfriends[index].uin] = friendservice.myfriends[index]
    end
  end
  return friendsCaches
end

function BirthdayPartyMgr:UpdateFriendDatas(friendsCaches)
  for key, value in pairs(self.data.playerCaches) do
    if not self.data.unFriends[key] then
      self.data.playerCaches[key] = nil
    end
  end
  for _, value in pairs(friendsCaches) do
    self.data.playerCaches[value.uin] = value
  end
end

function BirthdayPartyMgr:RefreshPlayerListDlg()
  if GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox") then
    local sortedCaches = self:SortPlayerCache()
    GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox"):RefreshFriend(sortedCaches)
  end
end

function BirthdayPartyMgr:CheckReqPlayerData(uins, friendsCaches)
  local reqUins = {}
  for index = 1, #uins do
    if not friendsCaches[uins[index]] then
      self.data.unFriends[uins[index]] = true
      reqUins[#reqUins + 1] = uins[index]
    end
  end
  return reqUins
end

function BirthdayPartyMgr:SortPlayerCache()
  if next(self.data.playerCaches) == nil then
    return
  end
  local tempFriends = {}
  for key, value in pairs(self.data.playerCaches) do
    tempFriends[#tempFriends + 1] = value
  end
  local cakeFriends = self:GetCurPeriodsCakeFriends()
  
  local function IsSendCakeByUin(uin)
    if cakeFriends and type(cakeFriends) == "table" then
      for index = 1, #cakeFriends do
        if uin == cakeFriends[index] then
          return 1
        end
      end
    end
    return 0
  end
  
  table.sort(tempFriends, function(a, b)
    local aSendResult = IsSendCakeByUin(a.uin)
    local bSendResult = IsSendCakeByUin(b.uin)
    local aRelation = a.relation.is_myfriend and 1 or 0
    local bRelation = b.relation.is_myfriend and 1 or 0
    if aSendResult ~= bSendResult then
      return aSendResult < bSendResult
    else
      return aRelation > bRelation
    end
  end)
  return tempFriends
end

function BirthdayPartyMgr:GetConstellationByMonDay(mon, day)
  local descId = 110054
  local index = 1
  local monDayNum = self:MonthDay2Number(mon, day)
  local bFind = false
  local desc = ""
  print("self.data.party_config.constellation", self.data.party_config.constellation)
  if self.data.party_config.constellation and type(self.data.party_config.constellation) == "table" then
    for key, value in ipairs(self.data.party_config.constellation) do
      if value[1] and monDayNum <= (value[1].etime or 0) and monDayNum >= (value[1].stime or 0) or value[2] and monDayNum <= (value[2].etime or 0) and monDayNum >= (value[2].stime or 0) then
        bFind = true
        break
      end
      index = index + 1
    end
  end
  if bFind then
    desc = GetS(descId + index - 1)
  end
  return index, desc
end

function BirthdayPartyMgr:CommonReqInterface(act, paras)
  if not act or act == "" then
    return ErrorCode.FAILED
  end
  local url = g_http_root .. "miniw/mission?act=" .. act .. "&" .. http_getS1()
  if paras and type(paras) == "table" and next(paras) ~= nil then
    for key, value in pairs(paras) do
      url = url + "&" + key + "=" + tostring(value)
    end
  end
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = 10
  local seq = gen_gid()
  ns_http.func.rpc(url, function(ret)
    threadpool:notify(seq, ErrorCode.OK, ret)
  end, nil, nil, true)
  return threadpool:wait(seq, timeout)
end

BirthdayPartyMgr:GetInst()
