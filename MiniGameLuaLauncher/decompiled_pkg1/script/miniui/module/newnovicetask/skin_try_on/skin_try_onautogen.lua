local skin_try_onAutoGen = Class("skin_try_onAutoGen", ClassList.MiniUICommonNodeClass)
local skin_try_onCtrl, skin_try_onModel, skin_try_onView = GetInst("MiniUIManager"):GetMVC("skin_try_onAutoGen")

function skin_try_onAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("skin_try_onAutoGen", {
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
  self.enableEscapeClose = true
end

function skin_try_onAutoGen:onShow()
  self.ctrl:Refresh()
end

function skin_try_onAutoGen:onHide()
  self.ctrl:Reset()
end

function skin_try_onAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function skin_try_onCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n2N54, UIEventType_Click, function(obj, context)
    if self.N2N54Click then
      self:N2N54Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n19, UIEventType_ClickItem, function(obj, context)
    if self.N19ClickItem then
      self:N19ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.n19, "GList.itemRenderer", function(comp, idx, obj)
    if self.N19ItemRenderer then
      self:N19ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGet, UIEventType_Click, function(obj, context)
    if self.BtnGetClick then
      self:BtnGetClick(obj, context)
    end
  end)
end

function skin_try_onView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n2N54 = self.root:getChildByPath("n2.n54")
  self.widgets.board_welfare = self.root:getChild("m1_board_welfare")
  self.widgets.n19 = self.root:getChild("n19")
  self.widgets.btnGet = self.root:getChild("m1_btnGet")
  self.widgets.txtTip = self.root:getChild("n11")
  self.widgets.txtBtn = self.widgets.btnGet:getChild("title")
end
