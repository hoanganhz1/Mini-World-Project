local FriendSearchNewAutoGen = Class("FriendSearchNewAutoGen", ClassList.MiniUICommonNodeClass)
local FriendSearchNewCtrl, FriendSearchNewModel, FriendSearchNewView = GetInst("MiniUIManager"):GetMVC("FriendSearchNewAutoGen")

function FriendSearchNewAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("FriendSearchNewAutoGen", {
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

function FriendSearchNewAutoGen:onShow()
  self.ctrl:Refresh()
end

function FriendSearchNewAutoGen:onHide()
  self.ctrl:Reset()
end

function FriendSearchNewAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function FriendSearchNewCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.returnBtn, UIEventType_Click, function(obj, context)
    if self.ReturnBtnClick then
      self:ReturnBtnClick(obj, context)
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
end

function FriendSearchNewView:GetHandleNodes()
  self.widgets = {}
  self.widgets.returnBtn = self.root:getChildByPath("frame.m2_returnBtn")
  self.widgets.searchInput = self.root:getChild("m2_searchInput")
  self.widgets.list = self.root:getChild("m2_list")
  self.widgets.nort = self.root:getChild("m2_nort")
end
