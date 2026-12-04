local SkinItemDetailFrameAutoGen = Class("SkinItemDetailFrameAutoGen", ClassList.MiniUICommonNodeClass)
local SkinItemDetailFrameCtrl, SkinItemDetailFrameModel, SkinItemDetailFrameView = GetInst("MiniUIManager"):GetMVC("SkinItemDetailFrameAutoGen")

function SkinItemDetailFrameAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SkinItemDetailFrameAutoGen", {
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

function SkinItemDetailFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function SkinItemDetailFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function SkinItemDetailFrameAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SkinItemDetailFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listview_act, UIEventType_ClickItem, function(obj, context)
    if self.Listview_actClickItem then
      self:Listview_actClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listview_act, "GList.itemRenderer", function(comp, idx, obj)
    if self.Listview_actItemRenderer then
      self:Listview_actItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_buy_forever, UIEventType_Click, function(obj, context)
    if self.Btn_buy_foreverClick then
      self:Btn_buy_foreverClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_buy_temp, UIEventType_Click, function(obj, context)
    if self.Btn_buy_tempClick then
      self:Btn_buy_tempClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_use, UIEventType_Click, function(obj, context)
    if self.Btn_useClick then
      self:Btn_useClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_scaleMax, UIEventType_Click, function(obj, context)
    if self.Btn_scaleMaxClick then
      self:Btn_scaleMaxClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_scaleMin, UIEventType_Click, function(obj, context)
    if self.Btn_scaleMinClick then
      self:Btn_scaleMinClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.model3D, UIEventType_TouchBegin, function(obj, context)
    self:Model3DTouchBegin(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.model3D, UIEventType_TouchMove, function(obj, context)
    self:Model3DTouchMove(obj, context)
  end)
end

function SkinItemDetailFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChildByPath("n2.btn_close")
  self.widgets.listview_act = self.root:getChildByPath("n2.listview_act.listview_act")
  self.widgets.btn_buy_forever = self.root:getChildByPath("n2.btn_buy_forever")
  self.widgets.btn_buy_temp = self.root:getChildByPath("n2.btn_buy_temp")
  self.widgets.btn_use = self.root:getChildByPath("n2.btn_use")
  self.widgets.btn_scaleMax = self.root:getChildByPath("n2.btn_scaleMax")
  self.widgets.btn_scaleMin = self.root:getChildByPath("n2.btn_scaleMin")
  self.widgets.model3D = self.root:getChildByPath("n2.model_view")
  self.widgets.modelview = self.widgets.model3D:getOrInitModelView()
  self.widgets.sale_type = self.root:getChildByPath("n2.sale_type")
end
