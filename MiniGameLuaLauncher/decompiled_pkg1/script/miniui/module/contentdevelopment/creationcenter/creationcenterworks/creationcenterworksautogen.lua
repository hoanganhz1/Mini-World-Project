local CreationCenterWorksAutoGen = Class("CreationCenterWorksAutoGen", ClassList.MiniUICommonNodeClass)
local CreationCenterWorksCtrl, CreationCenterWorksModel, CreationCenterWorksView = GetInst("MiniUIManager"):GetMVC("CreationCenterWorksAutoGen")

function CreationCenterWorksAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreationCenterWorksAutoGen", {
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

function CreationCenterWorksAutoGen:onShow()
  self.ctrl:Refresh()
  pcall(function()
    GetInst("CreationTipMgr"):TryOpenTipViewFromCreationCenter()
  end)
end

function CreationCenterWorksAutoGen:onHide()
  self.ctrl:Reset()
end

function CreationCenterWorksAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreationCenterWorksCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.moreWorksBtn, UIEventType_Click, function(obj, context)
    if self.MoreWorksBtnClick then
      self:MoreWorksBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.worksStartBtn, UIEventType_Click, function(obj, context)
    if self.WorksStartBtnClick then
      self:WorksStartBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tabList, UIEventType_ClickItem, function(obj, context)
    if self.TabListClickItem then
      self:TabListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TabListItemRenderer then
      self:TabListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.expansionBtn, UIEventType_Click, function(obj, context)
    if self.ExpansionBtnClick then
      self:ExpansionBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sortMenu, UIEventType_Click, function(obj, context)
    if self.SortMenuClick then
      self:SortMenuClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sortMenu, UIEventType_Changed, function(obj, context)
    if self.SortMenuChanged then
      self:SortMenuChanged(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.startCreatBtn, UIEventType_Click, function(obj, context)
    if self.StartCreatBtnClick then
      self:StartCreatBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mapList, UIEventType_ClickItem, function(obj, context)
    if self.MapListClickItem then
      self:MapListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mapList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MapListItemRenderer then
      self:MapListItemRenderer(comp, idx, obj)
    end
  end)
end

function CreationCenterWorksView:GetHandleNodes()
  self.widgets = {}
  self.widgets.worksCount = self.root:getChildByPath("info_panel.m2_worksCount")
  self.widgets.playCount = self.root:getChildByPath("info_panel.m2_playCount")
  self.widgets.likeNum = self.root:getChildByPath("info_panel.m2_likeNum")
  self.widgets.collectNum = self.root:getChildByPath("info_panel.m2_collectNum")
  self.widgets.commentNum = self.root:getChildByPath("info_panel.m2_commentNum")
  self.widgets.rewardNum = self.root:getChildByPath("info_panel.m2_rewardNum")
  self.widgets.moreWorksBtn = self.root:getChildByPath("info_panel.m2_moreWorksBtn")
  self.widgets.worksStartBtn = self.root:getChildByPath("info_panel.m2_worksStartBtn")
  self.widgets.tabList = self.root:getChildByPath("works_panel.m2_tabList")
  self.widgets.expansionLbl = self.root:getChildByPath("works_panel.m2_expansionLbl")
  self.widgets.expansionBtn = self.root:getChildByPath("works_panel.m2_expansionBtn")
  self.widgets.sortMenu = self.root:getChildByPath("works_panel.m2_sortMenu")
  self.widgets.startCreatBtn = self.root:getChildByPath("works_panel.m2_noMapUI.m2_startCreatBtn")
  self.widgets.noMapUI = self.root:getChildByPath("works_panel.m2_noMapUI")
  self.widgets.mapList = self.root:getChildByPath("works_panel.m2_mapList")
end
