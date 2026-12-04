local commonInputAutoGen = Class("commonInputAutoGen", ClassList.MiniUICommonNodeClass)
local commonInputCtrl, commonInputModel, commonInputView = GetInst("MiniUIManager"):GetMVC("commonInputAutoGen")

function commonInputAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("commonInputAutoGen", {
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

function commonInputAutoGen:onShow()
  self.ctrl:Refresh()
end

function commonInputAutoGen:onHide()
  self.ctrl:Reset()
end

function commonInputAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function commonInputCtrl:RegisterUIEvents()
end

function commonInputView:GetHandleNodes()
  self.widgets = {}
  self.widgets.backBtn = self.root:getChild("backBtn")
  self.widgets.okBtn = self.root:getChild("okBtn")
end
