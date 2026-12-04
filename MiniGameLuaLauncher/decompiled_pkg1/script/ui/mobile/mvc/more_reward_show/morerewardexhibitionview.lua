local MoreRewardExhibitionView = Class("MoreRewardExhibitionView", ClassList.UIBaseView)

function MoreRewardExhibitionView:Create(param)
  return ClassList.MoreRewardExhibitionView.new(param)
end

function MoreRewardExhibitionView:Init(param)
  self.reward = getglobal("MoreRewardExhibition")
  self.rewardItemList = getglobal("MoreRewardExhibitionItemList")
  self.rewardEffect = getglobal("MoreRewardExhibitionEffect")
end

function MoreRewardExhibitionView:Refresh()
end

function MoreRewardExhibitionView:InitRewardItemFrame(itemNum)
  local itemListDef = self.define.itemList
  local viewH = 0
  if itemNum <= self.define.itemList.colNum then
    viewH = itemListDef.onlyLineHight
    self.rewardItemList:SetSize(itemNum * itemListDef.btnWidth + (itemNum - 1) * itemListDef.btnIntervalW, itemListDef.onlyLineHight)
    self.rewardItemList:SetPoint("top", "MoreRewardExhibitionTitleBkg", "bottom", 0, itemListDef.onlyLineTop)
  else
    viewH = itemListDef.moreLineHight
    self.rewardItemList:SetSize(itemListDef.viewW, itemListDef.moreLineHight)
    self.rewardItemList:SetPoint("top", "MoreRewardExhibitionTitleBkg", "bottom", 0, itemListDef.moreLineTop)
  end
  if itemNum <= 2 * self.define.itemList.colNum then
    self.rewardItemList:setWheelDeal(false)
  else
    self.rewardItemList:setWheelDeal(true)
  end
  local rowNum = math.ceil(itemNum / itemListDef.colNum)
  local areaRefresh = true
  local itemListDef = self.define.itemList
  self.rewardItemList:initData(itemListDef.viewW, viewH, rowNum, itemListDef.colNum, areaRefresh)
  threadpool:work(function()
    local MoreRewardAngle = self.rewardEffect:GetAngle()
    local MoreRewardAngleSpeed = 5
    while true do
      if not self.rewardEffect:IsShown() then
        return
      end
      MoreRewardAngle = MoreRewardAngle + MoreRewardAngleSpeed
      if 360 < MoreRewardAngle then
        MoreRewardAngle = MoreRewardAngle - 360
      end
      self.rewardEffect:SetAngle(MoreRewardAngle)
      threadpool:wait(0.05)
    end
  end)
end

function MoreRewardExhibitionView:UpdateRewardItem(frameName, itemInfo)
  local icon = getglobal(frameName .. "Icon")
  SetItemIcon(icon, itemInfo.id)
  local num = getglobal(frameName .. "Num")
  num:SetText(itemInfo.num)
end
