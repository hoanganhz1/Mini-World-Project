local MailDetailAutoGen = Class("MailDetailAutoGen", ClassList.MiniUICommonNodeClass)
local MailDetailCtrl, MailDetailModel, MailDetailView = GetInst("MiniUIManager"):GetMVC("MailDetailAutoGen")

function MailDetailAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MailDetailAutoGen", {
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

function MailDetailAutoGen:onShow()
  self.ctrl:Refresh()
end

function MailDetailAutoGen:onHide()
  self.ctrl:Reset()
end

function MailDetailAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MailDetailCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listview_thumbnail, UIEventType_ClickItem, function(obj, context)
    if self.Listview_thumbnailClickItem then
      self:Listview_thumbnailClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listview_thumbnail, "GList.itemRenderer", function(comp, idx, obj)
    if self.Listview_thumbnailItemRenderer then
      self:Listview_thumbnailItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.img_bigPic, UIEventType_Click, function(obj, context)
    if self.Btn_bigPicClick then
      self:Btn_bigPicClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listview_reward, UIEventType_ClickItem, function(obj, context)
    if self.Listview_rewardClickItem then
      self:Listview_rewardClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listview_reward, "GList.itemRenderer", function(comp, idx, obj)
    if self.Listview_rewardItemRenderer then
      self:Listview_rewardItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_vftCode, UIEventType_Click, function(obj, context)
    if self.Btn_vftCodeClick then
      self:Btn_vftCodeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_take, UIEventType_Click, function(obj, context)
    if self.Btn_takeClick then
      self:Btn_takeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_goto, UIEventType_Click, function(obj, context)
    if self.Btn_gotoClick then
      self:Btn_gotoClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_goto2, UIEventType_Click, function(obj, context)
    if self.Btn_goto2Click then
      self:Btn_goto2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.lbl_text, UIEventType_Click, function(obj, context)
    if self.MailContentClick then
      self:MailContentClick(obj, context)
    end
  end)
end

function MailDetailView:GetHandleNodes()
  self.widgets = {}
  self.widgets.listview_thumbnail = self.root:getChild("listview_thumbnail")
  self.widgets.listview_reward = self.root:getChildByPath("comp_text.listview_reward")
  self.widgets.btn_switch = self.root:getChild("btn_switch")
  self.widgets.comp_menu = self.root:getChild("comp_menu")
  self.widgets.btn_vftCode = self.root:getChildByPath("comp_menu.btn_vftCode")
  self.widgets.btn_take = self.root:getChildByPath("comp_menu.btn_take")
  self.widgets.btn_goto = self.root:getChildByPath("comp_menu.btn_goto")
  self.widgets.btn_goto2 = self.root:getChildByPath("comp_menu.btn_goto2")
  self.widgets.btn_bigThumbnail = self.root:getChild("img_mapBtn")
  self.widgets.lbl_picTitle = self.root:getChildByPath("lbl_picTitle")
  self.widgets.lbl_text = self.root:getChildByPath("comp_text.lbl_text")
  self.widgets.lbl_limit = self.root:getChild("lbl_limit")
  self.widgets.img_bigPic = self.root:getChildByPath("comp_text.img_bigPic")
end
