local BasicSettingCtrl = Class("BasicSettingCtrl", ClassList.UIBaseCtrl)

function BasicSettingCtrl:Create(param)
  return ClassList.BasicSettingCtrl.new(param)
end

function BasicSettingCtrl:Init(param)
  self.define.tabs = {
    {
      name = GetS(34101),
      tabs = {
        {
          name = GetS(34102)
        },
        {
          name = GetS(6139)
        },
        {
          name = GetS(34104)
        },
        {
          name = GetS(34105)
        },
        {
          name = GetS(34106)
        }
      },
      page = "WorldSetting",
      contents = {
        {
          page = "WorldSettingTime"
        },
        {
          page = "WorldSettingWeather"
        },
        {
          page = "WorldSettingMonsterCreate"
        },
        {
          page = "WorldSettingGravity"
        },
        {
          page = "WorldSettingCarrier"
        }
      }
    },
    {
      name = GetS(34108),
      tabs = {
        {
          name = GetS(34109)
        },
        {
          name = GetS(34110)
        },
        {
          name = GetS(34111)
        },
        {
          name = GetS(37202)
        }
      },
      page = "MapRule",
      contents = {
        {
          page = "MapRuleStartSetting",
          mvc = true
        },
        {
          page = "MapRuleTarget"
        },
        {
          page = "MapRuleTeamEdit",
          mvc = true
        },
        {
          page = "MapRuleInteractiveSetting",
          mvc = true
        }
      }
    },
    {
      name = GetS(34115),
      tabs = {
        {
          name = GetS(34116)
        },
        {
          name = GetS(34117)
        },
        {
          name = GetS(34118)
        }
      },
      page = "PlayerSetting",
      contents = {
        {
          page = "PlayerSettingBehavior"
        },
        {
          page = "PlayerSettingReBorn"
        },
        {
          page = "PlayerSettingLife"
        }
      }
    },
    {
      name = GetS(34131),
      tabs = {
        {
          name = GetS(34132)
        },
        {
          name = GetS(34133)
        }
      },
      page = "DisplaySetting",
      contents = {
        {
          page = "DisplaySettingHint"
        },
        {
          page = "DisplaySettingView"
        }
      }
    },
    {
      name = GetS(34134),
      page = "BasicSettingPlayerAttr",
      tabs = {
        {
          name = GetS(34135)
        },
        {
          name = GetS(34136)
        },
        {
          name = GetS(34137)
        },
        {
          name = GetS(34138)
        }
      },
      contents = {
        {
          page = "BasicSettingPlayerAttr",
          mvc = true
        },
        {
          page = "BasicSettingPlayerAttr",
          mvc = true
        },
        {
          page = "BasicSettingPlayerAttr",
          mvc = true
        },
        {
          page = "BasicSettingPlayerAttr",
          mvc = true
        }
      }
    }
  }
  self.define.CallbackMap = {}
end

function BasicSettingCtrl:Start()
end

function BasicSettingCtrl:GetSettintManager()
  if WorldMgr then
    return WorldMgr:getBaseSettingManager()
  end
  return nil
end

function BasicSettingCtrl:Refresh()
  BasicSettingArchiveState = false
  BasicSettingArchivePropState = false
  if self.model:GetWorldId() ~= CurWorld:getOWID() then
    self.model:SetLastSelectTab()
    self.model:ResetWorldId()
  end
  local lastSelectTab = self.model:GetLastSelectTab()
  self:UpdateTabs(lastSelectTab.tabIndex, lastSelectTab.childIndex, true)
  local isSettingOpen = GetInst("QQMusicPlayerManager"):IsMapPartySettingOpened()
  self:IsShowInteractiveItem(isSettingOpen)
end

function BasicSettingCtrl:Reset()
  local lastTabIndex, lastChildIndex = self.model:GetTabIndex()
  self:OptTabPage("close", lastTabIndex, lastChildIndex)
  self.model:Reset()
  GetInst("UIManager"):Close("BasicSettingPlayerAttr")
end

function BasicSettingCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function BasicSettingCtrl:TabClicked()
  local tabIndex = this:GetClientID()
  local tabOpenState = self.model:GetTabOpenState(tabIndex)
  self.model:SetTabOpenState(tabIndex, not tabOpenState)
  self:UpdateTabs(tabIndex, 1)
  g_developerUI:HideMessageBox()
end

function BasicSettingCtrl:TabChildClicked()
  local baseIndex = 100
  local index = this:GetClientID()
  local tabIndex = math.floor(index / baseIndex)
  local tabChildIndex = index - tabIndex * baseIndex
  self:UpdateTabs(tabIndex, tabChildIndex)
  g_developerUI:HideMessageBox()
end

function BasicSettingCtrl:UpdateTabs(curTabIndex, curTabChildIndex, force)
  self.model:SetLastSelectTab(curTabIndex, curTabChildIndex)
  if curTabChildIndex == nil or curTabChildIndex <= 0 then
    curTabChildIndex = 1
  end
  local lastTabIndex, lastTabChildIndex = self.model:GetTabIndex()
  local disableOperateUI
  if self.model and self.model.GetIncomingParam and self.model:GetIncomingParam() then
    local incomingParam = self.model:GetIncomingParam()
    disableOperateUI = incomingParam.disableOperateUI == true
  end
  local param = {}
  param.disableOperateUI = disableOperateUI
  param.tabIndex = curTabIndex
  param.tabChildIndex = curTabChildIndex
  if curTabIndex ~= lastTabIndex then
    self:OptTabPage("close", lastTabIndex, lastTabChildIndex, param)
    self:OptTabPage("open", curTabIndex, curTabChildIndex, param)
    self.model:SetTabOpenState(lastTabIndex, false)
  elseif curTabChildIndex ~= lastTabChildIndex or force == true then
    self:IcommingParamTabPage(lastTabIndex, param)
    self:OptChildPage("close", lastTabIndex, lastTabChildIndex, param)
    self:OptChildPage("open", curTabIndex, curTabChildIndex, param)
  end
  local openStates = self.model:GetTabOpenStates()
  self.view:UpdateTabs(openStates, curTabIndex, curTabChildIndex)
  self.model:SetTabIndex(curTabIndex, curTabChildIndex)
end

function BasicSettingCtrl:IcommingParamTabPage(tabIdx, param)
  local tabPage = self:GetTabPage(tabIdx)
  if not tabPage then
    return
  end
  local ctrl = GetInst("UIManager"):GetCtrl(tabPage)
  if ctrl then
    ctrl.model:SetIncomingParam(param)
  end
end

function BasicSettingCtrl:OptTabPage(optType, tabIdx, childIdx, param)
  local tabPage = self:GetTabPage(tabIdx)
  if not tabPage then
    return
  end
  if optType == "open" then
    GetInst("UIManager"):Open(tabPage, param)
    getglobal(tabPage):SetPoint("top", "BasicSettingContents", "top", 0, 0)
  else
    GetInst("UIManager"):Close(tabPage, param)
  end
  self:OptChildPage(optType, tabIdx, childIdx, param)
end

function BasicSettingCtrl:OptChildPage(optType, tabIdx, childIdx, param)
  local childPage = self:GetChildPage(tabIdx, childIdx)
  if not childPage then
    return
  end
  local mvc = self.define.tabs[tabIdx].contents[childIdx].mvc
  if optType == "open" then
    if mvc == true then
      GetInst("UIManager"):Open(childPage, param)
    else
      getglobal(childPage):Show()
    end
    if getglobal(childPage).resetOffsetPos then
      getglobal(childPage):resetOffsetPos()
    end
  elseif mvc == true then
    GetInst("UIManager"):Close(childPage, param)
  else
    getglobal(childPage):Hide()
  end
end

function BasicSettingCtrl:GetTabPage(tabIdx)
  local curTab = self.define.tabs[tabIdx]
  if not curTab then
    return
  end
  return curTab.page
end

function BasicSettingCtrl:GetChildPage(tabIdx, childIdx)
  local curTab = self.define.tabs[tabIdx]
  if not curTab then
    return
  end
  local curCont = curTab.contents and curTab.contents[childIdx]
  if not curCont then
    return
  end
  return curCont.page
end

function BasicSettingCtrl:UpdateContents()
  local tabIndex, tabChildIndex = self.model:GetTabIndex()
  self.view:UpdateContents(tabIndex, tabChildIndex)
end

function BasicSettingCtrl:OnHandleUI(templateType, widgetIndex, curValue)
  local tabIndex, tabChildIndex = self.model:GetTabIndex()
  local page = self:GetTabPage(tabIndex)
  local childPage = self:GetChildPage(tabIndex, tabChildIndex)
  
  function SendEvent(page)
    local Ctrl = GetInst("UIManager"):GetCtrl(page)
    if Ctrl and Ctrl.OnHandleUI then
      Ctrl:OnHandleUI(templateType, widgetIndex, curValue)
    end
  end
  
  if childPage then
    local childMvc = self.define.tabs[tabIndex].contents[tabChildIndex].mvc
    if childMvc == true then
      SendEvent(childPage)
    end
  end
  if page and page ~= childPage then
    SendEvent(page)
  end
end

function BasicSettingCtrl:SliderValueChanged()
  local sliderName = this:GetName()
  local curValue = this:GetValue()
  local minValue = this:GetMinValue()
  local maxValue = this:GetMaxValue()
  local valueStep = this:GetValueStep()
  local ratio = (curValue - minValue) / (maxValue - minValue)
  local width = 338
  local progress = width * ratio
  local val = self.view:GetChild("RightTxt", this)
  local pro = self.view:GetChild("Bkg1", this)
  val:SetText(curValue)
  pro:ChangeTexUVWidth(progress)
  pro:SetWidth(progress)
  local index = this:GetParentFrame():GetClientID()
  self:OnHandleUI(BasicSettingTemType.templateType.slider, index, curValue)
end

function BasicSettingCtrl:SliderOnMouseUp()
  local sliderName = this:GetName()
  local curValue = this:GetValue()
  if "MapRuleStartSettingSlider2Bar" == sliderName and 1 == curValue then
    local switchName = "MapRuleStartSettingSwitch2Switch"
    local switchIndex = 7
    local state = TemplateSwitchBtn_GetState(switchName)
    if state == 0 then
      TemplateSwitchBtn_SetState(switchName, 1, true)
      self:OnHandleUI(BasicSettingTemType.templateType.switch, switchIndex, 1)
    end
  end
end

function BasicSettingCtrl:SliderLeftRightBtnClicked(isRight)
  local btnName = this:GetName()
  local parentName = this:GetParentFrame():GetName()
  local bar = getglobal(parentName .. "Bar")
  local curValue = bar:GetValue()
  local minValue = bar:GetMinValue()
  local maxValue = bar:GetMaxValue()
  local valueStep = bar:GetValueStep()
  if isRight then
    curValue = curValue + valueStep
    if maxValue < curValue then
      return
    end
  else
    curValue = curValue - valueStep
    if minValue > curValue then
      return
    end
  end
  bar:SetValue(curValue)
  if "MapRuleStartSettingSlider2BarLeftBtn" == btnName and 1 == curValue then
    local switchName = "MapRuleStartSettingSwitch2Switch"
    local switchIndex = 7
    local state = TemplateSwitchBtn_GetState(switchName)
    if state == 0 then
      TemplateSwitchBtn_SetState(switchName, 1, true)
      self:OnHandleUI(BasicSettingTemType.templateType.switch, switchIndex, 1)
    end
  end
end

function BasicSettingCtrl:SwitchBtnOnMouseDown()
  local switchName = this:GetName()
  local state = 0
  local bkg = getglobal(this:GetName() .. "Bkg")
  local point = getglobal(switchName .. "Point")
  local state = TemplateSwitchBtn_GetState(switchName)
  if "MapRuleStartSettingSwitch2Switch" == switchName then
    local humanCount = getglobal("MapRuleStartSettingSlider2Bar"):GetValue()
    if humanCount == 1 and state == 1 then
      if ShowGameTipsWithoutFilter then
        ShowGameTipsWithoutFilter(GetS(34272), 3)
      end
      return
    end
    local isNoLimit = getglobal("MapRuleStartSettingChoiceBtn3Tick"):IsShown()
    if isNoLimit and state == 1 then
      if ShowGameTipsWithoutFilter then
        ShowGameTipsWithoutFilter(GetS(34272), 3)
      end
      return
    end
  end
  if state == 0 then
    state = 1
  else
    state = 0
  end
  TemplateSwitchBtn_SetState(switchName, state, true)
  local optionId = 2
  local value = 0
  if state == 0 then
    optionId = 2
  else
    optionId = 1
  end
  local RedTag
  local tabIndex, tabChildIndex = self.model:GetTabIndex()
  local contents = self.define.tabs[tabIndex].contents[tabChildIndex]
  if contents then
    if switchName == "BasicSettingContentsSlidingGroup4Item2WatchLockSwitchSwitch" then
      self:WatchTickClicked(state)
      RedTag = "WatchLock"
    else
      for i = 1, #contents do
        local ruleId = contents[i].ruleId
        local btnName = "BasicSettingContentsSlidingGroup" .. tabIndex .. "Item" .. tabChildIndex .. contents[i].widgetName .. "Switch"
        if btnName == switchName then
          CurWorld:setGameRule(ruleId, optionId, value)
          local callback = contents[i].callback
          if callback then
            callback(state, optionId, value)
          end
          RedTag = contents[i].RedTag
          break
        end
      end
    end
    if RedTag then
      BasicSetting_SetSwitchBtnRedTag(switchName, RedTag)
    end
  end
  UIFrameMgr:UpdateChangedFrames()
  local index = this:GetParentFrame():GetClientID()
  self:OnHandleUI(BasicSettingTemType.templateType.switch, index, state)
end

function BasicSettingCtrl:BtnOptionChoiceClicked()
end

function BasicSettingCtrl:OptionBtnClicked()
  local btnName = this:GetName()
  local itemUI = this:GetParent()
  local id = this:GetClientID()
  local tabIndex, tabChildIndex = self.model:GetTabIndex()
  local index = this:GetParentFrame():GetClientID()
  BasicSetting_SetTickState(itemUI, id)
  self:OnHandleUI(BasicSettingTemType.templateType.optionChoice, index, id)
  if "MapRuleStartSettingChoiceBtn3" == btnName then
    local switchName = "MapRuleStartSettingSwitch2Switch"
    local switchIndex = 7
    local state = TemplateSwitchBtn_GetState(switchName)
    if state == 0 then
      TemplateSwitchBtn_SetState(switchName, 1, true)
      self:OnHandleUI(BasicSettingTemType.templateType.switch, switchIndex, 1)
    end
  end
  local contents = self.define.tabs[tabIndex].contents[tabChildIndex]
  local optionBtns = {}
  local content = {}
  if contents then
    for i = 1, #contents do
      local optionUIName = "BasicSettingContentsSlidingGroup" .. tabIndex .. "Item" .. tabChildIndex .. contents[i].widgetName
      if itemUI == optionUIName then
        print("ok:")
        optionBtns = contents[i].optionIds
        content = contents[i]
        local ruleId = content.ruleId
        local optionId = optionBtns[id]
        print("ruleId = ", ruleId, ", optionId = ", optionId)
        CurWorld:setGameRule(ruleId, optionId, 0)
        if ruleId == 9 then
          local switchName = "DisplaySettingViewSwitch1Switch"
          if id == 5 or id == 6 then
            TemplateSwitchBtn_SetState(switchName, 1, true)
            getglobal(switchName):Disable()
            break
          end
          if id <= 4 then
            TemplateSwitchBtn_SetState("DisplaySettingViewSwitch1Switch", 0, true)
            getglobal(switchName):Enable()
          end
        end
        break
      end
    end
  end
end

function BasicSettingCtrl:GridButtonOnClick()
end

function BasicSettingCtrl:SelectorOnClick()
  local index = this:GetParentFrame():GetClientID()
  self:OnHandleUI(BasicSettingTemType.templateType.selector, index, 0)
end

function BasicSettingCtrl:EditBtnOnClick()
  local index = this:GetParentFrame():GetClientID()
  self:OnHandleUI(BasicSettingTemType.templateType.editBtn, index, nil)
end

function BasicSettingCtrl:WatchTickClicked(state)
  local ruleId = 9
  local curOpId = 0
  local val = 0
  curOpId, val = CurWorld:getRuleOptionID(ruleId, curOpId, val)
  if state == 1 then
    if val + 1 <= 3 then
      curOpId = BasicSettingTemType.WatchList[val + 1 + 3]
    elseif val == 8 then
      curOpId = BasicSettingTemType.WatchList[val + 1 + 1]
    end
  elseif 3 <= val and val <= 5 then
    curOpId = BasicSettingTemType.WatchList[val + 1 - 3]
  elseif val == 9 then
    curOpId = BasicSettingTemType.WatchList[val + 1 - 1]
  end
  CurWorld:setGameRule(ruleId, curOpId, 0)
end

function BasicSettingCtrl:WatchSetTickBtnInit()
  Log("WatchSetSwitchInit")
  local ruleId = 9
  local optionId = 0
  local value = 0
  local state = 0
  local ret = false
  local btn = getglobal("DisplaySettingViewSwitch1Switch")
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
    ret = true
    btn:Enable()
    value = value + 1 - 3
  elseif value == 9 then
    TemplateSwitchBtn_SetState(btn:GetName(), 1, true)
    ret = true
    btn:Enable()
    value = value - 5
  elseif value == 6 or value == 7 then
    TemplateSwitchBtn_SetState(btn:GetName(), 1, true)
    ret = true
    btn:Disable()
    value = value - 1
  end
  BasicSetting_SetTickState("DisplaySettingViewOptionChoice1", value)
  local RedTag = "WatchLock"
  local redtagObj = getglobal(btn:GetName() .. "RedTag")
  redtagObj:Hide()
  if not AccountManager:getNoviceGuideState(RedTag) then
    redtagObj:Show()
  end
  return ret
end

function BasicSettingCtrl:SwitchTitleOnEnter()
  local tipName = this:GetParentFrame():GetName() .. "Tips"
  getglobal(tipName):Show()
end

function BasicSettingCtrl:SwitchTitleOnLeave()
  local tipName = this:GetParentFrame():GetName() .. "Tips"
  getglobal(tipName):Hide()
end

function BasicSettingCtrl:SwitchTitleOnClicked()
  local tipName = this:GetParentFrame():GetName() .. "Tips"
  if IsUIFrameShown(tipName) then
    getglobal(tipName):Hide()
  else
    getglobal(tipName):Show()
  end
end

function BasicSettingCtrl:ShowSetBtnTips()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(34601),
    textContent = GetS(34638)
  })
end

function BasicSettingCtrl:SetBtnOnClick()
  GetInst("UIManager"):Open("MapRulePlayerArchive")
end

function BasicSettingCtrl:getPlayerPermit(optType, teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    return self.baseSetterMgr:getPlayerPermit(optType, teamId)
  end
  return true
end

function BasicSettingCtrl:setPlayerPermit(optType, optVal, teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    self.baseSetterMgr:setPlayerPermit(optType, optVal, teamId)
  end
end

function BasicSettingCtrl:getRuleOptionID(ruleId)
  if CurWorld ~= nil then
    local optionId, _ = 0, 0
    optionId, _ = CurWorld:getRuleOptionID(ruleId, optionId, _)
    return optionId
  end
  return 1
end

function BasicSettingCtrl:setRuleOptionID(ruleId, optionId)
  self:setRuleOptionVal(ruleId, optionId, 0)
end

function BasicSettingCtrl:getRuleOptionVal(ruleId)
  if CurWorld ~= nil then
    local _, value = 0, 0
    _, value = CurWorld:getRuleOptionID(ruleId, _, value)
    return value
  end
  return 0
end

function BasicSettingCtrl:setRuleOptionVal(ruleId, optionId, value)
  if CurWorld ~= nil then
    CurWorld:setGameRule(ruleId, optionId, value or 0)
  end
end

function BasicSettingCtrl:getRuleOptionIndex(ruleId, options, def)
  def = def or 1
  if CurWorld ~= nil and options then
    local optionId, _ = 0, 0
    optionId, _ = CurWorld:getRuleOptionID(ruleId, optionId, _)
    for index = 1, #options do
      if optionId == options[index] then
        return index
      end
    end
  end
  return def
end

function BasicSettingCtrl:setRuleOptionIndex(ruleId, options, selIndex)
  if CurWorld ~= nil and options then
    local optionId = -1
    if selIndex <= #options then
      optionId = options[selIndex]
    end
    CurWorld:setGameRule(ruleId, optionId, 0)
  end
end

function BasicSettingCtrl:getPlayerBaseAttr(ruleId, teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    if ruleId == PATTR_HUNGER then
      local strengthUsed = self:getIsStrengthUsed(teamId)
      if strengthUsed then
        ruleId = PATTR_STRENGTH
      end
    end
    return self.baseSetterMgr:getPlayerBaseAttr(ruleId, teamId)
  end
end

function BasicSettingCtrl:setPlayerBaseAttr(ruleId, value, teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    if ruleId == PATTR_HUNGER then
      local strengthUsed = self:getIsStrengthUsed(teamId)
      if strengthUsed then
        ruleId = PATTR_STRENGTH
      end
    end
    self.baseSetterMgr:setPlayerBaseAttr(ruleId, value, teamId)
  end
end

function BasicSettingCtrl:getCustomFuncState(ruleId, teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    return self.baseSetterMgr:getCustomFuncState(ruleId, teamId)
  end
end

function BasicSettingCtrl:setCustomFuncState(ruleId, value, teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    self.baseSetterMgr:setCustomFuncState(ruleId, value, teamId)
  end
end

function BasicSettingCtrl:getTeamEnable(teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    return self.baseSetterMgr:getTeamEnable(teamId)
  end
end

function BasicSettingCtrl:setTeamEnable(teamId, value)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    self.baseSetterMgr:setTeamEnable(teamId, value)
  end
end

function BasicSettingCtrl:getTeamName(teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    return self.baseSetterMgr:getTeamName(teamId)
  end
end

function BasicSettingCtrl:setTeamName(nameText, teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    self.baseSetterMgr:setTeamName(nameText, teamId)
    local owid = G_GetFromMapid()
    if WorldStringManager and WorldStringManager.remove then
      WorldStringManager:remove("team" .. teamId, GAMESET_TEAM, owid)
    end
    if WorldStringManager and WorldStringManager.insert then
      WorldStringManager:insert("team" .. teamId, nameText, GAMESET_TEAM, owid)
    end
  end
end

function BasicSettingCtrl:getTeamPlayerNum(teamId)
  if not teamId then
    return 40
  end
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    return self.baseSetterMgr:getTeamPlayerNum(teamId)
  end
end

function BasicSettingCtrl:setTeamPlayerNum(value, teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    self.baseSetterMgr:setTeamPlayerNum(value, teamId)
  end
end

function BasicSettingCtrl:getTeamAssignMode()
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    return self.baseSetterMgr:getTeamAssignMode()
  end
  return TEAM_ASSIGN_BYORDER
end

function BasicSettingCtrl:setTeamAssignMode(modeId)
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    self.baseSetterMgr:setTeamAssignMode(modeId)
  end
end

function BasicSettingCtrl:getTeamCurPlayerNum(teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    self.baseSetterMgr:getTeamCurPlayerNum(teamId)
  end
end

function BasicSettingCtrl:SetMainPlayerTeam(teamId)
  teamId = teamId or -1
  if CurMainPlayer then
    CurMainPlayer:setTeam(teamId)
  end
end

function BasicSettingCtrl:setPlayerBaseModel(modelId, scale, teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    self.baseSetterMgr:setPlayerBaseModel(modelId, scale, teamId)
  end
end

function BasicSettingCtrl:getPlayerBaseModelID(teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    return self.baseSetterMgr:getPlayerBaseModelID(teamId)
  end
  return ""
end

function BasicSettingCtrl:getPlayerBaseModelScale(teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    return self.baseSetterMgr:getPlayerBaseModelScale(teamId)
  end
  return 1
end

function BasicSettingCtrl:getMapIntroEnable(teamId)
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    return self.baseSetterMgr:getMapIntroEnable()
  end
  return false
end

function BasicSettingCtrl:setMapIntroEnable(enable)
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    self.baseSetterMgr:setMapIntroEnable(enable)
  end
end

function BasicSettingCtrl:getIsStrengthUsed(teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    return self.baseSetterMgr:getIsStrengthUsed(teamId)
  end
end

function BasicSettingCtrl:setStrengthUsed(doUsed, teamId)
  teamId = teamId or -1
  self.baseSetterMgr = self:GetSettintManager()
  if self.baseSetterMgr then
    self.baseSetterMgr:setStrengthUsed(doUsed, teamId)
    self.baseSetterMgr:setStrengthFoodShowState(doUsed and 2 or 1, teamId)
  end
end

function BasicSettingCtrl:SwitchBtnOnClick()
  local index = this:GetParentFrame():GetClientID()
  self:OnHandleUI(BasicSettingTemType.templateType.powerSwitch, index, nil)
end

function BasicSettingCtrl:OnClickAnimationInSetting(...)
  local temp = {
    ...
  }
  local id = this:GetParentFrame():GetClientID()
  temp[3].realId = id - 1
  OnClickAnimation(unpack(temp))
end

function BasicSettingCtrl:IsShowInteractiveItem(visible)
  if type(visible) ~= "boolean" then
    visible = true
  end
  local mapRuleConfig = self.define.tabs[2]
  if not mapRuleConfig then
    return
  end
  local interactiveConfig = {
    name = GetS(37202)
  }
  local newTabsConfig = {}
  local interactiveIndex = -1
  for index, value in ipairs(mapRuleConfig.tabs) do
    if value.name ~= interactiveConfig.name then
      table.insert(newTabsConfig, value)
    else
      interactiveIndex = index
    end
  end
  local interactiveWidget = getglobal("BasicSettingTabsSlidingTab2Child4")
  if visible then
    table.insert(newTabsConfig, interactiveConfig)
    interactiveWidget:Show()
  else
    interactiveWidget:Hide()
  end
  mapRuleConfig.tabs = newTabsConfig
  local openStates = self.model:GetTabOpenStates()
  local curTabIndex, curTabChildIndex = self.model:GetTabIndex()
  self.view:UpdateTabs(openStates, curTabIndex, curTabChildIndex)
  if curTabIndex == 2 and curTabChildIndex == interactiveIndex and interactiveIndex ~= -1 and not visible then
    curTabChildIndex = 1
    self:UpdateTabs(curTabIndex, curTabChildIndex)
  end
end

function BasicSettingCtrl:JumptoLinkUrl()
  local index = this:GetParentFrame():GetClientID()
  self:OnHandleUI(BasicSettingTemType.templateType.descText, index, nil)
end
