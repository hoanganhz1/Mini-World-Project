local main_magicPopupAutoGen = Class("main_magicPopupAutoGen", ClassList.MiniUICommonNodeClass)
local main_magicPopupCtrl, main_magicPopupModel, main_magicPopupView = GetInst("MiniUIManager"):GetMVC("main_magicPopupAutoGen")

function main_magicPopupAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_magicPopupAutoGen", {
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

function main_magicPopupAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_magicPopupAutoGen:onHide()
  self.ctrl:Reset()
end

function main_magicPopupAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_magicPopupCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close_star, UIEventType_Click, function(obj, context)
    if self.Btn_close_starClick then
      self:Btn_close_starClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_buy, UIEventType_Click, function(obj, context)
    if self.Btn_buyClick then
      self:Btn_buyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_add, UIEventType_Click, function(obj, context)
    if self.Btn_addClick then
      self:Btn_addClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_reduce, UIEventType_Click, function(obj, context)
    if self.Btn_reduceClick then
      self:Btn_reduceClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_minimumblue, UIEventType_Click, function(obj, context)
    if self.Btn_minimumblueClick then
      self:Btn_minimumblueClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_buy_lottery, UIEventType_Click, function(obj, context)
    if self.Btn_buy_lotteryClick then
      self:Btn_buy_lotteryClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_add_lottery, UIEventType_Click, function(obj, context)
    if self.Btn_add_lotteryClick then
      self:Btn_add_lotteryClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_reduce_lottery, UIEventType_Click, function(obj, context)
    if self.Btn_reduce_lotteryClick then
      self:Btn_reduce_lotteryClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_minimumblue_lottery, UIEventType_Click, function(obj, context)
    if self.Btn_minimumblue_lotteryClick then
      self:Btn_minimumblue_lotteryClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_blue, UIEventType_Click, function(obj, context)
    if self.Btn_close_starClick then
      self:Btn_close_starClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_yellow, UIEventType_Click, function(obj, context)
    if self.Btn_yellowClick then
      self:Btn_yellowClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_blue_ptdz, UIEventType_Click, function(obj, context)
    if self.Btn_blue_ptdzClick then
      self:Btn_blue_ptdzClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_xjdz, UIEventType_Click, function(obj, context)
    if self.Btn_xjdzClick then
      self:Btn_xjdzClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_blue_lqjl, UIEventType_Click, function(obj, context)
    if self.Btn_blue_lqjlClick then
      self:Btn_blue_lqjlClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_blue_lq, UIEventType_Click, function(obj, context)
    if self.Btn_blue_lqClick then
      self:Btn_blue_lqClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_yellow_jxdz, UIEventType_Click, function(obj, context)
    if self.Btn_close_starClick then
      self:Btn_close_starClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_next, UIEventType_Click, function(obj, context)
    if self.Btn_nextClick then
      self:Btn_nextClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_last, UIEventType_Click, function(obj, context)
    if self.Btn_lastClick then
      self:Btn_lastClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cancel, UIEventType_Click, function(obj, context)
    if self.Btn_close_starClick then
      self:Btn_close_starClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_recharge, UIEventType_Click, function(obj, context)
    if self.Btn_rechargeClick then
      self:Btn_rechargeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reward_list, UIEventType_ClickItem, function(obj, context)
    if self.List_propsClickItem then
      self:List_propsClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.reward_list, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_propsItemRenderer then
      self:List_propsItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tips_list, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_tipsItemRenderer then
      self:List_tipsItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.title_count, UIEventType_LostFocus, function(obj, context)
    if self.change_buyNum then
      self:change_buyNum(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.title_count_lottery, UIEventType_LostFocus, function(obj, context)
    if self.change_lottery_buyNum then
      self:change_lottery_buyNum(obj, context)
    end
  end)
end

function main_magicPopupView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close_star = self.root:getChild("btn_close_star")
  self.widgets.btn_buy_lottery = self.root:getChild("btn_buy_lottery")
  self.widgets.btn_add_lottery = self.root:getChild("btn_add_lottery")
  self.widgets.btn_reduce_lottery = self.root:getChild("btn_reduce_lottery")
  self.widgets.btn_minimumblue_lottery = self.root:getChild("btn_minimumblue_lottery")
  self.widgets.btn_buy = self.root:getChild("btn_buy")
  self.widgets.btn_add = self.root:getChild("btn_add")
  self.widgets.btn_reduce = self.root:getChild("btn_reduce")
  self.widgets.btn_minimumblue = self.root:getChild("btn_minimumblue")
  self.widgets.btn_blue = self.root:getChild("btn_blue")
  self.widgets.btn_yellow = self.root:getChild("btn_yellow")
  self.widgets.btn_blue_ptdz = self.root:getChild("btn_blue_ptdz")
  self.widgets.btn_xjdz = self.root:getChild("btn_xjdz")
  self.widgets.btn_blue_lqjl = self.root:getChild("btn_blue_lqjl")
  self.widgets.btn_blue_lq = self.root:getChild("btn_blue_lq")
  self.widgets.btn_yellow_jxdz = self.root:getChild("btn_yellow_jxdz")
  self.widgets.btn_next = self.root:getChild("btn_next")
  self.widgets.btn_last = self.root:getChild("btn_last")
  self.widgets.btn_cancel = self.root:getChild("btn_cancel")
  self.widgets.btn_recharge = self.root:getChild("btn_recharge")
  self.widgets.loader_props = self.root:getChild("loader_props")
  self.widgets.title_dhsx = self.root:getChild("title_dhsx")
  self.widgets.title_count = self.root:getChild("title_count")
  self.widgets.title_count_lottery = self.root:getChild("title_count_lottery")
  self.widgets.title_num = self.root:getChild("title_num")
  self.widgets.loader_props1 = self.root:getChild("loader_props1")
  self.widgets.loader_props2 = self.root:getChild("loader_props2")
  self.widgets.loader_stars1 = self.root:getChild("loader_stars1")
  self.widgets.loader_stars2 = self.root:getChild("loader_stars2")
  self.widgets.title_charge = self.root:getChild("title_charge")
  self.widgets.reward_list = self.root:getChild("reward_list")
  self.widgets.title_tips = self.root:getChild("title_tips")
end
