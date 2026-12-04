local PlayerSettingView = Class("PlayerSettingView", ClassList.UIBaseView)

function PlayerSettingView:Create(param)
  return ClassList.PlayerSettingView.new(param)
end

function PlayerSettingView:Init(param)
  BasicSetting_InitWidgetsTemplateDynamic(self.define.gallery)
end
