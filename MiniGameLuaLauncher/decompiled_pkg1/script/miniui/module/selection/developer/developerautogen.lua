local developerAutoGen = Class("developerAutoGen", ClassList.MiniUICommonNodeClass)
local developerCtrl, developerModel, developerView = GetInst("MiniUIManager"):GetMVC("developerAutoGen")

function developerAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("developerAutoGen", {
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

function developerAutoGen:onShow()
  self.ctrl:Refresh()
end

function developerAutoGen:onHide()
  self.ctrl:Reset()
end

function developerAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function developerCtrl:RegisterUIEvents()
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGetTicket, UIEventType_Click, function(obj, context)
    if self.BtnGetTicketClick then
      self:BtnGetTicketClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnMap, UIEventType_Click, function(obj, context)
    if self.BtnMapClick then
      self:BtnMapClick(obj, context)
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnRules, UIEventType_Click, function(obj, context)
    if self.BtnRulesClick then
      self:BtnRulesClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.imgMask, UIEventType_Click, function(obj, context)
    if self.ImgMaskClick then
      self:ImgMaskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGuideGetTicket, UIEventType_Click, function(obj, context)
    if self.BtnGuideGetTicketClick then
      self:BtnGuideGetTicketClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGuideVote, UIEventType_Click, function(obj, context)
    if self.BtnGuideVoteClick then
      self:BtnGuideVoteClick(obj, context)
    end
  end)
end

function developerView:GetHandleNodes()
  self.widgets = {}
  self.widgets.voteList = self.root:getChild("voteList")
  self.widgets.btnGetTicket = self.root:getChild("btnGetTicket")
  self.widgets.btnMap = self.root:getChild("btnMap")
  self.widgets.btnExchange = self.root:getChild("btnExchange")
  self.widgets.btnList = self.root:getChild("n71")
  self.widgets.btnRules = self.root:getChild("btnRules")
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.imgMask = self.root:getChild("imgMask")
  self.widgets.btnGuideGetTicket = self.root:getChild("btnGuideGetTicket")
  self.widgets.btnGuideVote = self.root:getChild("btnGuideVote")
  self.widgets.txtTime = self.root:getChild("txtTime")
  self.widgets.btnGuideGetTicket = self.root:getChild("btnGuideGetTicket")
  self.widgets.imgGuideBg = self.root:getChild("imgGuideBg")
  self.widgets.mcClick = self.root:getChild("mcClick")
  self.widgets.txtGuideDesc = self.root:getChild("txtGuideDesc")
  self.widgets.btnGuideVote = self.root:getChild("btnGuideVote")
  self.widgets.imgGuideBg2 = self.root:getChild("imgGuideBg2")
  self.widgets.mcVote = self.root:getChild("mcVote")
  self.widgets.txtGuideVoteDesc = self.root:getChild("txtGuideVoteDesc")
  self.widgets.txtMap = self.root:getChild("txtMap")
  self.widgets.txtT = self.root:getChild("txtT")
  self.widgets.txtTickets = self.root:getChild("txtTickets")
  self.widgets.txtC = self.root:getChild("txtC")
  self.widgets.txtCoupons = self.root:getChild("txtCoupons")
  self.widgets.imgBigBg = self.root:getChild("n68")
  self.widgets.redPointTicket = self.root:getChild("n66")
  self.widgets.redPointTicket:setVisible(false)
  self.widgets.mcTicket = self.root:getChild("n88")
  self.widgets.tran1 = self.root:getTransition("getAnimation")
  self.widgets.tran2 = self.root:getTransition("exchangeAnimation")
  self.widgets.mcTicket:setVisible(false)
  self.widgets.imgTicket1 = self.root:getChild("n90")
  self.widgets.imgTicket2 = self.root:getChild("n91")
  self.widgets.imgTicketFly = self.root:getChild("n92")
  self.widgets.imgTicket1:setVisible(false)
  self.widgets.imgTicket2:setVisible(false)
  self.widgets.imgTicketFly:setVisible(false)
  self.widgets.bg_developer = self.root:getChild("bg_developer")
end
