local main_birthday_void_attackView = Class("main_birthday_void_attackView", ClassList.UIBaseView)

function main_birthday_void_attackView:Create(param)
  return ClassList.main_birthday_void_attackView.new(param)
end

function main_birthday_void_attackView:Init(param)
  self.super:Init(param)
end

function main_birthday_void_attackView:InitView()
  self.widgets.bg:setURL("ui/mobile/texture0/bigtex/anniversary_bg_voidattack.jpg")
  self.widgets.bg2:setURL("ui/mobile/texture0/bigtex/anniversary_fg_voidattack.png")
  self.widgets.loader_boss:setURL("ui/mobile/texture0/bigtex/img_boss_voidattack.png")
  local configMarket = GetInst("ActivityAnniversaryManager").voidAttack_config
  local _, _, _, m, d = string.find(configMarket.startTime, "(%d+)-(%d+)-(%d+)")
  local _, _, _, m1, d1 = string.find(configMarket.endTime, "(%d+)-(%d+)-(%d+)")
  self.widgets.title_time:setText(string.format(GetS(102021), m, d, m1, d1))
  self.widgets.title_subtitle:setText(GetS(102615))
  self.widgets.title_limit1:setText(GetS(102616))
  self.widgets.title_limit2:setText(GetS(102617))
  local awardNum = GetInst("ActivityAnniversaryManager"):GetAwardNum()
  self.widgets.label_currency:setText(awardNum)
  local itemDef = DefMgr:getItemDef(GetInst("ActivityAnniversaryManager"):GetSpecialItemId())
  local url = "items/" .. itemDef.Icon .. ".png"
  self.widgets.iconTotalMoney:setURL(url)
  self.widgets.icon_money:setURL(url)
  local _trans = self.root:getTransition("shangdengba")
  GetInst("MiniUIComponents"):run(_trans, "Transition.play")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end

function main_birthday_void_attackView:setTodayCurrency()
  local todayGainCurrency = GetInst("ActivityAnniversaryManager"):GetTodayGainCurrency()
  local todayLimiteCurrency = GetInst("ActivityAnniversaryManager").voidAttack_config.mission[1].target or 0
  self.widgets.title_number:setText(todayGainCurrency .. "/" .. todayLimiteCurrency)
end
