local SuccBoxView = Class("SuccBoxView", ClassList.UIBaseView)

function SuccBoxView:Create(param)
  return ClassList.SuccBoxView.new(param)
end

function SuccBoxView:Init()
  getglobal("SuccBoxTitleFrameName"):SetText(GetS(41606))
  self.icon1 = getglobal("SuccBoxInfoIcon1")
  self.icon2 = getglobal("SuccBoxInfoIcon2")
  self.icon3 = getglobal("SuccBoxInfoIcon3")
  self.tips = getglobal("SuccBoxTips")
end

function SuccBoxView:InitView(data)
  self.icon1:Hide()
  self.icon2:Hide()
  self.icon3:Hide()
  local index = data.BuildID - 1
  if index == 1 then
    self.icon1:Show()
  elseif index == 2 then
    self.icon2:Show()
  elseif index == 3 then
    self.icon3:Show()
  end
  self.tips:SetText(GetS(41096, GetS(data.BuildSize)), 55, 54, 47)
end
