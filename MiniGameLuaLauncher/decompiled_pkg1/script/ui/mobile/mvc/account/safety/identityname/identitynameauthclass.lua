IdentityNameAuthClass = {
  IsCanHide = 1,
  maid = 88880001,
  IsAutoAward = false,
  AdultAge = 18,
  IsShow = true,
  IsCanOptionType = false,
  IsCanResetAuth = false,
  IsShowResetTips = true,
  BindPhoneTimeLag = 7,
  IdentityAuthTimeLag = 15,
  CallBack = nil,
  StatisticsPopupScene = {
    none = 50,
    firstInGame = 1,
    firstIntoArchive = 2,
    pECAuthIconClick = 3,
    recharge = 4,
    noviceGuidanceEnd = 5,
    gameModeTimeEnd = 6,
    gameModeClick = 7,
    changeNickName = 8,
    community = 9,
    pl_releaseNews = 10,
    pl_comments = 11,
    mapAssessmentWriting = 12,
    friendChat = 13,
    groupChat = 14,
    mapChat = 15,
    voicChat = 16,
    changeMapDesc = 17,
    uploadmap = 18,
    writeCloudServiceNotice = 19,
    shareMap = 20,
    enterPEC = 21,
    useHeadFrame = 22,
    arPicUpload = 23,
    bindedPhone = 24,
    useMiniCoin = 25,
    moodPublish = 26,
    rentsevName = 27
  },
  CurStatisticsPopupScene = 50,
  HangUpFlag = false
}

function IdentityNameAuthClass:SetHangUpFlag(bFlag)
  self.HangUpFlag = bFlag
end

function IdentityNameAuthClass:SetStatisticsPopupScene(Scene)
  self.CurStatisticsPopupScene = Scene
end

function IdentityNameAuthClass:GetStatisticsPopupScene()
  return self.CurStatisticsPopupScene or self.StatisticsPopupScene.none
end

function IdentityNameAuthClass:SPSceneByASCFunType(type)
  local curScene = self.StatisticsPopupScene.none
  if type == AccountSafetyCheck.FunType.MAP_SHARE then
    curScene = self.StatisticsPopupScene.uploadmap
  elseif type == AccountSafetyCheck.FunType.FRIEND_CHAR then
    curScene = self.StatisticsPopupScene.friendChat
  elseif type == AccountSafetyCheck.FunType.GROUPS_CHAR then
    curScene = self.StatisticsPopupScene.groupChat
  elseif type == AccountSafetyCheck.FunType.INMAP_CHAR then
    curScene = self.StatisticsPopupScene.mapChat
  elseif type == AccountSafetyCheck.FunType.MAP_COMMENT then
    curScene = self.StatisticsPopupScene.mapAssessmentWriting
  elseif type == AccountSafetyCheck.FunType.DYNAMIC_PUBLISH then
    curScene = self.StatisticsPopupScene.pl_releaseNews
  elseif type == AccountSafetyCheck.FunType.DYNAMIC_COMMENT then
    curScene = self.StatisticsPopupScene.pl_comments
  elseif type == AccountSafetyCheck.FunType.MAP_RECOMMEND then
    curScene = self.StatisticsPopupScene.shareMap
  elseif type == AccountSafetyCheck.FunType.RENTSEV_NOTICE then
    curScene = self.StatisticsPopupScene.writeCloudServiceNotice
  elseif type == AccountSafetyCheck.FunType.AR_PIC_UPLOAD then
    curScene = self.StatisticsPopupScene.arPicUpload
  elseif type == AccountSafetyCheck.FunType.MOOD_PUBLISH then
    curScene = self.StatisticsPopupScene.moodPublish
  elseif type == AccountSafetyCheck.FunType.RENTSEV_NAME then
    curScene = self.StatisticsPopupScene.rentsevName
  end
  self:SetStatisticsPopupScene(curScene)
end

function IdentityNameAuthClass:SPSceneByFunctionType(type)
  local curScene = self.StatisticsPopupScene.none
  if type == FunctionType.RSET_NICKNAME then
    curScene = self.StatisticsPopupScene.changeNickName
  elseif type == FunctionType.COMMUNITY then
    curScene = self.StatisticsPopupScene.community
  elseif type == FunctionType.PL_HOMEPAGE_DYNAMIC then
    curScene = self.StatisticsPopupScene.pl_releaseNews
  elseif type == FunctionType.PL_HOMEPAGE_COMMENT then
    curScene = self.StatisticsPopupScene.pl_comments
  elseif type == FunctionType.FRIEND_CHAT_MSG then
    curScene = self.StatisticsPopupScene.friendChat
  elseif type == FunctionType.GCHAT_CHAT_MSG then
    curScene = self.StatisticsPopupScene.groupChat
  elseif type == FunctionType.INMAP_CHAT_MSG then
    curScene = self.StatisticsPopupScene.mapChat
  elseif type == FunctionType.RSET_MAPNAME then
    curScene = self.StatisticsPopupScene.changeMapDesc
  elseif type == FunctionType.VOICE_ROOM then
    curScene = self.StatisticsPopupScene.voicChat
  elseif type == FunctionType.PAY then
    curScene = self.StatisticsPopupScene.recharge
  elseif type == FunctionType.USE_MINICOIN then
    curScene = self.StatisticsPopupScene.useMiniCoin
  end
  self:SetStatisticsPopupScene(curScene)
end

function IdentityNameAuthClass:IdentityNameAuthStatistics(type, customParams)
  local curScene = self:GetStatisticsPopupScene()
  local since_create = AccountManager:get_time_since_create() or 0
  local playType = "2"
  if since_create < 86400 then
    playType = "1"
  end
  if type == 1 or type == 2 then
    local showType = "1"
    if customParams and customParams.showType == 2 then
      showType = "2"
    end
    statisticsGameEventNew(type == 1 and 830 or 831, curScene, playType, showType)
  elseif type == 3 then
    local playSelect = "1"
    if customParams and customParams.playSelect == 2 then
      playSelect = "2"
    end
    statisticsGameEventNew(832, curScene, playType, playSelect)
  end
end

function IdentityNameAuthClass:SetIsCanHide(isCan)
  self.IsCanHide = isCan
end

function IdentityNameAuthClass:SetIsShow(isShow)
  self.IsShow = isShow
end

function IdentityNameAuthClass:CheckIsCanOptionType()
  print("IdentityNameAuthClass:CheckIsCanOptionType", ns_version.identity_type)
  if ns_version and ns_version.identity_type then
    local idInfo = ns_version.identity_type
    local st = check_apiid_ver_conditions(idInfo)
    if not st then
      self.IsCanOptionType = false
      return
    end
    self.BindPhoneTimeLag = idInfo.bind_phont_time or 7
    self.IdentityAuthTimeLag = idInfo.identity_auth_time or 15
    self.IsCanOptionType = false
    self.IsCanResetAuth = false
    self.IsShowResetTips = false
    if idInfo.is_can_optiontype == 0 then
      self.IsCanOptionType = true
    end
    if idInfo.is_can_resetauth == 0 then
      local idcardtype = AccountSafetyCheck:GetIdCardType()
      if idcardtype ~= 0 and idcardtype ~= 1 then
        self.IsCanResetAuth = true
      end
    end
    if idInfo.is_show_resettips == 0 then
      local hasbindphone = AccountManager:hasBindedPhone()
      local bindphonetime = AccountManager.account and AccountManager.account.leveldb and AccountManager.account.leveldb.bindphonetime or 0
      local stime = AccountManager:getSvrTime()
      if hasbindphone ~= 1 or hasbindphone == 1 and (stime - bindphonetime < self.BindPhoneTimeLag * 24 * 60 * 60 or stime - AccountSafetyCheck:GetAuthTime() < self.IdentityAuthTimeLag * 24 * 60 * 60) then
        self.IsShowResetTips = true
      end
    end
  end
end

function IdentityNameAuthClass:GetCanOptionType()
  return self.IsCanOptionType
end

function IdentityNameAuthClass:SetCanOptionType(state)
  self.IsCanOptionType = state
end

function IdentityNameAuthClass:GetCanResetAuth()
  return self.IsCanResetAuth
end

function IdentityNameAuthClass:GetShowResetTips()
  return self.IsShowResetTips
end

local function isRightAbs(type)
  local tp = {
    "A",
    "B",
    "C",
    "F"
  }
  for _, v in ipairs(tp) do
    if v == type then
      return true
    end
  end
  return false
end

function FaceRecognitionSDKCallback(ret)
  if HasUIFrame("NewRealNameAuth") and getglobal("NewRealNameAuth"):IsShown() and ret and ret ~= "" then
    local tab = string.split(ret, "_") or {}
    GetInst("UIManager"):GetCtrl("NewRealNameAuth"):FaceRecognitionCallback(tonumber(tab[1] or "1"), tostring(tab[2]), tostring(tab[3]), tonumber(tab[4]))
  end
end

function ShowIdentityNameAuthFrame(isCanClose, isNewFrame, isCheckCanOptionType, sucCallback, failCallback, adsType, forceShow)
  local isReturn = false
  if IdentityNameAuthFrameIsShow() ~= 0 then
    isReturn = true
  end
  if IsOverseasVer() or isAbroadEvn() then
    isReturn = true
  end
  local sconfig
  if AccountManager.get_antiaddiction_def then
    sconfig = AccountManager:get_antiaddiction_def()
  end
  if not sconfig or type(sconfig) ~= "table" then
    isReturn = true
  else
    if sconfig.Auth == 0 then
      isReturn = true
    end
    if isCanClose ~= false and sconfig.ForceAuth == 1 then
      isCanClose = true
    elseif isCanClose ~= true and sconfig.ForceAuth == 2 then
      isCanClose = false
    end
  end
  if AccountGameModeClass:GetGameMode() == AccountGameModeEnum.GameType.VISITOR then
    isNewFrame = true
    local code, _ = AccountGameModeClass:isTimeTickStop()
    if code and not AccountGameModeClass.timeEndIsClose then
      isCanClose = false
    else
      if code and AccountGameModeClass.timeEndIsClose then
        IdentityNameAuthClass.IsShow = false
      end
      isCanClose = true
    end
  end
  if isCheckCanOptionType == false then
    IdentityNameAuthClass.IsCanOptionType = false
  else
    IdentityNameAuthClass:CheckIsCanOptionType()
  end
  if isReturn then
    if failCallback then
      failCallback()
    end
    return false
  end
  IdentityNameAuthClass.IsAutoAward = false
  IdentityNameAuthClass.CallBack = sucCallback
  IdentityNameAuthClass.failCallback = failCallback
  isCanClose = false
  adsType = adsType or "B"
  forceShow = true
  local state = AccountManager:realname_state()
  if state == 0 or state == 2 then
    GetInst("UIManager"):Open("NewRealNameAuth")
    GetInst("UIManager"):GetCtrl("NewRealNameAuth"):ShowAuthBox(adsType)
    GetInst("UIManager"):GetCtrl("NewRealNameAuth"):ShowCloseBtn(isCanClose == false)
    GetInst("UIManager"):GetCtrl("NewRealNameAuth"):ShowConfirmBtn(false)
    return true
  elseif state == 3 and forceShow and forceShow then
    GetInst("UIManager"):Open("NewRealNameAuth")
    GetInst("UIManager"):GetCtrl("NewRealNameAuth"):ShowAuthResultBox(3)
    GetInst("UIManager"):GetCtrl("NewRealNameAuth"):ShowCloseBtn(isCanClose == false)
    GetInst("UIManager"):GetCtrl("NewRealNameAuth"):ShowConfirmBtn(isCanClose == false)
    return true
  end
  if failCallback then
    failCallback()
  end
  return false
end

function ShowOldRealNameAuthFrame(isCanClose)
  local rafobj = getglobal("RealNameAuthFrame")
  if rafobj and not rafobj:IsShown() then
    rafobj:Show()
    if ClientCurGame and ClientCurGame:isInGame() then
      ClientCurGame:setOperateUI(true)
    end
  end
  standReportEvent("47", "ID_CERTIFICATION_POPUP1", "-", "view")
  standReportEvent("47", "ID_CERTIFICATION_POPUP1", "SubmitInformation", "view")
  if isCanClose == true then
    standReportEvent("47", "ID_CERTIFICATION_POPUP1", "Close", "view")
    getglobal("RealNameAuthFrameCloseBtn"):Show()
  else
    getglobal("RealNameAuthFrameCloseBtn"):Hide()
  end
end

local comp1 = {
  "MINI_REALNAME_ADS_A",
  "MINI_REALNAME_ADS_B",
  "MINI_REALNAME_ADS_C",
  "MINI_REALNAME_ADS_F"
}
local comp2 = {
  "MINI_REALNAME_ADS_SUCCESS",
  "MINI_REALNAME_ADS_FAILED",
  "MINI_REALNAME_ADS_PROCESS"
}

function HideIdentityNameAuthFrame(forceClose, type)
  if type then
    local state = GetInst("UIManager"):GetCtrl("NewRealNameAuth"):getState()
    local program = GetInst("UIManager"):GetCtrl("NewRealNameAuth"):getProgram()
    if state == 0 then
      if program == "F" then
        standReportEvent("9904", comp1[4], "Closed", "click")
      else
        standReportEvent("9904", comp1[type], "Closed", "click")
      end
    elseif 1 <= state and state <= 3 then
      standReportEvent("9904", comp2[type], "Closed", "click")
    end
  end
  if GetInst("UIManager"):GetCtrl("NewRealNameAuth", "uiCtrlOpenList") then
    if forceClose then
      GetInst("UIManager"):Close("NewRealNameAuth")
    else
      local state = GetInst("UIManager"):GetCtrl("NewRealNameAuth"):getState()
      if state and state == 0 then
        GetInst("UIManager"):Close("NewRealNameAuth")
      end
    end
  end
  if GetInst("UIManager"):GetCtrl("IdentityNameAuth", "uiCtrlOpenList") then
    GetInst("UIManager"):Close("IdentityNameAuth")
    if ClientCurGame and ClientCurGame:isInGame() then
      ClientCurGame:setOperateUI(false)
    end
    standReportEvent("19", "ID_CERTIFICATION_TOP", "close", "click")
    ShowPhtoneBindingAwardFrame()
  elseif getglobal("RealNameAuthFrame"):IsShown() then
    getglobal("RealNameAuthFrame"):Hide()
    if ClientCurGame and ClientCurGame:isInGame() then
      ClientCurGame:setOperateUI(false)
    end
    ShowPhtoneBindingAwardFrame()
  end
  if AccountSafetyCheck:MiniAutonymCheckState() then
    if IdentityNameAuthClass.CallBack then
      IdentityNameAuthClass.CallBack()
    end
    print("HideIdentityNameAuthFrame HangUpFlag", IdentityNameAuthClass.HangUpFlag)
    if IdentityNameAuthClass.HangUpFlag and LoginForceRealNameIns then
      LoginForceRealNameIns:NotifyCheckRealNameResult(true)
      IdentityNameAuthClass.HangUpFlag = false
    end
  elseif IdentityNameAuthClass.failCallback then
    IdentityNameAuthClass.failCallback()
  end
  IdentityNameAuthClass.CallBack = nil
  IdentityNameAuthClass.failCallback = nil
  if AccountSafetyCheck:MiniAutonymCheckState() then
    HideMiniLobbyRoomBoxRealNameBtn()
    ActivityRoomRefresh()
    MiniLobbyFrame_ShowFirstRechargeBtn(newfirstrecharge_status)
  end
  IdentityNameAuthClass:SetStatisticsPopupScene(IdentityNameAuthClass.StatisticsPopupScene.none)
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "HideIdentityNameAuthFrame"
  })
end

function IdentityNameAuthFrameIsShow()
  local isShow = 0
  if HasUIFrame("IdentityNameAuth") and getglobal("IdentityNameAuth"):IsShown() then
    isShow = 1
  elseif HasUIFrame("RealNameAuthFrame") and getglobal("RealNameAuthFrame"):IsShown() then
    isShow = 2
  elseif HasUIFrame("NewRealNameAuth") and getglobal("NewRealNameAuth"):IsShown() then
    return 3
  end
  return isShow
end

function UpdateIdentityNameAuthFrame()
  if HasUIFrame("IdentityNameAuth") and getglobal("IdentityNameAuth"):IsShown() then
  elseif not HasUIFrame("RealNameAuthFrame") or getglobal("RealNameAuthFrame"):IsShown() then
  end
end

function CheckIsInclueSymbol(str, stype, tstr)
  if str then
    if not stype or type(stype) ~= "number" then
      stype = 1
    end
    local switch = {
      [1] = function()
        local index, _, rs = string.find(str, "(%p+)")
        if index and 0 < index and rs then
          return true
        end
        return false
      end,
      [2] = function()
        local index, _, rs = string.find(str, "(%c+)")
        if index and 0 < index and rs then
          return true
        end
        return false
      end,
      [3] = function()
        local index, _, rs = string.find(str, "(%s+)")
        if index and 0 < index and rs then
          return true
        end
        return false
      end
    }
    if stype == 1 then
      if switch[1]() or switch[2]() or switch[3]() then
        return true
      end
      return false
    end
  end
  return false
end

RealNameFunc = {
  isShowIdentityNameAuth = function(self, index)
    return self:getAdsType(index) or "B"
  end,
  variable = {},
  curAuthConfig = nil,
  allAuthConfig = nil,
  configTb = nil,
  reset = function(self)
    self.curAuthConfig = nil
    self.allAuthConfig = nil
    self.configTb = nil
  end,
  init = function(self, allData)
    self:reset()
    local uin = AccountManager:getUin()
    local apiId = GetClientInfo():GetAppId()
    local uinAuthConfigJson = getkv(uin .. "_" .. apiId .. "newauth")
    local userTb
    if uinAuthConfigJson then
      local ok, tb = pcall(JSON.decode, JSON, uinAuthConfigJson)
      if ok then
        userTb = tb
      end
    end
    local data = allData and allData.newauthcheck
    if data then
      self.allAuthConfig = {}
      self.allAuthConfig.program = {}
      self.allAuthConfig.setup_ads = {}
      self.allAuthConfig.appid = {}
      for i = 1, 20 do
        local name = "program" .. i
        if data[name] then
          table.insert(self.allAuthConfig.program, data[name])
        end
      end
      local temp = {
        "A",
        "B",
        "C",
        "D",
        "E",
        "F",
        "G",
        "H",
        "I",
        "J",
        "K",
        "L",
        "M",
        "N"
      }
      for i = 1, #temp do
        local name = "setup_ads_" .. temp[i]
        if data[name] then
          self.allAuthConfig.setup_ads[temp[i]] = data[name]
        end
      end
      if data.appid then
        for k, v in pairs(data.appid) do
          if string.find(k, "id_") == 1 then
            local name = string.sub(k, 4)
            table.insert(self.allAuthConfig.appid, name, v)
          end
        end
      end
      local channelTb = self.allAuthConfig.appid[apiId] or self.allAuthConfig.appid[10000]
      userTb = userTb or {}
      if channelTb.time ~= userTb.time or not userTb.program then
        userTb.time = channelTb.time
        local now = AccountManager:getSvrTime()
        local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
        local isFirstDay = false
        if IsSameDay(now, createTime) then
          isFirstDay = true
        end
        local userProgram = isFirstDay and channelTb.newuser or channelTb.exgistuser
        local tb = split(userProgram, ",")
        local random = math.random(0, 100)
        local num = 0
        for _, v in ipairs(tb) do
          local temp = split(v, "-")
          if random < num + tonumber(temp[1]) then
            userTb.program = temp[2]
            break
          else
            num = num + tonumber(temp[1])
          end
        end
        local ok, json = pcall(JSON.encode, JSON, userTb)
        if ok then
          setkv(uin .. "_" .. apiId .. "newauth", json)
        end
      end
      self.curAuthConfig = userTb
    else
      self.curAuthConfig = nil
    end
  end,
  getAdsType = function(self, index)
    self:setTriggerIndex(index)
    if not self.curAuthConfig then
      return
    end
    if not self.configTb then
      self.configTb = {}
      if self.curAuthConfig and self.curAuthConfig.program then
        local i = string.sub(self.curAuthConfig.program, 8)
        local tb = split(self.allAuthConfig.program[tonumber(i)].triggerid, ",")
        for k, v in ipairs(tb) do
          local point = string.find(v, "-")
          self.configTb[tonumber(string.sub(v, 1, point - 1))] = string.sub(v, point + 1)
        end
        return self.configTb[index]
      end
    else
      return self.configTb[index]
    end
    return
  end,
  setTriggerIndex = function(self, index)
    self.curTriggerIndex = index
  end,
  getTriggerIndex = function(self, index)
    return self.curTriggerIndex
  end,
  getTriggerAdsType = function(self)
    return self:getAdsType(self.curTriggerIndex)
  end,
  isUseNewAuth = function(self)
    return ns_version.opennewauth == 1
  end
}
