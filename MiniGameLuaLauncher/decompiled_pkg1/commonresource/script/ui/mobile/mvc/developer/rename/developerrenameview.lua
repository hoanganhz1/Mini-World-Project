local DeveloperRenameView = Class("DeveloperRenameView", ClassList.UIBaseView)

function DeveloperRenameView:Create(param)
  return ClassList.DeveloperRenameView.new(param)
end

function DeveloperRenameView:Init()
  self.nameEditBox = getglobal("DeveloperRenameNameEdit")
end

function DeveloperRenameView:changeFocus()
  UIFrameMgr:setCurEditBox(self.nameEditBox)
end

function DeveloperRenameView:SetName(name)
  self.nameEditBox:SetText(name)
end

function DeveloperRenameView:SetDefaultName(name)
  self.nameEditBox:SetDefaultText(name)
end

function DeveloperRenameView:GetName()
  return self.nameEditBox:GetText()
end
