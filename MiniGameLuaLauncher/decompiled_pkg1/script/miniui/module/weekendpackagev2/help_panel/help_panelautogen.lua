local help_panelAutoGen = Class("help_panelAutoGen", ClassList.MiniUICommonNodeClass)
local help_panelCtrl, help_panelModel, help_panelView = GetInst("MiniUIManager"):GetMVC("help_panelAutoGen")

function help_panelAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("help_panelAutoGen", {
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

function help_panelAutoGen:onShow()
  self.ctrl:Refresh()
end

function help_panelAutoGen:onHide()
  self.ctrl:Reset()
end

function help_panelAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function help_panelCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n20, UIEventType_ClickItem, function(obj, context)
    if self.N20ClickItem then
      self:N20ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.n20, "GList.itemRenderer", function(comp, idx, obj)
    if self.N20ItemRenderer then
      self:N20ItemRenderer(comp, idx, obj)
    end
  end)
end

function help_panelView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChildByPath("n21.m2_closeBtn")
  self.widgets.n20 = self.root:getChild("n20")
end
