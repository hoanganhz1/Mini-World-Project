local main_popup_dlxyzhView = Class("main_popup_dlxyzhView", ClassList.UIBaseView)

function main_popup_dlxyzhView:Create(param)
  return ClassList.main_popup_dlxyzhView.new(param)
end

function main_popup_dlxyzhView:Init(param)
  self.super:Init(param)
end

function main_popup_dlxyzhView:init_data(num, fireNum, hadFireNum)
  local tex = MiniuiGetItemIconTexture(12934)
  self.widgets.icon:setTexture(tex)
  self.root:getChild("btn_lightup"):getChild("title"):setText(fireNum)
  self.widgets.awardNum:setText(num)
end
