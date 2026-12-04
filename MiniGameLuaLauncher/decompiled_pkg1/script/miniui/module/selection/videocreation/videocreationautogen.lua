local VideoCreationAutoGen = Class("VideoCreationAutoGen", ClassList.MiniUICommonNodeClass)
local VideoCreationCtrl, VideoCreationModel, VideoCreationView = GetInst("MiniUIManager"):GetMVC("VideoCreationAutoGen")

function VideoCreationAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VideoCreationAutoGen", {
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

function VideoCreationAutoGen:onShow()
  self.ctrl:Refresh()
end

function VideoCreationAutoGen:onHide()
  self.ctrl:Reset()
end

function VideoCreationAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VideoCreationCtrl:RegisterUIEvents()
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnExchange, UIEventType_Click, function(obj, context)
    if self.BtnExchangeClick then
      self:BtnExchangeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnRules, UIEventType_Click, function(obj, context)
    if self.BtnRulesClick then
      self:BtnRulesClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGetTicket, UIEventType_Click, function(obj, context)
    if self.BtnGetTicketClick then
      self:BtnGetTicketClick(obj, context)
    end
  end)
end

function VideoCreationView:GetHandleNodes()
  self.widgets = {}
  self.widgets.voteList = self.root:getChild("voteList")
  self.widgets.btnList = self.root:getChild("n42")
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.btnExchange = self.root:getChild("btnExchange")
  self.widgets.btnRules = self.root:getChild("btnRules")
  self.widgets.btnGetTicket = self.root:getChild("btnGetTicket")
  self.widgets.txtTime = self.root:getChild("txtTime")
  self.widgets.txtT = self.root:getChild("txtT")
  self.widgets.txtTickets = self.root:getChild("txtTickets")
  self.widgets.txtC = self.root:getChild("txtC")
  self.widgets.txtCoupons = self.root:getChild("txtCoupons")
  self.widgets.redPointTicket = self.root:getChild("n19")
  self.widgets.redPointTicket:setVisible(false)
  self.widgets.bg_video = self.root:getChild("bg_video")
end
