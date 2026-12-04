local shortcut_SelectViewAutoGen = Class("shortcut_SelectViewAutoGen", ClassList.MiniUICommonNodeClass)
local shortcut_SelectViewCtrl, shortcut_SelectViewModel, shortcut_SelectViewView = GetInst("MiniUIManager"):GetMVC("shortcut_SelectViewAutoGen")

function shortcut_SelectViewAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("shortcut_SelectViewAutoGen", {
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

function shortcut_SelectViewAutoGen:onShow()
  self.ctrl:Refresh()
end

function shortcut_SelectViewAutoGen:onHide()
  self.ctrl:Reset()
end

function shortcut_SelectViewAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function shortcut_SelectViewCtrl:RegisterUIEvents()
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root, UIEventType_Click, function(obj, context)
    if self.Close_buttonClick then
      self:Close_buttonClick()
    end
  end)
end

function shortcut_SelectViewView:GetHandleNodes()
  self.root:SetFrameLevel(5101)
  self.widgets = {}
  self.widgets.content = self.root:getChild("content")
  self.widgets.contentList = self.root:getChildByPath("content.list")
end
