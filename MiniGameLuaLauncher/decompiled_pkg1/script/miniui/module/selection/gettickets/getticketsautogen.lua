local getTicketsAutoGen = Class("getTicketsAutoGen", ClassList.MiniUICommonNodeClass)
local getTicketsCtrl, getTicketsModel, getTicketsView = GetInst("MiniUIManager"):GetMVC("getTicketsAutoGen")

function getTicketsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("getTicketsAutoGen", {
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

function getTicketsAutoGen:onShow()
  self.ctrl:Refresh()
end

function getTicketsAutoGen:onHide()
  self.ctrl:Reset()
end

function getTicketsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function getTicketsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.getVoteList, UIEventType_ClickItem, function(obj, context)
    if self.GetVoteListClickItem then
      self:GetVoteListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.getVoteList, "GList.itemRenderer", function(comp, idx, obj)
    if self.GetVoteListItemRenderer then
      self:GetVoteListItemRenderer(comp, idx, obj)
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGuideClose, UIEventType_Click, function(obj, context)
    if self.BtnGuideCloseClick then
      self:BtnGuideCloseClick(obj, context)
    end
  end)
end

function getTicketsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.getVoteList = self.root:getChild("getVoteList")
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.imgMask = self.root:getChild("imgMask")
  self.widgets.btnGuideGetTicket = self.root:getChild("btnGuideGetTicket")
  self.widgets.imgGuideBg1 = self.root:getChild("imgGuideBg1")
  self.widgets.mcClick = self.root:getChild("mcClick")
  self.widgets.txtGuideDesc1 = self.root:getChild("txtGuideDesc1")
  self.widgets.btnGuideClose = self.root:getChild("btnGuideClose")
  self.widgets.imgGuideBg2 = self.root:getChild("imgGuideBg2")
  self.widgets.mcClick2 = self.root:getChild("mcClick2")
  self.widgets.txtGuideDesc2 = self.root:getChild("txtGuideDesc2")
end
