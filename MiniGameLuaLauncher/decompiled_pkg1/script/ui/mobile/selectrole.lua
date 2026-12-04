SelectRoleIndex = -1
RoleNickName = ""
GameUIGuideStep = 0
local InputRoleBtnEabled = true
local t_RoleBindId = {2, 3}
local t_PlayerIndices = {
  {
    index = 1,
    roleName = "player02xiaonanhai"
  },
  {
    index = 7,
    roleName = "player08xiaonvhai"
  }
}
local t_RoleInfo = {
  {
    nameId = 538,
    desc = "    \229\142\159\229\144\141\229\183\180\230\137\142\194\183\233\187\145\239\188\140\228\187\142\229\176\143\231\148\159\230\180\187\229\156\168\229\142\159\229\167\139\233\131\168\232\144\189\239\188\140\230\139\165\230\156\137\232\190\131\229\188\186\231\154\132\231\148\159\229\173\152\232\131\189\229\138\155",
    effectId = 1103
  },
  {
    nameId = 584,
    desc = "\t\229\166\174\229\166\174\230\152\175\229\183\180\230\137\142\231\154\132\229\166\185\229\166\185\239\188\140\229\191\131\229\156\176\229\150\132\232\137\175\239\188\140\229\150\156\230\172\162\229\164\167\232\135\170\231\132\182\231\154\132\232\138\177\232\138\177\232\141\137\232\141\137",
    effectId = 1104
  }
}

function SelectRoleFrame_OnLoad()
  local SelectRoleView = getglobal("SelectRoleView")
  SelectRoleView:setCameraWidthFov(30)
  SelectRoleView:setCameraLookAt(0, 220, -1200, 0, 128, 0)
  SelectRoleView:setActorPosition(-220, 0, -320)
  local env_ = get_game_env()
  if env_ == 1 or env_ == 10 or env_ == 11 then
    getglobal("SelectRoleFrameBirthSelect"):Show()
  end
end

function SelectRoleFrame_OnEvent()
end

function PopLockScreenMessageBoxAsRegOverLoad()
  local isneedCheck = check_apiid_ver_conditions(ns_version.check_reg_overload)
  if isneedCheck then
    MessageBox(14, GetS(35500))
    _G.IgnoreEsc = true
  end
end

function SelectRoleFrame_OnShow()
  StatisticsTools:reportFirebaseAnalytic("create_role", nil)
  standReportEvent("36", "tech_reg_page", "", "page_show", {
    standby1 = {
      page = 1,
      adid = MINIW__GetIDFA and MINIW__GetIDFA() or ""
    }
  })
  ShowOverseaPolisyFrame()
  GetIWorldConfig():setGameData("physxparam", 0)
  DebugMgr:setRenderInfoPhysx(false)
  local isLoadBgWorld = false
  threadpool:work(function()
    while not isLoadBgWorld do
      if ClientCurGame then
        ClientCurGame:loadBGWorld()
        isLoadBgWorld = true
      end
      threadpool:wait(0.1)
    end
  end)
  getglobal("InputRoleNameFrame"):Show()
  InputRoleNameFrameRandomBtn_OnClick()
  local SelectRoleView = getglobal("SelectRoleView")
  for i = 1, 2 do
    local player = UIActorBodyManager:getRoleBody(t_PlayerIndices[i].index)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      SelectRoleView:attachActorBody(player, i - 1)
    else
      player:attachUIModelView(SelectRoleView, i - 1)
    end
    SelectRoleView:bindActorToAnchor(t_RoleBindId[i], i - 1)
    SelectRoleView:playActorAnim(100100, i - 1)
  end
  SelectRoleView:playEffect(1038, 0)
  SelectRoleView:playEffect(1038, 1)
  CurSelectIndex = 0
  SelectRoleIndex = 0
  SelectRoleView:playActorAnim(100108, SelectRoleIndex)
  SelectRoleView:setActorCollide(false, SelectRoleIndex)
  SelectRoleView:setActorScale(1.4, 1.4, 1.4, SelectRoleIndex)
  SelectRoleView:playEffect(t_RoleInfo[SelectRoleIndex + 1].effectId, SelectRoleIndex)
  if not FilterMgr.isAddString then
    threadpool:delay(3, function()
      FilterMgr.AddStringToClient()
    end)
  end
  threadpool:delay(2, function()
    DelayReportStandData()
  end)
end

local CurSelectIndex = -1

function SelectRoleFrame_OnMouseDown()
  local SelectRoleView = getglobal("SelectRoleView")
  local index = SelectRoleView:getActorOnScreenPoint(GetCursorPosX(), GetCursorPosY())
  if index ~= -1 then
    CurSelectIndex = index
    SelectRoleView:setActorScale(1, 1, 1, CurSelectIndex)
  end
end

function SelectRoleFrame_OnMouseUp()
  if CurSelectIndex ~= -1 then
    local SelectRoleView = getglobal("SelectRoleView")
    if SelectRoleIndex ~= -1 then
      SelectRoleView:playActorAnim(100100, SelectRoleIndex)
      SelectRoleView:setActorCollide(true, SelectRoleIndex)
      SelectRoleView:setActorScale(1, 1, 1, SelectRoleIndex)
      SelectRoleView:stopEffect(t_RoleInfo[SelectRoleIndex + 1].effectId, SelectRoleIndex)
      SelectRoleView:playEffect(1038, SelectRoleIndex)
    end
    SelectRoleIndex = CurSelectIndex
    SelectRoleView:playActorAnim(100108, SelectRoleIndex)
    SelectRoleView:setActorCollide(false, SelectRoleIndex)
    SelectRoleView:setActorScale(1.4, 1.4, 1.4, SelectRoleIndex)
    CurSelectIndex = -1
    SelectRoleView:stopEffect(1038, SelectRoleIndex)
    SelectRoleView:playEffect(t_RoleInfo[SelectRoleIndex + 1].effectId, SelectRoleIndex)
    if SelectRoleIndex == 0 then
      standReportEvent("37", "NEWPLAYER_ROLECHOOSE", "Switch", "click", {standby1 = "kaka"})
    else
      standReportEvent("37", "NEWPLAYER_ROLECHOOSE", "Switch", "click", {standby1 = "nini"})
    end
  end
end

function SelectRoleFrame_OnHide()
  DebugMgr:setRenderInfoPhysx(true)
  GetIWorldConfig():setGameData("physxparam", 1)
  local SelectRoleView = getglobal("SelectRoleView")
  if SelectRoleIndex ~= -1 then
    SelectRoleView:setActorScale(1, 1, 1, SelectRoleIndex)
    SelectRoleView:stopEffect(t_RoleInfo[SelectRoleIndex + 1].effectId, SelectRoleIndex)
  end
  SelectRoleView:stopEffect(1038, 0)
  SelectRoleView:stopEffect(1038, 1)
  if ClientCurGame and ClientCurGame.unloadBGWorld ~= nil then
    ClientCurGame:unloadBGWorld()
  end
end

function EnterLobby()
  if not AccountManager:getNoviceGuideState("noviceteach") and GetClientInfo():isMobile() then
    AccountManager:setNoviceGuideState("noviceteach", true)
  end
  getglobal("SelectRoleFrame"):Hide()
  ShowMiniLobby()
end

function SelectRoleFrameSkipNextBtn_OnClick()
  if AccountManager:requestEnterWorld(NewbieWorldId) then
    StatisticsTools:gameEvent("EnterSurviveWNum")
    getglobal("SelectRoleFrame"):Hide()
    ShowLoadingFrame()
  else
    ShowMiniLobby()
  end
end

local isTrueModify = false

function InputRoleNameFrame_OnShow()
  InputRoleNameFrameRandomBtn_OnClick()
end

function InputRoleNameFrameNameEdit_OnFocusGained()
  if not isTrueModify then
    isTrueModify = true
    StatisticsTools:gameEvent("ModifyName", AccountManager:getUin())
  end
end

function InputRoleNameFrameNameEdit_OnFocusLost()
end

function InputRoleNameFrameNameEdit_OnEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
  InputRoleNameFrameOkBtn_OnClick()
end

function InputRoleNameFrameNameEdit_OnClick()
  print("InputRoleNameFrameNameEdit_OnClick:")
  standReportEvent("37", "NEWPLAYER_NAME_CANTAINER", "InputName", "click")
  if FunctionLimitCtrl:IsNormalBtnClick(FunctionType.RSET_NICKNAME) then
  else
    return
  end
end

function InputRoleNameFrameOkBtn_OnClick()
  print("reportFirebaseAnalytic create_role_click")
  StatisticsTools:reportFirebaseAnalytic("create_role_click", nil)
  standReportEvent("37", "NEWPLAYER_NAME_CANTAINER", "Enter", "click", {
    standby1 = (ClientCurGame:getSelectRoleIndex() == 0 and {"kaka"} or {"nini"})[1],
    standby2 = getglobal("SelectRoleFrameBirthSelectMonthTitleName"):GetText() .. "_" .. getglobal("SelectRoleFrameBirthSelectYearTitleName"):GetText()
  })
  ReportEventToAppsFlyer("37", "NEWPLAYER_NAME_CANTAINER", "Enter", "click")
  if InputRoleBtnEabled == false then
    return
  end
  InputRoleBtnEabled = false
  local nameText = getglobal("InputRoleNameFrameNameEdit"):GetText()
  if CheckFilterString(nameText) then
    InputRoleBtnEabled = true
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, ClientCurGame:getSelectRoleIndex() + 1, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    return
  end
  if GetClientInfo():getApiId() < 300 and string.find(nameText, "%s") then
    ShowGameTips(GetS(20663), 3)
    InputRoleBtnEabled = true
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, ClientCurGame:getSelectRoleIndex() + 1, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    return
  end
  if string.find(nameText, "#") then
    ShowGameTips(GetS(121), 3)
    InputRoleBtnEabled = true
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, ClientCurGame:getSelectRoleIndex() + 1, GetClientInfo():isFirstEnterGame() and 1 or 2, get_game_lang())
    StatisticsTools:send(true, true)
    return
  end
  if nameText == "" then
    ShowGameTips(GetS(45), 3)
    InputRoleBtnEabled = true
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, ClientCurGame:getSelectRoleIndex() + 1, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    return
  end
  local i = ClientCurGame:getSelectRoleIndex()
  if i < 0 then
    ShowGameTips(GetS(89), 3)
    InputRoleBtnEabled = true
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, ClientCurGame:getSelectRoleIndex() + 1, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    return
  end
  local user_birth = {year = 0, month = 0}
  local index = 0
  local month_number = {
    "$4850",
    GetS(4851),
    GetS(4852),
    GetS(4853),
    GetS(4854),
    GetS(4855),
    GetS(4856),
    GetS(4857),
    GetS(4858),
    GetS(4859),
    GetS(4860),
    GetS(4861)
  }
  local user_month = getglobal("SelectRoleFrameBirthSelectMonthTitleName"):GetText()
  local user_year = getglobal("SelectRoleFrameBirthSelectYearTitleName"):GetText()
  local env_ = get_game_env()
  if not gIsSingleGame and (env_ == 1 or env_ == 10 or env_ == 11) then
    if user_month == GetS(4844) or user_year == GetS(4843) then
      local duration = 0.5
      local interval = 0.25
      if not AnimMgr.playing or next(AnimMgr.playing) == nil then
        AnimMgr:playBlink("SelectRoleFrameBirthSelectYearTitle", duration, interval)
        AnimMgr:playBlink("SelectRoleFrameBirthSelectMonthTitle", duration, interval)
      end
      InputRoleBtnEabled = true
      statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, ClientCurGame:getSelectRoleIndex() + 1, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
      StatisticsTools:send(true, true)
      return
    else
      for i = 1, 12 do
        if month_number[i] == user_month then
          index = i
          break
        end
      end
      local u_year = tonumber(user_year)
      if u_year == nil then
        user_birth.year = tonumber(os.date("%Y") - 39)
      else
        user_birth.year = u_year
      end
      user_birth.month = tonumber(index)
      if AccountManager.set_user_birthday then
        ShowNoTransparentLoadLoop()
        AccountManager:set_user_birthday(user_birth)
        HideNoTransparentLoadLoop()
      end
    end
  end
  SelectRoleIndex = i
  local result = AccountManager:requestModifyRole(nameText, t_PlayerIndices[SelectRoleIndex + 1].index + 1, 0)
  if result then
    print("reportFirebaseAnalytic create_role_click_success")
    ReportFirstCreateRoleEventToAppFlyer()
    if gIsSingleGame then
      local uin = AccountManager:getUin()
      local nickName = AccountManager:getNickName()
      StatisticsTools:chooseRole(t_PlayerIndices[SelectRoleIndex + 1].roleName, nickName, uin)
      readStatisticsData()
      StatisticsTools:gameEvent("EnterLobby")
      local GoogleAnalytics = _G.GoogleAnalytics
      GoogleAnalytics:CreatePostBuilder():SetAction(GoogleAnalytics.Actions.CREATE_ROLE):Post()
    end
    OldPlayerBtn_OnClick()
    statisticsGameEventNew(982, GetClientInfo():getDeviceID(), GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 1, ClientCurGame:getSelectRoleIndex() + 1, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    standReportEvent("36", "tech_reg_page", "", "reg_success")
    StatisticsTools:reportFirebaseAnalytic("create_role_click_success", nil)
  else
    StatisticsTools:gameEvent("EnterLobbyFail")
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, ClientCurGame:getSelectRoleIndex() + 1, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    ShowGameTips(GetS(583), 3)
    if IsStandAloneMode() then
      ChangeStandAloneMode(true)
      StandeModeCreateRoleEnterGame()
    end
    standReportEvent("36", "tech_reg_page", "", "reg_failed", {
      standby1 = {
        page = 1,
        fail_msg = "create role fail"
      }
    })
  end
  InputRoleBtnEabled = true
end

function SelectRoleFrameOldNewPlayerFrame_OnShow()
  standReportEvent("37", "NEWPLAYER_TYPECHOOSE", nil, "view")
  getglobal("SelectRoleFrameOldNewPlayerFrameNewPlayerBtnDesc"):SetText(GetS(35404), 61, 69, 70)
  standReportEvent("37", "NEWPLAYER_TYPECHOOSE", "New", "view")
  getglobal("SelectRoleFrameOldNewPlayerFrameOldPlayerBtnDesc"):SetText(GetS(35406), 61, 69, 70)
  standReportEvent("37", "NEWPLAYER_TYPECHOOSE", "Old", "view")
end

function EnterGuideWorld()
  getglobal("GuideTipsFrame"):Hide()
  SelectRoleFrameSkipNextBtn_OnClick()
  GoogleAnalytics:CreatePostBuilder():SetCategory("pc410"):SetAction("enter_novice_map"):Post()
  SetIsGuideMode(true)
  IsFirstEnterNoviceGuide = true
  if GetClientInfo():getApiId() == 345 or GetClientInfo():getApiId() == 346 or Android:IsBlockArt() then
    StatisticsTools:appsFlyer("tutorial")
  end
  GameUIGuideStep = 1
  SetGuideStep(1)
  HideIdentityNameAuthFrame()
  if GetClientInfo():getApiId() == 52 then
    local uin = AccountManager:getUin()
    local nickname = AccountManager:getNickName()
    InvocationBuilder():debug(true):setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("createRole"):addString(tostring(uin)):addString(tostring(nickname)):build():invokeStatic()
  end
end

local isShowLobby = false

function SetIsShowLobby(flag)
  DebugGuideLog("\232\174\190\231\189\174OldPlayerBtn_OnClick\230\160\135\232\174\176\228\189\141 flag=", flag)
  isShowLobby = flag
end

function GetIsShowLobby()
  return isShowLobby
end

function InputRoleNameFrameRandomBtn_OnClick()
  local nickname = DefMgr:getRandomName(0)
  getglobal("InputRoleNameFrameNameEdit"):SetText(nickname)
  standReportEvent("37", "NEWPLAYER_NAME_CANTAINER", "RandomName", "click")
end

function New_BirthSelect_OnLoad(...)
  getglobal("SelectRoleFrameBirthSelectTitle"):SetText(GetS(4840))
  local name1 = "SelectRoleFrameBirthSelectMonthListM"
  local name2 = "SelectRoleFrameBirthSelectYearListY"
  local base = -11
  local months = {
    GetS(4861),
    GetS(4860),
    GetS(4859),
    GetS(4858),
    GetS(4857),
    GetS(4856),
    GetS(4855),
    GetS(4854),
    GetS(4853),
    GetS(4852),
    GetS(4851),
    GetS(4850)
  }
  for i = 1, 12 do
    getglobal(name1 .. i):SetPoint("bottom", "SelectRoleFrameBirthSelectMonthListPlane", "bottom", 0, base - 51 * (i - 1))
    getglobal(name1 .. i .. "Num"):SetText(months[i])
  end
  local base_year = os.date("%Y") - 38
  for i = 1, 40 do
    getglobal(name2 .. i):SetPoint("bottom", "SelectRoleFrameBirthSelectYearListPlane", "bottom", 0, base - 51 * (i - 1))
    if i == 1 then
      getglobal(name2 .. i .. "Num"):SetText(GetS(4862) .. tostring(base_year))
    else
      getglobal(name2 .. i .. "Num"):SetText(tostring(base_year + i - 2))
    end
  end
  getglobal("SelectRoleFrameBirthSelectTitle2"):SetText(GetS(4845))
end

function New_MonthSelect_OnClick(...)
  local name = this:GetName()
  if name == "SelectRoleFrameBirthSelectMonthTitle" then
    getglobal("SelectRoleFrameBirthSelectMonthList"):setCurOffsetY(-151)
    getglobal("SelectRoleFrameBirthSelectMonthBar"):SetValue(151)
    standReportEvent("37", "NEWPLAYER_BIRTHDAY_CONTAINER", "Month", "click")
  elseif name == "SelectRoleFrameBirthSelectYearTitle" then
    getglobal("SelectRoleFrameBirthSelectYearList"):setCurOffsetY(-865)
    getglobal("SelectRoleFrameBirthSelectYearBar"):SetValue(865)
    standReportEvent("37", "NEWPLAYER_BIRTHDAY_CONTAINER", "Year", "click")
  end
  local parent_name = this:GetParentFrame():GetName()
  if getglobal(name .. "Down"):IsShown() then
    getglobal(name .. "Down"):Hide()
    getglobal(name .. "Up"):Show()
    getglobal(parent_name .. "List"):Show()
    getglobal(parent_name .. "ListBkg"):Show()
    getglobal(parent_name .. "Bar"):Show()
  else
    getglobal(name .. "Up"):Hide()
    getglobal(name .. "Down"):Show()
    getglobal(parent_name .. "List"):Hide()
    getglobal(parent_name .. "ListBkg"):Hide()
    getglobal(parent_name .. "Bar"):Hide()
  end
end

function New_BirthTime_OnClick(...)
  local name = this:GetName()
  local parent = this:GetParentFrame():GetName()
  local time = getglobal(name .. "Num"):GetText()
  if parent == "SelectRoleFrameBirthSelectMonthList" then
    getglobal("SelectRoleFrameBirthSelectMonthTitleName"):SetText(time)
    getglobal(parent):Hide()
    getglobal(parent .. "Bkg"):Hide()
    getglobal("SelectRoleFrameBirthSelectMonthBar"):Hide()
    getglobal("SelectRoleFrameBirthSelectMonthTitleDown"):Show()
    getglobal("SelectRoleFrameBirthSelectMonthTitleUp"):Hide()
  else
    getglobal("SelectRoleFrameBirthSelectYearTitleName"):SetText(time)
    getglobal(parent):Hide()
    getglobal(parent .. "Bkg"):Hide()
    getglobal("SelectRoleFrameBirthSelectYearBar"):Hide()
    getglobal("SelectRoleFrameBirthSelectYearTitleDown"):Show()
    getglobal("SelectRoleFrameBirthSelectYearTitleUp"):Hide()
  end
end

function New_MonthBar_OnValueChanged(...)
  local value = this:GetValue()
  local bar = getglobal("SelectRoleFrameBirthSelectMonthBar")
  if 299 <= value then
    value = 303
    bar:SetValue(value)
  elseif value <= 3 then
    value = 0
    bar:SetValue(value)
  end
  local sliderFrame = getglobal("SelectRoleFrameBirthSelectMonthList")
  sliderFrame:setCurOffsetY(-value)
end

function New_YearBar_OnValueChanged(...)
  local value = this:GetValue()
  local bar = getglobal("SelectRoleFrameBirthSelectYearBar")
  if 1700 <= value then
    value = 1731
    bar:SetValue(value)
  elseif value <= 6 then
    value = 0
    bar:SetValue(value)
  end
  local sliderFrame = getglobal("SelectRoleFrameBirthSelectYearList")
  sliderFrame:setCurOffsetY(-value)
end

function New_MonthSlide_OnMouseWheel()
  local sliderFrame = getglobal("SelectRoleFrameBirthSelectMonthList")
  local bar = getglobal("SelectRoleFrameBirthSelectMonthBar")
  local offsetY = sliderFrame:getCurOffsetY()
  bar:SetValue(-offsetY)
end

function New_YearSlide_OnMouseWheel()
  local sliderFrame = getglobal("SelectRoleFrameBirthSelectYearList")
  local bar = getglobal("SelectRoleFrameBirthSelectYearBar")
  local offsetY = sliderFrame:getCurOffsetY()
  bar:SetValue(-offsetY)
end

function DelayReportStandData()
  standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CONTAINER", "-", "view")
  standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CONTAINER", "LicenseAndServiceAgreement", "view")
  standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CONTAINER", "PrivacyPolicy", "view")
  standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CONTAINER", "Cancle", "view")
  standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CONTAINER", "Agree", "view")
  standReportEvent("37", "NEWPLAYER_ROLECHOOSE", "-", "view")
  standReportEvent("37", "NEWPLAYER_ROLECHOOSE", "Switch", "view")
  standReportEvent("37", "NEWPLAYER_NAME_CANTAINER", "-", "view")
  standReportEvent("37", "NEWPLAYER_NAME_CANTAINER", "RandomName", "view")
  standReportEvent("37", "NEWPLAYER_NAME_CANTAINER", "InputName", "view")
  standReportEvent("37", "NEWPLAYER_NAME_CANTAINER", "Enter", "view")
  if getglobal("SelectRoleFrameBirthSelect"):IsShown() then
    standReportEvent("37", "NEWPLAYER_BIRTHDAY_CONTAINER", "-", "view")
    standReportEvent("37", "NEWPLAYER_BIRTHDAY_CONTAINER", "Month", "view")
    standReportEvent("37", "NEWPLAYER_BIRTHDAY_CONTAINER", "Year", "view")
  end
end

function OldPlayerBtn_OnClick(isSkipRecommMap)
  standReportEvent("37", "NEWPLAYER_TYPECHOOSE", "Old", "click")
  getglobal("GuideTipsFrame"):Hide()
  local uin = AccountManager:getUin()
  if not getkv("FirstEnterMain" .. uin) then
    setkv("FirstEnterMain" .. uin, 1)
    SetGameUIGuideStep(3)
  end
  IsFirstEnterNoviceGuide = false
  if not isSkipRecommMap and CoroutineLoadRecommend then
    CoroutineLoadRecommend()
  else
    print("CoroutineLoadRecommend is nil")
  end
  getglobal("SelectRoleFrame"):Hide()
  if IsStandAloneMode() then
    StandeModeCreateRoleEnterGame()
  else
    SetIsShowLobby(true)
    ShowMiniLobby(true)
    LoginManager:HideHomePage()
  end
  if GetClientInfo():getApiId() == 52 then
    local uin = AccountManager:getUin()
    local nickname = AccountManager:getNickName()
    InvocationBuilder():debug(true):setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("createRole"):addString(tostring(uin)):addString(tostring(nickname)):build():invokeStatic()
  end
  statisticsGameEventNew(983, GetClientInfo():getDeviceID(), GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()), 2)
end

function NewPlayerBtn_OnClick()
  standReportEvent("37", "NEWPLAYER_TYPECHOOSE", "New", "click")
  local uin = AccountManager:getUin()
  if not getkv("FirstEnterMain" .. uin) then
    setkv("FirstEnterMain" .. uin, 1)
    SetGameUIGuideStep(3)
  end
  getglobal("SelectRoleFrame"):Hide()
  CreateWorldFrameReset(nil, nil, true)
  CJSJ_CheateWorld()
  getglobal("AdventureGuideFrame"):Show()
  statisticsGameEventNew(983, GetClientInfo():getDeviceID(), GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()), 1)
end
