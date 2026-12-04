local main_yinxiangCardView = Class("main_yinxiangCardView", ClassList.UIBaseView)

function main_yinxiangCardView:Create(param)
  return ClassList.main_yinxiangCardView.new(param)
end

function main_yinxiangCardView:Init(param)
  self.super:Init(param)
end

function main_yinxiangCardView:InitView()
  self.widgets.loader_bg:setURL("ui/mobile/texture0/bigtex/img_card_bg.png")
  self.widgets.btn_left:getController("c1"):setSelectedIndex(1)
  self.widgets.txt_season_check:setText(GetS(30716))
  self.widgets.txt_season:setText(GetS(30716))
  self.widgets.txt_addCard_check:setText(GetS(30717))
  self.widgets.txt_addCard:setText(GetS(30717))
  self.widgets.txt_halfYearCard_check:setText(GetS(30718))
  self.widgets.txt_halfYearCard:setText(GetS(30718))
  if GetClientInfo():isPC() then
    self.widgets.btn_scanner:setVisible(false)
  else
    self.widgets.btn_scanner:setVisible(true)
  end
end

function main_yinxiangCardView:setSeasonCardView()
  self.widgets.rootNode:getController("c1"):setSelectedIndex(0)
  self.define.selectIdx.selectType = self.define.btnType.seasonCard
  self.define.selectIdx.idx = 1
  self:setContentView()
end

function main_yinxiangCardView:setAddCardView()
  self.widgets.rootNode:getController("c1"):setSelectedIndex(1)
  self.define.selectIdx.selectType = self.define.btnType.addCard
  self.define.selectIdx.idx = 1
  self:setContentView()
end

function main_yinxiangCardView:setHalfYearCardView()
  self.widgets.rootNode:getController("c1"):setSelectedIndex(2)
  self.define.selectIdx.selectType = self.define.btnType.halfYearCard
  self.define.selectIdx.idx = 1
  self:setContentView()
end

function main_yinxiangCardView:setContentView()
  self:setAwardBg()
  self:SetTextColorByType(self.define.selectIdx.selectType)
  local YXCConfig = GetInst("YinxiangCardManager"):GetCardConfigDataList()
  local YXCData = GetInst("YinxiangCardManager"):GetYinXiangCardStatus()
  if not YXCConfig or next(YXCConfig) == nil then
    return
  end
  if not YXCData or next(YXCData) == nil then
    return
  end
  self:setAwardView(YXCConfig)
  local type = self.define.selectIdx.selectType
  local itemName1 = ItemDefCsv:get(YXCConfig[type].ItemID1).Name
  local itemName2 = ItemDefCsv:get(YXCConfig[type].ItemID2).Name
  local itemNum1 = YXCConfig[type].Num1
  local itemNum2 = YXCConfig[type].Num2
  local times = YXCConfig[type].Time
  if YXCData[type] and next(YXCData[type]) ~= nil then
    self.widgets.content:getController("c1"):setSelectedIndex(0)
    self.widgets.content:setY(396)
    self.widgets.amount:setVisible(true)
    self.widgets.btn_rule:setVisible(true)
    self.widgets.btn_receive:setVisible(true)
    self:setGetView()
    self:isShownGetAll(YXCData[type])
  else
    self:isShownBuyBtn()
    self.widgets.content:getController("c1"):setSelectedIndex(1)
    self.widgets.btn_receive:getController("c1"):setSelectedIndex(1)
    self.widgets.content:setY(346)
    local str1 = GetS(30728, itemName1, itemNum1, itemName2, itemNum2, times)
    local str2 = string.gsub(str1, "\\n", "\n")
    self.widgets.txt_lockTips:setText(str2)
    self.widgets.txt_tips:setVisible(true)
    self.widgets.txt_tips:setText(GetS(30729))
    self.widgets.btn_right:setVisible(false)
    self.widgets.btn_left:setVisible(false)
    self.widgets.amount:setVisible(false)
    self.widgets.btn_rule:setVisible(false)
  end
end

function main_yinxiangCardView:setAwardBg()
  local type = self.define.selectIdx.selectType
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
  self.widgets.loader_frame:setURL(string.format("ui/mobile/texture0/bigtex/%s.png", bgUrl[type]))
  self.widgets.award_bg_1:setURL(string.format("ui/mobile/texture0/bigtex/%s.png", iconUrl[type]))
  self.widgets.award_bg_2:setURL(string.format("ui/mobile/texture0/bigtex/%s.png", iconUrl[type]))
end

function main_yinxiangCardView:setAwardView(YXCConfig)
  local type = self.define.selectIdx.selectType
  local itemId1 = YXCConfig[type].ItemID1
  local itemId2 = YXCConfig[type].ItemID2
  self.widgets.award_icon_1:setTexture(MiniuiGetItemIconTexture(itemId1))
  self.widgets.award_icon_2:setTexture(MiniuiGetItemIconTexture(itemId2))
  self.widgets.award_num_1:setText(YXCConfig[type].Num1)
  self.widgets.award_num_2:setText(YXCConfig[type].Num2)
end

function main_yinxiangCardView:setGetView()
  local YXCData = GetInst("YinxiangCardManager"):GetYinXiangCardStatus()
  local YXCConfig = GetInst("YinxiangCardManager"):GetCardConfigDataList()
  if not YXCConfig or next(YXCConfig) == nil then
    return
  end
  local selectType = self.define.selectIdx.selectType
  local idx = self.define.selectIdx.idx
  if not YXCData[selectType][idx] or next(YXCData[selectType][idx]) == nil then
    return
  end
  local lefttimes = YXCData[selectType][idx].lefttimes
  local next_begintime = YXCData[selectType][idx].next_begintime
  local active_time = YXCData[selectType][idx].active_time
  self.widgets.txt_unlockTime:setText(os.date("%Y.%m.%d", active_time))
  self.widgets.txt_lastTimes:setText(GetS(30726, lefttimes))
  self.widgets.txt_tips:setVisible(false)
  if YXCData[selectType][idx].cur_times > 0 then
    local getNum1 = YXCConfig[selectType].Num1 * YXCData[selectType][idx].cur_times
    local getNum2 = YXCConfig[selectType].Num2 * YXCData[selectType][idx].cur_times
    self.widgets.award_num_1:setText(getNum1)
    self.widgets.award_num_2:setText(getNum2)
  end
  self:chengeAwardGetTips(next_begintime)
  self:setChanegBtnView(YXCData)
end

function main_yinxiangCardView:setChanegBtnView(YXCData)
  local selectType = self.define.selectIdx.selectType
  local len = #YXCData[selectType]
  if 1 < len then
    self.widgets.btn_right:setVisible(true)
    self.widgets.btn_left:setVisible(true)
    if 1 >= self.define.selectIdx.idx then
      self.define.selectIdx.idx = 1
      self.widgets.btn_left:setVisible(false)
    elseif len <= self.define.selectIdx.idx then
      self.define.selectIdx.idx = len
      self.widgets.btn_right:setVisible(false)
    end
  else
    self.widgets.btn_right:setVisible(false)
    self.widgets.btn_left:setVisible(false)
  end
  self.widgets.label_count:setText(string.format("%d/%d", self.define.selectIdx.idx, len))
end

function main_yinxiangCardView:isShownBuyBtn()
  local selectType = self.define.selectIdx.selectType
  local isOpen, buyUrl = GetInst("YinxiangCardManager"):GetBuyBtnStatus(selectType)
  if isOpen and buyUrl ~= "" then
    self.widgets.btn_receive:setVisible(true)
  else
    self.widgets.btn_receive:setVisible(false)
  end
end

function main_yinxiangCardView:isShownGetAll(data)
  local isGetNum = 0
  for key, value in pairs(data or {}) do
    if value.next_begintime == 0 then
      isGetNum = isGetNum + 1
      if 1 < isGetNum then
        break
      end
    end
  end
  if 1 < isGetNum then
    self.widgets.btn_receive:getController("c1"):setSelectedIndex(2)
  else
    self.widgets.btn_receive:getController("c1"):setSelectedIndex(0)
  end
end

function main_yinxiangCardView:chengeAwardGetTips(time)
  if 0 < time then
    self.widgets.curAwardTips:setVisible(false)
    self.widgets.nextAwardTips:setVisible(true)
    self.widgets.nextAwardTime:setVisible(true)
    self.widgets.nextAwardTime:setText(os.date("%Y.%m.%d", time))
  else
    self.widgets.curAwardTips:setVisible(true)
    self.widgets.nextAwardTips:setVisible(false)
    self.widgets.nextAwardTime:setVisible(false)
  end
end

function main_yinxiangCardView:SetTextColorByType(type)
  local n58 = self.widgets.content:getChild("n58")
  local n61 = self.widgets.content:getChild("n61")
  local curAwardTips = self.widgets.content:getChild("curAwardTips")
  local nextAwardTips = self.widgets.content:getChild("nextAwardTips")
  local txt_lockTips = self.widgets.content:getChild("txt_lockTips")
  local txt_lastTimes = self.widgets.content:getChild("txt_lastTimes")
  local txt_unlockTime = self.widgets.content:getChild("txt_unlockTime")
  local nextAwardTime = self.widgets.content:getChild("nextAwardTime")
  local normalColor = {
    r = 142,
    g = 144,
    b = 166
  }
  local normalBlackColor = {
    r = 72,
    g = 92,
    b = 118
  }
  local specialColor = {
    r = 166,
    g = 144,
    b = 142
  }
  local specialBlackColor = {
    r = 166,
    g = 104,
    b = 96
  }
  if type == self.define.btnType.halfYearCard then
    n58:setColor(specialColor)
    n61:setColor(specialColor)
    curAwardTips:setColor(specialColor)
    nextAwardTips:setColor(specialColor)
    txt_lockTips:setColor(specialColor)
    self.widgets.txt_tips:setColor({
      r = 166,
      g = 104,
      b = 96
    })
    txt_lastTimes:setColor(specialBlackColor)
    txt_unlockTime:setColor(specialBlackColor)
    nextAwardTime:setColor(specialBlackColor)
  else
    n58:setColor(normalColor)
    n61:setColor(normalColor)
    curAwardTips:setColor(normalColor)
    nextAwardTips:setColor(normalColor)
    txt_lockTips:setColor(normalColor)
    self.widgets.txt_tips:setColor({
      r = 72,
      g = 92,
      b = 118
    })
    txt_lastTimes:setColor(normalBlackColor)
    txt_unlockTime:setColor(normalBlackColor)
    nextAwardTime:setColor(normalBlackColor)
  end
end
