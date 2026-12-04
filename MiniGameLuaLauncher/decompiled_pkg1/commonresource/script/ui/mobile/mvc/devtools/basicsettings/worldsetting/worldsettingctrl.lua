local WorldSettingCtrl = Class("WorldSettingCtrl", ClassList.UIBaseCtrl)

function WorldSettingCtrl:Create(param)
  return ClassList.WorldSettingCtrl.new(param)
end

function WorldSettingCtrl:Init(param)
  self.mainCtrl = GetInst("UIManager"):GetCtrl("BasicSetting")
  self.define.gallery = {
    {
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6133),
        widgetName = "WorldSettingTimeTitle1",
        pname = "WorldSettingTime",
        id = 1
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = GMRULE_CURTIME,
        optionId = 8,
        name = GetS(6134),
        minValue = 0,
        maxValue = 23,
        widgetName = "WorldSettingTimeSlider1",
        pname = "WorldSettingTime",
        id = 2,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = GMRULE_TIMELOCKED,
        name = GetS(6135),
        redTag = nil,
        widgetName = "WorldSettingTimeSwitch1",
        pname = "WorldSettingTime",
        id = 3,
        curState = true,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, value and 1 or 2)
        end
      }
    },
    {
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6139),
        widgetName = "WorldSettingWeatherTitle1",
        pname = "WorldSettingWeather",
        id = 1
      },
      {
        templateType = BasicSettingTemType.templateType.optionChoice,
        ruleId = GMRULE_WEATHER,
        name = GetS(34275),
        optionIds = {
          60,
          10,
          11,
          97,
          107,
          108,
          109,
          110,
          111,
          112
        },
        optionNames = {
          GetS(6141),
          GetS(6142),
          GetS(6143),
          GetS(6378),
          GetS(6379),
          GetS(6380),
          GetS(6381),
          GetS(6382),
          GetS(6383)
        },
        widgetName = "WorldSettingWeatherOptionChoice1",
        pname = "WorldSettingWeather",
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
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = GMRULE_TEMPERATURE,
        name = GetS(34276),
        redTag = nil,
        widgetName = "WorldSettingWeatherSwitch1",
        pname = "WorldSettingWeather",
        id = 3,
        curState = true,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, value and 1 or 2)
        end
      }
    },
    {
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6144),
        widgetName = "WorldSettingMonsterCreateTitle1",
        id = 1
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = GMRULE_MOBGEN,
        name = GetS(6145),
        redTag = nil,
        widgetName = "WorldSettingMonsterCreateSwitch1",
        id = 2,
        curState = true,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, value and 1 or 2)
        end
      },
      pname = "WorldSettingMonsterCreate"
    },
    {
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6583),
        widgetName = "WorldSettingGravityTitle1",
        id = 1
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = GMRULE_GRAVITYFACTOR,
        optionId = 8,
        name = GetS(6148),
        minValue = 0.1,
        maxValue = 10,
        valueStep = 0.1,
        widgetName = "WorldSettingGravitySlider1",
        id = 2,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
          self.curValue = tonumber(string.format("%0.1f", self.curValue))
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
          getglobal("WorldSettingGravitySlider1BarRightTxt"):SetText(string.format("%0.1f", self.curValue))
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = GMRULE_GRAVITY_HURT,
        name = GetS(34107),
        redTag = nil,
        widgetName = "WorldSettingGravitySwitch1",
        id = 3,
        curState = true,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, value and 1 or 2)
        end
      },
      pname = "WorldSettingGravity"
    },
    {
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(12033),
        widgetName = "WorldSettingCarrierTitle1",
        id = 1
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = GMRULE_VEHICLE_HURT,
        name = GetS(12034),
        redTag = nil,
        widgetName = "WorldSettingCarrierSwitch1",
        id = 2,
        curState = true,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, value and 1 or 2)
        end
      },
      pname = "WorldSettingCarrier"
    }
  }
end

function WorldSettingCtrl:Start()
end

function WorldSettingCtrl:Refresh()
  self.view:Init()
end

function WorldSettingCtrl:OnHandleUI(templateType, widgetIndex, curValue)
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
    content.OnChanged(content, self.mainCtrl, curValue)
  end
end
