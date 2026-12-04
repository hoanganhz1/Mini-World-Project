local DeveloperParticleLibCtrl = Class("DeveloperParticleLibCtrl", ClassList.UIBaseCtrl)

function DeveloperParticleLibCtrl:Create(param)
  print("DeveloperParticleLibCtrl:Create:")
  return ClassList.DeveloperParticleLibCtrl.new(param)
end

function DeveloperParticleLibCtrl:Init(param)
  print("DeveloperParticleLibCtrl:Init:")
end

function DeveloperParticleLibCtrl:Reset()
  self.view:Reset()
end

function DeveloperParticleLibCtrl:Refresh()
  print("DeveloperParticleLibCtrl:Refresh():")
  local param = self.model:GetIncomingParam()
  local LibraryType = param.useLibrary
  if LibraryType and LibraryType == 13 then
    local Library = self.model:InitUILibrary()
    self.view:UpdateLibraryData(Library)
  elseif LibraryType and 0 < LibraryType then
    local Library = self.model:SelectLibrary()
    self.view:UpdateLibraryData(Library)
  end
  self.view:UpdateView(LibraryType)
  self.view:UpdateTabBtnState(1)
  self:CellBtnClicked(0)
end

function DeveloperParticleLibCtrl:CloseBtnClicked(isokclose)
  local param = self.model:GetIncomingParam()
  local LibraryType = param.useLibrary
  if LibraryType and LibraryType == 13 and not isokclose then
    local param = self.model:GetIncomingParam()
    local callback = param.callback
    callback(nil)
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function DeveloperParticleLibCtrl:OKBtnClicked()
  local ID = self.model:GetCurSelectID()
  print("DeveloperParticleLibCtrl:OKBtnClicked: ID = ", ID)
  local param = self.model:GetIncomingParam()
  local callback = param.callback
  callback(ID)
  self:CloseBtnClicked(true)
end

function DeveloperParticleLibCtrl:TabBtnClicked(index)
  local index = this:GetClientID()
  self.model:SetClass(index)
  self.view:UpdateTabBtnState(index)
  self:CellBtnClicked(0)
end

function DeveloperParticleLibCtrl:CellBtnClicked(index)
  print("DeveloperParticleLibCtrl:CellBtnClicked:")
  local index = index or this:GetClientID()
  local ID = self.model:SetCurSelectID(index + 1)
  self.view:UpdateListState(index + 1)
end

function DeveloperParticleLibCtrl:OnMaskBgFrameClicked()
  self:CloseBtnClicked()
end
