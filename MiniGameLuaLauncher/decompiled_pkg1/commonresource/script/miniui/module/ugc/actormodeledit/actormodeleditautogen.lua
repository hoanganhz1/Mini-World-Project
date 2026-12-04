local ActorModelEditAutoGen = Class("ActorModelEditAutoGen", ClassList.MiniUICommonNodeClass)
local ActorModelEditCtrl, ActorModelEditModel, ActorModelEditView = GetInst("MiniUIManager"):GetMVC("ActorModelEditAutoGen")

function ActorModelEditAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ActorModelEditAutoGen", {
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

function ActorModelEditAutoGen:onShow()
  self.ctrl:Refresh()
end

function ActorModelEditAutoGen:onHide()
  self.ctrl:Reset()
end

function ActorModelEditAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ActorModelEditCtrl:RegisterUIEvents()
end

function ActorModelEditView:GetHandleNodes()
end
