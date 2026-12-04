local main_magicPopupView = Class("main_magicPopupView", ClassList.UIBaseView)

function main_magicPopupView:Create(param)
  return ClassList.main_magicPopupView.new(param)
end

function main_magicPopupView:Init(param)
  self.super:Init(param)
end

function main_magicPopupView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:getChild("loader_bg_pop_up"):setURL("ui/mobile/texture0/bigtex/act_51_bg_pop_up.png")
  GetInst("MagicForgeActInterface"):setLanguageTexture(self.root:getChild("img_title_rule"), "img_title_rule.png")
end

function main_magicPopupView:SetExchangeGoods(item)
  local exCount = item.count or 0
  self.widgets.btn_buy:setTitle(item.price)
  self.widgets.title_num:setText("x" .. item.num)
  self.widgets.title_dhsx:setText(GetS(30810) .. item.limit - exCount)
  self.widgets.title_count:setText(1)
  pcall(function()
    g_SetItemTexture(self.widgets.loader_props, item.id)
  end)
end

function main_magicPopupView:SetForgePrice()
  local state, level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  local price = GetInst("MagicForgeActInterface"):GetForgePriceByLevel(level)
  self.widgets.btn_xjdz:setTitle(price)
end

function main_magicPopupView:SetExchangeCount(item, count)
  self.widgets.btn_buy:setTitle(item.price * count)
  self.widgets.title_count:setText(count)
end

function main_magicPopupView:SetRewardData()
  local state, level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  local curItem = GetInst("MagicForgeActInterface"):GetRewardByLevel(level)
  local curId = curItem[1].id
  if 1 < #curItem and GetInst("MagicForgeActInterface"):IsItemOwnedById(curId) then
    curId = curItem[2].id
  end
  local nextItem = GetInst("MagicForgeActInterface"):GetRewardByLevel(level + 1)
  local nextId = nextItem[1].id
  if 1 < #nextItem and GetInst("MagicForgeActInterface"):IsItemOwnedById(nextId) then
    nextId = nextItem[2].id
  end
  self.root:getController("c2"):setSelectedIndex(level - 1)
  self.root:getController("c3"):setSelectedIndex(level - 1)
  pcall(function()
    g_SetItemTexture(self.widgets.loader_props1, curId)
    g_SetItemTexture(self.widgets.loader_props2, nextId)
  end)
end

function main_magicPopupView:SetRechargeData(lackNum)
  local state, level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  local cost, buyNum = GetPayRealCost(lackNum)
  self.widgets.title_charge:setText(string.format(GetS(30812), cost, buyNum))
end

function main_magicPopupView:SetExchangeLottery(count)
  self.widgets.btn_buy_lottery:setTitle(count * 10)
  self.widgets.title_count_lottery:setText(count)
end

function main_magicPopupView:SetTipDesc(idx)
  local desc = GetS(55724)
  if idx == 1 then
    desc = GetS(30815)
  elseif idx == 2 then
    desc = GetS(30816)
  end
  self.widgets.title_tips:setText(desc)
end
