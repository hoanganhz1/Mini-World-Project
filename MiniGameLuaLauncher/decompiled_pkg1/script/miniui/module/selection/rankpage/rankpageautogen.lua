local rankPageAutoGen = Class("rankPageAutoGen", ClassList.MiniUICommonNodeClass)
local rankPageCtrl, rankPageModel, rankPageView = GetInst("MiniUIManager"):GetMVC("rankPageAutoGen")

function rankPageAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("rankPageAutoGen", {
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

function rankPageAutoGen:onShow()
  self.ctrl:Refresh()
end

function rankPageAutoGen:onHide()
  self.ctrl:Reset()
end

function rankPageAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function rankPageCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rankCompRankList, UIEventType_ClickItem, function(obj, context)
    if self.RankCompRankLIstClickItem then
      self:RankCompRankLIstClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.rankCompRankList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RankCompRankLIstItemRenderer then
      self:RankCompRankLIstItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnMoreMap, UIEventType_Click, function(obj, context)
    if self.BtnMoreMapClick then
      self:BtnMoreMapClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnMapView, UIEventType_Click, function(obj, context)
    if self.BtnMapViewClick then
      self:BtnMapViewClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnExchange, UIEventType_Click, function(obj, context)
    if self.BtnExchangeClick then
      self:BtnExchangeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
end

function rankPageView:GetHandleNodes()
  self.widgets = {}
  self.widgets.rankCompRankList = self.root:getChildByPath("rankComp.rankLIst")
  self.widgets.txtGouponDesc = self.root:getChild("txtGouponDesc")
  self.widgets.txtNum = self.root:getChild("txtNum")
  self.widgets.txtTimes = self.root:getChild("txtTimes")
  self.widgets.btnMoreMap = self.root:getChild("btnMoreMap")
  self.widgets.txtbtnMoreMapTitle = self.widgets.btnMoreMap:getChild("title")
  self.widgets.txtbtnMoreMapDesc = self.widgets.btnMoreMap:getChild("n2")
  self.widgets.btnMapView = self.root:getChild("btnMapView")
  self.widgets.txtbtnMapViewTitle = self.widgets.btnMapView:getChild("title")
  self.widgets.txtbtnMapViewDesc = self.widgets.btnMapView:getChild("n2")
  self.widgets.btnExchange = self.root:getChild("btnExchange")
  self.widgets.txtbtnExchangeDesc = self.widgets.btnExchange:getChild("title")
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.redPointTicket = self.root:getChild("n26")
  self.widgets.redPointTicket:setVisible(false)
  self.widgets.bg_rank = self.root:getChild("bg_rank")
end
