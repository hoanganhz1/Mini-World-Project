local NewMiniworksAutoGen = Class("NewMiniworksAutoGen", ClassList.MiniUICommonNodeClass)
local NewMiniworksCtrl, NewMiniworksModel, NewMiniworksView = GetInst("MiniUIManager"):GetMVC("NewMiniworksAutoGen")

function NewMiniworksAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NewMiniworksAutoGen", {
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

function NewMiniworksAutoGen:onShow()
  self.ctrl:Refresh()
end

function NewMiniworksAutoGen:onHide()
  self.ctrl:Reset()
end

function NewMiniworksAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NewMiniworksCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.resourceBtn, UIEventType_Click, function(obj, context)
    if self.ResourceGalleryClick then
      self:ResourceGalleryClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.searchBtn, UIEventType_Click, function(obj, context)
    if self.SearchClick then
      self:SearchClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tablist, UIEventType_ClickItem, function(obj, context)
    if self.TablistClickItem then
      self:TablistClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tablist, "GList.itemRenderer", function(comp, idx, obj)
    if self.TablistItemRenderer then
      self:TablistItemRenderer(comp, idx, obj)
    end
  end)
end

function NewMiniworksCtrl:OnTest(obj, context)
  ShowGameTips("Test")
end

function NewMiniworksView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChildByPath("Frame.n81")
  self.widgets.searchBtn = self.root:getChildByPath("Frame.n73")
  self.widgets.tabBg = self.root:getChildByPath("Frame.n76")
  self.widgets.tablist = self.root:getChildByPath("Frame.tabList")
  self.widgets.resourceBtn = self.root:getChildByPath("Frame.n83")
end
