local OnlineFriendAutoGen = Class("OnlineFriendAutoGen", ClassList.MiniUICommonNodeClass)
local OnlineFriendCtrl, OnlineFriendModel, OnlineFriendView = GetInst("MiniUIManager"):GetMVC("OnlineFriendAutoGen")

function OnlineFriendAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("OnlineFriendAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    if self.rootNode and param and tonumber(param.sortingOrder) then
      self.rootNode:setSortingOrder(tonumber(param.sortingOrder))
    end
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function OnlineFriendAutoGen:onShow()
  self.ctrl:Refresh()
end

function OnlineFriendAutoGen:onHide()
  self.ctrl:Reset()
end

function OnlineFriendAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function OnlineFriendCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_fold, UIEventType_ClickItem, function(obj, context)
    if self.List_foldClickItem then
      self:List_foldClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_fold, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_foldItemRenderer then
      self:List_foldItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_expand, UIEventType_ClickItem, function(obj, context)
    if self.List_expandClickItem then
      self:List_expandClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_expand, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_expandItemRenderer then
      self:List_expandItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.touchBack, UIEventType_Click, function(obj, context)
    if self.touchBackClick then
      self:touchBackClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_expand, UIEventType_Click, function(obj, context)
    if self.btn_expandClick then
      self:btn_expandClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.node_folded, UIEventType_Click, function(obj, context)
    if self.btn_expand2Click then
      self:btn_expand2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_hall, UIEventType_Click, function(obj, context)
    if self.btn_hallClick then
      self:btn_hallClick(obj, context)
    end
  end)
end

function OnlineFriendView:GetHandleNodes()
  self.widgets = {}
  self.widgets.list_fold = self.root:getChildByPath("node_fold.list_fold")
  self.widgets.list_fold:setVirtual()
  self.widgets.list_expand = self.root:getChildByPath("node_expand.list_expand")
  self.widgets.list_expand:setVirtual()
  self.widgets.touchBack = self.root:getChild("touchBack")
  self.widgets.btn_expand = self.root:getChildByPath("node_fold.btn_expand")
  self.widgets.btn_expand2 = self.root:getChild("btn_expand2")
  self.widgets.node_folded = self.root:getChildByPath("node_folded")
  self.widgets.btn_hall = self.root:getChildByPath("node_guide.btn_hall")
  self.widgets.node_bubble = self.root:getChildByPath("node_bubble")
  self.widgets.node_bubble:setVisible(false)
  self.widgets.lbl_bubble = self.root:getChildByPath("node_bubble.lbl_bubble")
  self.widgets.edgeObj = self.root:getChild("alig")
  self.widgets.headPool = GComponent:create()
  self.widgets.headPool:setName("__headPool")
  self.widgets.headPool:setVisible(false)
  self.root:addChild(self.widgets.headPool)
end
