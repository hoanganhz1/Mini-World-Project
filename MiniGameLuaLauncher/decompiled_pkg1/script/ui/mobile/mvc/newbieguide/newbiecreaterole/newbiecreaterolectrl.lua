local NewbieCreateRoleCtrl = Class("NewbieCreateRoleCtrl", ClassList.UIBaseCtrl)

function NewbieCreateRoleCtrl:Create(params)
  return ClassList.NewbieCreateRoleCtrl.new(params)
end

function NewbieCreateRoleCtrl:Init(params)
  self.super:Init(params)
  print("=======NewbieCreateRoleCtrl:Init()=======")
  self.define.playerTypes = {
    NewbieGuideManager.NEW_PLAYER_TYPEID,
    NewbieGuideManager.FAMILIAR_PLAYER_TYPEID,
    NewbieGuideManager.VERTERAN_PLAYER_TYPEID
  }
  self.define.createRoleInfo = {
    {
      nameId = 538,
      nameDesc = "kaka",
      desc = "    \229\142\159\229\144\141\229\183\180\230\137\142\194\183\233\187\145\239\188\140\228\187\142\229\176\143\231\148\159\230\180\187\229\156\168\229\142\159\229\167\139\233\131\168\232\144\189\239\188\140\230\139\165\230\156\137\232\190\131\229\188\186\231\154\132\231\148\159\229\173\152\232\131\189\229\138\155",
      effectId = 1103,
      BindId = 2,
      Indices = {
        index = 1,
        roleName = "player02xiaonanhai"
      }
    },
    {
      nameId = 584,
      nameDesc = "nini",
      desc = "\t\229\166\174\229\166\174\230\152\175\229\183\180\230\137\142\231\154\132\229\166\185\229\166\185\239\188\140\229\191\131\229\156\176\229\150\132\232\137\175\239\188\140\229\150\156\230\172\162\229\164\167\232\135\170\231\132\182\231\154\132\232\138\177\232\138\177\232\141\137\232\141\137",
      effectId = 1104,
      BindId = 3,
      Indices = {
        index = 7,
        roleName = "player08xiaonvhai"
      }
    }
  }
  self.define.playerTypeCfg = {}
  if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() then
    self.define.playerTypeCfg = {
      {
        bigTip = GetS(100724),
        bgName = "ui/mobile/texture0/bigtex/img_proficiency.png"
      },
      {
        bigTip = GetS(100725),
        bgName = "ui/mobile/texture0/bigtex/img_neoanthropic.png"
      }
    }
  else
    self.define.playerTypeCfg = {
      {
        bigTip = GetS(100669),
        smallTip = GetS(100670),
        bgName = "ui/mobile/texture0/bigtex/img_player_new.png"
      },
      {
        bigTip = GetS(100671),
        smallTip = GetS(100672),
        bgName = "ui/mobile/texture0/bigtex/img_player_familiar.png"
      },
      {
        bigTip = GetS(100673),
        smallTip = GetS(100674),
        bgName = "ui/mobile/texture0/bigtex/img_player_expert.png"
      }
    }
  end
  self.define.ageCfg = {
    GetS(100666),
    GetS(100667),
    GetS(100700),
    GetS(100701)
  }
  self.define.NEWPLAYER_NAME_CANTAINER = "NEWPLAYER_NAME_CANTAINER"
  self.define.NEWPLAYER_INFORMATION_CHOOSE = "NEWPLAYER_INFORMATION_CHOOSE"
  self.define.NEWPLAYER_PATHWAY_NEWUSER = "NEWPLAYER_PATHWAY_NEWUSER"
  self.define.NEWPLAYER_TRYON_SURVEY = "NEWPLAYER_TRYON_SURVEY"
  self.define.typeDescs = {
    {
      nameId = 100710,
      uvname = "icon_simulate_mini_c.png",
      w = 48,
      h = 34,
      posX = 26,
      posY = 18
    },
    {
      nameId = 422,
      uvname = "icon_puzzle_mini_c.png",
      w = 31,
      h = 41,
      posX = 33,
      posY = 15
    },
    {
      nameId = 419,
      uvname = "icon_create_mini_c.png",
      w = 42,
      h = 47,
      posX = 30,
      posY = 11
    },
    {
      nameId = 100711,
      uvname = "icon_adv_mini_c.png",
      w = 40,
      h = 39,
      posX = 16,
      posY = 15
    },
    {
      nameId = 100712,
      uvname = "icon_role_play_mini_c.png",
      w = 42,
      h = 33,
      posX = 13,
      posY = 18
    },
    {
      nameId = 421,
      uvname = "icon_elec_mini_c.png",
      w = 42,
      h = 43,
      posX = 31,
      posY = 14
    },
    {
      nameId = 100713,
      uvname = "icon_compete_for_speed_mini_c.png",
      w = 44,
      h = 42,
      posX = 24,
      posY = 15
    },
    {
      nameId = 420,
      uvname = "icon_battle_mini_c.png",
      w = 41,
      h = 43,
      posX = 31,
      posY = 15
    },
    {
      nameId = 423,
      uvname = "icon_run_mini_c.png",
      w = 37,
      h = 43,
      posX = 33,
      posY = 13
    },
    {
      nameId = 100714,
      uvname = "icon_sports_mini_c.png",
      w = 40,
      h = 40,
      posX = 29,
      posY = 14
    }
  }
  self.define.typeResearchRow = 2
  self.define.typeResearchCol = 5
  self.data = {}
  self.data.playerTypeFunc = nil
  self.data.closeCallbackFunc = nil
end

function NewbieCreateRoleCtrl:GetPlayerTypes()
  return self.define.playerTypes
end

function NewbieCreateRoleCtrl:SetSelPlayerTypeFunc(func)
  self.data.playerTypeFunc = func
end

function NewbieCreateRoleCtrl:IsCorrectPlayerTypeID(id)
  local bHasFind = false
  for index = 1, #self.define.playerTypes do
    if id == self.define.playerTypes[index] then
      bHasFind = true
      break
    end
  end
  return bHasFind
end

function NewbieCreateRoleCtrl:CloseView_OnClick()
  self.view:CloseSelectPlayerTypeView()
end

function NewbieCreateRoleCtrl:Start()
  self:ReportCreateRoleStandData(self.define.NEWPLAYER_NAME_CANTAINER, "-", "view")
  self:ReportCreateRoleStandData(self.define.NEWPLAYER_NAME_CANTAINER, "RandomName", "view")
  self:ReportCreateRoleStandData(self.define.NEWPLAYER_NAME_CANTAINER, "InputName", "view")
  self:ReportCreateRoleStandData(self.define.NEWPLAYER_NAME_CANTAINER, "Next", "view")
end

function NewbieCreateRoleCtrl:Refresh()
  self.view:LoadSelectRoleView()
  self.view:ShowSelectNameView()
  self.view:Refresh()
  self.view:SelectRole(self.model:GetCurSelRoleInfoIndex())
end

function NewbieCreateRoleCtrl:Reset()
  self.super:Reset()
  self.view:Hide()
end

function NewbieCreateRoleCtrl:LoadSelectPlayerTypeView()
  self.view:LoadSelectPlayerTypeView()
end

function NewbieCreateRoleCtrl:ShowSelectPlayerTypeView(func)
  if func ~= nil then
    self.data.closeCallbackFunc = func
    self:ReportCreateRoleStandData(self.define.NEWPLAYER_PATHWAY_NEWUSER, "NewUser", "view")
    self:ReportCreateRoleStandData(self.define.NEWPLAYER_PATHWAY_NEWUSER, "ProfessionalUser", "view")
  end
  self.view:ShowSelectPlayerTypeView()
end

function NewbieCreateRoleCtrl:SelectRoleSure_OnClick()
  self.view:EnableSelectSexAgeBt(false, false)
  if NewbieGuideManager and NewbieGuideManager:IsSwitch() == false then
    NewbieGuideManager:SetSwitch(true)
  end
  local nameText = self.model:GetPlayerInitAttr("name")
  local selectRoleIndex = self.model:GetCurSelRoleInfoIndex()
  local createSuccessFlag = AccountManager:requestModifyRole(nameText, self.define.createRoleInfo[selectRoleIndex + 1].Indices.index + 1, 0)
  if createSuccessFlag then
    if gIsSingleGame then
      local uin = AccountManager:getUin()
      local nickName = AccountManager:getNickName()
      StatisticsTools:chooseRole(self.define.createRoleInfo[selectRoleIndex + 1].Indices.roleName, nickName, uin)
      readStatisticsData()
      StatisticsTools:gameEvent("EnterLobby")
      local GoogleAnalytics = _G.GoogleAnalytics
      GoogleAnalytics:CreatePostBuilder():SetAction(GoogleAnalytics.Actions.CREATE_ROLE):Post()
    end
    t_exhibition.net_ok = true
    WWW_setPlayerGender(t_exhibition.gender_select)
    t_exhibition.net_ok = false
    self.view:CloseSelectSexAgeView()
    if NewbieGuideManager and NewbieGuideManager:IsSwitch() then
      if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() then
        self:BackSelTypeResultToMgr()
      else
        self.view:LoadSelectPlayerTypeView()
        self.view:ShowSelectPlayerTypeView()
        self:ReportCreateRoleStandData(self.define.NEWPLAYER_PATHWAY_NEWUSER, "NewUser", "view")
        self:ReportCreateRoleStandData(self.define.NEWPLAYER_PATHWAY_NEWUSER, "ProfessionalUser", "view")
      end
    else
      self:BackSelTypeResultToMgr()
      self:CloseView()
    end
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 1, selectRoleIndex + 1, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    if IsEnableNewBindLogin and IsEnableNewBindLogin() then
      LoginChannelBindMgr:SetNickNameForUin(AccountManager:getUin(), nameText)
    end
  else
    self.view:ShowSelectNameView()
    self.view:EnableSelectNameBt(true)
    self.view:CloseSelectSexAgeView()
    self.view:EnableSelectSexAgeBt(true, false)
    StatisticsTools:gameEvent("EnterLobbyFail")
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, selectRoleIndex + 1, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    ShowGameTips(GetS(583), 3)
  end
end

function NewbieCreateRoleCtrl:SelectAgeNameViewDice_OnClick()
  self.view:RandomName()
  self:ReportCreateRoleStandData(self.define.NEWPLAYER_NAME_CANTAINER, "RandomName", "click")
end

function NewbieCreateRoleCtrl:SelectNameNext_OnClick()
  self.view:EnableSelectNameBt(false)
  if self:CheckRoleLegal() == nil or self:CheckRoleLegal() == false then
    self.view:EnableSelectNameBt(true)
    return
  end
  if self:CheckNameLegal() == nil or self:CheckNameLegal() == false then
    self.view:EnableSelectNameBt(true)
    return
  end
  local selRoleIndex = self.model:GetCurSelRoleInfoIndex()
  self:ReportCreateRoleStandData(self.define.NEWPLAYER_NAME_CANTAINER, "Next", "click", {
    standby1 = self.define.createRoleInfo[selRoleIndex + 1].nameDesc
  })
  ReportEventToAppsFlyer("3701", self.define.NEWPLAYER_NAME_CANTAINER, "Next", "click")
  self.view:CloseSelectNameView()
  local defaultValue = 0
  defaultValue = NewbieGuideManager:SetGuideFlag(defaultValue, NewbieGuideManager.NEW_PLAYER_FLAG)
  defaultValue = NewbieGuideManager:SetGuideFlag(defaultValue, NewbieGuideManager.NEW_PLAYER_TYPEID)
  NewbieGuideManager:SetNoviceGuideFlag(defaultValue)
  self.model:SetPlayerInitAttr("sex", 1)
  self.model:SetPlayerInitAttr("age", self:AgeIndexToDesc(1))
  self:SelectRoleSure_OnClick()
end

function NewbieCreateRoleCtrl:CheckRoleLegal()
  local isLegal = false
  local selIndex = self.model:GetCurSelRoleInfoIndex()
  if selIndex < 0 then
    ShowGameTips(GetS(89), 3)
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, selIndex + 1, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    return isLegal
  end
  isLegal = true
  return isLegal
end

function NewbieCreateRoleCtrl:CheckNameLegal()
  local nameText = self.view:GetNameShow()
  local selRoleIndex = self.model:GetCurSelRoleInfoIndex()
  local isLegal, msg = CheckNameLawful(nameText)
  if not isLegal then
    if msg then
      ShowGameTips(msg, 3)
    end
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, selRoleIndex + 1, not GetClientInfo().isFirstEnterGame or GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
  end
  self.model:SetPlayerInitAttr("name", nameText)
  isLegal = true
  return isLegal
end

function NewbieCreateRoleCtrl:NewbieSelectSex_OnClick()
  local selId = this:GetClientID()
  print("NewbieSelectSex_OnClick: selId = " .. selId)
  self.view:RefreshSexSelectClick(selId)
  self.model:SetPlayerInitAttr("sex", selId)
  self:CheckSexAgeSureBtCanClick()
  t_exhibition.gender_select = selId
end

function NewbieCreateRoleCtrl:NewbieSelectAge_OnClick()
  local selId = this:GetClientID()
  print("NewbieSelectAge_OnClick: selId = " .. selId)
  self.view:RefreshAgeSelectClick(selId)
  local age = self:AgeIndexToDesc(selId)
  self.model:SetPlayerInitAttr("age", age)
  self:CheckSexAgeSureBtCanClick()
end

function NewbieCreateRoleCtrl:CheckSexAgeSureBtCanClick()
  local sexIndex = self.model:GetPlayerInitAttr("sex")
  local ageIndex = self:AgeDescToIndex(self.model:GetPlayerInitAttr("age"))
  if sexIndex < 1 or 2 < sexIndex then
    self.view:EnableSelectSexAgeBt(false, true)
    return
  end
  if ageIndex < 1 or ageIndex > #self.define.ageCfg then
    self.view:EnableSelectSexAgeBt(false, true)
    return
  end
  self.view:EnableSelectSexAgeBt(true, false)
end

function NewbieCreateRoleCtrl:AgeDescToIndex(ageDesc)
  local tempIdx = 0
  for index = 1, #self.define.ageCfg do
    if ageDesc == self.define.ageCfg[index] then
      tempIdx = index
      break
    end
  end
  return tempIdx
end

function NewbieCreateRoleCtrl:AgeIndexToDesc(ageIndex)
  local ageDesc = self.define.ageCfg[1]
  if 1 <= ageIndex and ageIndex <= #self.define.ageCfg then
    ageDesc = self.define.ageCfg[ageIndex]
  end
  return ageDesc
end

function NewbieCreateRoleCtrl:NewbieSelectPlayerCategory_OnClick()
  self.view:EnableSelectPlayerTypeSureBt(false)
  local selId = this:GetClientID()
  print("NewbieSelectPlayerCategory_OnClick: selId = " .. selId)
  if NewbieGuideManager and NewbieGuideManager:IsSwitch() and NewbieGuideManager:IsNewSwitch() then
    if selId == 1 then
      selId = 2
    elseif selId == 2 then
      selId = 1
    end
  end
  if not self:IsCorrectPlayerTypeID(selId) then
    self.view:EnableSelectPlayerTypeSureBt(true)
    print("NewbieSelectPlayerCategory select err!")
    return
  end
  self.model:SetCurSelPlayerTypeID(selId)
  local reportOID = ""
  if selId == NewbieGuideManager.NEW_PLAYER_TYPEID then
    reportOID = "NewUser"
  elseif selId == NewbieGuideManager.FAMILIAR_PLAYER_TYPEID then
    if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() then
      reportOID = "ProfessionalUser"
    else
      reportOID = "FamiliarUser"
    end
  elseif selId == NewbieGuideManager.VERTERAN_PLAYER_TYPEID then
    reportOID = "ProfessionalUser"
  end
  self:ReportCreateRoleStandData(self.define.NEWPLAYER_PATHWAY_NEWUSER, reportOID, "click")
  self.view:CloseSelectPlayerTypeView()
  if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() then
    NewbieGuideManager:SetPlayerTypeID(selId)
    if selId ~= NewbieGuideManager.NEW_PLAYER_TYPEID then
      self.view:RefreshResearchType(self.define.typeDescs)
      self:ReportCreateRoleStandData(self.define.NEWPLAYER_TRYON_SURVEY, "Complete", "view")
    else
      NewbieGuideManager:StartGoInGame({IsFromSelectPage = true})
      self:CloseView()
    end
  else
    self:BackSelTypeResultToMgr()
  end
end

function NewbieCreateRoleCtrl:BackSelTypeResultToMgr()
  if self.data.playerTypeFunc and type(self.data.playerTypeFunc) == "function" then
    self.data.playerTypeFunc(self.model:GetCurSelPlayerTypeID())
  end
end

function NewbieCreateRoleCtrl:SelectResearchType_OnClick()
  local index = this:GetClientID()
  print("SelectResearchType_OnClick index", index)
  local bPress = self.view:ClickResearchBt(index)
  print("SelectResearchType_OnClick bPress", bPress)
  self.model:SetSelectTypeCfg(index, bPress)
  self.view:UpdateNextBtn(true)
end

function NewbieCreateRoleCtrl:GetSelectTypeNums()
  return self.model:GetSelectTypeNums()
end

function NewbieCreateRoleCtrl:ReportCreateRoleStandData(cID, oID, evCode, evTb)
  standReportEvent("3701", cID, oID, evCode, evTb)
end

function NewbieCreateRoleCtrl:GetSexStandTable(sexId)
  local standDesc = ""
  if sexId == 1 then
    standDesc = "male"
  else
    standDesc = "female"
  end
  return standDesc
end

function NewbieCreateRoleCtrl:GetAgeStandTable(index)
  local standDesc = ""
  local ageStandDesc = {
    "8-",
    "9-12",
    "13-16",
    "17+"
  }
  if 1 <= index and index <= #ageStandDesc then
    standDesc = ageStandDesc[index]
  end
  return standDesc
end

function NewbieCreateRoleCtrl:CloseView()
  GetInst("UIManager"):Close("NewbieCreateRole")
  GetInst("UIManager"):resetPathLoadState("NewbieCreateRole")
  GetInst("UIManager"):DelCtrl("NewbieCreateRole")
end

function NewbieCreateRoleCtrl:Skip_OnClick()
  print("NewbieCreateRoleCtrl:Skip_OnClick")
  self.model:SetPlayerInitAttr("sex", 1)
  self.model:SetPlayerInitAttr("age", self:AgeIndexToDesc(1))
  self:SelectRoleSure_OnClick()
end

function NewbieCreateRoleCtrl:updateNameDesc()
  self.view:updateNameDesc()
end

function NewbieCreateRoleCtrl:SelectResearch_OnClick()
  local reportTable = {standby1 = ""}
  reportTable.standby1 = table.concat(self.model:GetSelectTypeCfgs(), ",")
  self:ReportCreateRoleStandData(self.define.NEWPLAYER_TRYON_SURVEY, "Complete", "click", reportTable)
  self.view:UpdateNextBtn(false)
  self:CloseView()
  if self.data.closeCallbackFunc and type(self.data.closeCallbackFunc) == "function" then
    self.data.closeCallbackFunc(false)
  end
end

function GetNewbieCreateRoleCtrl()
  return NewbieCreateRoleCtrl
end
