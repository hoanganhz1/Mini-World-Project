local emoji_SelectViewAutoGen = Class("emoji_SelectViewAutoGen", ClassList.MiniUICommonNodeClass)
local emoji_SelectViewCtrl, emoji_SelectViewModel, emoji_SelectViewView = GetInst("MiniUIManager"):GetMVC("emoji_SelectViewAutoGen")

function emoji_SelectViewAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("emoji_SelectViewAutoGen", {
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

function emoji_SelectViewAutoGen:onShow()
  self.ctrl:Refresh()
end

function emoji_SelectViewAutoGen:onHide()
  self.ctrl:Reset()
end

function emoji_SelectViewAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function emoji_SelectViewCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentList, UIEventType_ClickItem, function(obj, context)
    if self.ContentListClickItem then
      self:ContentListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.contentList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ContentListItemRenderer then
      self:ContentListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.action_list, UIEventType_ClickItem, function(obj, context)
    if self.ContentListClickItem then
      self:ContentListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.action_list, "GList.itemRenderer", function(comp, idx, obj)
    if self.ContentListItemRenderer then
      self:ContentListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentTab_default, UIEventType_Click, function(obj, context)
    if self.ContentTab_defaultClick then
      self:ContentTab_defaultClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentTab_hua, UIEventType_Click, function(obj, context)
    if self.ContentTab_huaClick then
      self:ContentTab_huaClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentTab_action, UIEventType_Click, function(obj, context)
    if self.ContentTab_actionClick then
      self:ContentTab_actionClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_bg, UIEventType_Click, function(obj, context)
    if self.Close_buttonClick then
      self:Close_buttonClick()
    end
  end)
end

function emoji_SelectViewView:GetHandleNodes()
  self.root:SetFrameLevel(5101)
  self.widgets = {}
  self.widgets.btn_bg = self.root:getChild("btn_bg")
  self.widgets.content = self.root:getChild("content")
  self.widgets.contentList = self.root:getChildByPath("content.list")
  self.widgets.action_list = self.root:getChildByPath("content.action_list")
  self.widgets.contentTab_default = self.root:getChildByPath("content.tab_default")
  self.widgets.contentTab_hua = self.root:getChildByPath("content.tab_hua")
  self.widgets.contentTab_action = self.root:getChildByPath("content.tab_action")
end
