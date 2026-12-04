local DeveloperRenameCtrl = Class("DeveloperRenameCtrl", ClassList.UIBaseCtrl)

function DeveloperRenameCtrl:Create(param)
  return ClassList.DeveloperRenameCtrl.new(param)
end

function DeveloperRenameCtrl:Init(param)
end

function DeveloperRenameCtrl:Start()
end

function DeveloperRenameCtrl:Refresh()
  local name = self.model:GetIncomingParam().name
  self.view:SetName(name)
  self.view:changeFocus()
end

function DeveloperRenameCtrl:Reset()
end

function DeveloperRenameCtrl:ConfirmBtnClicked()
  local name = self.view:GetName()
  if CheckFilterString(name) then
    self.view:SetName("")
    ShowGameTips(GetS(121), 3)
  else
    if name == "" then
      name = self.model:GetIncomingParam().name
    end
    local callback = self.model:GetIncomingParam().callback
    callback(name)
    self:CloseBtnClicked()
  end
end

function DeveloperRenameCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end
