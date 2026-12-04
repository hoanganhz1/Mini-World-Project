local IceFieldGetPageAutoGen = Class("IceFieldGetPageAutoGen", ClassList.MiniUICommonNodeClass)
local IceFieldGetPageCtrl, IceFieldGetPageModel, IceFieldGetPageView = GetInst("MiniUIManager"):GetMVC("IceFieldGetPageAutoGen")

function IceFieldGetPageAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("IceFieldGetPageAutoGen", {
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

function IceFieldGetPageAutoGen:onShow()
  self.ctrl:Refresh()
end

function IceFieldGetPageAutoGen:onHide()
  self.ctrl:Reset()
end

function IceFieldGetPageAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function IceFieldGetPageCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_props, UIEventType_ClickItem, function(obj, context)
    if self.List_propsClickItem then
      self:List_propsClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_props, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_propsItemRenderer then
      self:List_propsItemRenderer(comp, idx, obj)
    end
  end)
end

function IceFieldGetPageView:GetHandleNodes()
  self.widgets = {}
  self.widgets.click = self.root:getChild("m1_click")
  self.widgets.loader_bg01 = self.root:getChild("m1_loader_bg01")
  self.widgets.list_props = self.root:getChild("list_props")
end
