local UnlockCraftItemCtrl = Class("UnlockCraftItemCtrl", ClassList.UIBaseCtrl)

function UnlockCraftItemCtrl:Create(param)
  return ClassList.UnlockCraftItemCtrl.new(param)
end

function UnlockCraftItemCtrl:Init(param)
  self.define.defaultText = "default"
  self.define.selectTypeEnum = {
    none = 0,
    type1 = 1,
    type2 = 2
  }
end

function UnlockCraftItemCtrl:Start()
  UITemplateBaseFuncMgr:registerFunc("UnlockCraftItemCloseBtn", function()
    GetInst("UIManager"):Close(self.define.uiName)
    if self.model:GetIncomingParam().callback then
      self.model:GetIncomingParam().callback()
    end
  end)
end

function UnlockCraftItemCtrl:Refresh()
  local itemID = self.model:GetIncomingParam().itemID
  local cnt = CraftHelper:UpdateSameCraftItemIDBackpack(CurMainPlayer, itemID)
  self.model:SetShowCnt(cnt)
  self.view:UpdateListview(cnt)
end

function UnlockCraftItemCtrl:Reset()
end

function UnlockCraftItemCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function UnlockCraftItemCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function UnlockCraftItemCtrl:UnlockCraftItemCtrlNormalProductBox_numberOfCellsInTableView(tableView)
  return self.model:GetShowCnt()
end

function UnlockCraftItemCtrl:UnlockCraftItemCtrlNormalProductBox_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, 7)
  return 65 + colidx * 100, 20, 100, 100
end

function UnlockCraftItemCtrl:UnlockCraftItemCtrlNormalProductBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function UnlockCraftItemCtrl:UnlockCraftItemCtrlNormalProductBox_tableCellAtIndex(tableView, index)
  return self.view:UpdateListview_UI(index, COMMON_PRODUCT_LIST_INDEX, selectIndex)
end

function UnlockCraftItemNormalProductBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("UnlockCraftItem"):UnlockCraftItemCtrlNormalProductBox_tableCellAtIndex(tableView, index)
end

function UnlockCraftItemNormalProductBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("UnlockCraftItem"):UnlockCraftItemCtrlNormalProductBox_numberOfCellsInTableView(tableView)
end

function UnlockCraftItemNormalProductBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("UnlockCraftItem"):UnlockCraftItemCtrlNormalProductBox_tableCellSizeForIndex(tableView, index)
end

function UnlockCraftItemNormalProductBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("UnlockCraftItem"):UnlockCraftItemCtrlNormalProductBox_tableCellWillRecycle(tableView, cell)
end
