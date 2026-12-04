local TreasureMainMapAutoGen = Class("TreasureMainMapAutoGen", ClassList.MiniUICommonNodeClass)
local TreasureMainMapCtrl, TreasureMainMapModel, TreasureMainMapView = GetInst("MiniUIManager"):GetMVC("TreasureMainMapAutoGen")

function TreasureMainMapAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TreasureMainMapAutoGen", {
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

function TreasureMainMapAutoGen:onShow()
  self.ctrl:Refresh()
end

function TreasureMainMapAutoGen:onHide()
  self.ctrl:Reset()
end

function TreasureMainMapAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TreasureMainMapCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n6, UIEventType_Click, function(obj, context)
    if self.N6Click then
      self:N6Click(obj, context)
    end
  end)
end

function TreasureMainMapView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n6 = self.root:getChild("n6")
end
