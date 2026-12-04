local utils = GameBaseSettingUtils
local ruleId = utils.RuleId
local uiType = utils.UIType
game_setting[ruleId.Buttons] = {
  uiType = uiType.QuickBtn,
  list = {
    {
      text = GetS(13001),
      icon = "ui://ugc_resourcesidebar/Image/icon_setting_1",
      gotoFlg = "trigger"
    },
    {
      text = GetS(13002),
      icon = "ui://ugc_resourcesidebar/Image/icon_setting_2",
      gotoFlg = "script"
    },
    {
      text = GetS(100999),
      icon = "ui://ugc_resourcesidebar/Image/icon_setting_3",
      gotoFlg = "uiEditor"
    },
    {
      text = GetS(300218),
      icon = "ui://ugc_resourcesidebar/Image/icon_setting_4",
      gotoFlg = "shop"
    }
  }
}
game_setting[ruleId.GameForDev1] = {
  text = "\231\167\187\229\138\168\231\171\175\230\187\145\229\138\168\230\175\148\231\142\135\229\128\188",
  uiType = uiType.Slider,
  minValue = 1,
  maxValue = 1000,
  stepValue = 1,
  value = 501,
  getValue = function(self, levelix)
    return {
      value = self.value
    }
  end,
  setValue = function(self, param)
    self.value = param.value
  end
}
game_setting[ruleId.GameForDev2] = {
  text = "\231\167\187\229\138\168\231\171\175\230\187\145\229\138\168\231\129\181\230\149\143\229\186\166",
  uiType = uiType.Slider,
  minValue = 1,
  maxValue = 200,
  stepValue = 1,
  value = 51,
  getValue = function(self, levelix)
    return {
      value = self.value
    }
  end,
  setValue = function(self, param)
    self.value = param.value
  end
}
