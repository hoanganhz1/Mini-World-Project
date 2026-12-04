local DisplaySettingView = Class("DisplaySettingView", ClassList.UIBaseView)

function DisplaySettingView:Create(param)
  return ClassList.DisplaySettingView.new(param)
end

function DisplaySettingView:Init(param)
  BasicSetting_InitWidgetsTemplateDynamic(self.define.gallery)
end
