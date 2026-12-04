local MapRewardView = Class("MapRewardView", ClassList.UIBaseView)

function MapRewardView:Create(param)
  return ClassList.MapRewardView.new(param)
end

function MapRewardView:Init()
  print("MapRewardView:Init")
  self.RewardDescObj = getglobal("MapRewardDesc")
  self.RewardTitleNameObj = getglobal("MapRewardTitleName")
  self.RewardBtnIcon = getglobal("MapRewardConfirmBtnIcon")
  self.RewardBtnNum = getglobal("MapRewardConfirmBtnNum")
end

function MapRewardView:UpdateBlockUI(index, oldIndex)
  local btnName = "MapRewardPrize"
  if 0 < oldIndex then
    getglobal(btnName .. oldIndex .. "Shade"):Hide()
  end
  getglobal(btnName .. index .. "Shade"):Show()
  local devGrade = MapRewardClass:GetAuthorClass()
  local itemTab = MapRewardClass:GetDevRewardItemID(devGrade)
  local name = ItemDefCsv:get(tonumber(itemTab[index])).Name
  print("RewardBlockTemplateBtnClicked", devGrade, itemTab, name)
  MapRewardClass:SetRewardItemInfo(itemTab[index])
  local tips1Obj = getglobal("MapRewardTips1")
  local tips2Obj = getglobal("MapRewardTips2")
  local tips3Obj = getglobal("MapRewardTips3")
  local rewardItemInfo = MapRewardClass:GetDevRewardItemInfo(itemTab[index])
  print("RewardBlockTemplateBtnClicked2", rewardItemInfo)
  if rewardItemInfo.PresentList and 0 < string.len(rewardItemInfo.PresentList) then
    tips2Obj:SetText(GetS(21781, name, rewardItemInfo.BlockValue))
    tips3Obj:SetText(GetS(21782, ItemDefCsv:get(tonumber(rewardItemInfo.PresentList)).Name .. "*" .. rewardItemInfo.PresentNumList))
    tips1Obj:Hide()
    tips2Obj:Show()
    tips3Obj:Show()
  else
    tips1Obj:SetText(GetS(21781, name, rewardItemInfo.BlockValue))
    tips1Obj:Show()
    tips2Obj:Hide()
    tips3Obj:Hide()
  end
  if rewardItemInfo.CostType == 0 then
    local itemNum = AccountManager:getAccountData():getAccountItemNum(itemTab[index])
    self.RewardBtnIcon:SetTexture("items/icon" .. itemTab[index] .. ".png", true)
    self.RewardBtnNum:SetText(itemNum .. "/1")
  elseif rewardItemInfo.CostType == 1 then
    self.RewardBtnIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
    self.RewardBtnIcon:SetTexUV("icon_coin")
    self.RewardBtnNum:SetText(rewardItemInfo.CostNum)
  elseif rewardItemInfo.CostType == 2 then
    self.RewardBtnIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
    self.RewardBtnIcon:SetTexUV("icon_bean")
    self.RewardBtnNum:SetText(rewardItemInfo.CostNum)
  end
end
