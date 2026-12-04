local Member_groupAutoGen = Class("Member_groupAutoGen", ClassList.MiniUICommonNodeClass)
local Member_groupCtrl, Member_groupModel, Member_groupView = GetInst("MiniUIManager"):GetMVC("Member_groupAutoGen")

function Member_groupAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Member_groupAutoGen", {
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

function Member_groupAutoGen:onShow()
  self.ctrl:Refresh()
end

function Member_groupAutoGen:onHide()
  self.ctrl:Reset()
end

function Member_groupAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Member_groupCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_GOVIP01, UIEventType_Click, function(obj, context)
    if self.Btn_GOVIPClick then
      self:Btn_GOVIPClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_GOVIP02, UIEventType_Click, function(obj, context)
    if self.Btn_GOVIPClick then
      self:Btn_GOVIPClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_GOVIP03, UIEventType_Click, function(obj, context)
    if self.Btn_GOVIPClick then
      self:Btn_GOVIPClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_GOVIP04, UIEventType_Click, function(obj, context)
    if self.Btn_GOVIP_04Click then
      self:Btn_GOVIP_04Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close01, UIEventType_Click, function(obj, context)
    if self.Btn_close01Click then
      self:Btn_close01Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_by, UIEventType_Click, function(obj, context)
    if self.Btn_MainAddFriend_Next_Click then
      self:Btn_MainAddFriend_Next_Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cancel01, UIEventType_Click, function(obj, context)
    if self.Btn_ResetMainAddFriendItem_Click then
      self:Btn_ResetMainAddFriendItem_Click(1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cancel02, UIEventType_Click, function(obj, context)
    if self.Btn_ResetMainAddFriendItem_Click then
      self:Btn_ResetMainAddFriendItem_Click(2)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cancel03, UIEventType_Click, function(obj, context)
    if self.Btn_ResetMainAddFriendItem_Click then
      self:Btn_ResetMainAddFriendItem_Click(3)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cancel04, UIEventType_Click, function(obj, context)
    if self.Btn_ResetMainAddFriendItem_Click then
      self:Btn_ResetMainAddFriendItem_Click(4)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cancel05, UIEventType_Click, function(obj, context)
    if self.Btn_ResetMainAddFriendItem_Click then
      self:Btn_ResetMainAddFriendItem_Click(5)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_sy01, UIEventType_Click, function(obj, context)
    if self.Btn_GOVIP_Confirm_Click then
      self:Btn_GOVIP_Confirm_Click(1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_sy02, UIEventType_Click, function(obj, context)
    if self.Btn_GOVIP_Confirm_Click then
      self:Btn_GOVIP_Confirm_Click(2)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_sy03, UIEventType_Click, function(obj, context)
    if self.Btn_GOVIP_Confirm_Click then
      self:Btn_GOVIP_Confirm_Click(3)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_sy04, UIEventType_Click, function(obj, context)
    if self.Btn_GOVIP_Confirm_Click then
      self:Btn_GOVIP_Confirm_Click(4)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_sy05, UIEventType_Click, function(obj, context)
    if self.Btn_GOVIP_Confirm_Click then
      self:Btn_GOVIP_Confirm_Click(5)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_invide, UIEventType_Click, function(obj, context)
    if self.Btn_MainAddFriend_Sel_Click then
      self:Btn_MainAddFriend_Sel_Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_by02, UIEventType_Click, function(obj, context)
    if self.Btn_close01Click then
      self:Btn_close01Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_bb, UIEventType_Click, function(obj, context)
    if self.Btn_MainAddFriendConfirmBuyClick then
      self:Btn_MainAddFriendConfirmBuyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_by_ok, UIEventType_Click, function(obj, context)
    if self.Btn_MainAddFriendConfirmClick then
      self:Btn_MainAddFriendConfirmClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_invide03, UIEventType_Click, function(obj, context)
    if self.Btn_MainAddFriend_Sel_Click then
      self:Btn_MainAddFriend_Sel_Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_sb03, UIEventType_Click, function(obj, context)
    if self.Btn_sb03Click then
      self:Btn_sb03Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bth_by03, UIEventType_Click, function(obj, context)
    if self.Btn_MainSelfOpenBuyClick then
      self:Btn_MainSelfOpenBuyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_friends, UIEventType_ClickItem, function(obj, context)
    if self.List_friendsClickItem then
      self:List_friendsClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_friends, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_friendsItemRenderer then
      self:List_friendsItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_by04, UIEventType_Click, function(obj, context)
    if self.Btn_close01Click then
      self:Btn_close01Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close02, UIEventType_Click, function(obj, context)
    if self.Btn_close01Click then
      self:Btn_close01Click(obj, context)
    end
  end)
end

function Member_groupView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_GOVIP01 = self.root:getChild("btn_GOVIP01")
  self.widgets.btn_GOVIP02 = self.root:getChild("btn_GOVIP02")
  self.widgets.btn_GOVIP03 = self.root:getChild("btn_GOVIP03")
  self.widgets.btn_GOVIP04 = self.root:getChild("btn_GOVIP04")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_close01 = self.root:getChild("btn_close01")
  self.widgets.btn_by = self.root:getChild("btn_by")
  self.widgets.btn_cancel01 = self.root:getChild("btn_cancel01")
  self.widgets.btn_cancel02 = self.root:getChild("btn_cancel02")
  self.widgets.btn_cancel03 = self.root:getChild("btn_cancel03")
  self.widgets.btn_cancel04 = self.root:getChild("btn_cancel04")
  self.widgets.btn_cancel05 = self.root:getChild("btn_cancel05")
  self.widgets.btn_sy01 = self.root:getChild("btn_sy01")
  self.widgets.btn_sy02 = self.root:getChild("btn_sy02")
  self.widgets.btn_sy03 = self.root:getChild("btn_sy03")
  self.widgets.btn_sy04 = self.root:getChild("btn_sy04")
  self.widgets.btn_sy05 = self.root:getChild("btn_sy05")
  self.widgets.btn_invide = self.root:getChild("btn_invide")
  self.widgets.btn_by02 = self.root:getChild("btn_by02")
  self.widgets.btn_bb = self.root:getChild("btn_bb")
  self.widgets.btn_by_ok = self.root:getChild("btn_by_ok")
  self.widgets.btn_invide03 = self.root:getChild("btn_invide03")
  self.widgets.btn_sb03 = self.root:getChild("btn_sb03")
  self.widgets.bth_by03 = self.root:getChild("bth_by03")
  self.widgets.list_friends = self.root:getChild("list_friends")
  self.widgets.btn_by05 = self.root:getChild("btn_by05")
  self.widgets.btn_by04 = self.root:getChild("btn_by04")
  self.widgets.btn_close02 = self.root:getChild("btn_close02")
end

return Member_groupAutoGen
