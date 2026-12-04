local VipPrivilegeUseView = Class("VipPrivilegeUseView", ClassList.UIBaseView)

function VipPrivilegeUseView:Create(param)
  return ClassList.VipPrivilegeUseView.new(param)
end

function VipPrivilegeUseView:Init(param)
  self.super:Init(param)
end

function VipPrivilegeUseView:InitView()
  self.root:SetFrameLevel(1100)
  self.widgets.title = self.root:getChild("title")
  self.widgets.content = self.root:getChild("content")
  local str = GetS(70835)
  str = string.gsub(str, "\\n", "\n")
  self.widgets.title:setText(GetS(70834))
  self.widgets.content:setText(str)
end
