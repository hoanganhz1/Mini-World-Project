local MapEditAutoGen = Class("MapEditAutoGen", ClassList.MiniUICommonNodeClass)
local MapEditCtrl, MapEditModel, MapEditView = GetInst("MiniUIManager"):GetMVC("MapEditAutoGen")

function MapEditAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MapEditAutoGen", {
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

function MapEditAutoGen:onShow()
  self.ctrl:Refresh()
end

function MapEditAutoGen:onHide()
  self.ctrl:Reset()
end

function MapEditAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MapEditCtrl:RegisterUIEvents()
end

function MapEditView:GetHandleNodes()
end
