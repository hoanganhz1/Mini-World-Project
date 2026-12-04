local VipPaymentView = Class("VipPaymentView", ClassList.UIBaseView)

function VipPaymentView:Create(param)
  return ClassList.VipPaymentView.new(param)
end

function VipPaymentView:Init(param)
  self.super:Init(param)
  self.root:SetFrameLevel(1100)
  self.root:SetFrameStrata(FS_MEDIUM)
end

function VipPaymentView:SetBg(IsDeveloper)
  self.widgets.bg:setURL("ui/mobile/texture0/bigtex/board_big_hy.png")
  self.widgets.btn_months_1:setTitle(GetS(70829, 1))
  self.widgets.btn_months_3:setTitle(GetS(70829, 3))
  self.widgets.btn_months_selected_1:setTitle(GetS(70829, 1))
  self.widgets.btn_months_selected_3:setTitle(GetS(70829, 3))
  self.widgets.btn_months_6:setTitle(GetS(70829, 6))
  self.widgets.btn_months_12:setTitle(GetS(70829, 12))
  self.widgets.btn_months_selected_6:setTitle(GetS(70829, 6))
  self.widgets.btn_months_selected_12:setTitle(GetS(70829, 12))
  if IsDeveloper then
    self.widgets.controller_buychannel:setSelectedIndex(0)
    self.btn_coin_posX = self.widgets.btn_coin:getX()
  else
    self.widgets.controller_buychannel:setSelectedIndex(1)
    self.btn_coin_posX = self.widgets.btn_coin:getX()
    local isshow = if_open_vipgift()
    self.widgets.btn_demand:setVisible(isshow)
    self.widgets.btn_present:setVisible(isshow)
  end
end

function VipPaymentView:RefreshPayBtn(isMember)
  local title = isMember and GetS(70786) or GetS(70787)
  self.widgets.btn_pay:setTitle(title)
  self.widgets.tips_time:setVisible(isMember)
  if isMember then
    local time, date = GetInst("MembersSysMgr"):GetMembersRepiredtime()
    self.widgets.tips_time:setText(GetS(70830, date))
  end
end

function VipPaymentView:RefreshCoinCost(config)
  self.widgets.coin_price:setText(config.cost_num)
end

function VipPaymentView:RefreshCNYCost(config)
  self.widgets.CNY_price_discount:setText(GetS(70836) .. "<font size=\"38\">" .. config.cost_num / 100 .. "</font>")
  self.widgets.CNY_price_original:setText(GetS(70836) .. "<font size=\"20\">" .. config.cost_num_show / 100 .. "</font>")
  self.widgets.CNY_discount:setText(config.cost_discount_show .. "<font size=\"18\">" .. GetS(70838) .. "</font>")
  self.widgets.tips_gift:setText(GetS(70837, config.minicoin))
end

function VipPaymentView:RefreshCostBtn(isShowCNYCost)
  self.widgets.btn_cny:setVisible(isShowCNYCost)
  if isShowCNYCost then
    self.widgets.btn_coin:setX(self.btn_coin_posX)
  else
    local x = self.widgets.btn_pay:getX() + (self.widgets.btn_pay:getWidth() - self.widgets.btn_coin:getWidth()) / 2
    self.widgets.btn_coin:setX(x)
  end
  local x = self.widgets.btn_coin:getX()
  self.widgets.btn_demand:setX(x + 20)
  self.widgets.btn_present:setX(x + 81)
end

function VipPaymentView:RefreshBtnColor(coinOrCNY)
  if coinOrCNY == 0 then
    self.widgets.controller_c2:setSelectedIndex(0)
    self.widgets.controller_btn_coin:setSelectedIndex(1)
    self.widgets.controller_btn_cny:setSelectedIndex(0)
    self.widgets.coin_price:setColor({
      r = 112,
      g = 117,
      b = 204
    })
    self.widgets.coin_price:setOutlineColor({
      r = 255,
      g = 242,
      b = 167
    })
    self.widgets.CNY_price_discount:setColor({
      r = 224,
      g = 148,
      b = 50
    })
    self.widgets.CNY_price_discount:setOutlineColor({
      r = 225,
      g = 242,
      b = 234
    })
    self.widgets.btn_coin_title:setColor({
      r = 192,
      g = 89,
      b = 9
    })
    self.widgets.btn_coin_title:setOutlineColor({
      r = 255,
      g = 242,
      b = 167
    })
    self.widgets.CNY_coin_title:setColor({
      r = 40,
      g = 106,
      b = 115
    })
    self.widgets.CNY_coin_title:setOutlineColor({
      r = 255,
      g = 242,
      b = 234
    })
  elseif coinOrCNY == 1 then
    self.widgets.controller_c2:setSelectedIndex(1)
    self.widgets.controller_btn_coin:setSelectedIndex(0)
    self.widgets.controller_btn_cny:setSelectedIndex(1)
    self.widgets.coin_price:setColor({
      r = 224,
      g = 148,
      b = 50
    })
    self.widgets.coin_price:setOutlineColor({
      r = 225,
      g = 242,
      b = 234
    })
    self.widgets.CNY_price_discount:setColor({
      r = 112,
      g = 117,
      b = 204
    })
    self.widgets.CNY_price_discount:setOutlineColor({
      r = 255,
      g = 242,
      b = 167
    })
    self.widgets.CNY_coin_title:setColor({
      r = 192,
      g = 89,
      b = 9
    })
    self.widgets.CNY_coin_title:setOutlineColor({
      r = 255,
      g = 242,
      b = 167
    })
    self.widgets.btn_coin_title:setColor({
      r = 40,
      g = 106,
      b = 115
    })
    self.widgets.btn_coin_title:setOutlineColor({
      r = 255,
      g = 242,
      b = 234
    })
  end
end
