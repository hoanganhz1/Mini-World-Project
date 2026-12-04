local CreateRoleAgeView = Class("CreateRoleAgeView", ClassList.UIBaseView)

function CreateRoleAgeView:Create(param)
  return ClassList.CreateRoleAgeView.new(param)
end

function CreateRoleAgeView:Init()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(500)
end

function CreateRoleAgeView:InitView(param)
  self.widgets.tipsText:setText("*" .. GetS(55496))
end
