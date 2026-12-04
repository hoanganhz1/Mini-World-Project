local gashaponCheapAutoGen = Class("gashaponCheapAutoGen", ClassList.MiniUICommonNodeClass)
local gashaponCheapCtrl, gashaponCheapModel, gashaponCheapView = GetInst("MiniUIManager"):GetMVC("gashaponCheapAutoGen")

function gashaponCheapAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("gashaponCheapAutoGen", {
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

function gashaponCheapAutoGen:onShow()
  self.ctrl:Refresh()
end

function gashaponCheapAutoGen:onHide()
  self.ctrl:Reset()
end

function gashaponCheapAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function gashaponCheapCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_Checkbox, UIEventType_Click, function(obj, context)
    if self.Btn_CheckboxClick then
      self:Btn_CheckboxClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_exchange, UIEventType_Click, function(obj, context)
    if self.Btn_exchangeClick then
      self:Btn_exchangeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_preview, UIEventType_Click, function(obj, context)
    if self.Btn_previewClick then
      self:Btn_previewClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_rule, UIEventType_Click, function(obj, context)
    if self.Btn_ruleClick then
      self:Btn_ruleClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_lottery1, UIEventType_Click, function(obj, context)
    if self.Btn_lottery1Click then
      self:Btn_lottery1Click()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_lottery5, UIEventType_Click, function(obj, context)
    if self.Btn_lottery5Click then
      self:Btn_lottery5Click()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.avatarLoader, UIEventType_TouchBegin, function(obj, context)
    self:avatarLoaderTouchBegin(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.avatarLoader, UIEventType_TouchMove, function(obj, context)
    self:avatarLoaderTouchMove(obj, context)
  end)
  for i = 1, 3 do
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reward_time_list[i], UIEventType_TouchBegin, function(obj, context)
      self:OnItemDescShow(obj, context, i)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reward_time_list[i], UIEventType_TouchEnd, function(obj, context)
      self:OnItemDescHide(obj, context, i)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reward_time_list[i], UIEventType_RollOver, function(obj, context)
      self:OnItemDescShow(obj, context, i, true)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reward_time_list[i], UIEventType_RollOut, function(obj, context)
      self:OnItemDescHide(obj, context, i)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_light[i], UIEventType_Click, function(obj, context)
      self:BtnRewards(obj, context, i)
    end)
  end
  for i = 1, 12 do
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reward_icon_list[i], UIEventType_TouchBegin, function(obj, context)
      self:OnRewardItemDescShow(obj, context, i)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reward_icon_list[i], UIEventType_RollOver, function(obj, context)
      self:OnRewardItemDescShow(obj, context, i)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reward_icon_list[i], UIEventType_RollOut, function(obj, context)
      self:OnItemDescHide(obj, context, i)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reward_icon_list[i], UIEventType_TouchEnd, function(obj, context)
      self:OnItemDescHide(obj, context, i)
    end)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_itemshop, UIEventType_Click, function(obj, context)
    if self.Btn_itemshopClick then
      self:Btn_itemshopClick(obj, context)
    end
  end)
end

function gashaponCheapView:GetHandleNodes()
  self.root:SetFrameLevel(1011)
  self.widgets = {}
  self.widgets.btn_Checkbox = self.root:getChild("btn_Checkbox")
  self.widgets.btn_exchange = self.root:getChild("btn_exchange")
  self.widgets.btn_preview = self.root:getChild("btn_preview")
  self.widgets.btn_rule = self.root:getChild("Btn_rule")
  self.widgets.btn_lottery1 = self.root:getChild("btn_lottery1")
  self.widgets.btn_lottery5 = self.root:getChild("btn_lottery5")
  self.widgets.btn_itemshop = self.root:getChild("btn_itemshop")
  self.widgets.view_controller = self.root:getController("c1")
  self.widgets.title_loader = self.root:getChild("title_loader")
  self.widgets.loader_cheap_bg = self.root:getChild("loader_cheap_bg")
  self.widgets.loader_cheap_bg02 = self.root:getChild("loader_cheap_bg02")
  self.widgets.loader_img_ShopGashaponbg_zmlh02 = self.root:getChild("loader_img_ShopGashaponbg_zmlh02")
  self.widgets.loader_ShopGashaponbg_zmlh02 = self.root:getChild("loader_ShopGashaponbg_zmlh02")
  self.widgets.loader_img_ShopGashaponbg_xhzmbg = self.root:getChild("loader_img_ShopGashaponbg_xhzmbg")
  self.widgets.title_desc = self.root:getChild("title_desc")
  self.widgets.item_desc = self.root:getChild("item_desc")
  self.widgets.lottery_times = self.root:getChild("title_info08")
  self.widgets.reward_time_list = {}
  self.widgets.reward_controller = {}
  self.widgets.lottery_times_text = {}
  self.widgets.lottery_times_icon = {}
  self.widgets.lottery_times_num = {}
  self.widgets.btn_light = {}
  for i = 1, 3 do
    self.widgets.reward_time_list[i] = self.root:getChild("reward_time" .. i)
    self.widgets.reward_controller[i] = self.widgets.reward_time_list[i]:getController("c1")
    self.widgets.lottery_times_text[i] = self.widgets.reward_time_list[i]:getChild("title_time")
    self.widgets.lottery_times_icon[i] = self.widgets.reward_time_list[i]:getChild("loader_down_icon01")
    self.widgets.lottery_times_num[i] = self.widgets.reward_time_list[i]:getChild("title_num")
    self.widgets.btn_light[i] = self.widgets.reward_time_list[i]:getChild("btn_light")
  end
  self.widgets.reward_icon_list = {}
  self.widgets.reward_icon_list[1] = self.root:getChild("loder_icon01")
  self.widgets.reward_icon_list[2] = self.root:getChild("loder_icon02")
  self.widgets.reward_icon_list[3] = self.root:getChild("loder_icon03")
  self.widgets.reward_icon_list[4] = self.root:getChild("loder_icon04")
  self.widgets.reward_icon_list[5] = self.root:getChild("loder_icon05")
  self.widgets.reward_icon_list[6] = self.root:getChild("loder_icon06")
  self.widgets.reward_icon_list[7] = self.root:getChild("loder_icon11")
  self.widgets.reward_icon_list[8] = self.root:getChild("loder_icon12")
  self.widgets.reward_icon_list[9] = self.root:getChild("loder_icon13")
  self.widgets.reward_icon_list[10] = self.root:getChild("loder_icon14")
  self.widgets.reward_icon_list[11] = self.root:getChild("loder_icon15")
  self.widgets.reward_icon_list[12] = self.root:getChild("loder_icon16")
  self.widgets.reward_text_list = {}
  self.widgets.reward_text_list[1] = self.root:getChild("title_iconinfo01")
  self.widgets.reward_text_list[2] = self.root:getChild("title_iconinfo02")
  self.widgets.reward_text_list[3] = self.root:getChild("title_iconinfo03")
  self.widgets.reward_text_list[4] = self.root:getChild("title_iconinfo04")
  self.widgets.reward_text_list[5] = self.root:getChild("title_iconinfo05")
  self.widgets.reward_text_list[6] = self.root:getChild("title_iconinfo06")
  self.widgets.reward_text_list[7] = self.root:getChild("title_iconinfo11")
  self.widgets.reward_text_list[8] = self.root:getChild("title_iconinfo12")
  self.widgets.reward_text_list[9] = self.root:getChild("title_iconinfo13")
  self.widgets.reward_text_list[10] = self.root:getChild("title_iconinfo14")
  self.widgets.reward_text_list[11] = self.root:getChild("title_iconinfo15")
  self.widgets.reward_text_list[12] = self.root:getChild("title_iconinfo16")
  self.widgets.avatarLoader = self.root:getChild("loader_3D")
  self.widgets.Progress_lucky = self.root:getChild("Progress_lucky")
  self.widgets.price_icon = self.root:getChild("loader_money")
  self.widgets.price_icon_five = self.root:getChild("loader_money05")
  self.widgets.price_num = self.root:getChild("title_info04")
  self.widgets.price_num_five = self.root:getChild("title_info06")
  self.widgets.price_discount = self.root:getChild("title_info05")
  self.widgets.price_discount_five = self.root:getChild("title_info07")
  self.widgets.price_line = self.root:getChild("line1")
  self.widgets.price_line_five = self.root:getChild("line2")
  self.widgets.ani_exchange_1 = self.root:getChild("n100")
  self.widgets.ani_exchange_2 = self.root:getChild("n102")
  self.widgets.ani_exchange_btn = self.root:getChild("n101")
end
