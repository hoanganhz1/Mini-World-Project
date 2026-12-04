local Comp_rewardsView = Class("Comp_rewardsView", ClassList.UIBaseView)

function Comp_rewardsView:Create(param)
  return ClassList.Comp_rewardsView.new(param)
end

function Comp_rewardsView:Init(param)
  self.super:Init(param)
end

function Comp_rewardsView:InitView()
  self.widgets.loader_rewardsbg:setURL("ui/mobile/texture0/bigtex/img_ShopGashaponbg_gxhd.png")
  local mgr = GetInst("GashponManger")
  mgr:setLanguageTexture(self.widgets.title_loader, "img_ShopGashap_get_title.png")
  for i = 1, 5 do
    self.widgets.comp_rewards[i]:setVisible(false)
  end
end

function Comp_rewardsView:ShowAni(view_type)
  if not self.widgets.rewards_ani then
    if view_type == self.define.Lottery.dreamLottery then
      self.widgets.rewards_ani = UIPackage:createObject("ShopGashapon", "Comp_OpenGift_cheap")
      self.root:addChild(self.widgets.rewards_ani)
      self.widgets.load_ani_bg = self.widgets.rewards_ani:getChild("loader_cheapgiftbg")
      self.widgets.load_ani_bg:setURL("ui/mobile/texture0/bigtex/img_ShopGashapon_cheapbg.png")
    else
      self.widgets.rewards_ani = UIPackage:createObject("ShopGashapon", "Comp_OpenGift_Expensive")
      self.root:addChild(self.widgets.rewards_ani)
      self.widgets.load_ani_bg = self.widgets.rewards_ani:getChild("loader_Expensivegiftbg")
      self.widgets.load_ani_bg:setURL("ui/mobile/texture0/bigtex/img_ShopGashapon_Expensivebg.png")
    end
    self.widgets.rewards_ani:makeFullScreen()
    local t = self.widgets.rewards_ani:getTransition("t2")
    GetInst("MiniUIComponents"):run(t, "Transition.play", function()
      self.root:removeChild(self.widgets.rewards_ani)
    end)
  end
end

function Comp_rewardsView:UpdatePriceBtnState(view_type, btn_type, btn_price_type, price)
  self.widgets.price_num:setFontSize(24)
  if btn_type == self.define.BtnType.one then
    self.widgets.btn_lottery5_2:setTitle(GetS(170118))
  else
    self.widgets.btn_lottery5_2:setTitle(GetS(170119))
  end
  self.widgets.btn_green:setTitle(GetS(70640))
  if btn_price_type == self.define.Price.lottery then
    if view_type == self.define.Lottery.dreamLottery then
      self.widgets.price_icon:setURL("ui://ShopGashapon/c_img/icon_lottery01")
    else
      self.widgets.price_icon:setURL("ui://ShopGashapon/c_img/icon_lottery02")
    end
    self.widgets.price_icon:setVisible(true)
    if btn_type == self.define.BtnType.one then
      self.widgets.price_num:setText(1)
    else
      self.widgets.price_num:setText(5)
    end
  elseif btn_price_type == self.define.Price.free then
    self.widgets.price_icon:setVisible(false)
    self.widgets.price_num:setText(GetS(170120))
    self.widgets.price_num:setFontSize(15)
    self.widgets.price_icon:setURL("ui://ShopGashapon/c_img/icon_coin")
    self.widgets.price_icon:setVisible(true)
  elseif btn_price_type == self.define.Price.half then
    self.widgets.price_icon:setURL("ui://ShopGashapon/c_img/icon_coin")
    self.widgets.price_icon:setVisible(true)
    self.widgets.price_num:setText(price or 60)
  elseif btn_price_type == self.define.Price.gold then
    self.widgets.price_icon:setURL("ui://ShopGashapon/c_img/icon_coin")
    self.widgets.price_icon:setVisible(true)
    self.widgets.price_num:setText(price or 120)
  end
end

function Comp_rewardsView:ShowLetteryBtn(is_show_btn_lottery)
  if is_show_btn_lottery == false then
    self.widgets.lottery_controller:setSelectedIndex(1)
  else
    self.widgets.lottery_controller:setSelectedIndex(0)
    self.widgets.btn_lottery5_2:setVisible(true)
    self.widgets.price_icon:setVisible(true)
    self.widgets.price_num:setVisible(true)
    self.widgets.img_bg02:setVisible(true)
  end
end

function Comp_rewardsView:ShowRewardsList(data)
  local items = data.items or {}
  for i = 1, #self.widgets.comp_rewards do
    if items[i] then
      self.widgets.comp_rewards[i]:setVisible(true)
      local items_id, items_num = self:GetIndex(items[i])
      local loader_icon = self.widgets.comp_rewards[i]:getChild("loader_icon")
      local title_num = self.widgets.comp_rewards[i]:getChild("title_info07")
      local name_icon = self.widgets.comp_rewards[i]:getChild("name_icon")
      local special_ani = self.widgets.comp_rewards[i]:getChild("n93")
      title_num:setText("X" .. (items_num or 0))
      local itemDef = DefMgr:getItemDef(items_id)
      if itemDef then
        if itemDef.ShowType == 6 then
          loader_icon:setURL(string.format("ui/gunicons/%d.png", itemDef.ShowId))
        else
          local tex = MiniuiGetItemIconTexture(items_id or 10000)
          if tex then
            loader_icon:setTexture(tex)
          end
        end
        local ShowType = itemDef.ShowType
        name_icon:setText(itemDef.Name)
        if self:CheckSpecialItem(items_id) then
          special_ani:setVisible(true)
        end
      end
    end
  end
end

function Comp_rewardsView:CheckSpecialItem(items_id)
  local is_special_item = false
  for k, v in pairs(special_effects_item) do
    if v.itemid == items_id then
      is_special_item = true
      break
    end
  end
  return is_special_item
end

function Comp_rewardsView:GetIndex(t)
  for key, value in pairs(t) do
    return key, value
  end
  return nil
end
