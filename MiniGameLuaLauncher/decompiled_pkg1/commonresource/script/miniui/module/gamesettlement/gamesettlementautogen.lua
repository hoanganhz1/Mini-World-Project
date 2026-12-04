local GameSettlementAutoGen = Class("GameSettlementAutoGen", ClassList.MiniUICommonNodeClass)
local GameSettlementCtrl, GameSettlementModel, GameSettlementView = GetInst("MiniUIManager"):GetMVC("GameSettlementAutoGen")

function GameSettlementAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("GameSettlementAutoGen", {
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

function GameSettlementAutoGen:onShow()
  self.ctrl:Refresh()
end

function GameSettlementAutoGen:onHide()
  self.ctrl:Reset()
end

function GameSettlementAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function GameSettlementCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_observe, UIEventType_Click, function(obj, context)
    if self.Btn_observeClick then
      self:Btn_observeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_again, UIEventType_Click, function(obj, context)
    if self.Btn_againClick then
      self:Btn_againClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_share, UIEventType_Click, function(obj, context)
    if self.Btn_shareClick then
      self:Btn_shareClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_join, UIEventType_Click, function(obj, context)
    if self.Btn_joinClick then
      self:Btn_joinClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_ranking, UIEventType_ClickItem, function(obj, context)
    if self.List_rankingClickItem then
      self:List_rankingClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_ranking, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_rankingItemRenderer then
      self:List_rankingItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_ADclose, UIEventType_Click, function(obj, context)
    if self.Btn_ADcloseClick then
      self:Btn_ADcloseClick(obj, context)
    end
  end)
end

function GameSettlementView:GetHandleNodes()
  self.widgets = {}
  self.widgets = {}
  self.widgets.btn_close = self.root:getChildByPath("comp_bg.btn_close")
  self.widgets.btn_observe = self.root:getChildByPath("comp_bg.btn_observe")
  self.widgets.btn_again = self.root:getChildByPath("comp_bg.btn_again")
  self.widgets.btn_share = self.root:getChildByPath("comp_bg.btn_share")
  self.widgets.btn_join = self.root:getChildByPath("comp_bg.btn_join")
  self.widgets.list_ranking = self.root:getChild("list_ranking")
  self.widgets.btn_ADclose = self.root:getChild("Btn_ADclose")
end
