local BasicSettingsCtrl = Class("BasicSettingsCtrl", ClassList.UIBaseCtrl)

function BasicSettingsCtrl:Create(param)
  return ClassList.BasicSettingsCtrl.new(param)
end

function BasicSettingsCtrl:Init(param)
  self.define.defaultText = "default"
  self.define.selectTypeEnum = {
    none = 0,
    type1 = 1,
    type2 = 2
  }
  self.define.CurWatch = 0
  self.define.WatchList = {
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
end

function BasicSettingsCtrl:Start()
  self:InitSwitchBtnsCallback()
  self.view:InitLinesName(self.model:GetLinesData())
end

function BasicSettingsCtrl:Refresh()
  self.view:InitSwitchBtns(self.model:GetSwitchBtns())
  self.view:InitSliders(self.model:GetSlidersData())
  self.view:InitTickBtns(self.model:GetTickBtnsData())
  self.view:WatchSetTickBtnInit()
  self.view:InitTab(self.model:GetSelectTabIndex(), self.model:GetLeftTabsInfo())
end

function BasicSettingsCtrl:Reset()
  self.model:SetSelectTimes(0)
end

function BasicSettingsCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function BasicSettingsCtrl:tabBtnClicked()
  local index = this:GetClientID()
  if index == 7 then
    GetInst("UIManager"):Open("StartSetting")
    return
  end
  self.model:SetSelectTabIndex(index)
  self.view:UpdateSelectTab(index, self.model:GetLeftTabsInfo())
end

function BasicSettingsCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function BasicSettingsCtrl:InitSwitchBtnsCallback()
  local function pollutionCallback(state, optionId, val)
    self:PollutionSwitchCallback(state, optionId, val)
  end
  
  self.model:SetSwitchBtnsCallback(35, pollutionCallback)
  
  local function limitGameTime(state, optionId, val)
    self:LimitGameTime(state, optionId, val)
  end
  
  self.model:SetSwitchBtnsCallback(14, limitGameTime)
  
  local function isReachScoreToWin(state, optionId, val)
    self:IsReachScoreToWin(state, optionId, val)
  end
  
  self.model:SetSwitchBtnsCallback(15, isReachScoreToWin)
  
  local function isQuitGameReset(state, optionId, val)
    self:IsQuitGameReset(state, optionId, val)
  end
  
  self.model:SetSwitchBtnsCallback(23, isQuitGameReset)
  
  local function isResetRoundMode(state, optionId, val)
    self:IsResetRoundMode(state, optionId, val)
  end
  
  self.model:SetSwitchBtnsCallback(43, isResetRoundMode)
  
  local function isLimitLife(state, optionId, val)
    self:IsLimitLife(state, optionId, val)
  end
  
  self.model:SetSwitchBtnsCallback(31, isLimitLife)
  
  local function isLoserWatching(state, optionId, val)
    self:IsLoserWatching(state, optionId, val)
  end
  
  self.model:SetSwitchBtnsCallback(40, isLoserWatching)
end

function BasicSettingsCtrl:SliderLeftRightBtnClick()
  local sliderLeftRightBtnName = this:GetName()
  local sliders = self.model:GetSlidersData()
  if sliders then
    for i = 1, #sliders do
      local SliderName = sliders[i].btnName
      if string.find(sliderLeftRightBtnName, SliderName) then
        local oldVal = getglobal(SliderName):GetValue()
        local val = oldVal
        if string.find(sliderLeftRightBtnName, "LeftBtn") then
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

function BasicSettingsCtrl:SliderValueChanged()
  local SliderName = this:GetName()
  local value = getglobal(SliderName):GetValue()
  local sliders = self.model:GetSlidersData()
  if sliders then
    for i = 1, #sliders do
      local btnName = sliders[i].btnName
      if btnName == SliderName then
        local maxvalue = sliders[i].maxvalue
        local minvalue = sliders[i].minvalue
        local ruleId = sliders[i].ruleId
        local optionId = sliders[i].optionId
        local callback = sliders[i].callback
        local bkgtype = sliders[i].bkgtype
        local optionIdList = sliders[i].optionIdList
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
          if SliderName == "BasicSettingsWorldSettingBoxBodyForceBar" then
            value = value / 10
          end
          CurWorld:setGameRule(ruleId, optionId, value)
        end
        getglobal(bkg1):ChangeTexUVWidth(width)
        getglobal(bkg1):SetWidth(width)
        if 1 == bkgtype then
          self:SliderValueChangedCallback(SliderName)
          break
        end
        if 2 == bkgtype then
          self:SliderValueChangedCallback2(SliderName)
        end
        break
      end
    end
  end
end

function BasicSettingsCtrl:SliderValueChangedCallback(sliderName)
  Log("SliderValueChangedCallback: sliderName = " .. sliderName)
  local value = getglobal(sliderName):GetValue()
  local sliders = self.model:GetSlidersData()
  if sliders then
    for i = 1, #sliders do
      local btnName = sliders[i].btnName
      if btnName == sliderName then
        local textName = sliderName .. "RightTxt"
        if sliderName == "BasicSettingsWorldSettingBoxBodyForceBar" then
          value = value / 10
        end
        if textName then
          local text = value or ""
          local unitNameID = sliders[i].unitNameID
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

function BasicSettingsCtrl:SliderValueChangedCallback2(sliderName)
  Log("SliderValueChangedCallback2: sliderName = " .. sliderName)
  local value = getglobal(sliderName):GetValue()
  local sliders = self.model:GetSlidersData()
  if sliders then
    for i = 1, #sliders do
      local btnName = sliders[i].btnName
      if btnName == sliderName then
        local minvalue = sliders[i].minvalue
        local maxvalue = sliders[i].maxvalue
        local bottomTxts = sliders[i].bottomTxts
        if bottomTxts and 0 < #bottomTxts then
          local text = GetS(bottomTxts[value + 1])
          Log("text = " .. text .. ", value = " .. value)
          getglobal(sliderName .. "BottomTxt"):SetText(text)
        end
        break
      end
    end
  end
end

function BasicSettingsCtrl:SliderOnMouseUp()
  Log("BasicSettingsCtrl:SliderOnMouseUp():")
  local SliderName = this:GetName()
  local value = getglobal(SliderName):GetValue()
  local sliders = self.model:GetSlidersData()
  if sliders then
    for i = 1, #sliders do
      local btnName = sliders[i].btnName
      if btnName == SliderName and sliders[i].bkgtype == 2 then
        getglobal(btnName):SetValue(value)
        break
      end
    end
  end
end

function BasicSettingsCtrl:SwitchBtnOnMouseDown()
  Log("SwitchBtnOnMouseDown")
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
  local RedTag
  local switchBtns = self.model:GetSwitchBtns()
  if switchBtns then
    if switchName == "BasicSettingsDisplaySettingBoxBodyWatchLockBtnSwitch" then
      self:WatchTickClicked(state)
      RedTag = "WatchLock"
    else
      for i = 1, #switchBtns do
        local ruleId = switchBtns[i].ruleId
        local btnName = switchBtns[i].btnName
        if btnName == switchName then
          Log("btnName = " .. btnName)
          CurWorld:setGameRule(ruleId, optionId, value)
          local callback = switchBtns[i].callback
          if callback then
            Log("Have callback")
            callback(state, optionId, value)
          end
          RedTag = switchBtns[i].RedTag
          break
        end
      end
    end
    if RedTag then
      self.view:SetSwitchBtnRedTag(switchName, RedTag)
    end
  end
end

function BasicSettingsCtrl:PollutionSwitchCallback(state, optionId, val)
  if state == 0 and CurWorld then
    CurWorld:clearGmaeMakerEventScripts()
  end
  self.view:PollutionInfoIsShow(state, optionId, val)
end

function BasicSettingsCtrl:LimitGameTime(state, optionId, val)
  Log("SwitchBtnCallback_IsLimitGameTime:")
  local barName = "BasicSettingsGameGoalBoxBodyGameTime"
  local bar = getglobal(barName)
  local overTitle = getglobal("BasicSettingsGameGoalBoxBodyOver")
  local myFrame = getglobal("BasicSettingsGameGoalBoxBodyGameTime")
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

function BasicSettingsCtrl:IsReachScoreToWin(state, optionId, val)
  Log("SwitchBtnCallback_IsLCompletePoint:")
  local barName = "BasicSettingsGameGoalBoxBodyPointNeed"
  local bar = getglobal(barName)
  local myFrame = getglobal("BasicSettingsGameGoalBoxBodyPointNeed")
  local frameWidth = myFrame:GetWidth()
  if state == 0 then
    bar:Hide()
    myFrame:SetSize(frameWidth, 0)
  else
    bar:Show()
    myFrame:SetSize(frameWidth, 70)
  end
end

function BasicSettingsCtrl:IsQuitGameReset(state, optionId, val)
  local switch = getglobal("BasicSettingsGameGoalBoxBodyResetRound")
  local bar = getglobal("BasicSettingsGameGoalBoxBodyResetRoundScore")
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

function BasicSettingsCtrl:IsResetRoundMode(state, optionId, val)
  local switch = getglobal("BasicSettingsGameGoalBoxBodyResetRound")
  local bar = getglobal("BasicSettingsGameGoalBoxBodyResetRoundScore")
  if state == 0 then
    bar:Hide()
  elseif switch:IsShown() then
    bar:Show()
  end
end

function BasicSettingsCtrl:IsLimitLife(state, optionId, val)
  Log("BasicSettingsCtrl:IsLimitLife:")
  local lifenumBar = getglobal("BasicSettingsOtherSettingBoxBodyLifeNum")
  local lifenumBarWidth = lifenumBar:GetWidth()
  local commonLifeBtn = getglobal("BasicSettingsOtherSettingBoxBodyCommonLifeBtn")
  local commonLifeBtnWidth = commonLifeBtn:GetWidth()
  local spectatorModeBtn = getglobal("BasicSettingsOtherSettingBoxBodySpectatorModeBtn")
  local SpectatorModeValue = getglobal("BasicSettingsOtherSettingBoxBodySpectatorModeValue")
  local spectatorModeBtnWidth = spectatorModeBtn:GetWidth()
  local SpectatorModeValueWidth = SpectatorModeValue:GetWidth()
  local myFrame = getglobal("BasicSettingsOtherSettingBoxBodyReliveTitle")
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

function BasicSettingsCtrl:IsLoserWatching(state, optionId, val)
  Log("BasicSettingsCtrl:IsLoserWatching:")
  local spectatorModeBtn = getglobal("BasicSettingsOtherSettingBoxBodySpectatorModeBtn")
  local SpectatorModeValue = getglobal("BasicSettingsOtherSettingBoxBodySpectatorModeValue")
  if state == 0 then
    SpectatorModeValue:Hide()
  elseif spectatorModeBtn:IsShown() then
    SpectatorModeValue:Show()
  end
end

function BasicSettingsCtrl:TickBtnClicked()
  local itemUI = this:GetParent()
  local id = this:GetClientID()
  self.view:SetTickState(itemUI, id)
  local tickBtns = self.model:GetTickBtnsData()
  if tickBtns then
    for i = 1, #tickBtns do
      if tickBtns[i].btnItemUI == itemUI then
        print("ok:")
        local node = tickBtns[i]
        local ruleId = node.ruleId
        local optionId = node.optionIdList[id]
        print("ruleId = ", ruleId, ", optionId = ", optionId)
        CurWorld:setGameRule(ruleId, optionId, 0)
        if ruleId == 9 then
          local switchName = "BasicSettingsDisplaySettingBoxBodyWatchLockBtnSwitch"
          if id == 5 or id == 6 then
            TemplateSwitchBtn_SetState(switchName, 1, true)
            getglobal(switchName):Disable()
            break
          end
          if id <= 4 then
            TemplateSwitchBtn_SetState("BasicSettingsDisplaySettingBoxBodyWatchLockBtnSwitch", 0, true)
            getglobal(switchName):Enable()
          end
        end
        break
      end
    end
  end
end

function BasicSettingsCtrl:WatchTickClicked(state)
  Log("WatchSetSwitchBtn_OnClick")
  local ruleId = 9
  local curOpId = 0
  local val = 0
  curOpId, val = CurWorld:getRuleOptionID(ruleId, curOpId, val)
  if state == 1 then
    if val + 1 <= 3 then
      curOpId = self.define.WatchList[val + 1 + 3]
    elseif val == 8 then
      curOpId = self.define.WatchList[val + 1 + 1]
    end
  elseif 3 <= val and val <= 5 then
    curOpId = self.define.WatchList[val + 1 - 3]
  elseif val == 9 then
    curOpId = self.define.WatchList[val + 1 - 1]
  end
  CurWorld:setGameRule(ruleId, curOpId, 0)
  Log("value = " .. val .. "optionId = " .. curOpId)
end

function BasicSettingsCtrl:MusicBtnClicked()
  local devCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
  if devCtrl then
    devCtrl:ShowOptionMusic()
  end
end

function BasicSettingsCtrl:PollutionTipBtnClicked()
  local tipFrame = getglobal("BasicSettingsWorldSettingBoxBodyPollutionTipFrame")
  if tipFrame:IsShown() then
    tipFrame:Hide()
  else
    tipFrame:Show()
  end
end
