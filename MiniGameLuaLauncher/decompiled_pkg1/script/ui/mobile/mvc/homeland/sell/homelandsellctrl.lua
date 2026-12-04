local HomelandSellCtrl = Class("HomelandSellCtrl", ClassList.UIBaseCtrl)

function HomelandSellCtrl:Create(param)
  return ClassList.HomelandSellCtrl.new(param)
end

function HomelandSellCtrl:Init(param)
  self.define.boxColumn = 5
  self.define.limitMinSellNum = 1
  self.refreshBackpack = false
  self.define.TypeIndex_Block = 1
  self.define.TypeIndex_Furniture = 2
end

function HomelandSellCtrl:Start()
end

function HomelandSellCtrl:Refresh()
  self.refreshBackpack = false
  local param = self.model:GetIncomingParam() or {}
  self:RefreshPanel(param.goods or {})
  local typeIndex = param.typeIndex or self.define.TypeIndex_Block
  local subTypeIndex = param.subTypeIndex or 1
  local cID = ""
  if typeIndex == self.define.TypeIndex_Block then
    cID = "MINI_MY_HOMELAND_EDIT_BAG_SELL"
  elseif typeIndex == self.define.TypeIndex_Furniture then
    cID = "MINI_MY_HOMELAND_EDIT_BAG_SELL_2"
  end
  if cID ~= "" then
    standReportEvent("622", cID, "All_Select", "view", {standby1 = subTypeIndex})
    standReportEvent("622", cID, "All_Cancel", "view", {standby1 = subTypeIndex})
    standReportEvent("622", cID, "Sell", "view", {standby1 = subTypeIndex})
  end
end

function HomelandSellCtrl:RefreshPanel(data)
  self.model:SetByKey("curData", data)
  local tmpSelectList = {}
  for k, v in ipairs(data or {}) do
    table.insert(tmpSelectList, {
      select = false,
      selectNum = v.num,
      sid = v.sid,
      id = v.id
    })
  end
  self.model:SetByKey("selectedList", tmpSelectList)
  self.view:InitListViewFrame(data)
  self.model:SetByKey("priceNum", 0)
  self.view:UpdatePriceNum(0)
end

function HomelandSellCtrl:Reset()
  self.model:Reset()
end

function HomelandSellCtrl:CloseBtnClicked()
  if self.refreshBackpack then
    GetInst("UIManager"):GetCtrl("HomelandBackpack"):DoSubTypeSelect()
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function HomelandSellCtrl:AllBtn_OnClick()
  local goods = self.model:GetByKey("curData") or {}
  local selectList = self.model:GetByKey("selectedList")
  local num = 0
  for i, v in ipairs(goods) do
    if not selectList[i] then
      selectList[i] = {}
    end
    selectList[i].select = true
    selectList[i].selectNum = v.num
    local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", v.id)
    if homeItemDef then
      num = num + homeItemDef.SellNum * v.num
    end
    local cellIndex = i - 1
    local partCell = self.view:GetPartCellAtIndex(cellIndex)
    if partCell then
      local partCellName = partCell:GetName()
      self.view:UpdateItemSelectTick_UI(selectList[i], partCellName)
      self.view:UpdateSelectNum(cellIndex, selectList[i].selectNum)
    end
  end
  self.model:SetByKey("priceNum", num)
  self.view:UpdatePriceNum(num)
  local param = self.model:GetIncomingParam() or {}
  local typeIndex = param.typeIndex or self.define.TypeIndex_Block
  local subTypeIndex = param.subTypeIndex or 1
  local cID = ""
  if typeIndex == self.define.TypeIndex_Block then
    cID = "MINI_MY_HOMELAND_EDIT_BAG_SELL"
  elseif typeIndex == self.define.TypeIndex_Furniture then
    cID = "MINI_MY_HOMELAND_EDIT_BAG_SELL_2"
  end
  if cID ~= "" then
    standReportEvent("622", cID, "All_Select", "click", {standby1 = subTypeIndex})
  end
end

function HomelandSellCtrl:AllCancelBtn_OnClick()
  local goods = self.model:GetByKey("curData") or {}
  local selectList = self.model:GetByKey("selectedList")
  for i, v in ipairs(goods) do
    if not selectList[i] then
      selectList[i] = {}
    end
    selectList[i].select = false
    selectList[i].selectNum = v.num
    local cellIndex = i - 1
    local partCell = self.view:GetPartCellAtIndex(cellIndex)
    if partCell then
      local partCellName = partCell:GetName()
      self.view:UpdateItemSelectTick_UI(selectList[i], partCellName)
    end
  end
  self.model:SetByKey("priceNum", 0)
  self.view:UpdatePriceNum(0)
  local param = self.model:GetIncomingParam() or {}
  local typeIndex = param.typeIndex or self.define.TypeIndex_Block
  local subTypeIndex = param.subTypeIndex or 1
  local cID = ""
  if typeIndex == self.define.TypeIndex_Block then
    cID = "MINI_MY_HOMELAND_EDIT_BAG_SELL"
  elseif typeIndex == self.define.TypeIndex_Furniture then
    cID = "MINI_MY_HOMELAND_EDIT_BAG_SELL_2"
  end
  if cID ~= "" then
    standReportEvent("622", cID, "All_Cancel", "click", {standby1 = subTypeIndex})
  end
end

function HomelandSellCtrl:SellBtn_OnClick()
  local selectList = self.model:GetByKey("selectedList")
  local items = {}
  for k, v in pairs(selectList or {}) do
    if v.select then
      table.insert(items, {
        sid = v.sid,
        num = v.selectNum,
        id = v.id
      })
    end
  end
  if not items or not next(items) then
    ShowGameTips(GetS(41560))
    return
  end
  
  local function callback(ret, userdata)
    ShowGameTips(GetS(41489))
    self.refreshBackpack = true
    GetInst("UIManager"):GetCtrl("HomelandBackpack"):UpdateManorCoin()
    local data = GetInst("UIManager"):GetCtrl("HomelandBackpack"):GetSellGoods()
    self:RefreshPanel(data)
  end
  
  local param = self.model:GetIncomingParam() or {}
  local typeIndex = param.typeIndex or self.define.TypeIndex_Block
  local subTypeIndex = param.subTypeIndex or 1
  local cID = ""
  if typeIndex == self.define.TypeIndex_Block then
    cID = "MINI_MY_HOMELAND_EDIT_BAG_SELL"
  elseif typeIndex == self.define.TypeIndex_Furniture then
    cID = "MINI_MY_HOMELAND_EDIT_BAG_SELL_2"
  end
  if cID ~= "" then
    local items_list = ""
    local homeCoinNum = 0
    for k, v in pairs(items or {}) do
      if items_list == "" then
        items_list = v.id .. "_" .. v.num
      else
        items_list = items_list .. ";" .. v.id .. "_" .. v.num
      end
    end
    standReportEvent("622", cID, "Sell", "click", {
      standby1 = subTypeIndex,
      standby2 = items_list,
      standby3 = tostring(self.model:GetByKey("priceNum"))
    })
  end
  GetInst("HomeLandService"):ReqSellGoods(items, callback)
end

function HomelandSellCtrl:OnSelectClicked(parent)
  local parentname = parent:GetName()
  local index = parent:GetClientID() + 1
  local selectList = self.model:GetByKey("selectedList")
  local priceNum = self.model:GetByKey("priceNum")
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", selectList[index].id)
  if selectList[index].select then
    selectList[index].select = false
    priceNum = priceNum - homeItemDef.SellNum * selectList[index].selectNum
  else
    selectList[index].select = true
    selectList[index].selectNum = self.view:GetSelectNum(index - 1)
    priceNum = priceNum + homeItemDef.SellNum * selectList[index].selectNum
  end
  self.model:SetByKey("selectedList", selectList)
  self.view:UpdateItemSelectTick_UI(selectList[index], parentname)
  self.model:SetByKey("priceNum", priceNum)
  self.view:UpdatePriceNum(priceNum)
end

function HomelandSellCtrl:SellItemSelectClicked()
  local parent = this:GetParentFrame()
  self:OnSelectClicked(parent)
end

function HomelandSellCtrl:SellItemBtnClicked()
  self:OnSelectClicked(this)
end

function HomelandSellCtrl:ChangeTotalPriceNum(index, num)
  local selectList = self.model:GetByKey("selectedList")
  if selectList[index + 1].select then
    local priceNum = self.model:GetByKey("priceNum")
    local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", selectList[index + 1].id)
    if homeItemDef then
      priceNum = priceNum + homeItemDef.SellNum * num
    end
    self.model:SetByKey("priceNum", priceNum)
    self.view:UpdatePriceNum(priceNum)
  end
end

function HomelandSellCtrl:SellItemNumEdit_OnFocusLost()
  local parent = this:GetParentFrame()
  local index = parent:GetClientID()
  local num = self.view:GetSelectNum(index)
  local selectList = self.model:GetByKey("selectedList")
  local goods = self.model:GetByKey("curData") or {}
  if goods[index + 1] and goods[index + 1].num and num > goods[index + 1].num then
    num = goods[index + 1].num
  end
  if num < self.define.limitMinSellNum then
    num = self.define.limitMinSellNum
  end
  self.view:UpdateSelectNum(index, num)
  local changeNum = num - selectList[index + 1].selectNum
  selectList[index + 1].selectNum = num
  self.model:SetByKey("selectedList", selectList)
  self:ChangeTotalPriceNum(index, changeNum)
end

function HomelandSellCtrl:DelBtn_OnClick()
  local parent = this:GetParentFrame()
  local index = parent:GetClientID()
  local num = self.view:GetSelectNum(index)
  num = num - 1
  if num < self.define.limitMinSellNum then
    self.view:UpdateSelectNum(index, self.define.limitMinSellNum)
    return
  end
  self.view:UpdateSelectNum(index, num)
  local selectList = self.model:GetByKey("selectedList")
  selectList[index + 1].selectNum = num
  self.model:SetByKey("selectedList", selectList)
  self:ChangeTotalPriceNum(index, -1)
end

function HomelandSellCtrl:AddBtn_OnClick()
  local parent = this:GetParentFrame()
  local index = parent:GetClientID()
  local num = self.view:GetSelectNum(index)
  num = num + 1
  local goods = self.model:GetByKey("curData") or {}
  if goods[index + 1] and goods[index + 1].num and num > goods[index + 1].num then
    self.view:UpdateSelectNum(index, goods[index + 1].num)
    return
  end
  self.view:UpdateSelectNum(index, num)
  local selectList = self.model:GetByKey("selectedList")
  selectList[index + 1].selectNum = num
  self.model:SetByKey("selectedList", selectList)
  self:ChangeTotalPriceNum(index, 1)
end

function HomelandSellCtrl:HomelandSellBox_tableCellAtIndex(tableView, index)
  local goods = self.model:GetByKey("curData") or {}
  local data = goods[index + 1] or {}
  local selectList = self.model:GetByKey("selectedList")
  return self.view:UpdatePartCell_UI(index, data, selectList[index + 1])
end

function HomelandSellCtrl:HomelandSellBox_numberOfCellsInTableView(tableView)
  local goods = self.model:GetByKey("curData") or {}
  return #(goods or {})
end

function HomelandSellCtrl:HomelandSellBox_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, self.define.boxColumn)
  return 10 + colidx * 194, 10, 146, 220
end

function HomelandSellCtrl:HomelandSellBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
