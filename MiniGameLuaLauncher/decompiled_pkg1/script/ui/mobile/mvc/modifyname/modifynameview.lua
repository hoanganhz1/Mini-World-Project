local ModifyNameView = Class("ModifyNameView", ClassList.UIBaseView)

function ModifyNameView:Create(param)
  return ClassList.ModifyNameView.new(param)
end

function ModifyNameView:Init()
  self.m_modifyNameTextEdit = getglobal("ModifyNameTextEdit")
end

function ModifyNameView:getEditText()
  return self.m_modifyNameTextEdit:GetText()
end
