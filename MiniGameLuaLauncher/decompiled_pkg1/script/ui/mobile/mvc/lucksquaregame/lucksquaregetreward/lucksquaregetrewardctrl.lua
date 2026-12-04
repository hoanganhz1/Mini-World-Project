local LuckSquareGetRewardCtrl = Class("LuckSquareGetRewardCtrl", ClassList.UIBaseCtrl)

function LuckSquareGetRewardCtrl:Create(param)
  return ClassList.LuckSquareGetRewardCtrl.new(param)
end

function LuckSquareGetRewardCtrl:Init(param)
  self.itemSize = {width = 110, height = 110}
  self.maxLine = 5
end

function LuckSquareGetRewardCtrl:Start()
end

function LuckSquareGetRewardCtrl:Refresh()
  self:UpdateRewardListview()
  self.view:UpdateView(self.model:GetIncomingParam())
  local reportData = ""
  for k, value in ipairs(self.model:getItemDataTbl() or {}) do
    if k == #self.model:getItemDataTbl() then
      if value.id then
        reportData = reportData .. value.id
      end
    elseif value.id then
      reportData = reportData .. value.id .. ","
    end
  end
  LuckSquare_ReportEvent("LUCK_BOX_REWARD", "-", "view", {standby1 = reportData})
end

function LuckSquareGetRewardCtrl:UpdateRewardListview()
  local list = self.view:getRewardList()
  if #self.model:getItemDataTbl() > 0 then
    list:Show()
    list:setCurOffsetX(0)
    local row = math.ceil(#self.model:getItemDataTbl() / self.maxLine)
    local listWidth = self.maxLine * self.itemSize.width
    local listHeight = row * self.itemSize.height
    list:initData(listWidth, listHeight, row, self.maxLine)
    list:SetHeight(listHeight)
  else
    list:Hide()
  end
end

function LuckSquareGetRewardRewardList_tableCellAtIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("LuckSquareGetReward")
  local itemdata = ctrl.model:getItemDataTbl()[index + 1]
  local templateName = "LuckSquareGetItemTemplate"
  local cell, uiidx = tableView:dequeueCell(0, templateName)
  if not cell then
    local itemName = table.concat({
      "LuckSquareGetRewardRewardList",
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, "LuckSquareGetRewardRewardList")
    cell:SetSize(ctrl.itemSize.width, ctrl.itemSize.height)
  end
  ctrl.view:UpdateCell(cell, itemdata)
  cell:Show()
  return cell
end

function LuckSquareGetRewardRewardList_numberOfCellsInTableView(tableView)
  local ctrl = GetInst("UIManager"):GetCtrl("LuckSquareGetReward")
  return #ctrl.model:getItemDataTbl()
end

function LuckSquareGetRewardRewardList_tableCellSizeForIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("LuckSquareGetReward")
  local list = ctrl.view:getRewardList()
  local listWidth = math.max(list:GetRealWidth2(), ctrl.itemSize.width * #ctrl.model:getItemDataTbl())
  local cellWidth = ctrl.itemSize.width
  local cellHeight = ctrl.itemSize.height
  local posX = listWidth / 2 + (index - #ctrl.model:getItemDataTbl() / 2 + 0.5) * cellWidth - cellWidth / 2
  local posY = 0
  if #ctrl.model:getItemDataTbl() >= ctrl.maxLine then
    posX = index % ctrl.maxLine * cellWidth
  end
  return posX, posY, cellWidth, cellHeight
end

function LuckSquareGetRewardRewardList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function LuckSquareGetRewardCtrl:CloseBtn_OnClick()
  local data = self.model:GetIncomingParam()
  if data.callback then
    data.callback()
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function LuckSquareGetRewardCtrl:AgainBtn_OnClick()
  LuckSquare_ReportEvent("LUCK_BOX_REWARD", "again_button", "click")
  if gIsDailyPageLuckySquareNodeValid() then
    GetInst("eventMgr"):dispatch(GameEnum.eEvent.eStartGameLuckySquare)
  else
    LuckSquarePlayBtn_OnClick()
  end
end

return LuckSquareGetRewardCtrl
