local spittingShelterView = Class("spittingShelterView", ClassList.UIBaseView)

function spittingShelterView:Create(param)
  return ClassList.spittingShelterView.new(param)
end

function spittingShelterView:Init()
  self.spittingShelter = getglobal("spittingShelter")
  self.Mask = getglobal("spittingShelterMask")
end

function spittingShelterView:UpdateSelectType(selectType)
end

function spittingShelterView:UpdatePanel(Alpha)
  self.Mask:SetBlendAlpha(Alpha)
end
