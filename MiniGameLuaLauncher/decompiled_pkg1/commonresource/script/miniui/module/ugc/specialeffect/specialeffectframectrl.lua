local SpecialEffectFrameCtrl = ClassEx("SpecialEffectFrameCtrl", ClassList.UIBaseCtrl)

function SpecialEffectFrameCtrl:Create(param)
  return ClassList.SpecialEffectFrameCtrl.new(param)
end

function SpecialEffectFrameCtrl:Init(param)
end

function SpecialEffectFrameCtrl:Reset()
end

function SpecialEffectFrameCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  local LibraryType = param.useLibrary
  if LibraryType and LibraryType == 13 then
    local Library = self.model:InitUILibrary()
    self.view:UpdateLibraryData(Library)
  elseif LibraryType and 0 < LibraryType then
    local Library = self.model:SelectLibrary()
    self.view:UpdateLibraryData(Library)
  end
  self.view:UpdateTitle(LibraryType)
  self.view:UpdateTabBtnState(1)
  self:UpdateCurSelectID(0)
end

function SpecialEffectFrameCtrl:UpdateCurSelectID(index)
  self.view.widgets.effectList:setSelectedIndex(index)
  self.model:SetCurSelectID(index + 1)
  self.view:UpdateShowView(index + 1)
end

function SpecialEffectFrameCtrl:CloseBtnClicked(isOkClose)
  local param = self.model:GetIncomingParam()
  local LibraryType = param.useLibrary
  if LibraryType and LibraryType == 13 and not isOkClose then
    local param = self.model:GetIncomingParam()
    local callback = param.callback
    callback(nil)
  end
  GetInst("MiniUIManager"):CloseUI("SpecialEffectFrameAutoGen")
end

function SpecialEffectFrameCtrl:OKBtnClicked()
  local ID = self.model:GetCurSelectID()
  local param = self.model:GetIncomingParam()
  local callback = param.callback
  callback(ID)
  self:CloseBtnClicked(true)
end

function SpecialEffectFrameCtrl:TabListClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.tabList:getChildIndex(item)
  self.model:SetClass(index + 1)
  self.view:UpdateTabBtnState(index + 1)
  self:UpdateCurSelectID(0)
end

function SpecialEffectFrameCtrl:EffectListClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.effectList:getChildIndex(item)
  self:UpdateCurSelectID(index)
end

function SpecialEffectFrameCtrl:OnMaskBgFrameClicked()
  self:CloseBtnClicked()
end
