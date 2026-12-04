local FoodSelectCtrl = Class("FoodSelectCtrl", ClassList.UIBaseCtrl)

function FoodSelectCtrl:Create(param)
  return ClassList.FoodSelectCtrl.new(param)
end

function FoodSelectCtrl:Init(param)
  self.define.listViewDef = {
    listWidth = 553,
    listHeight = 434,
    cellWidth = 527,
    cellHeight = 113,
    cellTemplate = "FoodSelectBtnTemplate",
    listViewName = "FoodSelectListView"
  }
end

function FoodSelectCtrl:Refresh()
end

function FoodSelectCtrl:Reset()
  self.model:Reset()
  self.view:Reset()
end

function FoodSelectCtrl:ShowUI(Maxbear_load, foodDataInfo, curFoodData, isModify)
  if foodDataInfo and 0 < #foodDataInfo then
    self.model:SetFoodDataInfo(foodDataInfo)
    self.model:SetCurFoodData(curFoodData)
    self.model:SetPetMaxLoad(Maxbear_load)
    self.define.IsModify = isModify
    self.view:ShowUI(false)
    local weight = self:GetFoodWeight()
    local petMaxLoad = self.model:GetPetMaxLoad()
    self.view:ShowTotalWeightUI(weight, Maxbear_load)
    self.view:RefreshList()
  else
    self.view:ShowUI(true)
  end
end

function FoodSelectCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

function FoodSelectCtrl:ConfirmBtn_OnClick()
  local data = self.model:GetCurFoodData()
  if data then
    local weight = self:GetFoodWeight(data)
    local petMaxLoad = self.model:GetPetMaxLoad()
    if weight > petMaxLoad then
      ShowGameTipsWithoutFilter(GetS(41688))
      return
    end
    local PetExploreCtrl = GetInst("UIManager"):GetCtrl("PetExplore")
    if PetExploreCtrl then
      PetExploreCtrl:UpdateFoodList(data)
      PetExploreCtrl:CheckCanAddStartBtnEffect()
    end
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function FoodSelectCtrl:Edit_OnFocusLost()
  local cell = this:GetParentFrame()
  local index = cell:GetClientID()
  local data = self.model:GetFoodDataInfo()
  local selectedFoodData = self.model:GetCurFoodData()
  if selectedFoodData then
    local num = tonumber(this:GetText() or "0") or 0
    if 0 < num and num <= selectedFoodData.maxNum then
      local sid = data[index + 1].goods_id or data[index + 1].sid
      local state = self:GetFoodCellState(sid, selectedFoodData)
      if 2 < state then
        return
      end
      selectedFoodData.num = num
      self.model:SetCurFoodData(selectedFoodData)
      self.view:ResetCellData(cell, data[index + 1], state, selectedFoodData)
      local petMaxLoad = self.model:GetPetMaxLoad()
      local weight = self:GetFoodWeight(selectedFoodData)
      self.view:ShowTotalWeightUI(weight, petMaxLoad)
    elseif num > selectedFoodData.maxNum then
      this:SetText(selectedFoodData.num)
    elseif num < 1 then
      this:SetText(selectedFoodData.num)
    end
  end
end

function FoodSelectCtrl:SubtractBtnClicked()
  local cell = this:GetParentFrame()
  local index = cell:GetClientID()
  local data = self.model:GetFoodDataInfo()
  local selectedFoodData = self.model:GetCurFoodData()
  if selectedFoodData and selectedFoodData.num > 1 then
    selectedFoodData.num = selectedFoodData.num - 1
    self.model:SetCurFoodData(selectedFoodData)
    local sid = data[index + 1].goods_id or data[index + 1].sid
    local state = self:GetFoodCellState(sid, selectedFoodData)
    self.view:ResetCellData(cell, data[index + 1], state, selectedFoodData)
    local petMaxLoad = self.model:GetPetMaxLoad()
    local weight = self:GetFoodWeight(selectedFoodData)
    self.view:ShowTotalWeightUI(weight, petMaxLoad)
  else
    this:Disable(true)
  end
end

function FoodSelectCtrl:AddBtnClicked()
  local cell = this:GetParentFrame()
  local index = cell:GetClientID()
  local data = self.model:GetFoodDataInfo()
  local selectedFoodData = self.model:GetCurFoodData()
  if selectedFoodData and selectedFoodData.num < selectedFoodData.maxNum then
    selectedFoodData.num = selectedFoodData.num + 1
    self.model:SetCurFoodData(selectedFoodData)
    local sid = data[index + 1].goods_id or data[index + 1].sid
    local state = self:GetFoodCellState(sid, selectedFoodData)
    self.view:ResetCellData(cell, data[index + 1], state, selectedFoodData)
    local petMaxLoad = self.model:GetPetMaxLoad()
    local weight = self:GetFoodWeight(selectedFoodData)
    self.view:ShowTotalWeightUI(weight, petMaxLoad)
  else
    this:Disable(true)
  end
end

function FoodSelectCtrl:PetItemClick()
  local index = this:GetClientID()
  local curFoodData = self.model:GetFoodDataInfoByIndex(index + 1)
  if curFoodData then
    local sid = curFoodData.goods_id or curFoodData.sid
    local curId = curFoodData.id or curFoodData.item_id
    local lastSelectdData = self.model:GetCurFoodData()
    if lastSelectdData then
      local lastSid = lastSelectdData.sid
      if sid == lastSid then
        return
      end
    end
    local data = {
      id = curId,
      sid = sid,
      num = 1,
      maxNum = curFoodData.num
    }
    local state = self:GetFoodCellState(sid, data)
    if 2 < state then
      return
    end
    self.model:SetCurFoodData(data)
    self.view:ShowSelectedState(this, sid, state, data)
    local petMaxLoad = self.model:GetPetMaxLoad()
    local weight = self:GetFoodWeight(data)
    self.view:ShowTotalWeightUI(weight, petMaxLoad)
  end
end

function FoodSelectCtrl:GetFoodWeight(data)
  local weight = 0
  local petMaxLoad = self.model:GetPetMaxLoad()
  local PetExploreCtrl = GetInst("UIManager"):GetCtrl("PetExplore")
  if PetExploreCtrl and PetExploreCtrl.model then
    weight = PetExploreCtrl.model:GetSelectedFoodTotalWeight(data)
  end
  return weight
end

function FoodSelectCtrl:GetExploreFoodDataById(sid)
  local PetExploreCtrl = GetInst("UIManager"):GetCtrl("PetExplore")
  if PetExploreCtrl and PetExploreCtrl.model then
    return PetExploreCtrl.model:GetExploreFoodDataById(sid)
  end
  return nil
end

function FoodSelectCtrl:GetFoodCellState(sid, selectedPetData)
  local isInFoodList = false
  if self:GetExploreFoodDataById(sid) then
    isInFoodList = true
  end
  local state = 1
  if self.define.IsModify then
    if not isInFoodList then
      state = 4
    else
      local curData = self.model:GetCurFoodData()
      if curData and curData.sid == sid then
        state = 1
      else
        state = 3
      end
    end
  elseif isInFoodList then
    state = 3
  elseif not selectedPetData or selectedPetData.sid ~= sid then
    state = 2
  end
  return state
end

function FoodSelectListView_tableCellAtIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("FoodSelect")
  local data = ctrl.model:GetFoodDataInfo()
  local curFoodData = ctrl.model:GetCurFoodData()
  local def = ctrl.define.listViewDef
  local cell, uiidx = tableView:dequeueCell(0, def.cellTemplate)
  local itemName = tableView:GetName()
  cell = cell or UIFrameMgr:CreateFrameByTemplate("Button", itemName .. "Item" .. uiidx, def.cellTemplate, def.listViewName)
  cell:Show()
  local sid = data[index + 1].goods or data[index + 1].sid
  local selectedData = ctrl:GetExploreFoodDataById(sid)
  local state = ctrl:GetFoodCellState(sid, curFoodData)
  ctrl.view:ResetCellData(cell, data[index + 1], state, selectedData)
  return cell
end

function FoodSelectListView_numberOfCellsInTableView(tableView)
  local ctrl = GetInst("UIManager"):GetCtrl("FoodSelect")
  local dataInfo = ctrl.model:GetFoodDataInfo()
  return #dataInfo
end

function FoodSelectListView_tableCellSizeForIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("FoodSelect")
  local def = ctrl.define.listViewDef
  return 13, 13, def.cellWidth, def.cellHeight
end

function FoodSelectListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
