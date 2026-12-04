local GameHallCompComListAutoGen = ClassEx("GameHallCompComListAutoGen", ClassList.MiniUICommonNodeClass)
local GameHallCompComListCtrl, GameHallCompComListModel, GameHallCompComListView = GetInst("MiniUIManager"):GetMVC("GameHallCompComListAutoGen")

function GameHallCompComListAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("GameHallCompComListAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:LoadControllers()
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function GameHallCompComListAutoGen:onShow(showingData)
  if GetInst("ReportPathMgr") and GetInst("ReportPathMgr").SetSceneId then
    GetInst("ReportPathMgr"):SetSceneId(10)
  end
  self.ctrl:Refresh(showingData)
end

function GameHallCompComListAutoGen:onHide()
  self.ctrl:Reset()
end

function GameHallCompComListAutoGen:onPause()
  self.ctrl:onPause()
end

function GameHallCompComListAutoGen:onRemove(removeObj)
  self.ctrl:Reset()
  if removeObj and not tolua.isnull(self.ctrl.view.root) then
    self.ctrl.view.root:removeFromParent()
  end
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function GameHallCompComListAutoGen:GetShowingDatas()
  return self.ctrl:GetShowingDatas()
end

function GameHallCompComListAutoGen:GetCfgToken()
  return self.ctrl:GetCfgToken()
end

function GameHallCompComListCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listSubTitle, UIEventType_ClickItem, function(obj, context)
    if self.List_subTitleClickItem and context.getData then
      local clickItem = tolua.cast(context:getData(), "miniui.GComponent")
      self:List_subTitleClickItem(obj, context, clickItem)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listSubTitle, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_subTitleItemRenderer then
      self:List_subTitleItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listCards, UIEventType_ClickItem, function(obj, context)
    if self.List_cardsClickItem then
      self:List_cardsClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listCards, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_cardsItemRenderer then
      self:List_cardsItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listCards, "GList.itemProvider", function(comp, idx, obj)
    return self:List_cardsItemResource(idx)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnToTop, UIEventType_Click, function(obj, context)
    if self.Btn_toTopClick then
      self:Btn_toTopClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnReload, UIEventType_Click, function(obj, context)
    if self.Btn_reloadClick then
      self:Btn_reloadClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.header, UIEventType_SizeChange, function(obj, context)
    if self.ListCards_HeadSizeChange then
      self:ListCards_HeadSizeChange(obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.footer, UIEventType_SizeChange, function(obj, context)
    if self.ListCards_FooterSizeChange then
      self:ListCards_FooterSizeChange(obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listCards, UIEventType_PullDownRelease, function(obj, context)
    if self.ListCards_PullDownRelease then
      self:ListCards_PullDownRelease(obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listCards, UIEventType_PullUpRelease, function(obj, context)
    if self.ListCards_PullUpRelease then
      self:ListCards_PullUpRelease(obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listCards, UIEventType_Scroll, function(obj, context)
    if self.ListCards_Scroll then
      self:ListCards_Scroll(obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listCards, UIEventType_TouchMove, function(obj, context)
    if self.ListCards_TouchMove then
      self:ListCards_TouchMove(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root, UIEventType_SizeChange, function(obj, context)
    if self.Root_SizeChange then
      self:Root_SizeChange(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listBanner, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_bannerItemRenderer then
      self:List_bannerItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listBanner, UIEventType_ClickItem, function(obj, context)
    if self.List_bannerClickItem and context.getData then
      local clickItem = tolua.cast(context:getData(), "miniui.GComponent")
      self:List_bannerClickItem(obj, context, clickItem)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listBanner, UIEventType_Scroll, function(obj, context)
    if self.List_bannerScrolling then
      self:List_bannerScrolling(obj, context)
    end
  end)
end

function GameHallCompComListCtrl:LoadControllers()
  self.controllers = {}
  self.controllers.c1 = self.view.root:getController("c1")
  self.controllers.noDataTipType = self.view.root:getController("noDataTipType")
  self.controllers.retryBtnSupport = self.view.root:getController("retryBtnSupport")
  self.view.controllers = self.controllers
end

function GameHallCompComListView:GetHandleNodes()
  self.widgets = {}
  self.widgets.topContent = self.root:getChild("topContent")
  self.widgets.listCards = self.root:getChild("listCards")
  self.widgets.listSubTitle = self.root:getChildByPath("topContent.listSubTitle")
  self.widgets.listBanner = self.root:getChildByPath("topContent.listBanner")
  self.widgets.listBannerPot = self.root:getChildByPath("topContent.listBannerPot")
  self.widgets.btnToTop = self.root:getChild("btnToTop")
  self.widgets.btnReload = self.root:getChild("btnReload")
  self.widgets.labelNoData = self.root:getChild("labelNoData")
  self.widgets.groupNoData = self.root:getChild("groupNoData")
  self.widgets.imgLoading = self.root:getChild("imgLoading")
  self.widgets.header = self.widgets.listCards:getScrollPane():getHeader()
  self.widgets.footer = self.widgets.listCards:getScrollPane():getFooter()
end
