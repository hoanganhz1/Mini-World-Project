local mian_cardActivateView = Class("mian_cardActivateView", ClassList.UIBaseView)

function mian_cardActivateView:Create(param)
  return ClassList.mian_cardActivateView.new(param)
end

function mian_cardActivateView:Init(param)
  self.super:Init(param)
end

function mian_cardActivateView:InitView(cardType)
  if not cardType then
    return
  end
  local YXCConfig = GetInst("YinxiangCardManager"):GetCardConfigDataList()
  if not YXCConfig or next(YXCConfig) == nil then
    return
  end
  local itemName1 = ItemDefCsv:get(YXCConfig[cardType].ItemID1).Name
  local itemName2 = ItemDefCsv:get(YXCConfig[cardType].ItemID2).Name
  local itemId1 = YXCConfig[cardType].ItemID1
  local itemId2 = YXCConfig[cardType].ItemID2
  local itemNum1 = YXCConfig[cardType].Num1
  local itemNum2 = YXCConfig[cardType].Num2
  local times = YXCConfig[cardType].Time
  local iconUrl = {
    [1] = "img_board_blue",
    [2] = "img_board_cyan",
    [3] = "img_board_gold"
  }
  local bgUrl = {
    [1] = "img_card_blue",
    [2] = "img_card_color",
    [3] = "img_card_gold"
  }
  self.widgets.loader_bg:setURL("ui/mobile/texture0/bigtex/bg_activation.png")
  self.widgets.loader_frame:setURL(string.format("ui/mobile/texture0/bigtex/%s.png", bgUrl[cardType]))
  self.widgets.award_bg_1:setURL(string.format("ui/mobile/texture0/bigtex/%s.png", iconUrl[cardType]))
  self.widgets.award_bg_2:setURL(string.format("ui/mobile/texture0/bigtex/%s.png", iconUrl[cardType]))
  self.widgets.award_icon_1:setTexture(MiniuiGetItemIconTexture(itemId1))
  self.widgets.award_icon_2:setTexture(MiniuiGetItemIconTexture(itemId2))
  self.widgets.award_num_1:setText(itemNum1)
  self.widgets.award_num_2:setText(itemNum2)
  local str1 = GetS(30728, itemName1, itemNum1, itemName2, itemNum2, times)
  local str2 = string.gsub(str1, "\\n", "\n")
  self.widgets.award_tips:setText(str2)
end
