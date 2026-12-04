local PackingCMAutoGen = Class("PackingCMAutoGen", ClassList.MiniUICommonNodeClass)
local PackingCMCtrl, PackingCMModel, PackingCMView = GetInst("MiniUIManager"):GetMVC("PackingCMAutoGen")

function PackingCMAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("PackingCMAutoGen", {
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

function PackingCMAutoGen:onShow()
  self.ctrl:Refresh()
end

function PackingCMAutoGen:onHide()
  self.ctrl:Reset()
end

function PackingCMAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function PackingCMCtrl:RegisterUIEvents()
end

function PackingCMView:GetHandleNodes()
end
