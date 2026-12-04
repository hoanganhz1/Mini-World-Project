local CreateServer_PlayerSettingAutoGen = Class("CreateServer_PlayerSettingAutoGen", ClassList.MiniUICommonNodeClass)
local CreateServer_PlayerSettingCtrl, CreateServer_PlayerSettingModel, CreateServer_PlayerSettingView = GetInst("MiniUIManager"):GetMVC("CreateServer_PlayerSettingAutoGen")

function CreateServer_PlayerSettingAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateServer_PlayerSettingAutoGen", {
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

function CreateServer_PlayerSettingAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateServer_PlayerSettingAutoGen:onHide()
  self.ctrl:Reset()
end

function CreateServer_PlayerSettingAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateServer_PlayerSettingCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tab1, UIEventType_Click, function(obj, context)
    if self.Tab1Click then
      self:Tab1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tab2, UIEventType_Click, function(obj, context)
    if self.Tab2Click then
      self:Tab2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tab3, UIEventType_Click, function(obj, context)
    if self.Tab3Click then
      self:Tab3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tab4, UIEventType_Click, function(obj, context)
    if self.Tab4Click then
      self:Tab4Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_search, UIEventType_Click, function(obj, context)
    if self.Btn_searchClick then
      self:Btn_searchClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.playerlist, UIEventType_ClickItem, function(obj, context)
    if self.PlayerlistClickItem then
      self:PlayerlistClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.playerlist, "GList.itemRenderer", function(comp, idx, obj)
    if self.PlayerlistItemRenderer then
      self:PlayerlistItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.playergrouplistN86List, UIEventType_ClickItem, function(obj, context)
    if self.PlayergrouplistN86ListClickItem then
      self:PlayergrouplistN86ListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.playergrouplistN86List, "GList.itemRenderer", function(comp, idx, obj)
    if self.PlayergrouplistN86ListItemRenderer then
      self:PlayergrouplistN86ListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.playergrouplistN87List, UIEventType_ClickItem, function(obj, context)
    if self.PlayergrouplistN87ListClickItem then
      self:PlayergrouplistN87ListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.playergrouplistN87List, "GList.itemRenderer", function(comp, idx, obj)
    if self.PlayergrouplistN87ListItemRenderer then
      self:PlayergrouplistN87ListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_clearmanager, UIEventType_Click, function(obj, context)
    if self.Btn_clearmanagerClick then
      self:Btn_clearmanagerClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_clear_supermanager, UIEventType_Click, function(obj, context)
    if self.Btn_clear_supermanagerClick then
      self:Btn_clear_supermanagerClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_clearwhitelist, UIEventType_Click, function(obj, context)
    if self.Btn_clearwhitelistClick then
      self:Btn_clearwhitelistClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_clearblacklist, UIEventType_Click, function(obj, context)
    if self.Btn_clearblacklistClick then
      self:Btn_clearblacklistClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.operate_frame_leftBtn_tosupper, UIEventType_Click, function(obj, context)
    if self.Btn_tosupperClick then
      self:Btn_tosupperClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.operate_frame_leftBtn_revoke, UIEventType_Click, function(obj, context)
    if self.Btn_revokeClick then
      self:Btn_revokeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.operate_frame_leftBtn_rmwhite, UIEventType_Click, function(obj, context)
    if self.Btn_rmwhiteClick then
      self:Btn_rmwhiteClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.operate_frame_leftBtn_rmblack, UIEventType_Click, function(obj, context)
    if self.Btn_rmblackClick then
      self:Btn_rmblackClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.operate_frame_leftBtn_addwhite, UIEventType_Click, function(obj, context)
    if self.Btn_addwhiteClick then
      self:Btn_addwhiteClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.operate_frame_leftBtn_addblack, UIEventType_Click, function(obj, context)
    if self.Btn_addblackClick then
      self:Btn_addblackClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.operate_frame_leftBtn_toadmin, UIEventType_Click, function(obj, context)
    if self.Btn_toadminClick then
      self:Btn_toadminClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_mask, UIEventType_Click, function(obj, context)
    if self.Btn_maskClick then
      self:Btn_maskClick(obj, context)
    end
  end)
end

function CreateServer_PlayerSettingView:GetHandleNodes()
  self.widgets = {}
  self.widgets.tab1 = self.root:getChild("tab1")
  self.widgets.tab2 = self.root:getChild("tab2")
  self.widgets.tab3 = self.root:getChild("tab3")
  self.widgets.tab4 = self.root:getChild("tab4")
  self.widgets.btn_search = self.root:getChild("btn_search")
  self.widgets.playerlist = self.root:getChild("playerlist")
  self.widgets.playergrouplistN86List = self.root:getChildByPath("playergrouplist.n86.list")
  self.widgets.playergrouplistN87List = self.root:getChildByPath("playergrouplist.n87.list")
  self.widgets.btn_clearmanager = self.root:getChild("btn_clearmanager")
  self.widgets.btn_clear_supermanager = self.root:getChild("btn_clear_supermanager")
  self.widgets.btn_clearwhitelist = self.root:getChild("btn_clearwhitelist")
  self.widgets.btn_clearblacklist = self.root:getChild("btn_clearblacklist")
  self.widgets.operate_frame_leftBtn_tosupper = self.root:getChildByPath("operate_frame_left.btn_tosupper")
  self.widgets.operate_frame_leftBtn_revoke = self.root:getChildByPath("operate_frame_left.btn_revoke")
  self.widgets.operate_frame_leftBtn_rmwhite = self.root:getChildByPath("operate_frame_left.btn_rmwhite")
  self.widgets.operate_frame_leftBtn_rmblack = self.root:getChildByPath("operate_frame_left.btn_rmblack")
  self.widgets.operate_frame_leftBtn_addwhite = self.root:getChildByPath("operate_frame_left.btn_addwhite")
  self.widgets.operate_frame_leftBtn_addblack = self.root:getChildByPath("operate_frame_left.btn_addblack")
  self.widgets.operate_frame_leftBtn_toadmin = self.root:getChildByPath("operate_frame_left.btn_toadmin")
  self.widgets.input_uin = self.root:getChild("input_search")
  self.widgets.btn_mask = self.root:getChild("btn_mask")
end
