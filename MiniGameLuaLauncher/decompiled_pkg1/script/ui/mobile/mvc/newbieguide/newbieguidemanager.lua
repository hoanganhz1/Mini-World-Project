local NewbieGuideManagerExt = Class("NewbieGuideManagerExt")
_G.NewbieGuideManagerExt = nil
NewbieGuideManagerExt.NEW_PLAYER_FLAG = 0
NewbieGuideManagerExt.NEW_PLAYER_TYPEID = 1
NewbieGuideManagerExt.FAMILIAR_PLAYER_TYPEID = 2
NewbieGuideManagerExt.VERTERAN_PLAYER_TYPEID = 3
NewbieGuideManagerExt.GUIDE_FLAG_CREATE_MAP = 4
NewbieGuideManagerExt.GUIDE_FLAG_GO_HALL = 5
NewbieGuideManagerExt.GUIDE_FLAG_GO_ALONE = 6
NewbieGuideManagerExt.GUIDE_TEAM_UP = 7
NewbieGuideManagerExt.GUIDE_ROOM_SET = 8
NewbieGuideManagerExt.GUIDE_BE_LOST = 9
NewbieGuideManagerExt.GUIDE_SINGLE_P2P = 11
NewbieGuideManagerExt.GUIDE_AUTO_ADD_RECORD = 12
NewbieGuideManagerExt.GUIDE_TEAM_VOICE = 13
NewbieGuideManagerExt.GUIDE_SOCIAL_SWITCH_BTN = 14
NewbieGuideManagerExt.GUIDE_GAME_HALL_SOCIAL = 15
NewbieGuideManagerExt.GUIDE_IN_SOCIAL_ROOM = 16

function NewbieGuideManagerExt:GetInst()
  if not _G.NewbieGuideManagerExt then
    _G.NewbieGuideManagerExt = ClassList.NewbieGuideManagerExt.instance()
  end
  return _G.NewbieGuideManagerExt
end

function NewbieGuideManagerExt:Init()
  print("=======NewbieGuideManagerExt:Init()=======")
  self.data = {}
  self.data.playerTypeID = NewbieGuideManagerExt.NEW_PLAYER_TYPEID
  self.data.guideFinishFlag = {
    [NewbieGuideManagerExt.GUIDE_FLAG_CREATE_MAP] = false,
    [NewbieGuideManagerExt.GUIDE_FLAG_GO_HALL] = false,
    [NewbieGuideManagerExt.GUIDE_FLAG_GO_ALONE] = false,
    [NewbieGuideManagerExt.GUIDE_TEAM_UP] = false,
    [NewbieGuideManagerExt.GUIDE_ROOM_SET] = false,
    [NewbieGuideManagerExt.GUIDE_BE_LOST] = false,
    [NewbieGuideManagerExt.GUIDE_SINGLE_P2P] = false
  }
  self.data.newPlayerFlag = false
  self.data.switch = false
  self.data.newSwitch = false
  self.data.abSwitchV13 = false
  self.data.abTestCfg = {}
  self.data.skipCreateRole = false
end

function NewbieGuideManagerExt:SetGuideFlagByPos(pos)
  print("SetGuideFlagByPos " .. pos)
  if AccountManager and AccountManager.set_noviceGuideFlag and AccountManager.get_noviceGuideFlag then
    local value = AccountManager:get_noviceGuideFlag()
    value = value or 0
    value = self:SetGuideFlag(value, pos)
    print("SetGuideFlagByPos  value" .. value)
    self:SetNoviceGuideFlag(value)
  end
end

function NewbieGuideManagerExt:SetGuideFlag(value, pos)
  value = value or 0
  value = LuaInterface:bor(value, LuaInterface:lshift(1, pos))
  return value
end

function NewbieGuideManagerExt:ResetGuideFlagByPos(value, pos)
  value = value or 0
  value = LuaInterface:band(value, LuaInterface:bnot(LuaInterface:lshift(1, pos)))
  return value
end

function NewbieGuideManagerExt:PraseNewPlayerData(value)
  value = value or 0
  print("PraseNewPlayerData " .. value)
  self:SetNewPlayer(LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.NEW_PLAYER_FLAG)) ~= 0)
  if LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.NEW_PLAYER_TYPEID)) ~= 0 then
    self:SetPlayerTypeID(NewbieGuideManagerExt.NEW_PLAYER_TYPEID)
  elseif LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.FAMILIAR_PLAYER_TYPEID)) ~= 0 then
    self:SetPlayerTypeID(NewbieGuideManagerExt.FAMILIAR_PLAYER_TYPEID)
  elseif LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.VERTERAN_PLAYER_TYPEID)) ~= 0 then
    self:SetPlayerTypeID(NewbieGuideManagerExt.VERTERAN_PLAYER_TYPEID)
  end
  self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_FLAG_CREATE_MAP, LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.GUIDE_FLAG_CREATE_MAP)) ~= 0)
  self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_FLAG_GO_HALL, LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.GUIDE_FLAG_GO_HALL)) ~= 0)
  self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_FLAG_GO_ALONE, LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.GUIDE_FLAG_GO_ALONE)) ~= 0)
  self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_TEAM_UP, LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.GUIDE_TEAM_UP)) ~= 0)
  self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_ROOM_SET, LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.GUIDE_ROOM_SET)) ~= 0)
  self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_BE_LOST, LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.GUIDE_BE_LOST)) ~= 0)
  self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_SINGLE_P2P, LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.GUIDE_SINGLE_P2P)) ~= 0)
  self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_AUTO_ADD_RECORD, LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.GUIDE_AUTO_ADD_RECORD)) ~= 0)
  self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_TEAM_VOICE, LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.GUIDE_TEAM_VOICE)) ~= 0)
  self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_SOCIAL_SWITCH_BTN, LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.GUIDE_SOCIAL_SWITCH_BTN)) ~= 0)
  self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_GAME_HALL_SOCIAL, LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.GUIDE_GAME_HALL_SOCIAL)) ~= 0)
  self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_IN_SOCIAL_ROOM, LuaInterface:band(value, LuaInterface:lshift(1, NewbieGuideManagerExt.GUIDE_IN_SOCIAL_ROOM)) ~= 0)
end

function NewbieGuideManagerExt:SetNoviceGuideFlag(value)
  if AccountManager and AccountManager.set_noviceGuideFlag then
    threadpool:work(function()
      for i = 1, 3 do
        local code = AccountManager:set_noviceGuideFlag(value)
        print("SetNoviceGuideFlag value", value)
        print("SetNoviceGuideFlag code", code)
        print("SetNoviceGuideFlag maxSetNum", maxSetNum)
        if code == 0 then
          break
        end
        threadpool:wait(0.1)
      end
    end)
  end
end

function NewbieGuideManagerExt:IsABSwitch0628()
  return self.data.abSwitch0628 or true
end

function NewbieGuideManagerExt:SetABSwitch0628(switch)
  self.data.abSwitch0628 = switch
end

function NewbieGuideManagerExt:IsABSwitchV13()
  return self.data.abSwitchV13
end

function NewbieGuideManagerExt:SetABSwitchV13(switch)
  self.data.abSwitchV13 = switch
end

function NewbieGuideManagerExt:IsSwitch()
  return self.data.switch
end

function NewbieGuideManagerExt:SetSwitch(switch)
  self.data.switch = switch
end

function NewbieGuideManagerExt:IsNewSwitch()
  return self.data.newSwitch
end

function NewbieGuideManagerExt:SetNewSwitch(switch)
  self.data.newSwitch = switch
end

function NewbieGuideManagerExt:IsNewPlayer()
  return self.data.newPlayerFlag
end

function NewbieGuideManagerExt:SetNewPlayer(newPlayer)
  self.data.newPlayerFlag = newPlayer
end

function NewbieGuideManagerExt:GetPlayerTypeID()
  return self.data.playerTypeID
end

function NewbieGuideManagerExt:SetPlayerTypeID(playType)
  self.data.playerTypeID = playType
end

function NewbieGuideManagerExt:SetGuideFinishFlag(key, value)
  self.data.guideFinishFlag[key] = value
end

function NewbieGuideManagerExt:GetGuideFinishFlag(key)
  return self.data.guideFinishFlag[key]
end

function NewbieGuideManagerExt:isInGaming()
  return ClientCurGame:isInGame()
end

function NewbieGuideManagerExt:SetSkipCreateRole(value)
  self.data.skipCreateRole = value
end

function NewbieGuideManagerExt:CheckShowOnlineHallGuide()
  local bShow = false
  if not self:GetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_FLAG_GO_HALL) and not IsUserOuterChecker(AccountManager:getUin()) then
    bShow = true
  end
  return bShow
end

function NewbieGuideManagerExt:CheckShowMapCreateGuide()
  if not self:GetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_FLAG_CREATE_MAP) then
    self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_FLAG_CREATE_MAP, true)
    self:SetGuideFlagByPos(NewbieGuideManagerExt.GUIDE_FLAG_CREATE_MAP)
  end
  return false
end

function NewbieGuideManagerExt:CheckShowCreateRoleGuide()
  local bShow = false
  if self:IsABSwitchV13() and not self:GetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_FLAG_GO_ALONE) and self:GetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_BE_LOST) then
    bShow = true
  end
  return bShow
end

function NewbieGuideManagerExt:GetNoviceGuideSkinCfg()
  local novice_guide_skin = {}
  if ns_shop_config2 and ns_shop_config2.novice_guide_skin and type(ns_shop_config2.novice_guide_skin) == "table" then
    novice_guide_skin = ns_shop_config2.novice_guide_skin
  end
  return novice_guide_skin
end

function NewbieGuideManagerExt:CheckPlayerCanGetPlaySkinSwitch()
  local bShow = false
  local novice_guide_skin = self:GetNoviceGuideSkinCfg() or {}
  print("novice_guide_skin", novice_guide_skin)
  if self:IsSwitch() and novice_guide_skin.isenable and novice_guide_skin.isenable == 1 and self:GetPlaySkinSwitchByPlayerType(novice_guide_skin) then
    bShow = true
  end
  return bShow
end

function NewbieGuideManagerExt:GetPlaySkinSwitchByPlayerType(noviceGuideSkin)
  local bSwitch = false
  noviceGuideSkin = noviceGuideSkin or {}
  if self:GetPlayerTypeID() == NewbieGuideManagerExt.NEW_PLAYER_TYPEID and noviceGuideSkin.newuser_isopen and noviceGuideSkin.newuser_isopen == 1 then
    bSwitch = true
  elseif self:GetPlayerTypeID() == NewbieGuideManagerExt.FAMILIAR_PLAYER_TYPEID and noviceGuideSkin.familiar_isopen and noviceGuideSkin.familiar_isopen == 1 then
    bSwitch = true
  elseif self:GetPlayerTypeID() == NewbieGuideManagerExt.VERTERAN_PLAYER_TYPEID and noviceGuideSkin.olduser_isopen and noviceGuideSkin.olduser_isopen == 1 then
    bSwitch = true
  end
  return bSwitch
end

function NewbieGuideManagerExt:InitAbTestFlag(forceCfg, callback)
  print("NewbieGuideManagerExt:InitAbTestFlag start")
end

function NewbieGuideManagerExt:InitAbTestCfg(forceCfg, callback)
  local TempForceCfg = false
  if forceCfg then
    TempForceCfg = true
  end
  if TempForceCfg or self.data.abTestCfg and next(self.data.abTestCfg) == nil then
    ShowLoadLoopFrame(true, "NewbieGuideManagerExt:InitAbTestCfg")
    local code, ret = self:RequestNewAbTestCfg()
    local retC = JSON:decode(ret)
    if retC and retC.code == ErrorCode.OK then
      self.data.abTestCfg = retC.data
    end
    ShowLoadLoopFrame(false)
  end
  local bHit = self:AB_Test_Hit("new_user_guide", self.data.abTestCfg)
  self:SetABSwitch0628(bHit)
  local bHit = false
  self:SetABSwitchV13(bHit)
  if callback then
    callback()
  end
  print("InitAbTestFlag InitAbTestCfg", self.data.abTestCfg)
end

function NewbieGuideManagerExt:RequestNewAbTestCfg()
  local url = g_http_root .. "miniw/ab_test?act=ab_test_device_all&" .. http_getS1GuardMap("ab_test_device_all")
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = 3
  local seq = gen_gid()
  ns_http.func.rpc_string_raw_ex(url, function(ret)
    threadpool:notify(seq, ErrorCode.OK, ret)
  end, nil, nil, true)
  return threadpool:wait(seq, timeout)
end

function NewbieGuideManagerExt:AB_Test_Hit(key, cfg)
  local hitTable = cfg or {}
  for _, v in ipairs(hitTable) do
    if v.type == "exp" and v.key == key then
      return true
    end
  end
  return false
end

function NewbieGuideManagerExt:InitFirstNoviceFlag()
  local isSuccess = false
  print("=======NewbieGuideManagerExt:InitFirstNoviceFlag()=======")
  if AccountManager and AccountManager.set_noviceGuideFlag then
    print("=======NewbieGuideManagerExt:InitFirstNoviceFlag() in =======")
    isSuccess = true
    self:SetNewPlayer(true)
  else
    self:SetNewPlayer(false)
  end
  return isSuccess
end

function NewbieGuideManagerExt:InitPlayerNoviceFlagData()
  local isSuccess = false
  print("=======NewbieGuideManagerExt:InitPlayerNoviceFlagData()=======")
  if AccountManager and AccountManager.get_noviceGuideFlag then
    print("InitPlayerNoviceFlagData value", value)
    isSuccess = true
    local value = AccountManager:get_noviceGuideFlag()
    self:PraseNewPlayerData(value)
  else
    self:SetNewPlayer(false)
  end
  return isSuccess
end

function NewbieGuideManagerExt:HideAllGuide()
  if GetInst("UIManager"):GetCtrl("NewbieOlineHall") then
    GetInst("UIManager"):GetCtrl("NewbieOlineHall"):DelAllGuide()
  end
end

function NewbieGuideManagerExt:StartCreateRole(callback)
end

function NewbieGuideManagerExt:DelayReportAgreePolicyData()
  threadpool:delay(2, function()
    standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CONTAINER", "-", "view")
    standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CONTAINER", "LicenseAndServiceAgreement", "view")
    standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CONTAINER", "PrivacyPolicy", "view")
    standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CONTAINER", "Cancle", "view")
    standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CONTAINER", "Agree", "view")
  end)
end

function NewbieGuideManagerExt:InitSensitiveWords()
  if not FilterMgr.isAddString then
    threadpool:delay(3, function()
      FilterMgr.AddStringToClient()
    end)
  end
end

function NewbieGuideManagerExt:StartOnlineHallMapGuide()
  local bShow = false
  if self:CheckShowOnlineHallGuide() then
    if GetInst("UIManager"):GetCtrl("NewbieOlineHall") then
      bShow = true
      GetInst("UIManager"):GetCtrl("NewbieOlineHall"):CheckShowOnlineHallView()
    else
      bShow = true
      GetInst("UIManager"):Open("NewbieOlineHall")
      GetInst("UIManager"):GetCtrl("NewbieOlineHall"):CheckShowOnlineHallView()
    end
  end
  return bShow
end

function NewbieGuideManagerExt:DelAllGuide()
  if GetInst("UIManager"):GetCtrl("NewbieOlineHall") then
    GetInst("UIManager"):GetCtrl("NewbieOlineHall"):DelAllGuide()
  end
end

function NewbieGuideManagerExt:CloseRecommendMapAndMark()
  local bShow = false
  if self:CheckShowOnlineHallGuide() and GetInst("UIManager"):GetCtrl("NewbieOlineHall") then
    bShow = true
    GetInst("UIManager"):GetCtrl("NewbieOlineHall"):CloseRecommendMapView()
  end
  return bShow
end

function NewbieGuideManagerExt:StartShowMapCreateHelp()
  if not self:GetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_FLAG_CREATE_MAP) then
    self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_FLAG_CREATE_MAP, true)
    self:SetGuideFlagByPos(NewbieGuideManagerExt.GUIDE_FLAG_CREATE_MAP)
  end
  return false
end

function NewbieGuideManagerExt:StartGoInGame(param)
  if param and param.IsFromSelectPage then
    GetInst("UserTaskInterface"):SetNewbieGuideStatu(1)
  end
  ShowLoadLoopFrame(true, "NewbieGuideManagerExt:StartGoInGame")
  if not self:IsSwitch() then
    self:EnterNewPlayerGuideWorld()
  elseif self:CheckShowCreateRoleGuide() then
    if EnterMainMenuInfo then
      SetEnterMainMenuBy("")
    end
    self:EnterNewPlayerGuideWorld()
  else
    self:DirectGoLobby(param)
  end
  if GetClientInfo():isAndroid() and (GetClientInfo():GetAppId() == 52 or GetClientInfo():GetAppId() == 29) then
    local uin = AccountManager:getUin()
    local nickname = AccountManager:getNickName()
    InvocationBuilder():debug(true):setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("createRole"):addString(tostring(uin)):addString(tostring(nickname)):build():invokeStatic()
  end
  ShowLoadLoopFrame(false)
end

function NewbieGuideManagerExt:DirectGoLobby(param)
  if not AccountManager:getNoviceGuideState("noviceteach") and GetClientInfo():isMobile() then
    AccountManager:setNoviceGuideState("noviceteach", true)
  end
  if self:IsSwitch() then
    GameUIGuideStep = 4
    SetGuideStep(7)
  end
  ShowMiniLobby()
  if param and param.IsFromSelectPage and param.PlayerTypeID == NewbieGuideManagerExt.VERTERAN_PLAYER_TYPEID then
    threadpool:work(function()
      threadpool:wait(0.1)
      GetInst("UserTaskInterface"):UserTaskReFresh(true)
    end)
  end
end

function NewbieGuideManagerExt:EnterNewPlayerGuideWorld()
  NewbieGuideManagerExt.needOpenRewardV13 = true
  GetInst("UserTaskInterface"):SetNewbieGuideStatu(0)
  getglobal("GuideTipsFrame"):Hide()
  local mapid = self:IsABSwitchV13() == true and NewbieWorldId2 or NewbieWorldId
  if AccountManager:requestEnterWorld(mapid) then
    StatisticsTools:gameEvent("EnterSurviveWNum")
    ShowLoadingFrame()
  else
    self:DirectGoLobby()
  end
  GoogleAnalytics:CreatePostBuilder():SetCategory("pc410"):SetAction("enter_novice_map"):Post()
  IsFirstEnterNoviceGuide = true
  if GetClientInfo():GetAppId() == 345 or GetClientInfo():GetAppId() == 346 or Android:IsBlockArt() then
    StatisticsTools:appsFlyer("tutorial")
  end
  GameUIGuideStep = 1
  SetGuideStep(1)
  HideIdentityNameAuthFrame()
end

function NewbieGuideManagerExt:RequestSelectSkinPlay()
  return false
end

function NewbieGuideManagerExt:RequestPlaySkinStatus()
  local httpUrl = g_http_root
  if 0 == get_game_env() then
    httpUrl = ClientUrl:GetUrlString("HttpMiniSheQu", "")
  end
  local url = httpUrl .. "miniw/business?"
  local reqParams = {
    act = "novice_guide_statusreport",
    status = 1
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = 3
  local seq = gen_gid()
  ns_http.func.rpc_string_business(url, function(ret)
    threadpool:notify(seq, ErrorCode.OK, ret)
  end, nil, nil)
  return threadpool:wait(seq, timeout)
end

function NewbieGuideManagerExt:StartSelectSkinPlay()
  GetInst("UIManager"):Open("NewbieSkinTryPlay", {
    skins = self:GetNoviceGuideSkinCfg().skins or {},
    isNewPlayerType = self:GetPlayerTypeID() == NewbieGuideManagerExt.NEW_PLAYER_TYPEID
  })
  GetInst("UIManager"):GetCtrl("NewbieSkinTryPlay"):SetCloseCallbackFunc(function(giveup)
    if NewbieGuideManagerExt and NewbieGuideManagerExt:IsNewSwitch() then
      NewbieGuideManagerExt:StartGoInGame({
        IsFromSelectPage = true,
        PlayerTypeID = NewbieGuideManagerExt:GetPlayerTypeID()
      })
    elseif NewbieGuideManagerExt:GetPlayerTypeID() == NewbieGuideManagerExt.NEW_PLAYER_TYPEID then
      GoToMainMenu()
    else
      NewbieGuideManagerExt:StartGoInGame({
        IsFromSelectPage = true,
        PlayerTypeID = NewbieGuideManagerExt:GetPlayerTypeID()
      })
    end
  end)
end

NewbieGuideManagerExt.needOpenRewardV13 = nil

function NewbieGuideManagerExt:openGuideRewardV13()
  GetInst("ActivityPopupManager"):InsertActivity(1, function()
    GetInst("MiniUIManager"):OpenUI("newbie_reward_v13", "miniui/miniworld/newbie_reward_v13", "newbie_reward_v13AutoGen")
  end)
end

function NewbieGuideManagerExt:openBeLostV13()
  GetInst("MiniUIManager"):OpenUI("newbie_beLost_v13", "miniui/miniworld/newbie_reward_v13", "newbie_beLost_v13AutoGen")
end

function NewbieGuideManagerExt:OldCreateRole(callback)
  if callback then
    callback()
  end
  if GetInst("mainDataMgr"):GetSwitch() then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_hpm_common",
      "miniui/miniworld/c_hpm_guide"
    })
    GetInst("MiniUIManager"):OpenUI("main_createrole", "miniui/miniworld/hpm_guide", "main_createroleAutoGen")
  else
    GetInst("UIManager"):Open("NewbieCreateRole")
    GetInst("UIManager"):GetCtrl("NewbieCreateRole"):SetSelPlayerTypeFunc(function(selPlayerType)
      GetInst("UIManager"):GetCtrl("NewbieCreateRole"):CloseView()
      if ClientCurGame and ClientCurGame.unloadBGWorld ~= nil then
        ClientCurGame:unloadBGWorld()
      end
      GetInst("UserTaskInterface"):SetNewbieGuideStatu(1)
      if self:IsABSwitchV13() then
        SetGuideStep(7)
        self:DirectGoLobby()
      else
        self:DirectGoLobby()
      end
    end)
  end
end

function NewbieGuideManagerExt:DeleteCreateRole()
  local nickname = GetRandomNameFilter()
  local createSuccessFlag, code = AccountManager:requestModifyRole(nickname, 0, 0)
  if createSuccessFlag then
    if GetInst("MiniUIManager"):GetUI("MiniUIHomepageMain") then
      GetInst("MiniUIManager"):CloseUI("MiniUIHomepageMain", true)
    end
    local model = AccountManager:getRoleModel()
    local selModel = 2
    if model == selModel then
      AccountManager:useRoleModel(0)
    end
    AccountManager:useRoleModel(selModel)
    if gIsSingleGame then
      local uin = AccountManager:getUin()
      local nickName = AccountManager:getNickName()
      StatisticsTools:chooseRole(2, nickName, uin)
      readStatisticsData()
      StatisticsTools:gameEvent("EnterLobby")
      local GoogleAnalytics = _G.GoogleAnalytics
      GoogleAnalytics:CreatePostBuilder():SetAction(GoogleAnalytics.Actions.CREATE_ROLE):Post()
    end
    t_exhibition.net_ok = true
    WWW_setPlayerGender(0)
    t_exhibition.net_ok = false
    StatisticsTools:send(true, true)
    if IsEnableNewBindLogin and IsEnableNewBindLogin() then
      LoginChannelBindMgr:SetNickNameForUin(AccountManager:getUin(), nickname)
    end
    LoginManager:ReportRegist3701StandData("NEWPLAYER_NAME_CANTAINER", "Next", "reg_success", reportData)
    if self.data.skipCreateRole then
      SetGuideStep(7)
      NewbieGuideManagerExt:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_FLAG_GO_HALL, true)
      NewbieGuideManagerExt:SetGuideFlagByPos(NewbieGuideManagerExt.GUIDE_FLAG_GO_HALL)
    end
    GetInst("UserTaskInterface"):SetNewbieGuideStatu(1)
    if self:IsABSwitchV13() then
      SetGuideStep(7)
      self:DirectGoLobby()
    else
      self:DirectGoLobby()
    end
  else
    StatisticsTools:gameEvent("EnterLobbyFail")
    StatisticsTools:send(true, true)
    ShowGameTips(GetS(583), 3)
    LoginManager:ReportRegist3701StandData("NEWPLAYER_NAME_CANTAINER", "Next", "reg_failed", reportData)
  end
end

function NewbieGuideManagerExt:SetGuideAutoAddRecordFinish()
  self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_AUTO_ADD_RECORD, true)
  self:SetGuideFlagByPos(NewbieGuideManagerExt.GUIDE_AUTO_ADD_RECORD)
end

function NewbieGuideManagerExt:SetGuideTeamVoiceFinish()
  self:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_TEAM_VOICE, true)
  self:SetGuideFlagByPos(NewbieGuideManagerExt.GUIDE_TEAM_VOICE)
end

function NewbieGuideManagerExt:openNewbieGameHallGuide(param)
  GetInst("MiniUIManager"):OpenUI("NewbieGameHallGuide", "miniui/miniworld/NewbieMapType", "NewbieGameHallGuideAutoGen", param)
end

function NewbieGuideManagerExt:openNewbieMapTypeFrame(param)
  GetInst("MiniUIManager"):OpenUI("NewbieMapType", "miniui/miniworld/NewbieMapType", "NewbieMapTypeAutoGen", param)
end

function NewbieGuideManagerExt:initConfig(call_back)
  if NewbieGuideManagerExt.newbieCfg0628 then
    if type(call_back) == "function" then
      call_back(NewbieGuideManagerExt.newbieCfg0628)
    end
    return
  end
  local newbieCfg = GetInst("VisualCfgMgr"):GetCfg("NewbieGuide0628")
  if not newbieCfg then
    GetInst("VisualCfgMgr"):ReqCfg("NewbieGuide0628", function(code, configValue)
      if code == ErrorCode.OK then
        for i = #configValue.list_mapType, 1, -1 do
          if not configValue.list_mapType[i].isUse then
            table.remove(configValue.list_mapType, i)
          end
        end
        NewbieGuideManagerExt.newbieCfg0628 = copy_table(configValue)
        call_back(NewbieGuideManagerExt.newbieCfg0628)
      end
    end)
  else
    NewbieGuideManagerExt.newbieCfg0628 = copy_table(newbieCfg)
    if type(call_back) == "function" then
      call_back(NewbieGuideManagerExt.newbieCfg0628)
    end
  end
end

NewbieGuideManagerExt:GetInst()
