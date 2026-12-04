local activity_douluo_rankingAutoGen = Class("activity_douluo_rankingAutoGen", ClassList.MiniUICommonNodeClass)
local activity_douluo_rankingCtrl, activity_douluo_rankingModel, activity_douluo_rankingView = GetInst("MiniUIManager"):GetMVC("activity_douluo_rankingAutoGen")

function activity_douluo_rankingAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_douluo_rankingAutoGen", {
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

function activity_douluo_rankingAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_douluo_rankingAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_douluo_rankingAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_douluo_rankingCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_shop, UIEventType_Click, function(obj, context)
    if self.Btn_shopClick then
      self:Btn_shopClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tab01, UIEventType_Click, function(obj, context)
    if self.Btn_tab01Click then
      self:Btn_tab01Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tab02, UIEventType_Click, function(obj, context)
    if self.Btn_tab02Click then
      self:Btn_tab02Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_player, UIEventType_ClickItem, function(obj, context)
    if self.List_playerClickItem then
      self:List_playerClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_player, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_playerItemRenderer then
      self:List_playerItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.comp_meBtn_addfriends, UIEventType_Click, function(obj, context)
    if self.Comp_meBtn_addfriendsClick then
      self:Comp_meBtn_addfriendsClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_go, UIEventType_Click, function(obj, context)
    if self.Btn_goClick then
      self:Btn_goClick(obj, context)
    end
  end)
end

function activity_douluo_rankingView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_shop = self.root:getChild("btn_shop")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.coin = self.root:getChild("m1_coin")
  self.widgets.btn_tab01 = self.root:getChild("btn_tab01")
  self.widgets.btn_tab02 = self.root:getChild("btn_tab02")
  self.widgets.list_player = self.root:getChild("list_player")
  self.widgets.comp_meBtn_addfriends = self.root:getChildByPath("comp_me.btn_addfriends")
  self.widgets.btn_go = self.root:getChild("btn_go")
  self.widgets.lable_money = self.root:getChild("m1_coin")
  self.widgets.lable_limitDay = self.root:getChild("title_info01")
  self.widgets.title_info04 = self.root:getChild("title_info04")
  self.widgets.lable_name = self.root:getChild("title_info05")
  self.widgets.lable_winDesc = self.root:getChild("title_info07")
  self.widgets.lable_failDesc = self.root:getChild("title_info08")
  self.widgets.lable_score = self.root:getChild("title_info09")
  self.widgets.self_item = self.root:getChild("comp_me")
  self.widgets.img_level = self.root:getChild("img_level")
  self.widgets.nextRefreshTips = self.root:getChild("next_refreshtime")
  self.widgets.image_title = self.root:getChild("image_title")
end
