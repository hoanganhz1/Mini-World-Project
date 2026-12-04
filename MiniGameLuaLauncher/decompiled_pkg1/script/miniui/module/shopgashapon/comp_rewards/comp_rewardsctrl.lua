local Comp_rewardsCtrl = Class("Comp_rewardsCtrl", ClassList.UIBaseCtrl)

function Comp_rewardsCtrl:Create(param)
  return ClassList.Comp_rewardsCtrl.new(param)
end

local m_show_exchange_ani = false

function Comp_rewardsCtrl:Init(param)
  self.super:Init(param)
  self.define.Lottery = {
    none = 0,
    dreamLottery = 1,
    starLottery = 2
  }
  self.define.Price = {
    none = 0,
    lottery = 1,
    gold = 2,
    free = 3,
    half = 4
  }
  self.define.BtnType = {
    none = 0,
    one = 1,
    five = 2
  }
  self.define.sound_rewards = "sounds/gashapon/rewards.ogg"
  self.define.sound_rewards_skip = "sounds/gashapon/rewards_skip.ogg"
  self.is_from_rewards = param.is_from_rewards
  self.view_type = param.view_type
  self.btn_type = param.btn_type
  self.btn_price_type = param.btn_price_type
  self.lottery_ani_skip = param.lottery_ani_skip
end

function Comp_rewardsCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.root:SetFrameStrata(FS_MEDIUM)
  self.view.root:SetFrameLevel(5100)
  self.view.root:makeFullScreen()
end

function Comp_rewardsCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  self:RefreshView(param)
end

function Comp_rewardsCtrl:Reset()
  self.super:Reset()
end

function Comp_rewardsCtrl:onRemove()
  self:setOperateUI(false)
  GetMusicManager():PlayStoreSound2D("")
end

function Comp_rewardsCtrl:FGUIHandleEvent(eventName)
end

function Comp_rewardsCtrl:RefreshView(param)
  local is_show_btn_lottery = true
  if param.is_show_btn_lottery ~= nil then
    is_show_btn_lottery = param.is_show_btn_lottery
  end
  if not param.lottery_ani_skip and is_show_btn_lottery == true then
    self.view:ShowAni(param.view_type)
    GetMusicManager():PlayStoreSound2D(self.define.sound_rewards)
  else
    GetMusicManager():PlayStoreSound2D(self.define.sound_rewards_skip)
  end
  self.view:ShowLetteryBtn(is_show_btn_lottery)
  local data = param.data or {}
  self.view:ShowRewardsList(data)
  self.view:UpdatePriceBtnState(param.view_type, param.btn_type, param.btn_price_type, param.price)
  if not m_show_exchange_ani then
    m_show_exchange_ani = self:CheckExchangeItem(data)
  end
  self:StandReport(data, "view")
  self:StandReport(data, "click")
end

function Comp_rewardsCtrl:CheckExchangeItem(data)
  local is_exchange_item = false
  local items = data.items or {}
  for i = 1, #self.view.widgets.comp_rewards do
    if items[i] then
      local items_id, items_num = self.view:GetIndex(items[i])
      if items_id == 10041 or items_id == 10042 then
        is_exchange_item = true
        break
      end
    end
  end
  return is_exchange_item
end

function Comp_rewardsCtrl:ShowExchangeAni()
  local gashapon = GetInst("MiniUIManager"):GetUI("gashaponCheapAutoGen")
  if gashapon then
    gashapon.ctrl:ShowExchangeAni()
  end
end

function Comp_rewardsCtrl:GetBtnType()
  return self.btn_type
end

function Comp_rewardsCtrl:RefreshPriceBtnState(view_type, btn_type, btn_price_type, price)
  self.view:UpdatePriceBtnState(view_type, btn_type, btn_price_type, price)
end

function Comp_rewardsCtrl:Btn_greenClick()
  if m_show_exchange_ani then
    m_show_exchange_ani = false
    self:ShowExchangeAni()
  end
  GetInst("MiniUIManager"):CloseUI("Comp_rewardsAutoGen")
end

function Comp_rewardsCtrl:Btn_lottery5_2Click()
  local gashapon = GetInst("MiniUIManager"):GetUI("gashaponCheapAutoGen")
  if self.btn_type == self.define.BtnType.one then
    gashapon.ctrl:Btn_lottery1Click(true)
  elseif self.btn_type == self.define.BtnType.five then
    gashapon.ctrl:Btn_lottery5Click(true)
  end
  GetInst("MiniUIManager"):CloseUI("Comp_rewardsAutoGen")
end

function Comp_rewardsCtrl:StandReport(data, event)
  event = event or "click"
  local standby1 = ""
  local items = data.items or {}
  for i = 1, #self.view.widgets.comp_rewards do
    if items[i] then
      local items_id, items_num = self.view:GetIndex(items[i])
      standby1 = standby1 .. items_id .. ","
    end
  end
  if self.btn_type == self.define.BtnType.one then
    if self.is_from_rewards then
      if self.view_type == self.define.Lottery.dreamLottery then
        standReportEvent("22", "SHOP_Dreambox", "Rewardonce", event, {standby1 = standby1})
      else
        standReportEvent("22", "SHOP_Starbox", "Rewardonce", event, {standby1 = standby1})
      end
    elseif self.view_type == self.define.Lottery.dreamLottery then
      standReportEvent("22", "SHOP_Dreambox", "Openonce", event, {standby1 = standby1})
    else
      standReportEvent("22", "SHOP_Starbox", "Openonce", event, {standby1 = standby1})
    end
  elseif self.is_from_rewards then
    if self.view_type == self.define.Lottery.dreamLottery then
      standReportEvent("22", "SHOP_Dreambox", "Rewardfivetimes", event, {standby1 = standby1})
    else
      standReportEvent("22", "SHOP_Starbox", "Rewardfivetimes", event, {standby1 = standby1})
    end
  elseif self.view_type == self.define.Lottery.dreamLottery then
    standReportEvent("22", "SHOP_Dreambox", "Openfive", event, {standby1 = standby1})
  else
    standReportEvent("22", "SHOP_Starbox", "Openfive", event, {standby1 = standby1})
  end
end
