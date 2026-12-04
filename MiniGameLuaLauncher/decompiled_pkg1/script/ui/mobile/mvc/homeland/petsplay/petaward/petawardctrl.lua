local PetAwardCtrl = Class("PetAwardCtrl", ClassList.UIBaseCtrl)

function PetAwardCtrl:Create(param)
  return ClassList.PetAwardCtrl.new(param)
end

function PetAwardCtrl:Init(param)
  self.define.AwardItemCount = 0
end

function PetAwardCtrl:Start()
end

function PetAwardCtrl:Refresh()
  self:ShowUI()
end

function PetAwardCtrl:Reset()
  self.define.AwardItemCount = 0
  self.closeCallback = nil
end

function PetAwardCtrl:ShowUI()
  self:Reset()
  local data = GetInst("HomeLandDataManager"):GetPetExploreAwardData()
  self.define.AwardItemCount = #data or 0
  local exploreTime, exploreDistance = GetInst("PetPlayDataManager"):GetExploreTimeAndDistance()
  self.view:ShowExploreInfo(exploreDistance, exploreTime)
  self.view:RefreshAwardList()
  self.view:scrollToBottom()
end

function PetAwardCtrl:AwardTableCellAtIndex(index)
  local data = GetInst("HomeLandDataManager"):GetPetExploreAwardData()
  return self.view:AwardTableCellAtIndex(data, index)
end

function PetAwardCtrl:AwardNumberOfCellsInTableView()
  local count = self.define.AwardItemCount
  return self.view:AwardNumberOfCellsInTableView(count)
end

function PetAwardCtrl:AwardTableCellSizeForIndex(index)
  return self.view:AwardTableCellSizeForIndex(index)
end

function PetAwardCtrl:AwardTableCellWillRecycle(cell)
  if cell then
    cell:Hide()
  end
end

function PetAwardCtrl:CloseBtn_OnClick()
  if self.closeCallback then
    self.closeCallback()
  end
  self:Reset()
  GetInst("UIManager"):Close(self.define.uiName)
end

function PetAwardCtrl:SetCloseCallback(closeCallback)
  self.closeCallback = closeCallback
end

function PetAwardCtrl:AwardReviewTableCellAtIndex(index)
  local data = GetInst("PetPlayDataManager"):GetReviewData()
  return self.view:AwardReviewTableCellAtIndex(data[index + 1])
end

function PetAwardCtrl:AwardReviewNumberOfCellsInTableView()
  return #GetInst("PetPlayDataManager"):GetReviewData()
end

function PetAwardCtrl:AwardReviewTableCellSizeForIndex(tableView, index)
  local data = GetInst("PetPlayDataManager"):GetReviewData()
  return self.view:AwardReviewTableCellSizeForIndex(data[index + 1])
end

function PetAwardCtrl:AwardReviewTableCellWillRecycle(cell)
  if cell then
    cell:Hide()
  end
end
