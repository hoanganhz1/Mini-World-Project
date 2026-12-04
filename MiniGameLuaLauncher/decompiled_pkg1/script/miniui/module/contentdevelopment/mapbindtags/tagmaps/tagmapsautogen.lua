local TagMapsAutoGen = Class("TagMapsAutoGen", ClassList.MiniUICommonNodeClass)
local TagMapsCtrl, TagMapsModel, TagMapsView = GetInst("MiniUIManager"):GetMVC("TagMapsAutoGen")

function TagMapsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TagMapsAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
    self.ctrl:Refresh()
  end
  self.firstInit = 0
end

function TagMapsAutoGen:onShow()
  self.ctrl:Refresh()
end

function TagMapsAutoGen:onHide()
  self.ctrl:Reset()
end

function TagMapsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TagMapsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.returnBtn, UIEventType_Click, function(obj, context)
    if self.ReturnBtnClick then
      self:ReturnBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.hotBtn, UIEventType_Click, function(obj, context)
    if self.HotBtnClick then
      self:HotBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.lastBtn, UIEventType_Click, function(obj, context)
    if self.LastBtnClick then
      self:LastBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.attendBtn, UIEventType_Click, function(obj, context)
    if self.AttendBtnClick then
      self:AttendBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.toDetail, UIEventType_Click, function(obj, context)
    if self.ToDetailClick then
      self:ToDetailClick(obj, context)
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tagsList, UIEventType_ClickItem, function(obj, context)
    if self.TagListClickItem then
      self:TagsListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tagsList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TagsListItemRenderer then
      self:TagsListItemRenderer(comp, idx, obj)
    end
  end)
  if self.view.widgets.mapListFooter then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mapList, UIEventType_PullUpRelease, function(obj, context)
      if self.MapListPullUpToRefresh then
        self:MapListPullUpToRefresh()
      end
    end)
  end
end

function TagMapsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bgLeft = self.root:getChild("bg_left")
  self.widgets.returnBtn = self.root:getChild("m2_returnBtn")
  self.widgets.hotBtn = self.root:getChild("m2_hotBtn")
  self.widgets.lastBtn = self.root:getChild("m2_lastBtn")
  self.widgets.attendBtn = self.root:getChild("m2_attendBtn")
  self.widgets.tagName = self.root:getChild("m2_tagName")
  self.widgets.downCnt = self.root:getChild("m2_downCnt")
  self.widgets.mapCnt = self.root:getChild("m2_mapCnt")
  self.widgets.moreTags = self.root:getChild("m2_moreTags")
  self.widgets.loaderTexture = self.root:getChild("loader_texture")
  self.widgets.loaderTextureDot = self.root:getChild("load_texture_dot")
  self.widgets.mapList = self.root:getChild("m2_mapList")
  self.widgets.mapListFooter = self.widgets.mapList:getScrollPane():getFooter()
  self.widgets.tagsList = self.root:getChild("m2_tagsList")
  self.widgets.noMapUI = self.root:getChild("m2_noMapUI")
end
