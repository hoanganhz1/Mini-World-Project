local RaceSystemMainAutoGen = Class("RaceSystemMainAutoGen", ClassList.MiniUICommonNodeClass)
local RaceSystemMainCtrl, RaceSystemMainModel, RaceSystemMainView = GetInst("MiniUIManager"):GetMVC("RaceSystemMainAutoGen")

function RaceSystemMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("RaceSystemMainAutoGen", {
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

function RaceSystemMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function RaceSystemMainAutoGen:onHide()
  self.ctrl:Reset()
end

function RaceSystemMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function RaceSystemMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.close, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tablist, UIEventType_ClickItem, function(obj, context)
    if self.TablistClickItem then
      self:TablistClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tablist, "GList.itemRenderer", function(comp, idx, obj)
    if self.TablistItemRenderer then
      self:TablistItemRenderer(comp, idx, obj)
    end
  end)
end

function RaceSystemMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.close = self.root:getChild("m1_close")
  self.widgets.tablist = self.root:getChild("tablist")
end
