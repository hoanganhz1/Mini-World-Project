local CommunitystarAutoGen = Class("CommunitystarAutoGen", ClassList.MiniUICommonNodeClass)
local CommunitystarCtrl, CommunitystarModel, CommunitystarView = GetInst("MiniUIManager"):GetMVC("CommunitystarAutoGen")

function CommunitystarAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CommunitystarAutoGen", {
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

function CommunitystarAutoGen:onShow()
  self.ctrl:Refresh()
end

function CommunitystarAutoGen:onHide()
  self.ctrl:Reset()
end

function CommunitystarAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CommunitystarCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnRules, UIEventType_Click, function(obj, context)
    if self.BtnRulesClick then
      self:BtnRulesClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.voteList, UIEventType_ClickItem, function(obj, context)
    if self.VoteListClickItem then
      self:VoteListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.voteList, "GList.itemRenderer", function(comp, idx, obj)
    if self.VoteListItemRenderer then
      self:VoteListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnList, UIEventType_ClickItem, function(obj, context)
    if self.BtnListClickItem then
      self:BtnListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.btnList, "GList.itemRenderer", function(comp, idx, obj)
    if self.BtnListItemRenderer then
      self:BtnListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnExchange, UIEventType_Click, function(obj, context)
    if self.BtnExchangeClick then
      self:BtnExchangeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btndefault, UIEventType_Click, function(obj, context)
    if self.BtndefaultClick then
      self:BtndefaultClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnHot, UIEventType_Click, function(obj, context)
    if self.BtnHotClick then
      self:BtnHotClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGetTicket, UIEventType_Click, function(obj, context)
    if self.BtnGetTicketClick then
      self:BtnGetTicketClick(obj, context)
    end
  end)
end

function CommunitystarView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.btnRules = self.root:getChild("btnRules")
  self.widgets.voteList = self.root:getChild("voteList")
  self.widgets.btnList = self.root:getChild("n38")
  self.widgets.btnHot = self.root:getChild("btnHot")
  self.widgets.btnGetTicket = self.root:getChild("btnGetTicket")
  self.widgets.btnExchange = self.root:getChild("btnExchange")
  self.widgets.txtTime = self.root:getChild("txtTime")
  self.widgets.txtT = self.root:getChild("txtT")
  self.widgets.txtTickets = self.root:getChild("txtTickets")
  self.widgets.txtC = self.root:getChild("txtCoupons")
  self.widgets.txtCoupons = self.root:getChild("n40")
  self.widgets.redPointTicket = self.root:getChild("n6")
  self.widgets.redPointTicket:setVisible(false)
  self.widgets.bg_Communitystar = self.root:getChild("bg_Communitystar")
end
