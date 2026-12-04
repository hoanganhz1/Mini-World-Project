local NewBattlePassExchangeCtrl = Class("NewBattlePassExchangeCtrl", ClassList.UIBaseCtrl)

function NewBattlePassExchangeCtrl:Create(param)
  return ClassList.NewBattlePassExchangeCtrl.new(param)
end

function NewBattlePassExchangeCtrl:Init(param)
  self.define.ListViewDefine = {
    cellWidth = 140,
    cellHeight = 190,
    width = 647,
    height = 474,
    row = 3,
    column = 4,
    template = "NewBattlePass_ExChangeBtnTemplate",
    listName = "NewBattlePassExchangeList"
  }
  self.define.ProgressDefine = {
    lightColor = {
      r = 84,
      g = 201,
      b = 255
    },
    darkColor = {
      r = 39,
      g = 89,
      b = 158
    },
    quality = {
      [1] = {
        width = 90,
        height = 84,
        icon = "green"
      },
      [2] = {
        width = 111,
        height = 97,
        icon = "bule"
      },
      [3] = {
        width = 90,
        height = 84,
        icon = "purple"
      },
      [4] = {
        width = 111,
        height = 97,
        icon = "golden"
      }
    }
  }
  self.enableEscapeClose = true
end

function NewBattlePassExchangeCtrl:Start()
end

function NewBattlePassExchangeCtrl:Refresh()
  self.model:Refresh()
  GetInst("NewBattlePassService"):GetBPPlayerExchangeInfo()
  local BPDataMgr = GetInst("NewBattlePassDataManager")
  standReportEvent("55", "NEW_BP_EXCHANGE", "-", "view", {
    standby1 = BPDataMgr:GetBPPlayerScore()
  })
  local exchangeData = self.model:GetExchangeData()
  for i = 1, #exchangeData do
    local reportData = {
      standby1 = exchangeData[i].GoodsItem,
      standby2 = exchangeData[i].Count,
      standby3 = exchangeData[i].Price,
      slot = exchangeData[i].GoodId
    }
    standReportEvent("55", "NEW_BP_EXCHANGE", "PropButton", "view", reportData)
    standReportEvent("55", "NEW_BP_EXCHANGE", "Exchange", "view", reportData)
  end
end

function NewBattlePassExchangeCtrl:Reset()
end

function NewBattlePassExchangeList_tableCellAtIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("NewBattlePassExchange")
  local def = ctrl.define.ListViewDefine
  local cell, uiidx = tableView:dequeueCell(0, def.template)
  if not cell then
    local itemName = table.concat({
      def.listName,
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, def.template, def.listName)
  end
  cell:Show()
  index = index + 1
  local exchangeData = ctrl.model:GetExchangeData()
  if exchangeData and exchangeData[index] then
    ctrl.view:ResetCellData(cell, exchangeData[index], index)
    local lastRewardInfo = ctrl.model:GetSelectRewardInfo()
    if not lastRewardInfo and index == 1 then
      ctrl:SelectRewardLogic(index, cell, exchangeData[index])
    end
  end
  return cell
end

function NewBattlePassExchangeList_numberOfCellsInTableView(tableView)
  local ctrl = GetInst("UIManager"):GetCtrl("NewBattlePassExchange")
  local exchangeData = ctrl.model:GetExchangeData()
  return exchangeData and #exchangeData or 0
end

function NewBattlePassExchangeList_tableCellSizeForIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("NewBattlePassExchange")
  local def = ctrl.define.ListViewDefine
  local posX = (def.cellWidth + 22) * (index % def.column)
  return posX, 26, def.cellWidth, def.cellHeight
end

function NewBattlePassExchangeList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function NewBattlePassExchangeCtrl:SelectRewardLogic(index, cell, exchangeData)
  if index and cell and exchangeData then
    local lastRewardInfo = self.model:GetSelectRewardInfo()
    if lastRewardInfo and lastRewardInfo.index == index then
      return
    end
    if lastRewardInfo and lastRewardInfo.cell then
      self.view:UpdateCellSelectStatus(lastRewardInfo.cell, true)
    end
    self.model:SetSelectRewardInfo(index, cell)
    self.view:UpdateCellSelectStatus(cell, false)
    NewBattlePass_ShowRewardInfo(1, exchangeData)
  end
end

function NewBattlePassExchangeCtrl:SelectBtn_OnClick()
  local str = this:GetClientString() or ""
  local index = tonumber(str) or 0
  local exchangeData = self.model:GetExchangeData()
  if exchangeData and exchangeData[index] then
    local reportData = {
      standby1 = exchangeData[index].GoodsItem,
      standby2 = exchangeData[index].Count,
      standby3 = exchangeData[index].Price,
      slot = exchangeData[index].GoodId
    }
    standReportEvent("55", "NEW_BP_EXCHANGE", "PropButton", "click", reportData)
    self:SelectRewardLogic(index, this, exchangeData[index])
  end
end

function NewBattlePassExchangeCtrl:ExchangeBtn_OnClick()
  local str = this:GetClientString() or ""
  local index = tonumber(str) or 0
  local exchangeData = self.model:GetExchangeData()
  if exchangeData and exchangeData[index] then
    local reportData = {
      standby1 = exchangeData[index].GoodsItem,
      standby2 = exchangeData[index].Count,
      standby3 = exchangeData[index].Price,
      slot = exchangeData[index].GoodId
    }
    standReportEvent("55", "NEW_BP_EXCHANGE", "Exchange", "click", reportData)
    self:SelectRewardLogic(index, this:GetParentFrame(), exchangeData[index])
    local goodId = exchangeData[index].GoodId
    local itemId = exchangeData[index].GoodsItem
    local itemNum = exchangeData[index].Count
    local needScore = exchangeData[index].Price
    local BPDataMgr = GetInst("NewBattlePassDataManager")
    if needScore > BPDataMgr:GetBPPlayerScore() then
      ShowGameTipsWithoutFilter(GetS(70443))
      standReportEvent("55", "NEW_BP_EXCHANGE", "Exchange", "purchase_failed", reportData)
    elseif not BPDataMgr:IsBPPlayerHaveCard() and exchangeData[index].IsPay == 1 then
      ShowGameTipsWithoutFilter(GetS(70440))
      standReportEvent("55", "NEW_BP_EXCHANGE", "Exchange", "purchase_failed", reportData)
    else
      local count = GetInst("NewBattlePassDataManager"):GetBPPlayerExchangeState(goodId)
      if 0 < exchangeData[index].LimitCount and count >= exchangeData[index].LimitCount then
        if exchangeData[index].Limit == 1 then
          ShowGameTipsWithoutFilter(GetS(70441))
        elseif exchangeData[index].Limit == 2 then
          ShowGameTipsWithoutFilter(GetS(70442))
        end
        standReportEvent("55", "NEW_BP_EXCHANGE", "Exchange", "purchase_failed", reportData)
      else
        GetInst("NewBattlePassService"):GetBPPlayerExchange(goodId, itemId, itemNum, needScore)
      end
    end
  end
end

function NewBattlePassExchangeCtrl:ExchangeSuccessCallBack()
  local lastRewardInfo = self.model:GetSelectRewardInfo()
  if lastRewardInfo and lastRewardInfo.index then
    self.view:Refresh()
    local index = lastRewardInfo.index
    local exchangeData = self.model:GetExchangeData()
    if exchangeData and exchangeData[index] then
      local itemId = exchangeData[index].GoodsItem
      local itemNum = exchangeData[index].Count
      GetInst("UIManager"):Open("NewBPAward", {
        bAddReward = false,
        LevelReward = {
          {ItemId = itemId, ItemNum = itemNum}
        }
      })
    end
  end
end

function NewBattlePassExchangeCtrl:onEscapeClose()
  GetInst("UIManager"):GetCtrl("NewBattlePass"):CloseBtn_OnClick()
end
