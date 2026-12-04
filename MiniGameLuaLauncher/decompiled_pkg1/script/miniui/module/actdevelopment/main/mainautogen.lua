local mainAutoGen = Class("mainAutoGen", ClassList.MiniUICommonNodeClass)
local mainCtrl, mainModel, mainView = GetInst("MiniUIManager"):GetMVC("mainAutoGen")

function mainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("mainAutoGen", {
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

function mainAutoGen:onShow()
  self.ctrl:Refresh()
end

function mainAutoGen:onHide()
  self.ctrl:Reset()
end

function mainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function mainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_banner, UIEventType_ClickItem, function(obj, context)
    if self.List_bannerClickItem then
      self:List_bannerClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_banner, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_bannerItemRenderer then
      self:List_bannerItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tread, UIEventType_Click, function(obj, context)
    if self.Btn_treadClick then
      self:Btn_treadClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_great, UIEventType_Click, function(obj, context)
    if self.Btn_greatClick then
      self:Btn_greatClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_giftbox, UIEventType_Click, function(obj, context)
    if self.Btn_giftboxClick then
      self:Btn_giftboxClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_luckybag, UIEventType_Click, function(obj, context)
    if self.Btn_luckybagClick then
      self:Btn_luckybagClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.icon_minibeansN13, UIEventType_Click, function(obj, context)
    if self.Icon_minibeansN13Click then
      self:Icon_minibeansN13Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.icon_minicoinN15, UIEventType_Click, function(obj, context)
    if self.Icon_minicoinN15Click then
      self:Icon_minicoinN15Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_home_startthegame, UIEventType_Click, function(obj, context)
    if self.Btn_home_startthegameClick then
      self:Btn_home_startthegameClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_home_gameslobby, UIEventType_Click, function(obj, context)
    if self.Btn_home_gameslobbyClick then
      self:Btn_home_gameslobbyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_home_creationcenter, UIEventType_Click, function(obj, context)
    if self.Btn_home_creationcenterClick then
      self:Btn_home_creationcenterClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_home_minimall, UIEventType_Click, function(obj, context)
    if self.Btn_home_minimall then
      self:Btn_home_minimall(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_head, UIEventType_Click, function(obj, context)
    if self.Btn_HeadClick then
      self:Btn_HeadClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_beans_add, UIEventType_Click, function(obj, context)
    if self.Btn_BeanAddClick then
      self:Btn_BeanAddClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_beans_add_empty, UIEventType_Click, function(obj, context)
    if self.Btn_BeanAddClick then
      self:Btn_BeanAddClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_coin_add, UIEventType_Click, function(obj, context)
    if self.Btn_CoinAddClick then
      self:Btn_CoinAddClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_coin_add_empty, UIEventType_Click, function(obj, context)
    if self.Btn_CoinAddClick then
      self:Btn_CoinAddClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_welfare, UIEventType_Click, function(obj, context)
    if self.Btn_WelfareClick then
      self:Btn_WelfareClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_skip, UIEventType_Click, function(obj, context)
    if self.Btn_SkipClick then
      self:Btn_SkipClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.img_mask, UIEventType_Click, function(obj, context)
    if self.Img_maskClick then
      self:Img_maskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_vip, UIEventType_Click, function(obj, context)
    if self.Btn_vipClick then
      self:Btn_vipClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_battlepass, UIEventType_Click, function(obj, context)
    if self.Btn_BattlepassClick then
      self:Btn_BattlepassClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_friend, UIEventType_Click, function(obj, context)
    if self.Btn_FriendClick then
      self:Btn_FriendClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_fruit, UIEventType_Click, function(obj, context)
    if self.Btn_fruitClick then
      self:Btn_fruitClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_community, UIEventType_Click, function(obj, context)
    if self.Btn_communityClick then
      self:Btn_communityClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_mail, UIEventType_Click, function(obj, context)
    if self.Btn_mailClick then
      self:Btn_mailClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_setup, UIEventType_Click, function(obj, context)
    if self.Btn_setupClick then
      self:Btn_setupClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_home, UIEventType_Click, function(obj, context)
    if self.Btn_homeClick then
      self:Btn_homeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_task, UIEventType_Click, function(obj, context)
    if self.Btn_taskClick then
      self:Btn_taskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_comeback, UIEventType_Click, function(obj, context)
    if self.Btn_comebackClick then
      self:Btn_comebackClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_downloading, UIEventType_Click, function(obj, context)
    if self.Btn_downloadingClick then
      self:Btn_downloadingClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_searchd, UIEventType_Click, function(obj, context)
    if self.Btn_searchdClick then
      self:Btn_searchdClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_resource_shop, UIEventType_Click, function(obj, context)
    if self.Btn_resource_shopClick then
      self:Btn_resource_shopClick(obj, context)
    end
  end)
end

function mainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.list_banner = self.root:getChild("list_banner")
  self.widgets.btn_tread = self.root:getChild("btn_tread")
  self.widgets.btn_great = self.root:getChild("btn_great")
  self.widgets.btn_giftbox = self.root:getChild("btn_giftbox")
  self.widgets.btn_luckybag = self.root:getChild("btn_luckybag")
  self.widgets.icon_minibeansN13 = self.root:getChildByPath("icon_minibeans.n13")
  self.widgets.icon_minicoinN15 = self.root:getChildByPath("icon_minicoin.n15")
  self.widgets.btn_home_startthegame = self.root:getChild("btn_home_startthegame")
  self.widgets.btn_home_gameslobby = self.root:getChild("btn_home_gameslobby")
  self.widgets.btn_home_creationcenter = self.root:getChild("btn_home_creationcenter")
  self.widgets.btn_home_minimall = self.root:getChild("icon_home_minimall")
  self.widgets.FeedParent = self.root:getChild("FeedParent")
  self.widgets.btn_head = self.root:getChildByPath("personal_avatar_name_id.btn_head")
  self.widgets.btn_beans_add = self.root:getChildByPath("icon_minibeans.btn_add")
  self.widgets.btn_beans_add_empty = self.root:getChildByPath("icon_minibeans.btn_empty")
  self.widgets.btn_coin_add = self.root:getChildByPath("icon_minicoin.btn_add")
  self.widgets.btn_coin_add_empty = self.root:getChildByPath("icon_minicoin.btn_empty")
  self.widgets.btn_vip = self.root:getChild("btn_vip")
  self.widgets.btn_battlepass = self.root:getChild("btn_battlepass")
  self.widgets.btn_fruit = self.root:getChild("btn_fruit")
  self.widgets.btn_community = self.root:getChild("btn_community")
  self.widgets.btn_mail = self.root:getChild("btn_mail")
  self.widgets.btn_setup = self.root:getChild("btn_setup")
  self.widgets.btn_home = self.root:getChild("btn_home")
  self.widgets.btn_task = self.root:getChild("btn_task")
  self.widgets.btn_comeback = self.root:getChild("btn_comeback")
  self.widgets.btn_welfare = self.root:getChild("btn_welfare")
  self.widgets.btn_welfare_icon = self.root:getChildByPath("btn_welfare.icon")
  self.widgets.btn_welfare_specialicon = self.root:getChildByPath("btn_welfare.specialIcon")
  self.widgets.btn_welfare_tips_reddot = self.root:getChildByPath("btn_welfare.tips_reddot")
  self.widgets.btn_welfare_reddot_icon = self.root:getChildByPath("btn_welfare.tips_reddot.icon_tips")
  self.widgets.btn_welfare_reddot_text = self.root:getChildByPath("btn_welfare.tips_reddot.text")
  self.widgets.btn_welfare_notice = self.root:getChildByPath("frame_notice2")
  self.widgets.btn_welfare_notice_text = self.root:getChildByPath("frame_notice2.text")
  self.widgets.btn_welfare_notice_bg = self.root:getChildByPath("frame_notice2.bg")
  self.widgets.btn_skip = self.root:getChild("btn_skip")
  self.widgets.img_mask = self.root:getChild("img_mask")
  self.widgets.btn_friend = self.root:getChild("btn_friend")
  self.widgets.frame_bubble = self.root:getChild("frame_notice")
  self.widgets.frame_bubble_bg = self.root:getChildByPath("frame_notice.n41")
  self.widgets.frame_bubble_text = self.root:getChildByPath("frame_notice.n56")
  self.widgets.frame_bubble_arrow = self.root:getChildByPath("frame_notice.n57")
  self.widgets.btn_downloading = self.root:getChild("btn_downloading")
  self.widgets.btn_searchd = self.root:getChild("btn_searchd")
  self.widgets.btn_resource_shop = self.root:getChild("btn_resource_shop")
end

return mainAutoGen
