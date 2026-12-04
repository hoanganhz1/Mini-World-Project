local BattleEndFriendListAutoGen = Class("BattleEndFriendListAutoGen", ClassList.MiniUICommonNodeClass)
local BattleEndFriendListCtrl, BattleEndFriendListModel, BattleEndFriendListView = GetInst("MiniUIManager"):GetMVC("BattleEndFriendListAutoGen")

function BattleEndFriendListAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("BattleEndFriendListAutoGen", {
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
  self.ctrl.eventInfos = {}
  self.ctrl.callbacks = {}
end

function BattleEndFriendListAutoGen:onShow()
  self.ctrl:Refresh()
end

function BattleEndFriendListAutoGen:onHide()
  self.ctrl:Reset()
end

function BattleEndFriendListAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function BattleEndFriendListCtrl:RegisterLocalUIEvents(obj, eventType, callfunc)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(obj, eventType, callfunc)
  table.insert(self.eventInfos, {obj = obj, key = key})
end

function BattleEndFriendListCtrl:RegisterUIEvents()
  self.eventInfos = {}
  self:RegisterLocalUIEvents(self.view.widgets.btn_Mask, UIEventType_Click, function(obj, context)
    if self.Btn_MaskClick then
      self:Btn_MaskClick(obj, context)
    end
  end)
  self:RegisterLocalUIEvents(self.view.widgets.listview, UIEventType_ClickItem, function(obj, context)
    if self.ListviewClickItem then
      self:ListviewClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listview, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListviewItemRenderer then
      self:ListviewItemRenderer(comp, idx, obj)
    end
  end)
  self:RegisterLocalUIEvents(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function BattleEndFriendListView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_Mask = self.root:getChild("Btn_Mask")
  self.widgets.listview = self.root:getChild("listview")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.group_playmates = self.root:getChild("group_playmates")
  self.widgets.lbl_title = self.root:getChild("title")
end
