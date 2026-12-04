local DisplaySettingCtrl = Class("DisplaySettingCtrl", ClassList.UIBaseCtrl)

function DisplaySettingCtrl:Create(param)
  return ClassList.DisplaySettingCtrl.new(param)
end

function DisplaySettingCtrl:Init(param)
  self.mainCtrl = GetInst("UIManager"):GetCtrl("BasicSetting")
  local switchGray = false
  local showDamageRule = DefMgr:getGameRuleDef(GMRULE_SHOW_DAMAGE)
  local showDamageOptionIds = {
    showDamageRule.OptionID[0],
    showDamageRule.OptionID[1],
    showDamageRule.OptionID[2],
    showDamageRule.OptionID[3]
  }
  local showBloodRule = DefMgr:getGameRuleDef(GMRULE_SHOW_BLOOD_BAR)
  local switchBloodId = showBloodRule.OptionID[0]
  self.define.gallery = {
    {
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6186),
        widgetName = "DisplaySettingHintTitle1",
        pname = "DisplaySettingHint",
        id = 1
      },
      {
        templateType = BasicSettingTemType.templateType.optionChoice,
        ruleId = GMRULE_MINIMAP_TEAMS,
        name = GetS(6140),
        optionIds = {65, 66},
        optionNames = {
          GetS(6187),
          GetS(6188)
        },
        widgetName = "DisplaySettingHintOptionChoice1",
        id = 2,
        curIndex = 1,
        OnInit = function(self, ctrl)
          self.curIndex = ctrl:getRuleOptionIndex(self.ruleId, self.optionIds)
        end,
        OnChanged = function(self, ctrl, selIndx)
          self.curIndex = selIndx
          ctrl:setRuleOptionIndex(self.ruleId, self.optionIds, selIndx)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6189),
        widgetName = "DisplaySettingHintTitle2",
        pname = "DisplaySettingHint",
        id = 3
      },
      {
        templateType = BasicSettingTemType.templateType.optionChoice,
        ruleId = GMRULE_DISPLAY_NAME,
        name = GetS(6140),
        optionIds = {
          71,
          72,
          73,
          74
        },
        optionNames = {
          GetS(6190),
          GetS(6191),
          GetS(6192),
          GetS(6193)
        },
        widgetName = "DisplaySettingHintOptionChoice2",
        id = 4,
        curIndex = 1,
        OnInit = function(self, ctrl)
          self.curIndex = ctrl:getRuleOptionIndex(self.ruleId, self.optionIds)
        end,
        OnChanged = function(self, ctrl, selIndx)
          self.curIndex = selIndx
          ctrl:setRuleOptionIndex(self.ruleId, self.optionIds, selIndx)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(34250),
        widgetName = "DisplaySettingHintTitle6",
        pname = "DisplaySettingHint",
        id = 5
      },
      {
        templateType = BasicSettingTemType.templateType.optionChoice,
        ruleId = GMRULE_SHOW_DAMAGE,
        name = GetS(6140),
        optionIds = showDamageOptionIds,
        optionNames = {
          GetS(34251),
          GetS(34252),
          GetS(34253),
          GetS(34254)
        },
        widgetName = "DisplaySettingHintOptionChoice3",
        id = 6,
        curIndex = 1,
        OnInit = function(self, ctrl)
          self.curIndex = ctrl:getRuleOptionIndex(self.ruleId, self.optionIds)
        end,
        OnChanged = function(self, ctrl, selIndx)
          self.curIndex = selIndx
          ctrl:setRuleOptionVal(self.ruleId, self.optionIds[selIndx], selIndx - 1)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(34256),
        widgetName = "DisplaySettingHintTitle7",
        pname = "DisplaySettingHint",
        id = 7
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = GMRULE_SHOW_BLOOD_BAR,
        name = GetS(6195),
        redTag = nil,
        widgetName = "DisplaySettingHintSwitch4",
        pname = "DisplaySettingHint",
        id = 8,
        curState = false,
        OnInit = function(self, ctrl)
          local val = 0
          local optionId = 0
          optionId, val = CurWorld:getRuleOptionID(self.ruleId, optionId, val)
          self.curState = val == 1 and true or false
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, switchBloodId, value and 1 or 2)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6194),
        widgetName = "DisplaySettingHintTitle3",
        pname = "DisplaySettingHint",
        id = 9
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = GMRULE_SHOW_SIGHT,
        name = GetS(6195),
        redTag = nil,
        widgetName = "DisplaySettingHintSwitch1",
        pname = "DisplaySettingHint",
        id = 10,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, value and 1 or 2)
        end,
        curState = true
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6196),
        widgetName = "DisplaySettingHintTitle4",
        pname = "DisplaySettingHint",
        id = 11
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = GMRULE_DISPLAY_SCORE,
        name = GetS(6195),
        redTag = nil,
        widgetName = "DisplaySettingHintSwitch2",
        pname = "DisplaySettingHint",
        id = 12,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, value and 1 or 2)
        end,
        curState = true
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6197),
        widgetName = "DisplaySettingHintTitle5",
        pname = "DisplaySettingHint",
        id = 13
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = GMRULE_KILLNOTIFY,
        name = GetS(6195),
        redTag = nil,
        widgetName = "DisplaySettingHintSwitch3",
        pname = "DisplaySettingHint",
        id = 14,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, value and 1 or 2)
        end,
        curState = true
      },
      pname = "DisplaySettingHint"
    },
    {
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6179),
        widgetName = "DisplaySettingViewTitle1",
        pname = "DisplaySettingView",
        id = 1
      },
      {
        templateType = BasicSettingTemType.templateType.optionChoice,
        ruleId = 9,
        optionId = 0,
        name = GetS(6140),
        optionIds = {
          24,
          25,
          26,
          95,
          78,
          88
        },
        optionNames = {
          GetS(6180),
          GetS(6181),
          GetS(6182),
          GetS(29992),
          GetS(6183),
          GetS(6184)
        },
        widgetName = "DisplaySettingViewOptionChoice1",
        id = 2,
        curIndex = 1,
        OnChanged = function(self, ctrl, selIndx)
          self.curIndex = selIndx
          local ruleId = self.ruleId
          local optionId = self.optionIds[selIndx]
          CurWorld:setGameRule(ruleId, optionId, 0)
          if ruleId == 9 then
            local switchName = "DisplaySettingViewSwitch1Switch"
            if selIndx == 5 or selIndx == 6 then
              TemplateSwitchBtn_SetState(switchName, 1, true)
              getglobal(switchName):Disable()
            elseif selIndx <= 4 then
              TemplateSwitchBtn_SetState("DisplaySettingViewSwitch1Switch", 0, true)
              getglobal(switchName):Enable()
            end
          end
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = 9,
        name = GetS(6185),
        redTag = nil,
        widgetName = "DisplaySettingViewSwitch1",
        pname = "DisplaySettingView",
        id = 3,
        OnInit = function(self, ctrl)
          self.curState = ctrl:WatchSetTickBtnInit()
        end,
        OnChanged = function(self, ctrl, value)
          ctrl:WatchTickClicked(value and 1 or 2)
        end,
        curState = true
      },
      pname = "DisplaySettingView"
    }
  }
end

function DisplaySettingCtrl:Start()
end

function DisplaySettingCtrl:Refresh()
  self.view:Init()
end

function DisplaySettingCtrl:OnHandleUI(templateType, widgetIndex, curValue)
  local childIdx = self.model:GetIncomingParam().tabChildIndex
  if not childIdx then
    return
  end
  local gallery = self.define.gallery[childIdx]
  if not gallery or #gallery == 0 then
    return
  end
  local content = gallery[widgetIndex]
  if not content then
    return
  end
  if content.OnChanged then
    if content.templateType == BasicSettingTemType.templateType.switch then
      curValue = curValue == 1 and true or false
    end
    content:OnChanged(self.mainCtrl, curValue)
  end
end
