local IceFieldAnchorPlayAutoGen = Class("IceFieldAnchorPlayAutoGen", ClassList.MiniUICommonNodeClass)
local IceFieldAnchorPlayCtrl, IceFieldAnchorPlayModel, IceFieldAnchorPlayView = GetInst("MiniUIManager"):GetMVC("IceFieldAnchorPlayAutoGen")

function IceFieldAnchorPlayAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("IceFieldAnchorPlayAutoGen", {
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

function IceFieldAnchorPlayAutoGen:onShow()
  self.ctrl:Refresh()
end

function IceFieldAnchorPlayAutoGen:onHide()
  self.ctrl:Reset()
end

function IceFieldAnchorPlayAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function IceFieldAnchorPlayCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_anchor, UIEventType_ClickItem, function(obj, context)
    if self.List_anchorClickItem then
      self:List_anchorClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_anchor, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_anchorItemRenderer then
      self:List_anchorItemRenderer(comp, idx, obj)
    end
  end)
end

function IceFieldAnchorPlayView:GetHandleNodes()
  self.widgets = {}
  self.widgets.loader_bg01 = self.root:getChild("m1_loader_bg01")
  self.widgets.loader_bg02 = self.root:getChild("m1_loader_bg02")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.zb_massageLoader_message = self.root:getChildByPath("zb_massage.m1_loader_message")
  self.widgets.zb_massageTitle_time = self.root:getChildByPath("zb_massage.m1_title_time")
  self.widgets.list_anchor = self.root:getChild("list_anchor")
end
