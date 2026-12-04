local UGCSelectorMainAutoGen = Class("UGCSelectorMainAutoGen", ClassList.MiniUICommonNodeClass)
local UGCSelectorMainCtrl, UGCSelectorMainModel, UGCSelectorMainView = GetInst("MiniUIManager"):GetMVC("UGCSelectorMainAutoGen")

function UGCSelectorMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("UGCSelectorMainAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function UGCSelectorMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function UGCSelectorMainAutoGen:onHide()
  self.ctrl:Reset()
end

function UGCSelectorMainAutoGen:onRemove()
  self.ctrl:RemoveUIEvents()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function UGCSelectorMainCtrl:RegisterUIEvents()
end

function UGCSelectorMainCtrl:RemoveUIEvents()
end

function UGCSelectorMainView:GetHandleNodes()
end
