local GameSprayPaintAutoGen = Class("GameSprayPaintAutoGen", ClassList.MiniUICommonNodeClass)
local GameSprayPaintCtrl, GameSprayPaintModel, GameSprayPaintView = GetInst("MiniUIManager"):GetMVC("GameSprayPaintAutoGen")

function GameSprayPaintAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("GameSprayPaintAutoGen", {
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

function GameSprayPaintAutoGen:onShow()
  self.ctrl:Refresh()
end

function GameSprayPaintAutoGen:onHide()
  self.ctrl:Reset()
end

function GameSprayPaintAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function GameSprayPaintCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.titleBgBtn, UIEventType_Click, function(obj, context)
    if self.TitleBgBtnClick then
      self:TitleBgBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.titleBgN16, UIEventType_Click, function(obj, context)
    if self.TitleBgN16Click then
      self:TitleBgN16Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list, UIEventType_ClickItem, function(obj, context)
    if self.ListClickItem then
      self:ListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListItemRenderer then
      self:ListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.partList, UIEventType_ClickItem, function(obj, context)
    if self.PartListClickItem then
      self:PartListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.partList, "GList.itemRenderer", function(comp, idx, obj)
    if self.PartListItemRenderer then
      self:PartListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.partHeadBtn, UIEventType_Click, function(obj, context)
    if self.PartHeadBtnClick then
      self:PartHeadBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sel_itemItemBtn, UIEventType_Click, function(obj, context)
    if self.Sel_itemItemBtnClick then
      self:Sel_itemItemBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.okBtn, UIEventType_Click, function(obj, context)
    if self.OkBtnClick then
      self:OkBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.history_list, UIEventType_ClickItem, function(obj, context)
    if self.History_listClickItem then
      self:History_listClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.history_list, "GList.itemRenderer", function(comp, idx, obj)
    if self.History_listItemRenderer then
      self:History_listItemRenderer(comp, idx, obj)
    end
  end)
end

function GameSprayPaintView:GetHandleNodes()
  self.widgets = {}
  self.widgets.titleBgBtn = self.root:getChildByPath("titleBg.btn")
  self.widgets.titleBgN16 = self.root:getChildByPath("titleBg.n16")
  self.widgets.list = self.root:getChild("list")
  self.widgets.partList = self.root:getChildByPath("part.list")
  self.widgets.partHeadBtn = self.root:getChildByPath("partHead.btn")
  self.widgets.sel_itemItemBtn = self.root:getChildByPath("sel_item.item.btn")
  self.widgets.okBtn = self.root:getChild("okBtn")
  self.widgets.history_list = self.root:getChild("history_list")
end
