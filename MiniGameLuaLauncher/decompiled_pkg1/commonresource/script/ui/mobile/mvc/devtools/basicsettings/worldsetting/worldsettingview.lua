local WorldSettingView = Class("WorldSettingView", ClassList.UIBaseView)

function WorldSettingView:Create(param)
  return ClassList.WorldSettingView.new(param)
end

function WorldSettingView:InitPos()
end

function WorldSettingView:Init(param)
  BasicSetting_InitWidgetsTemplateDynamic(self.define.gallery)
  getglobal("WorldSettingWeatherSwitch1"):SetPoint("top", "WorldSettingWeatherOptionChoice1", "bottom", 0, 60)
end
