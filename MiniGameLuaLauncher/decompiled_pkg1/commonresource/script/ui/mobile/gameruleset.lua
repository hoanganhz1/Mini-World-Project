local Rule_Type_Max_Num = 15
local Rule_Item_Max_Num = 10
local HightLightItemName = ""
local t_GameRuleType = {}
local t_GameRule = {}
local t_NeedSaveInfo = {}
local g_PlayResetBtnState = true

function RuleFrameCloseBtn_OnClick()
  getglobal("RuleSetFrame"):Hide()
end

function RuleFrameConverBtn_OnClick()
  CurMainPlayer:changeGameMode(if_open_scene_fallback())
  if CurWorld:isGameMakerRunMode() and (CurMainPlayer:getCurToolID() == ITEM_COLORED_GUN or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG_SMALL) then
    local curOpId = 0
    local val = 0
    curOpId, val = CurWorld:getRuleOptionID(33, curOpId, val)
    if val ~= 0 and CurMainPlayer:getTeam() ~= 0 then
      CurMainPlayer:setSelectedColor(GetTeamColor(CurMainPlayer:getTeam()))
      SetGunMagazine(0, 0)
    end
  end
  getglobal("RuleSetFrame"):Hide()
end

function RuleItemTemplateChooseBtn_OnClick()
  local btnName = this:GetParent()
  RuleItemSet(btnName)
end

function RuleItemTemplate_OnClick()
  RuleItemSet(this:GetName())
end

function RuleItemSet(btnName)
  HideHightLightItem()
  local check = getglobal(btnName .. "Check")
  check:Show()
  HightLightItemName = btnName
  local ruleId = getglobal(btnName):GetClientUserData(0)
  UpdateOptionFrame(ruleId, btnName)
end

function HideHightLightItem()
  if HightLightItemName ~= "" then
    local check = getglobal(HightLightItemName .. "Check")
    check:Hide()
    HightLightItemName = ""
  end
end

function RuleFrame_OnLoad()
  for i = 1, Rule_Type_Max_Num do
    local type = getglobal("GameRuleBoxType" .. i)
    if i == 1 then
      type:SetPoint("top", "GameRuleBoxPlane", "top", 0, 0)
    else
      local index = i - 1
      local preType = getglobal("GameRuleBoxType" .. index)
      type:SetPoint("top", preType:GetName(), "bottom", 0, 13)
    end
  end
  LoadGameRule()
end

function GetGameRuleType(typeId)
  for i = 1, #t_GameRuleType do
    if t_GameRuleType[i].ID == typeId then
      return i, true
    end
  end
  return 0, false
end

function HasGameRule(index, id)
  for i = 1, #t_GameRuleType[index].RuleIDs do
    if id == t_GameRuleType[index].RuleIDs[i] then
      return true
    end
  end
  return false
end

function LoadGameRuleType(gameRuleDef)
  local index, hasType = GetGameRuleType(gameRuleDef.TypeID)
  if not hasType then
    table.insert(t_GameRuleType, {
      ID = gameRuleDef.TypeID,
      Name = gameRuleDef.TypeName,
      RuleIDs = {
        gameRuleDef.ID
      }
    })
  elseif not HasGameRule(index, gameRuleDef.ID) then
    table.insert(t_GameRuleType[index].RuleIDs, gameRuleDef.ID)
  end
end

function LoadGameRule()
  t_GameRuleType = {}
  t_GameRule = {}
  local num = DefMgr:getGameRuleNum() - 1
  for i = 1, num do
    local gameRuleDef = DefMgr:getGameRuleDef(i)
    if gameRuleDef ~= nil then
      LoadGameRuleType(gameRuleDef)
      table.insert(t_GameRule, gameRuleDef)
    end
  end
  table.sort(t_GameRuleType, function(a, b)
    return a.ID < b.ID
  end)
end

function RuleFrame_OnShow()
  HideAllFrame("RuleSetFrame", true)
  t_NeedSaveInfo = {}
  UpdateRuleFrameType()
  if not getglobal("RuleSetFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
end

function RuleFrame_OnHide()
  ShowMainFrame()
  HideHightLightItem()
  if not getglobal("RuleSetFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function UpdateRuleFrameType()
  local height = 0
  local typeNum = #t_GameRuleType
  for i = 1, Rule_Type_Max_Num do
    local type = getglobal("GameRuleBoxType" .. i)
    if i <= typeNum then
      type:Show()
      local title = getglobal(type:GetName() .. "Title")
      title:SetText(t_GameRuleType[i].Name)
      height = height + UpdateRule2Type(t_GameRuleType[i].ID, i)
    else
      type:Hide()
    end
  end
  if height < 480 then
    getglobal("GameRuleBoxPlane"):SetSize(523, 480)
  else
    getglobal("GameRuleBoxPlane"):SetSize(523, height)
  end
end

function GetRule2TypeId(typeId)
  local t_rule = {}
  for i = 1, #t_GameRule do
    if t_GameRule[i].TypeID == typeId then
      table.insert(t_rule, t_GameRule[i])
    end
  end
  table.sort(t_rule, function(a, b)
    return a.OrderID < b.OrderID
  end)
  return t_rule
end

function UpdateRule2Type(typeId, index)
  local type = getglobal("GameRuleBoxType" .. index)
  local t_rule = GetRule2TypeId(typeId)
  local num = #t_rule
  for i = 1, Rule_Item_Max_Num do
    local ruleItem = getglobal(type:GetName() .. "Item" .. i)
    if i <= num then
      ruleItem:Show()
      ruleItem:SetClientUserData(0, t_rule[i].ID)
      local desc = getglobal(ruleItem:GetName() .. "Desc")
      local chooseName = getglobal(ruleItem:GetName() .. "ChooseBtnName")
      local optionId = 0
      local val = 0
      optionId, val = CurWorld:getRuleOptionID(t_rule[i].ID, optionId, val)
      local optionDef = DefMgr:getRuleOptionDef(optionId)
      if optionDef ~= nil then
        if optionDef.Type == 0 or optionId ~= optionDef.ID then
          chooseName:SetText(optionDef.DefaultDesc)
        else
          local text = string.gsub(optionDef.AfterDesc, "$Num", val)
          chooseName:SetText(text)
        end
        if optionId ~= t_rule[i].DefOption[0] then
          desc:SetTextColor(98, 197, 59)
          desc:SetText(t_rule[i].Name .. "*")
        else
          desc:SetTextColor(254, 249, 209)
          desc:SetText(t_rule[i].Name)
        end
      end
    else
      ruleItem:SetClientUserData(0, 0)
      ruleItem:Hide()
    end
  end
  local height = 0
  if 1 < num then
    height = 110 + (num - 1) * 55
  else
    height = 110
  end
  type:SetSize(562, height)
  return height + 13
end

function RuleFrameRuleModeBtn_OnClick()
  UpdateOptionFrame(0, this:GetName())
end

local Rule_Mode_Max_Num = 3
local Rule_Option_Max_Num = 10
local CurSetRuleName = ""
local CurRuleOpID = 0
local CurRuleID = 0

function RuleOptionTemplate_OnClick()
  if string.find(CurSetRuleName, "RuleModeBtn") then
    local iset = this:GetClientUserData(0)
    CurWorld:resetGameRuleOptions(iset - 1)
    getglobal("RuleOptionFrame"):Hide()
    UpdateRuleFrameType()
  else
    if CurRuleOpID ~= 0 and CurRuleOpID == this:GetClientUserData(0) then
      return
    end
    local optionDef = DefMgr:getRuleOptionDef(this:GetClientUserData(0))
    if optionDef == nil then
      return
    end
    if optionDef.Type == 0 then
      local chooseName = getglobal(CurSetRuleName .. "ChooseBtnName")
      local desc = getglobal(CurSetRuleName .. "Desc")
      chooseName:SetText(optionDef.DefaultDesc)
      local gameRuleDef = DefMgr:getGameRuleDef(CurRuleID)
      if gameRuleDef ~= nil and optionDef.ID ~= gameRuleDef.DefOption[0] then
        desc:SetText(gameRuleDef.Name .. "*")
        desc:SetTextColor(23, 234, 17)
      else
        desc:SetText(gameRuleDef.Name)
        desc:SetTextColor(254, 249, 209)
      end
      Log("RuleOptionTemplate_OnClick: CurRuleID = " .. CurRuleID .. ", optionDef.ID = " .. optionDef.ID)
      CurWorld:setGameRule(CurRuleID, optionDef.ID, 0)
      getglobal("RuleOptionFrame"):Hide()
    end
  end
end

function RuleOptionTemplateEdit_OnFocusGained()
  this:Clear()
end

function RuleOptionTemplateEdit_OnFocusLost()
  local opId = this:GetParentFrame():GetClientUserData(0)
  local optionDef = DefMgr:getRuleOptionDef(opId)
  if optionDef == nil then
    return
  end
  local chooseName = getglobal(CurSetRuleName .. "ChooseBtnName")
  local text = tonumber(this:GetText())
  if text == nil or text == "" then
    ShowGameTips(GetS(710), 3)
    this:SetText(optionDef.DefaultDesc)
  elseif optionDef.Type == 2 and IsDecimal(text) then
    ShowGameTips(GetS(4885), 3)
    this:SetText(optionDef.DefaultDesc)
  else
    if text < optionDef.MinVal then
      text = optionDef.MinVal
    elseif text > optionDef.MaxVal then
      text = optionDef.MaxVal
    end
    local desc = string.gsub(optionDef.AfterDesc, "$Num", text)
    chooseName:SetText(desc)
    CurWorld:setGameRule(CurRuleID, opId, text)
    getglobal("RuleOptionFrame"):Hide()
  end
end

function RuleOptionTemplateEdit_OnEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
end

local t_RuleModeNameId = {
  754,
  752,
  753
}

function UpdateOptionFrame(ruleId, btnName)
  CurSetRuleName = btnName
  local num = 0
  if string.find(btnName, "RuleModeBtn") then
    local title = getglobal("RuleOptionFrameTitle")
    local desc = getglobal("RuleOptionFrameDesc")
    title:SetText(GetS(750))
    desc:SetText(GetS(751), 163, 129, 97)
    num = #t_RuleModeNameId
    for i = 1, Rule_Option_Max_Num do
      local option = getglobal("RuleOptionBox" .. i)
      if i <= num then
        option:Show()
        option:SetClientUserData(0, i)
        local check = getglobal(option:GetName() .. "Check")
        local desc = getglobal(option:GetName() .. "Desc")
        local edit = getglobal(option:GetName() .. "Edit")
        check:Hide()
        edit:Hide()
        desc:Show()
        desc:SetText(GetS(t_RuleModeNameId[i]))
      else
        option:Hide()
      end
    end
  else
    local gameRuleDef = DefMgr:getGameRuleDef(ruleId)
    if gameRuleDef == nil then
      return
    end
    CurRuleID = ruleId
    local title = getglobal("RuleOptionFrameTitle")
    local desc = getglobal("RuleOptionFrameDesc")
    title:SetText(gameRuleDef.Name)
    desc:SetText(gameRuleDef.Desc, 163, 129, 97)
    local curOpId = 0
    local val = 0
    curOpId, val = CurWorld:getRuleOptionID(ruleId, curOpId, val)
    CurRuleOpID = curOpId
    for i = 1, Rule_Option_Max_Num do
      local optionDef = DefMgr:getRuleOptionDef(gameRuleDef.OptionID[i - 1])
      local option = getglobal("RuleOptionBox" .. i)
      if optionDef ~= nil then
        num = num + 1
        option:Show()
        local check = getglobal(option:GetName() .. "Check")
        local desc = getglobal(option:GetName() .. "Desc")
        local edit = getglobal(option:GetName() .. "Edit")
        option:SetClientUserData(0, optionDef.ID)
        if optionDef.Type == 0 then
          edit:Hide()
          desc:Show()
          desc:SetText(optionDef.DefaultDesc)
        else
          desc:Hide()
          edit:Show()
          if curOpId ~= optionDef.ID then
            edit:SetText(optionDef.DefaultDesc)
          else
            local text = string.gsub(optionDef.AfterDesc, "$Num", val)
            edit:SetText(text)
          end
        end
        if curOpId == optionDef.ID then
          check:Show()
        else
          check:Hide()
        end
      else
        option:SetClientUserData(0, 0)
        option:Hide()
      end
      getglobal("RuleOptionFrame"):Show()
    end
  end
  if num <= 6 then
    getglobal("RuleOptionBoxPlane"):SetSize(385, 330)
  else
    getglobal("RuleOptionBoxPlane"):SetSize(385, num * 57)
  end
  getglobal("RuleOptionFrame"):Show()
end

function RuleOptionFrameCloseBtn_OnClick()
  getglobal("RuleOptionFrame"):Hide()
end

function RuleOptionFrame_OnLoad()
  for i = 1, Rule_Option_Max_Num do
    local option = getglobal("RuleOptionBox" .. i)
    option:SetPoint("top", "RuleOptionBoxPlane", "top", 0, (i - 1) * 57)
  end
end

function RuleOptionFrame_OnShow()
  getglobal("GameRuleBox"):setDealMsg(false)
end

function RuleOptionFrame_OnHide()
  getglobal("GameRuleBox"):setDealMsg(true)
  CurSetRuleName = ""
end

local g_NewRuleSetFrameLeftBtnInfos = {
  {nameId = 6128},
  {nameId = 6129},
  {nameId = 6130},
  {nameId = 6131},
  {nameId = 6132},
  {nameId = 6212}
}
local g_NewRuleSetFrame_CurPage = 0

local function RestSliderValueChanged_CommonCallback1(barName)
  Log("RestSliderValueChanged_CommonCallback1: barName = " .. barName)
  local SliderName = barName
  local value = getglobal(SliderName):GetValue()
  if g_NewRuleSetFrameVar and g_NewRuleSetFrameVar.Slider then
    for i = 1, #g_NewRuleSetFrameVar.Slider do
      local btnName = g_NewRuleSetFrameVar.Slider[i].btnName
      if btnName == SliderName then
        local textName = barName .. "RightTxt"
        if SliderName == "NewRuleSetFramePage1BoxBodyForceBar" then
          value = value / 10
        end
        if textName then
          local text = value or ""
          local unitNameID = g_NewRuleSetFrameVar.Slider[i].unitNameID
          if unitNameID then
            text = text .. GetS(unitNameID)
          end
          getglobal(textName):SetText(text)
        end
        break
      end
    end
  end
end

local function RestSliderValueChanged_CommonCallback2(barName)
  Log("RestSliderValueChanged_CommonCallback2")
  local SliderName = barName
  local value = getglobal(SliderName):GetValue()
  if g_NewRuleSetFrameVar and g_NewRuleSetFrameVar.Slider then
    for i = 1, #g_NewRuleSetFrameVar.Slider do
      local btnName = g_NewRuleSetFrameVar.Slider[i].btnName
      if btnName == SliderName then
        local minvalue = g_NewRuleSetFrameVar.Slider[i].minvalue
        local maxvalue = g_NewRuleSetFrameVar.Slider[i].maxvalue
        local bottomTxts = g_NewRuleSetFrameVar.Slider[i].bottomTxts
        if bottomTxts and 0 < #bottomTxts then
          local text = GetS(bottomTxts[value + 1])
          Log("text = " .. text .. ", value = " .. value)
          getglobal(barName .. "BottomTxt"):SetText(text)
        end
        break
      end
    end
  end
end

local function SwitchBtnCallback_IsLimitGameTime(state, optionId, val)
  Log("SwitchBtnCallback_IsLimitGameTime:")
  local barName = "NewRuleSetFramePage3BoxBodyGameTime"
  local bar = getglobal(barName)
  local overTitle = getglobal("NewRuleSetFramePage3BoxBodyOver")
  local myFrame = getglobal("NewRuleSetFramePage3BoxBodyGameTime")
  local frameWidth = myFrame:GetWidth()
  if state == 0 then
    bar:Hide()
    overTitle:SetPoint("topright", barName .. "Title", "topright", 9, 113)
    myFrame:SetSize(frameWidth, 75)
  else
    bar:Show()
    overTitle:SetPoint("topright", barName .. "Title", "topright", 9, 204)
    myFrame:SetSize(frameWidth, 75)
  end
end

local function SwitchBtnCallback_IsLCompletePoint(state, optionId, val)
  Log("SwitchBtnCallback_IsLCompletePoint:")
  local barName = "NewRuleSetFramePage3BoxBodyPointNeed"
  local bar = getglobal(barName)
  local myFrame = getglobal("NewRuleSetFramePage3BoxBodyPointNeed")
  local frameWidth = myFrame:GetWidth()
  if state == 0 then
    bar:Hide()
    myFrame:SetSize(frameWidth, 0)
  else
    bar:Show()
    myFrame:SetSize(frameWidth, 70)
  end
end

local function SwitchBtnCallback_IsLimitLife(state, optionId, val)
  Log("SwitchBtnCallback_IsLimitLife:")
  local lifenumBar = getglobal("NewRuleSetFramePage6BoxBodyLifeNum")
  local lifenumBarWidth = lifenumBar:GetWidth()
  local commonLifeBtn = getglobal("NewRuleSetFramePage6BoxBodyCommonLifeBtn")
  local commonLifeBtnWidth = commonLifeBtn:GetWidth()
  local spectatorModeBtn = getglobal("NewRuleSetFramePage6BoxBodySpectatorModeBtn")
  local SpectatorModeValue = getglobal("NewRuleSetFramePage6BoxBodySpectatorModeValue")
  local spectatorModeBtnWidth = spectatorModeBtn:GetWidth()
  local SpectatorModeValueWidth = SpectatorModeValue:GetWidth()
  local myFrame = getglobal("NewRuleSetFramePage6BoxBodyReliveTitle")
  local frameWidth = myFrame:GetWidth()
  if state == 0 then
    commonLifeBtn:Hide()
    lifenumBar:Hide()
    spectatorModeBtn:Hide()
    SpectatorModeValue:Hide()
    lifenumBar:SetSize(lifenumBarWidth, 0)
    commonLifeBtn:SetSize(commonLifeBtnWidth, 0)
    spectatorModeBtn:SetSize(spectatorModeBtnWidth, 0)
    SpectatorModeValue:SetSize(SpectatorModeValueWidth, 0)
    myFrame:SetSize(frameWidth, 50)
  else
    commonLifeBtn:Show()
    lifenumBar:Show()
    spectatorModeBtn:Show()
    SpectatorModeValue:Show()
    lifenumBar:SetSize(lifenumBarWidth, 70)
    commonLifeBtn:SetSize(commonLifeBtnWidth, 70)
    spectatorModeBtn:SetSize(spectatorModeBtnWidth, 70)
    SpectatorModeValue:SetSize(SpectatorModeValueWidth, 70)
    myFrame:SetSize(frameWidth, 50)
  end
end

local function SwitchBtnCallback_IsSpectatorMode(state, optionId, val)
  Log("SwitchBtnCallback_IsSpectatorMode:")
  local spectatorModeBtn = getglobal("NewRuleSetFramePage6BoxBodySpectatorModeBtn")
  local SpectatorModeValue = getglobal("NewRuleSetFramePage6BoxBodySpectatorModeValue")
  if state == 0 then
    SpectatorModeValue:Hide()
  elseif spectatorModeBtn:IsShown() then
    SpectatorModeValue:Show()
  end
end

local function SwitchBtnCallback_IsReset(state, optionId, val)
  local switch = getglobal("NewRuleSetFramePage3BoxBodyResetRound")
  local bar = getglobal("NewRuleSetFramePage3BoxBodyResetRoundScore")
  g_PlayResetBtnState = true
  if state == 0 then
    switch:Hide()
    bar:Hide()
  else
    switch:Show()
    local optionId = 0
    local val = 0
    optionId, val = CurWorld:getRuleOptionID(43, optionId, val)
    if val == 0 then
      bar:Hide()
    else
      bar:Show()
    end
  end
end

local function SwitchBtnCallback_IsResetRound(state, optionId, val)
  local switch = getglobal("NewRuleSetFramePage3BoxBodyResetRound")
  local bar = getglobal("NewRuleSetFramePage3BoxBodyResetRoundScore")
  if state == 0 then
    bar:Hide()
  elseif switch:IsShown() then
    bar:Show()
  end
end

local function SwitchBtnCallback_IsChiJi(state, optionId, val)
  if state == 0 then
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar1BarLeftTitle"):Hide()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar1BarBkg"):Hide()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar1BarBkg1"):Hide()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar1BarRightTxt"):Hide()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar2BarLeftTitle"):Hide()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar2BarBkg"):Hide()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar2BarBkg1"):Hide()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar2BarRightTxt"):Hide()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar1"):Hide()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar1BarLeftBtn"):Hide()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar1BarRightBtn"):Hide()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar2"):Hide()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar2BarLeftBtn"):Hide()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar2BarRightBtn"):Hide()
    getglobal("NewRuleSetFramePage1BoxBodyVehicleHurtTitle"):SetPoint("top", "NewRuleSetFramePage1BoxBodyOpenChiJiBtn", "bottom", 0, 0)
    if CurWorld then
      CurWorld:clearGmaeMakerEventScripts()
    end
  else
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar1BarLeftTitle"):Show()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar1BarBkg"):Show()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar1BarBkg1"):Show()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar1BarRightTxt"):Show()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar2BarLeftTitle"):Show()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar2BarBkg"):Show()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar2BarBkg1"):Show()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar2BarRightTxt"):Show()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar1"):Show()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar1BarLeftBtn"):Show()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar1BarRightBtn"):Show()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar2"):Show()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar2BarLeftBtn"):Show()
    getglobal("NewRuleSetFramePage1BoxBodyChiJiSetBar2BarRightBtn"):Show()
    getglobal("NewRuleSetFramePage1BoxBodyVehicleHurtTitle"):SetPoint("top", "NewRuleSetFramePage1BoxBodyChiJiSetBar2", "bottom", 0, 0)
  end
end

g_NewRuleSetFrameVar = {
  SwitchBtn = {
    {
      ruleId = 2,
      btnName = "NewRuleSetFramePage1BoxBodyLockBtnSwitch",
      callback = nil,
      nameID = 6135
    },
    {
      ruleId = 6,
      btnName = "NewRuleSetFramePage1BoxBodyPutBtnSwitch",
      callback = nil,
      nameID = 6136
    },
    {
      ruleId = 7,
      btnName = "NewRuleSetFramePage1BoxBodyUseBtnSwitch",
      callback = nil,
      nameID = 6137
    },
    {
      ruleId = 5,
      btnName = "NewRuleSetFramePage1BoxBodyDestroyBtnSwitch",
      callback = nil,
      nameID = 6138
    },
    {
      ruleId = 14,
      btnName = "NewRuleSetFramePage3BoxBodyLimitTimeSwitch",
      callback = SwitchBtnCallback_IsLimitGameTime,
      nameID = 6158
    },
    {
      ruleId = 15,
      btnName = "NewRuleSetFramePage3BoxBodyCompleteSwitch",
      callback = SwitchBtnCallback_IsLCompletePoint,
      nameID = 6169
    },
    {
      ruleId = 23,
      btnName = "NewRuleSetFramePage3BoxBodyResetSwitch",
      callback = SwitchBtnCallback_IsReset,
      nameID = 6172
    },
    {
      ruleId = 26,
      btnName = "NewRuleSetFramePage1BoxBodyMonsterBtnSwitch",
      callback = nil,
      nameID = 6145
    },
    {
      ruleId = 32,
      btnName = "NewRuleSetFramePage5BoxBodyHeartSwitch",
      callback = nil,
      nameID = 6195
    },
    {
      ruleId = 30,
      btnName = "NewRuleSetFramePage5BoxBodyPandTSwitch",
      callback = nil,
      nameID = 6195
    },
    {
      ruleId = 24,
      btnName = "NewRuleSetFramePage5BoxBodyStartSwitch",
      callback = nil,
      nameID = 6195
    },
    {
      ruleId = 31,
      btnName = "NewRuleSetFramePage6BoxBodyLifeLimitBtnSwitch",
      callback = SwitchBtnCallback_IsLimitLife,
      nameID = 6203
    },
    {
      ruleId = 35,
      btnName = "NewRuleSetFramePage1BoxBodyOpenChiJiBtnSwitch",
      callback = SwitchBtnCallback_IsChiJi,
      nameID = 8000,
      RedTag = "OpenChiJi"
    },
    {
      ruleId = 38,
      btnName = "NewRuleSetFramePage2BoxBodyJoinAfterBeginSwitch",
      callback = nil,
      nameID = 8003,
      RedTag = "JoinAfterBegin"
    },
    {
      ruleId = 39,
      btnName = "NewRuleSetFramePage6BoxBodyCommonLifeBtnSwitch",
      callback = nil,
      RedTag = "CommonLife",
      nameID = 8027
    },
    {
      ruleId = 40,
      btnName = "NewRuleSetFramePage6BoxBodySpectatorModeBtnSwitch",
      callback = SwitchBtnCallback_IsSpectatorMode,
      nameID = 9067
    },
    {
      ruleId = 43,
      btnName = "NewRuleSetFramePage3BoxBodyResetRoundSwitch",
      callback = SwitchBtnCallback_IsResetRound,
      nameID = 1346
    },
    {
      ruleId = 9,
      btnName = "NewRuleSetFramePage5BoxBodyWatchLockBtnSwitch",
      callback = nil,
      nameID = 6185
    },
    {
      ruleId = 45,
      btnName = "NewRuleSetFramePage1BoxBodyOpenVehicleHurtBtnSwitch",
      callback = nil,
      nameID = 12034
    }
  },
  Slider = {
    {
      bkgtype = 1,
      maxvalue = 23,
      minvalue = 0,
      valueStep = 1,
      ruleId = 1,
      optionId = 8,
      leftNameID = 6134,
      btnName = "NewRuleSetFramePage1BoxBodyTimeBar"
    },
    {
      bkgtype = 1,
      maxvalue = 40,
      minvalue = 1,
      valueStep = 1,
      ruleId = 4,
      optionId = 8,
      leftNameID = 6140,
      btnName = "NewRuleSetFramePage2BoxBodyPlayerLimitBar"
    },
    {
      bkgtype = 1,
      maxvalue = 40,
      minvalue = 1,
      valueStep = 1,
      ruleId = 11,
      optionId = 8,
      leftNameID = 6140,
      btnName = "NewRuleSetFramePage2BoxBodyNeedPlayerBar"
    },
    {
      bkgtype = 1,
      maxvalue = 100,
      minvalue = 1,
      valueStep = 1,
      ruleId = 42,
      optionId = 8,
      leftNameID = 6140,
      btnName = "NewRuleSetFramePage2BoxBodyCountdownBar"
    },
    {
      bkgtype = 1,
      maxvalue = 60,
      minvalue = 1,
      valueStep = 1,
      ruleId = 14,
      optionId = 37,
      leftNameID = 6159,
      btnName = "NewRuleSetFramePage3BoxBodyGameTimeBar"
    },
    {
      bkgtype = 1,
      maxvalue = 99,
      minvalue = 0,
      valueStep = 1,
      ruleId = 16,
      optionId = 8,
      leftNameID = 6165,
      btnName = "NewRuleSetFramePage3BoxBodyPointGet1Bar"
    },
    {
      bkgtype = 1,
      maxvalue = 99,
      minvalue = 0,
      valueStep = 1,
      ruleId = 17,
      optionId = 8,
      leftNameID = 6166,
      btnName = "NewRuleSetFramePage3BoxBodyPointGet2Bar"
    },
    {
      bkgtype = 1,
      maxvalue = 99,
      minvalue = 0,
      valueStep = 1,
      ruleId = 18,
      optionId = 8,
      leftNameID = 6167,
      btnName = "NewRuleSetFramePage3BoxBodyPointGet3Bar"
    },
    {
      bkgtype = 1,
      maxvalue = 99,
      minvalue = 0,
      valueStep = 1,
      ruleId = 33,
      optionId = 8,
      leftNameID = 21582,
      btnName = "NewRuleSetFramePage3BoxBodyPointGet4Bar"
    },
    {
      bkgtype = 1,
      maxvalue = 999,
      minvalue = 1,
      valueStep = 1,
      ruleId = 15,
      optionId = 8,
      leftNameID = 6170,
      btnName = "NewRuleSetFramePage3BoxBodyPointNeedBar"
    },
    {
      bkgtype = 1,
      maxvalue = 100,
      minvalue = 1,
      valueStep = 1,
      ruleId = 8,
      optionId = 23,
      leftNameID = 6148,
      btnName = "NewRuleSetFramePage1BoxBodyForceBar"
    },
    {
      bkgtype = 1,
      maxvalue = 6,
      minvalue = 0,
      valueStep = 1,
      ruleId = 12,
      optionId = 8,
      leftNameID = 6174,
      btnName = "NewRuleSetFramePage4BoxBodyTeamNumBar"
    },
    {
      bkgtype = 1,
      maxvalue = 99,
      minvalue = 1,
      valueStep = 1,
      ruleId = 31,
      optionId = 83,
      leftNameID = 6204,
      btnName = "NewRuleSetFramePage6BoxBodyLifeNumBar"
    },
    {
      bkgtype = 1,
      maxvalue = 320,
      minvalue = 0,
      valueStep = 1,
      ruleId = 19,
      optionId = 44,
      leftNameID = 6205,
      btnName = "NewRuleSetFramePage6BoxBodyReliveTimeBar"
    },
    {
      bkgtype = 1,
      maxvalue = 99,
      minvalue = 1,
      valueStep = 1,
      ruleId = 20,
      optionId = 44,
      leftNameID = 6206,
      btnName = "NewRuleSetFramePage6BoxBodyReliveProtectBar"
    },
    {
      bkgtype = 1,
      maxvalue = 100,
      minvalue = 1,
      valueStep = 1,
      ruleId = 36,
      optionId = 8,
      leftNameID = 8001,
      unitNameID = 8005,
      btnName = "NewRuleSetFramePage1BoxBodyChiJiSetBar1Bar"
    },
    {
      bkgtype = 1,
      maxvalue = 600,
      minvalue = 1,
      valueStep = 1,
      ruleId = 37,
      optionId = 8,
      leftNameID = 8002,
      unitNameID = 6283,
      btnName = "NewRuleSetFramePage1BoxBodyChiJiSetBar2Bar"
    },
    {
      bkgtype = 1,
      maxvalue = 100,
      minvalue = 1,
      valueStep = 1,
      ruleId = 44,
      optionId = 8,
      leftNameID = 1347,
      btnName = "NewRuleSetFramePage3BoxBodyResetRoundScoreBar"
    }
  },
  Slider2Tick = {
    {
      ruleId = 3,
      optionId = 8,
      leftNameID = 6140,
      bottomTxts = {
        6141,
        6142,
        6143
      },
      optionIdList = {
        60,
        10,
        11
      },
      btnItemUI = "NewRuleSetFramePage1BoxBodyWeather"
    },
    {
      ruleId = 10,
      optionId = 8,
      leftNameID = 6140,
      bottomTxts = {
        6154,
        6155,
        6156
      },
      optionIdList = {
        30,
        31,
        70
      },
      btnItemUI = "NewRuleSetFramePage2BoxBodyStart"
    },
    {
      ruleId = 22,
      optionId = 8,
      leftNameID = 6160,
      bottomTxts = {
        6161,
        6162,
        6163
      },
      optionIdList = {
        75,
        76,
        77
      },
      btnItemUI = "NewRuleSetFramePage3BoxBodyOver"
    },
    {
      ruleId = 13,
      optionId = 8,
      leftNameID = 6140,
      bottomTxts = {
        6176,
        6177,
        6178
      },
      optionIdList = {
        59,
        58,
        57
      },
      btnItemUI = "NewRuleSetFramePage4BoxBodyMode"
    },
    {
      ruleId = 28,
      optionId = 8,
      leftNameID = 6140,
      bottomTxts = {6187, 6188},
      optionIdList = {65, 66},
      btnItemUI = "NewRuleSetFramePage5BoxBodyMapShow"
    },
    {
      ruleId = 21,
      optionId = 8,
      leftNameID = 6140,
      bottomTxts = {
        6190,
        6191,
        6192,
        6193
      },
      optionIdList = {
        71,
        72,
        73,
        74
      },
      btnItemUI = "NewRuleSetFramePage5BoxBodyNameShow"
    },
    {
      ruleId = 29,
      optionId = 8,
      leftNameID = 6330,
      bottomTxts = {
        6200,
        6201,
        6202,
        9088
      },
      optionIdList = {
        67,
        68,
        69,
        94
      },
      btnItemUI = "NewRuleSetFramePage6BoxBodyDie"
    },
    {
      ruleId = 27,
      optionId = 8,
      leftNameID = 6207,
      bottomTxts = {6208, 6209},
      optionIdList = {63, 64},
      btnItemUI = "NewRuleSetFramePage6BoxBodyRelivePoint"
    },
    {
      ruleId = 41,
      optionId = 8,
      leftNameID = 8040,
      bottomTxts = {
        8037,
        8038,
        8039
      },
      optionIdList = {
        91,
        92,
        93
      },
      btnItemUI = "NewRuleSetFramePage6BoxBodySpectatorModeValue"
    },
    {
      ruleId = 9,
      optionId = 0,
      leftNameID = 6140,
      bottomTxts = {
        6180,
        6181,
        6182,
        29992,
        6183,
        6184
      },
      optionIdList = {
        24,
        25,
        26,
        95,
        78,
        88
      },
      btnItemUI = "NewRuleSetFramePage5BoxBodyWatch"
    }
  },
  Line = {
    {
      lineNameUI = "NewRuleSetFramePage1BoxBodyTitleName",
      nameId = 6133
    },
    {
      lineNameUI = "NewRuleSetFramePage1BoxBodyBlockTitleName",
      nameId = 4803
    },
    {
      lineNameUI = "NewRuleSetFramePage1BoxBodyWeatherTitleName",
      nameId = 6139
    },
    {
      lineNameUI = "NewRuleSetFramePage1BoxBodyMonsterTitleName",
      nameId = 6144
    },
    {
      lineNameUI = "NewRuleSetFramePage1BoxBodyForceTitleName",
      nameId = 6583
    },
    {
      lineNameUI = "NewRuleSetFramePage1BoxBodyChiJiSetTitleName",
      nameId = 8004
    },
    {
      lineNameUI = "NewRuleSetFramePage1BoxBodyVehicleHurtTitleName",
      nameId = 12033
    },
    {
      lineNameUI = "NewRuleSetFramePage2BoxBodyPlayerLimitTitleName",
      nameId = 6149
    },
    {
      lineNameUI = "NewRuleSetFramePage2BoxBodyNeedPlayerTitleName",
      nameId = 6211
    },
    {
      lineNameUI = "NewRuleSetFramePage2BoxBodyNeedStartTitleName",
      nameId = 6152
    },
    {
      lineNameUI = "NewRuleSetFramePage2BoxBodyCountdownTitleName",
      nameId = 1344
    },
    {
      lineNameUI = "NewRuleSetFramePage3BoxBodyGameTimeTitleName",
      nameId = 6157
    },
    {
      lineNameUI = "NewRuleSetFramePage3BoxBodyPointTitleName",
      nameId = 6164
    },
    {
      lineNameUI = "NewRuleSetFramePage3BoxBodyAimPointTitleName",
      nameId = 6168
    },
    {
      lineNameUI = "NewRuleSetFramePage3BoxBodyResetTitleName",
      nameId = 6171
    },
    {
      lineNameUI = "NewRuleSetFramePage4BoxBodyTeamTitleName",
      nameId = 6173
    },
    {
      lineNameUI = "NewRuleSetFramePage4BoxBodyModeTitleName",
      nameId = 6175
    },
    {
      lineNameUI = "NewRuleSetFramePage5BoxBodyWatchTitleName",
      nameId = 6179
    },
    {
      lineNameUI = "NewRuleSetFramePage5BoxBodyMapShowTitleName",
      nameId = 6186
    },
    {
      lineNameUI = "NewRuleSetFramePage5BoxBodyNameShowTitleName",
      nameId = 6189
    },
    {
      lineNameUI = "NewRuleSetFramePage5BoxBodyHeartTitleName",
      nameId = 6194
    },
    {
      lineNameUI = "NewRuleSetFramePage5BoxBodyPandTTitleName",
      nameId = 6196
    },
    {
      lineNameUI = "NewRuleSetFramePage5BoxBodyStartTitleName",
      nameId = 6197
    },
    {
      lineNameUI = "NewRuleSetFramePage6BoxBodyMusicTitleName",
      nameId = 6198
    },
    {
      lineNameUI = "NewRuleSetFramePage6BoxBodyDieTitleName",
      nameId = 6199
    },
    {
      lineNameUI = "NewRuleSetFramePage6BoxBodyLifeTitleName",
      nameId = 6331
    },
    {
      lineNameUI = "NewRuleSetFramePage6BoxBodyReliveTitleName",
      nameId = 6210
    },
    initName = function(self)
      print("initName:")
      for i = 1, #self do
        if HasUIFrame(self[i].lineNameUI) then
          getglobal(self[i].lineNameUI):SetText(GetS(self[i].nameId))
        end
      end
    end
  }
}

function NewRuleSetFrame_OnLoad()
  Log("NewRuleSetFrame_OnLoad:")
  getglobal("NewRuleSetFrameTitleName"):SetText(GetS(13000))
  getglobal("NewRuleSetFrameHelpBtn"):Hide()
  getglobal("NewRuleSetFrameTitleBkgHelp"):Hide()
  getglobal("NewRuleSetFrameTitleName"):SetAnchorOffset(30, 0)
  g_NewRuleSetFrameVar.Line:initName()
  NewRuleSetFrameLeftBtnInit()
  NewRuleSetFrameSwitchPageState(1)
  LoadGameRule()
  NewRuleSetFrameSettingTypeInit()
  UITemplateBaseFuncMgr:registerFunc("NewRuleSetFrameCloseBtn", NewRuleSetFrameCloseBtn_OnClick, "\229\159\186\231\161\128\232\174\190\231\189\174\229\133\179\233\151\173\230\140\137\233\146\174")
end

function NewRuleSetFrame_OnShow()
  print("NewRuleSetFrame_OnShow:")
  HideAllFrame("NewRuleSetFrame", true)
  ClientCurGame:setOperateUI(true)
  NewRuleSetFrameInitRuleSets()
  if not AccountManager:getNoviceGuideState("editmode") then
    AccountManager:setNoviceGuideState("editmode", true)
    getglobal("GongNengFrameRuleSetGNBtnRedTag"):Hide()
  end
  NewRuleSetFrameSwitchSetting(1)
end

function NewRuleSetFrame_OnHide()
  ShowMainFrame()
  ClientCurGame:setOperateUI(false)
  if CurMainPlayer and not CurMainPlayer:isSightMode() then
    CurMainPlayer:setSightMode(true)
    if getglobal("PcGuideKeySightMode"):IsShown() then
      getglobal("PcGuideKeySightMode"):Hide()
    end
  end
  CloseAllDeveloperWindow()
end

function NewRuleSetFrameCloseBtn_OnClick()
  CloseAllDeveloperWindow()
  getglobal("NewRuleSetFrame"):Hide()
  DeveloperGlobalSwitchTab = true
end

function NewRuleSetFrameLeftBtn_OnClick()
  local index = this:GetClientID()
  if index < 10 then
    NewRuleSetFrameSwitchPageState(index)
  else
    index = index % 10
    NewRuleSetFrameSwitchSetting(index)
  end
  if index == 1 and not AccountManager:getNoviceGuideState("basesetWorldset") then
    AccountManager:setNoviceGuideState("basesetWorldset", true)
    local RedTag = getglobal(this:GetName() .. "RedTag")
    RedTag:Hide()
  end
end

function NewRuleSetFrameLeftBtnInit()
  local btnHeight = 60
  local y = 10
  for i = 1, 99 do
    local btn = "NewRuleSetFrameLeftBoxBtn" .. i
    local name = btn .. "Name"
    if HasUIFrame(btn) then
      local btnObj = getglobal(btn)
      local nameObj = getglobal(name)
      btnObj:SetPoint("top", "NewRuleSetFrameLeftBoxPlane", "top", 0, y)
      nameObj:SetText(GetS(g_NewRuleSetFrameLeftBtnInfos[i].nameId))
      y = y + btnHeight
    end
    if i == 1 then
      local retTag = getglobal(btn .. "RedTag")
      if not AccountManager:getNoviceGuideState("basesetWorldset") then
        retTag:Show()
      else
        retTag:Hide()
      end
    end
  end
end

function NewRuleSetFrameLeftBtnSwitch(index)
  for i = 1, 99 do
    local btn = "NewRuleSetFrameLeftBoxBtn" .. i
    if HasUIFrame(btn) then
      local name = getglobal(btn .. "Name")
      local normal = getglobal(btn .. "Normal")
      local checked = getglobal(btn .. "Checked")
      local arrow = getglobal(btn .. "Jiantou")
      if index == i then
        normal:Hide()
        checked:Show()
        arrow:Show()
        arrow:SetAngle(180)
      else
        normal:Show()
        checked:Hide()
        arrow:Hide()
      end
    else
      break
    end
  end
end

function NewRuleSetFrameSwitchPage(index)
  Log("NewRuleSetFrameSwitchPage:")
  if index ~= g_NewRuleSetFrame_CurPage then
    Log("g_NewRuleSetFrame_CurPage = " .. g_NewRuleSetFrame_CurPage)
    local NextFrameName = "NewRuleSetFramePage" .. index
    if HasUIFrame(NextFrameName) then
      getglobal(NextFrameName):Show()
      for i = 1, 99 do
        local frameName = "NewRuleSetFramePage" .. i
        if not HasUIFrame(frameName) then
          break
        end
        Log("frameName = " .. frameName)
        if i ~= index then
          getglobal(frameName):Hide()
        end
      end
      NewRuleSetFrameLeftBtnSwitch(index)
      g_NewRuleSetFrame_CurPage = index
    end
  end
end

function NewRuleSetFrameSwitchPageState(index)
  NewRuleSetFrameSwitchPage(index)
end

function NewRuleSetFrameRuleConverBtn_OnClick()
  RuleFrameConverBtn_OnClick()
  CloseAllDeveloperWindow()
  getglobal("NewRuleSetFrame"):Hide()
  DeveloperGlobalSwitchTab = true
end

function RulesSetSliderLeftRightBtn_OnClick()
  Log("RulesSetSliderLeftRightBtn_OnClick:")
  local myName = this:GetName()
  if g_NewRuleSetFrameVar and g_NewRuleSetFrameVar.Slider then
    for i = 1, #g_NewRuleSetFrameVar.Slider do
      local SliderName = g_NewRuleSetFrameVar.Slider[i].btnName
      if string.find(myName, SliderName) then
        local oldVal = getglobal(SliderName):GetValue()
        local val = oldVal
        if string.find(myName, "LeftBtn") then
          val = val - 1
        else
          val = val + 1
        end
        getglobal(SliderName):SetValue(val)
        break
      end
    end
  end
end

function RuleTickBtnTemplate_OnClick()
  local itemUI = this:GetParent()
  local id = this:GetClientID()
  RulesSet_SetTickState(itemUI, id)
  if g_NewRuleSetFrameVar and g_NewRuleSetFrameVar.Slider2Tick then
    for i = 1, #g_NewRuleSetFrameVar.Slider2Tick do
      if g_NewRuleSetFrameVar.Slider2Tick[i].btnItemUI == itemUI then
        print("ok:")
        local node = g_NewRuleSetFrameVar.Slider2Tick[i]
        local ruleId = node.ruleId
        local optionId = node.optionIdList[id]
        print("ruleId = ", ruleId, ", optionId = ", optionId)
        CurWorld:setGameRule(ruleId, optionId, 0)
        if ruleId == 9 then
          local switchName = "NewRuleSetFramePage5BoxBodyWatchLockBtnSwitch"
          if id == 5 or id == 6 then
            TemplateSwitchBtn_SetState(switchName, 1, true)
            getglobal(switchName):Disable()
            break
          end
          if id <= 4 then
            TemplateSwitchBtn_SetState("NewRuleSetFramePage5BoxBodyWatchLockBtnSwitch", 0, true)
            getglobal(switchName):Enable()
          end
        end
        break
      end
    end
  end
end

function RulesSet_SetTickState(itemUI, selectIndex)
  print("RulesSet_SetTickState:", itemUI, selectIndex)
  for i = 1, 6 do
    local tickBtnUI = itemUI .. "Btn" .. i
    local tick = getglobal(tickBtnUI .. "Tick")
    if i == selectIndex then
      tick:Show()
    else
      tick:Hide()
    end
  end
end

function RulesSetCommomTickBtn_Init()
  print("RulesSetCommomTickBtn_Init:---------------------")
  if g_NewRuleSetFrameVar and g_NewRuleSetFrameVar.Slider2Tick then
    local Slider2Tick = g_NewRuleSetFrameVar.Slider2Tick
    for i = 1, #Slider2Tick do
      local node = Slider2Tick[i]
      if node then
        local itemUI = node.btnItemUI
        local title = getglobal(itemUI .. "LeftTitle")
        local ruleId = node.ruleId
        local optionId = 0
        local val = 0
        local selectIndex = 1
        local optionId, val = CurWorld:getRuleOptionID(ruleId, optionId, val)
        print("i = ", i, ", btnName = " .. itemUI .. ", optionId = " .. optionId .. ", val = " .. val)
        title:SetText(GetS(node.leftNameID))
        local offsetX = 335
        local offsetY = 0
        for j = 1, 6 do
          local tickBtnUI = itemUI .. "Btn" .. j
          if HasUIFrame(tickBtnUI) then
            local tickBtn = getglobal(tickBtnUI)
            local tickBtnName = getglobal(tickBtnUI .. "Name")
            if j <= #node.bottomTxts then
              tickBtn:Show()
              tickBtnName:SetText(GetS(node.bottomTxts[j]))
              tickBtn:SetPoint("left", itemUI, "left", offsetX, offsetY)
              offsetX = offsetX + 200
              if j == 3 then
                offsetX = 335
                offsetY = 40
              end
              if node.optionIdList[j] == optionId then
                selectIndex = j
              end
            else
              tickBtn:Hide()
            end
          end
        end
        print("selectIndex = ", selectIndex)
        RulesSet_SetTickState(itemUI, selectIndex)
      end
    end
  end
  print("RulesSetCommomTickBtn_Init:end------------------")
end

function RulesSetCommomSlider_OnValueChanged()
  Log("RulesSetCommomSlider_OnValueChanged:")
  local SliderName = this:GetName()
  local value = getglobal(SliderName):GetValue()
  if g_NewRuleSetFrameVar and g_NewRuleSetFrameVar.Slider then
    for i = 1, #g_NewRuleSetFrameVar.Slider do
      local btnName = g_NewRuleSetFrameVar.Slider[i].btnName
      if btnName == SliderName then
        local maxvalue = g_NewRuleSetFrameVar.Slider[i].maxvalue
        local minvalue = g_NewRuleSetFrameVar.Slider[i].minvalue
        local ruleId = g_NewRuleSetFrameVar.Slider[i].ruleId
        local optionId = g_NewRuleSetFrameVar.Slider[i].optionId
        local callback = g_NewRuleSetFrameVar.Slider[i].callback
        local bkgtype = g_NewRuleSetFrameVar.Slider[i].bkgtype
        local optionIdList = g_NewRuleSetFrameVar.Slider[i].optionIdList
        local offset = maxvalue - minvalue
        local ratio = (value - minvalue) / offset
        local AllWidth = 338
        if offset == 1 then
          AllWidth = 193
        end
        local width = math.floor(AllWidth * ratio)
        local bkg1 = btnName .. "Bkg1"
        Log("btnName = " .. btnName .. ", optionId = " .. optionId .. ", value = " .. value .. ", offset = " .. offset .. ", ratio = " .. ratio .. ", width = " .. width)
        if optionIdList and 0 < #optionIdList then
          optionId = optionIdList[value + 1]
          Log("1. optionIdList: optionId = " .. optionId)
          CurWorld:setGameRule(ruleId, optionId, 0)
        else
          Log("1. Don`t Have optionIdList.")
          if SliderName == "NewRuleSetFramePage1BoxBodyForceBar" then
            value = value / 10
          end
          CurWorld:setGameRule(ruleId, optionId, value)
        end
        getglobal(bkg1):ChangeTexUVWidth(width)
        getglobal(bkg1):SetWidth(width)
        if 1 == bkgtype then
          RestSliderValueChanged_CommonCallback1(SliderName)
          break
        end
        if 2 == bkgtype then
          RestSliderValueChanged_CommonCallback2(SliderName)
        end
        break
      end
    end
  end
end

function RulesSetCommomSlider_OnMouseUp()
  Log("RulesSetCommomSlider_OnMouseUp:")
  local SliderName = this:GetName()
  local value = getglobal(SliderName):GetValue()
  if g_NewRuleSetFrameVar and g_NewRuleSetFrameVar.Slider then
    for i = 1, #g_NewRuleSetFrameVar.Slider do
      local btnName = g_NewRuleSetFrameVar.Slider[i].btnName
      if btnName == SliderName and g_NewRuleSetFrameVar.Slider[i].bkgtype == 2 then
        local maxvalue = g_NewRuleSetFrameVar.Slider[i].maxvalue
        local minvalue = g_NewRuleSetFrameVar.Slider[i].minvalue
        local ruleId = g_NewRuleSetFrameVar.Slider[i].ruleId
        local optionId = g_NewRuleSetFrameVar.Slider[i].optionId
        local callback = g_NewRuleSetFrameVar.Slider[i].callback
        local bkgtype = g_NewRuleSetFrameVar.Slider[i].bkgtype
        local offset = maxvalue - minvalue
        local ratio = value / offset
        local AllWidth = 338
        if offset == 1 then
          AllWidth = 193
        end
        local width = math.floor(AllWidth * ratio)
        local bkg1 = btnName .. "Bkg1"
        Log("btnName = " .. btnName .. ", value = " .. value .. ", offset = " .. offset .. ", ratio = " .. ratio .. ", width = " .. width)
        getglobal(btnName):SetValue(value)
        break
      end
    end
  end
end

function RulesSetCommomSlider_Init()
  Log("RulesSetCommomSlider_Init:")
  if g_NewRuleSetFrameVar and g_NewRuleSetFrameVar.Slider then
    for i = 1, #g_NewRuleSetFrameVar.Slider do
      local btnName = g_NewRuleSetFrameVar.Slider[i].btnName
      local maxvalue = g_NewRuleSetFrameVar.Slider[i].maxvalue
      local minvalue = g_NewRuleSetFrameVar.Slider[i].minvalue
      local ruleId = g_NewRuleSetFrameVar.Slider[i].ruleId
      local optionIdList = g_NewRuleSetFrameVar.Slider[i].optionIdList
      local optionId = 0
      local val = 0
      local optionId, val = CurWorld:getRuleOptionID(ruleId, optionId, val)
      Log("btnName = " .. btnName .. ", optionId = " .. optionId .. ", val = " .. val)
      local barObj = getglobal(btnName)
      local maxvalue = g_NewRuleSetFrameVar.Slider[i].maxvalue
      local minvalue = g_NewRuleSetFrameVar.Slider[i].minvalue
      local valuestep = g_NewRuleSetFrameVar.Slider[i].minvalue
      if maxvalue and minvalue then
        barObj:SetMaxValue(maxvalue)
        barObj:SetMinValue(minvalue)
        barObj:SetValueStep(1)
      end
      local leftNameID = g_NewRuleSetFrameVar.Slider[i].leftNameID
      if leftNameID then
        Log("leftName = " .. GetS(leftNameID))
        local leftName = getglobal(btnName .. "LeftTitle")
        leftName:SetText(GetS(leftNameID))
      end
      local bkgtype = g_NewRuleSetFrameVar.Slider[i].bkgtype
      if bkgtype and leftNameID then
        local barbkg = getglobal(btnName .. "Bkg")
        local barbkg1 = getglobal(btnName .. "Bkg1")
        local bottomTxt = getglobal(btnName .. "BottomTxt")
        local rightTxt = getglobal(btnName .. "RightTxt")
        local leftBtn = getglobal(btnName .. "LeftBtn")
        local rightBtn = getglobal(btnName .. "RightBtn")
        local bkg1Width = barbkg1:GetWidth()
        if bkgtype == 1 then
          barbkg1:ChangeTexUVWidth(bkg1Width)
          barbkg:SetSize(338, 6)
          barbkg1:SetSize(bkg1Width, 6)
          rightTxt:Show()
          bottomTxt:Hide()
          leftBtn:Show()
          rightBtn:Show()
        elseif bkgtype == 2 then
        end
      end
      if optionIdList and 0 < #optionIdList then
        for jj = 1, #optionIdList do
          if optionIdList[jj] == optionId then
            val = jj - 1
            Log("jj = " .. jj .. ", so val = " .. val)
          end
        end
      end
      if btnName == "NewRuleSetFramePage1BoxBodyForceBar" then
        Log("after val = " .. val)
        val = val * 10
      end
      getglobal(btnName):SetValue(val)
      if callback then
        Log("Have callback!!!")
        callback()
      else
      end
    end
  end
end

function RulesSetCommomSwitchBtn_Init()
  Log("RulesSetCommomSwitchBtn_Init:")
  local ruleId = 1
  local optionId = 0
  local val = 0
  local state = 0
  if g_NewRuleSetFrameVar and g_NewRuleSetFrameVar.SwitchBtn then
    for i = 1, #g_NewRuleSetFrameVar.SwitchBtn do
      local ruleId = g_NewRuleSetFrameVar.SwitchBtn[i].ruleId
      local btnName = g_NewRuleSetFrameVar.SwitchBtn[i].btnName
      local optionId = 0
      local val = 0
      local state = 0
      optionId, val = CurWorld:getRuleOptionID(ruleId, optionId, val)
      Log("ruleId = " .. ruleId .. ", optionId = " .. optionId .. "val = " .. val)
      if optionId == 2 then
        state = 0
      elseif optionId == 1 then
        state = 1
      elseif optionId == 33 then
        state = 0
      elseif optionId == 61 then
        state = 0
      elseif optionId == 79 then
        state = 0
      else
        state = 1
      end
      RuleSetFrameSetSwitchBtnState(btnName, state)
      local callback = g_NewRuleSetFrameVar.SwitchBtn[i].callback
      if callback then
        Log("Have callback")
        callback(state, optionId, val)
      end
      nameID = g_NewRuleSetFrameVar.SwitchBtn[i].nameID
      if nameID then
        getglobal(btnName .. "Title"):SetText(GetS(nameID))
      end
      RedTag = g_NewRuleSetFrameVar.SwitchBtn[i].RedTag
      redtagObj = getglobal(btnName .. "RedTag")
      redtagObj:Hide()
      if RedTag and not AccountManager:getNoviceGuideState(RedTag) then
        redtagObj:Show()
      end
    end
  end
end

function NewRuleSetFrameInitRuleSets()
  Log("NewRuleSetFrameInitRuleSets:")
  RulesSetCommomSlider_Init()
  RulesSetCommomTickBtn_Init()
  RulesSetCommomSwitchBtn_Init()
  WatchSetSwitchInit()
  SetMusicBtnName()
  AdvancedPhysicsInit()
end

function TimeSetTimeBarLeftBtn_OnClick()
end

function TimeSetTimeBarRightBtn_OnClick()
end

function RuleSetFrameSwitchBtn_OnMouseUp()
  Log("RuleSetFrameSwitchBtn_OnMouseUp")
  local switchName = this:GetName()
  local state = 0
  local bkg = getglobal(this:GetName() .. "Bkg")
  local point = getglobal(switchName .. "Point")
  if point:GetRealLeft() - bkg:GetRealLeft() > 20 then
    state = 0
  else
    state = 1
  end
  TemplateSwitchBtn_SetState(switchName, state, true)
  Log("state = " .. state)
  local optionId = 2
  local value = 0
  if state == 0 then
    optionId = 2
  else
    optionId = 1
  end
  local RedTag, redtagObj
  if g_NewRuleSetFrameVar and g_NewRuleSetFrameVar.SwitchBtn then
    if switchName == "NewRuleSetFramePage5BoxBodyWatchLockBtnSwitch" then
      WatchSetSwitchBtn_OnClick(state)
      RedTag = "WatchLock"
    elseif switchName == "NewRuleSetFramePage1BoxBodyAdvancedPhysicsSwitch" then
      AdvancedPhysicsBtn_Onclick(state)
    else
      for i = 1, #g_NewRuleSetFrameVar.SwitchBtn do
        local ruleId = g_NewRuleSetFrameVar.SwitchBtn[i].ruleId
        local btnName = g_NewRuleSetFrameVar.SwitchBtn[i].btnName
        if btnName == switchName then
          Log("btnName = " .. btnName)
          CurWorld:setGameRule(ruleId, optionId, value)
          local callback = g_NewRuleSetFrameVar.SwitchBtn[i].callback
          if callback then
            Log("Have callback")
            callback(state, optionId, value)
          end
          RedTag = g_NewRuleSetFrameVar.SwitchBtn[i].RedTag
          break
        end
      end
    end
    redtagObj = getglobal(switchName .. "RedTag")
    redtagObj:Hide()
    if RedTag and not AccountManager:getNoviceGuideState(RedTag) then
      redtagObj:Hide()
      AccountManager:setNoviceGuideState(RedTag, true)
    end
  end
end

function RuleSetFrameSetSwitchBtnState(switchName, state)
  local point = getglobal(switchName .. "Point")
  if state == 1 then
  else
  end
  TemplateSwitchBtn_SetState(switchName, state, true)
end

function WeatherBar_OnValueChanged()
  Log("WeatherBar_OnValueChanged")
  local value = getglobal("NewRuleSetFramePage1BoxBodyWeatherBar"):GetValue()
  Log("value = " .. value)
end

function WeatherBar_OnMouseUp()
end

g_WatchSet_IsFirstShow = true
g_WatchSet_CurSelect = 0
g_WatchSet_optionIdList = {
  24,
  25,
  26,
  27,
  28,
  29,
  78,
  88,
  95,
  96
}

function WatchSetSwitchBtn_OnClick(state)
  Log("WatchSetSwitchBtn_OnClick")
  local ruleId = 9
  local curOpId = 0
  local val = 0
  curOpId, val = CurWorld:getRuleOptionID(ruleId, curOpId, val)
  if state == 1 then
    if val + 1 <= 3 then
      curOpId = g_WatchSet_optionIdList[val + 1 + 3]
    elseif val == 8 then
      curOpId = g_WatchSet_optionIdList[val + 1 + 1]
    end
  elseif 3 <= val and val <= 5 then
    curOpId = g_WatchSet_optionIdList[val + 1 - 3]
  elseif val == 9 then
    curOpId = g_WatchSet_optionIdList[val + 1 - 1]
  end
  CurWorld:setGameRule(ruleId, curOpId, 0)
  Log("value = " .. val .. "optionId = " .. curOpId)
end

function WatchSetSwitchInit(...)
  Log("WatchSetSwitchInit")
  local ruleId = 9
  local optionId = 0
  local value = 0
  local state = 0
  local btn = getglobal("NewRuleSetFramePage5BoxBodyWatchLockBtnSwitch")
  optionId, value = CurWorld:getRuleOptionID(ruleId, optionId, value)
  Log("optionId = " .. optionId .. "val = " .. value)
  if value < 3 then
    TemplateSwitchBtn_SetState(btn:GetName(), 0, true)
    btn:Enable()
    value = value + 1
  elseif value == 8 then
    TemplateSwitchBtn_SetState(btn:GetName(), 0, true)
    btn:Enable()
    value = value - 4
  elseif 3 <= value and value < 6 then
    TemplateSwitchBtn_SetState(btn:GetName(), 1, true)
    btn:Enable()
    value = value + 1 - 3
  elseif value == 9 then
    TemplateSwitchBtn_SetState(btn:GetName(), 1, true)
    btn:Enable()
    value = value - 5
  elseif value == 6 or value == 7 then
    TemplateSwitchBtn_SetState(btn:GetName(), 1, true)
    btn:Disable()
    value = value - 1
  end
  RulesSet_SetTickState("NewRuleSetFramePage5BoxBodyWatch", value)
  local RedTag = "WatchLock"
  local redtagObj = getglobal(btn:GetName() .. "RedTag")
  redtagObj:Hide()
  if not AccountManager:getNoviceGuideState(RedTag) then
    redtagObj:Show()
  end
end

local g_RuleOptionFrame_CurRuleId = 0

function RulePage6MusicBtn_OnClick()
  g_RuleOptionFrame_CurRuleId = 25
  getglobal("RuleOptionMusicFrame"):Show()
end

function RuleOptionMusicFrame_OnLoad()
end

local m_MusicOptionIdList = {
  9,
  49,
  50,
  51,
  52,
  53,
  54,
  55,
  56,
  48
}

function RuleOptionMusicFrame_OnShow()
  getglobal("RuleOptionMusicFrameTitleFrameName"):SetText(GetS(6140))
  local y = 0
  local frameTitle = getglobal("RuleOptionMusicFrameTitleFrameName")
  if g_RuleOptionFrame_CurRuleId == 25 then
    frameTitle:SetText(GetS(6198))
    for i = 1, 10 do
      local optionObj = getglobal("RuleOptionMusicFrameBox" .. i)
      if i <= #m_MusicOptionIdList then
        optionObj:Show()
        optionObj:SetPoint("top", "RuleOptionMusicFrameBoxPlane", "top", 0, y)
        y = y + 58
        local curOpId = 0
        local val = 0
        local ruleId = 25
        local desc = getglobal("RuleOptionMusicFrameBox" .. i .. "Desc")
        local gameRuleDef = DefMgr:getGameRuleDef(ruleId)
        if gameRuleDef then
          curOpId, val = CurWorld:getRuleOptionID(ruleId, curOpId, val)
          local optionDef = DefMgr:getRuleOptionDef(gameRuleDef.OptionID[i - 1])
          if optionDef then
            desc:SetText(optionDef.DefaultDesc)
          end
        end
      else
        optionObj:Hide()
      end
    end
    getglobal("NewRuleSetFramePage6Box"):setDealMsg(false)
  else
    if g_RuleOptionFrame_CurRuleId == 0 then
      local RuleModeNameId = {
        752,
        753,
        9005
      }
      frameTitle:SetText(GetS(750))
      for i = 1, 10 do
        local optionObj = getglobal("RuleOptionMusicFrameBox" .. i)
        if i <= #RuleModeNameId then
          optionObj:Show()
          optionObj:SetPoint("top", "RuleOptionMusicFrameBoxPlane", "top", 0, y)
          y = y + 58
          local curOpId = 0
          local val = 0
          local ruleId = 25
          local desc = getglobal("RuleOptionMusicFrameBox" .. i .. "Desc")
          desc:SetText(GetS(RuleModeNameId[i]))
        else
          optionObj:Hide()
        end
      end
    else
    end
  end
  local planeObj = getglobal("RuleOptionMusicFrameBoxPlane")
  local totalHight = 0
  local totalWidth = planeObj:GetWidth()
  if 349 <= y then
    totalHight = y
  else
    totalHight = 349
  end
  planeObj:SetSize(totalWidth, totalHight)
end

function RuleOptionMusicFrame_OnHide()
  getglobal("NewRuleSetFramePage6Box"):setDealMsg(true)
end

function RuleOptionMusicFrameCloseBtn_OnClick()
  getglobal("RuleOptionMusicFrame"):Hide()
end

function RuleOptionMusicTemplate_OnClick()
  local indexId = this:GetClientID()
  if g_RuleOptionFrame_CurRuleId == 25 then
    local indexId = this:GetClientID()
    local ruleId = 25
    local curOpId = m_MusicOptionIdList[indexId]
    CurWorld:setGameRule(ruleId, curOpId, 0)
    SetMusicBtnName()
  else
    if g_RuleOptionFrame_CurRuleId == 0 then
      CurWorld:resetGameRuleOptions(indexId)
      getglobal("NewRuleSetFrame"):Hide()
      getglobal("NewRuleSetFrame"):Show()
    else
    end
  end
  getglobal("RuleOptionMusicFrame"):Hide()
end

function SetMusicBtnName()
  Log("SetMusicBtnName:")
  local NameObj = getglobal("NewRuleSetFramePage6BoxBodyMusicBtnTitle")
  local curOpId = 0
  local val = 0
  local ruleId = 25
  local gameRuleDef = DefMgr:getGameRuleDef(ruleId)
  if gameRuleDef then
    curOpId, val = CurWorld:getRuleOptionID(ruleId, curOpId, val)
    local optionDef = DefMgr:getRuleOptionDef(curOpId)
    if optionDef then
      NameObj:SetText(optionDef.DefaultDesc)
    end
  end
end

function NewRuleSetFrameReSetBtn_OnClick()
  Log("NewRuleSetFrameReSetBtn_OnClick:")
  MessageBox(5, GetS(754))
  GetInst("MessageBoxFrameMgr"):SetClientString("\230\152\175\229\144\166\230\129\162\229\164\141\233\187\152\232\174\164\232\174\190\231\189\174")
end

function NewRuleSetFrameRuleModeBtn_OnClick()
  g_RuleOptionFrame_CurRuleId = 0
  getglobal("RuleOptionMusicFrame"):Show()
end

function ChiJiTips_OnClick()
  local tipFrame = getglobal("ChiJiTipFrame")
  if tipFrame:IsShown() then
    tipFrame:Hide()
  else
    tipFrame:Show()
  end
end

function AdvancedPhysicsTipFrame_OnLoad(...)
  getglobal("AdvancedPhysicsTipBoxContent"):SetText(GetS(6582), 140, 103, 84)
end

function AdvancedPhysicsFrameTipBtn_OnClick(...)
  local tipFrame = getglobal("AdvancedPhysicsTipFrame")
  if not tipFrame:IsShown() then
    tipFrame:Show()
  end
end

function AdvancedPhysicsFrameCloseBtn_OnClick(...)
  local tipFrame = getglobal("AdvancedPhysicsTipFrame")
  tipFrame:Hide()
end

function AdvancedPhysicsInit(...)
  getglobal("NewRuleSetFramePage1BoxBodyAdvancedPhysicsSwitchTitle"):SetText(GetS(6580))
  local state = _G.physx_config.enable
  local switchName = "NewRuleSetFramePage1BoxBodyAdvancedPhysicsSwitch"
  local point = getglobal(switchName .. "Point")
  getglobal(switchName):SetPoint("left", "NewRuleSetFramePage1BoxBodyAdvancedPhysicsSwitchTitle", "right", 45, 0)
  if state then
    point:SetPoint("right", switchName, "right", -6, -3)
  else
    point:SetPoint("left", switchName, "left", 4, -3)
  end
end

function AdvancedPhysicsBtn_Onclick(state)
  if state == 1 then
    _G.physx_config.enable = true
  else
    _G.physx_config.enable = false
  end
end

function IsFirstSetPlayResetBtn(val, hasrole)
  if val == 0 and not hasrole then
    return true
  end
  if g_PlayResetBtnState and val == 0 then
    g_PlayResetBtnState = false
    return true
  end
  return false
end

NewRuleSetFrameSettingTypeTitles = {
  GetS(584),
  GetS(13001),
  GetS(13002)
}

function NewRuleSetFrameSettingTypeInit()
  local btnHeight = 70
  local y = 19
  for i = 1, 99 do
    local btn = "NewRuleSetFrameSettingTypeBoxBtn" .. i
    local name = btn .. "Name"
    if HasUIFrame(btn) then
      local btnObj = getglobal(btn)
      local nameObj = getglobal(name)
      btnObj:SetPoint("topleft", "NewRuleSetFrameSettingTypeBoxPlane", "topleft", 0, y)
      nameObj:SetText(NewRuleSetFrameSettingTypeTitles[i])
      y = y + btnHeight
      if not EnableDeveloper and 1 < i then
        btnObj:Hide()
      end
    else
      break
    end
  end
end

function NewRuleSetFrameSettingTypeSwitch(index)
  for i = 1, 99 do
    local btn = "NewRuleSetFrameSettingTypeBoxBtn" .. i
    if HasUIFrame(btn) then
      local name = getglobal(btn .. "Name")
      local normal = getglobal(btn .. "Normal")
      local checked = getglobal(btn .. "Checked")
      if index == i then
        normal:Hide()
        checked:Show()
        name:SetTextColor(255, 153, 63)
      else
        normal:Show()
        checked:Hide()
        name:SetTextColor(158, 225, 231)
      end
    else
      break
    end
  end
end

function NewRuleSetFrameSwitchSetting(index)
  NewRuleSetFrameSettingTypeSwitch(index)
  DeveloperSwitchTab(1, index)
end

function NewRuleSetFrameShowSetFrame(isShow)
  if isShow then
    getglobal("NewRuleSetFramePage" .. g_NewRuleSetFrame_CurPage):Show()
    getglobal("NewRuleSetFrameLeftBox"):Show()
    getglobal("NewRuleSetFrameLeftBtnDiban"):Show()
    getglobal("NewRuleSetFrameRuleModeBtn"):Show()
    getglobal("NewRuleSetFrameReSetBtn"):Show()
  else
    getglobal("NewRuleSetFramePage" .. g_NewRuleSetFrame_CurPage):Hide()
    getglobal("NewRuleSetFrameLeftBox"):Hide()
    getglobal("NewRuleSetFrameLeftBtnDiban"):Hide()
    getglobal("NewRuleSetFrameRuleModeBtn"):Hide()
    getglobal("NewRuleSetFrameReSetBtn"):Hide()
  end
end
