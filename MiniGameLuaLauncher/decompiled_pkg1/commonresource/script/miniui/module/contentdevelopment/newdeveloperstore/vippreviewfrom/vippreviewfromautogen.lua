local VipPreviewFromAutoGen = Class("VipPreviewFromAutoGen", ClassList.MiniUICommonNodeClass)
local VipPreviewFromCtrl, VipPreviewFromModel, VipPreviewFromView = GetInst("MiniUIManager"):GetMVC("VipPreviewFromAutoGen")

function VipPreviewFromAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VipPreviewFromAutoGen", {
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

function VipPreviewFromAutoGen:onShow()
  self.ctrl:Refresh()
end

function VipPreviewFromAutoGen:onHide()
  self.ctrl:Reset()
end

function VipPreviewFromAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VipPreviewFromCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buybtton, UIEventType_Click, function(obj, context)
    if self.BuybttonClick then
      self:BuybttonClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.feedBack, UIEventType_Click, function(obj, context)
    if self.FeedBackClick then
      self:FeedBackClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.close, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
end

function VipPreviewFromView:GetHandleNodes()
  self.widgets = {}
  self.widgets.buybtton = self.root:getChildByPath("n1.n1.m2_buybtton")
  self.widgets.desc = self.root:getChildByPath("n1.n1.m2_desc")
  self.widgets.vip1 = self.root:getChildByPath("n1.n1.m2_vip1")
  self.widgets.vip2 = self.root:getChildByPath("n1.n1.m2_vip2")
  self.widgets.vip3 = self.root:getChildByPath("n1.n1.m2_vip3")
  self.widgets.local3vip3 = self.root:getChildByPath("n1.n1.m2_local3vip3")
  self.widgets.local3vip1 = self.root:getChildByPath("n1.n1.m2_local3vip1")
  self.widgets.local3vip2 = self.root:getChildByPath("n1.n1.m2_local3vip2")
  self.widgets.local1vip1 = self.root:getChildByPath("n1.n1.m2_local1vip1")
  self.widgets.local1vip2 = self.root:getChildByPath("n1.n1.m2_local1vip2")
  self.widgets.local1vip3 = self.root:getChildByPath("n1.n1.m2_local1vip3")
  self.widgets.feedBack = self.root:getChildByPath("n1.n1.m2_feedBack")
  self.widgets.ico = self.root:getChildByPath("n1.n1.authorhead.m2_Ico")
  self.widgets.icoFrame = self.root:getChildByPath("n1.n1.authorhead.m2_IcoFrame")
  self.widgets.authorName = self.root:getChildByPath("n1.n1.m2_authorName")
  self.widgets.close = self.root:getChildByPath("n1.n2.m2_close")
  self.widgets.title = self.root:getChildByPath("n1.m2_title")
end
