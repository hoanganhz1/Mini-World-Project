local RecentlyPlayedAutoGen = Class("RecentlyPlayedAutoGen", ClassList.MiniUICommonNodeClass)
local RecentlyPlayedCtrl, RecentlyPlayedModel, RecentlyPlayedView = GetInst("MiniUIManager"):GetMVC("RecentlyPlayedAutoGen")

function RecentlyPlayedAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("RecentlyPlayedAutoGen", {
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

function RecentlyPlayedAutoGen:onShow()
  self.ctrl:Refresh()
end

function RecentlyPlayedAutoGen:onHide()
  self.ctrl:Reset()
end

function RecentlyPlayedAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function RecentlyPlayedCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.returnBtn, UIEventType_Click, function(obj, context)
    if self.ReturnBtnClick then
      self:ReturnBtnClick(obj, context)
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mapList, UIEventType_Scroll, function(obj, context)
    if self.ListCards_Scroll then
      self:ListCards_Scroll(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.recentBtn, UIEventType_Click, function(obj, context)
    if self.RecentBtnClick then
      self:RecentBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.serverBtn, UIEventType_Click, function(obj, context)
    if self.ServerBtnClick then
      self:ServerBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.gameBtn, UIEventType_Click, function(obj, context)
    if self.GameBtnClick then
      self:GameBtnClick(obj, context)
    end
  end)
end

function RecentlyPlayedView:GetHandleNodes()
  self.widgets = {}
  self.widgets.returnBtn = self.root:getChild("m2_returnBtn")
  self.widgets.noMapTitle = self.root:getChild("m2_noMapTitle")
  self.widgets.noMapUI = self.root:getChild("m2_noMapUI")
  self.widgets.mapList = self.root:getChild("m2_mapList")
  self.widgets.recentBtn = self.root:getChild("m2_recentBtn")
  self.widgets.serverBtn = self.root:getChild("m2_serverBtn")
  self.widgets.gameBtn = self.root:getChild("m2_gameBtn")
  self.widgets.edge_obj = self.root:getChild("edge_obj")
end
