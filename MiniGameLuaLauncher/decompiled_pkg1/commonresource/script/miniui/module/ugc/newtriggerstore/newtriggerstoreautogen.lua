local NewTriggerStoreAutoGen = Class("NewTriggerStoreAutoGen", ClassList.MiniUICommonNodeClass)
local NewTriggerStoreCtrl, NewTriggerStoreModel, NewTriggerStoreView = GetInst("MiniUIManager"):GetMVC("NewTriggerStoreAutoGen")

function NewTriggerStoreAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NewTriggerStoreAutoGen", {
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

function NewTriggerStoreAutoGen:onShow()
  self.ctrl:Refresh()
end

function NewTriggerStoreAutoGen:onHide()
  self.ctrl:Reset()
end

function NewTriggerStoreAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NewTriggerStoreCtrl:RegisterUIEvents()
end

function NewTriggerStoreView:GetHandleNodes()
end
