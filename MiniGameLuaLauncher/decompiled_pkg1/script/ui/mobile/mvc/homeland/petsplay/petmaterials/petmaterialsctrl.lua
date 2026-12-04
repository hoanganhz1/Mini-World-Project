local PetMaterialsCtrl = Class("PetMaterialsCtrl", ClassList.UIBaseCtrl)

function PetMaterialsCtrl:Create(param)
  return ClassList.PetMaterialsCtrl.new(param)
end

function PetMaterialsCtrl:Init(param)
  self.define.Title = {
    [1] = {
      title = GetS(41348)
    },
    [2] = {
      title = GetS(41294)
    }
  }
  self.define.DescColor = {
    101,
    116,
    118
  }
  self.define.CurSelectPropsIndex = 1
  self.define.LastSelectPropsIndex = 0
  self.define.GridCount = 24
end

function PetMaterialsCtrl:Start()
end

function PetMaterialsCtrl:Refresh()
  self:ShowUI()
end

function PetMaterialsCtrl:Reset()
  self:ResetData()
  self:ShowConfirmFrame(false, nil, nil, nil)
end

function PetMaterialsCtrl:ShowUI()
  self.define.MaterialsType = GetInst("PetPlayDataManager"):GetMaterialsType()
  local data
  if self.define.MaterialsType == 1 then
    data = GetInst("PetPlayDataManager"):GetCurPetGroomData()
  else
    data = GetInst("PetPlayDataManager"):GetExploreProp()
  end
  if data and next(data) then
    self.view:ShowUI(false)
    self.model:SetAllMaterialsData(data)
    self.view:RefreshMaterialsList()
    self.model:SetCurMaterialsData(self.define.CurSelectPropsIndex)
    local curData = self.model:GetCurMaterialsData()
    if curData then
      local petExploreTabData
      local PetExploreCtrl = GetInst("UIManager"):GetCtrl("PetExplore")
      if PetExploreCtrl then
        petExploreTabData = PetExploreCtrl.model:GetCurExploreTabData(PetExploreCtrl.define.CurTabIndex)
      end
      self.petExploreTabData = petExploreTabData
      self.view:ShowCurMaterialsInfo(curData, petExploreTabData)
    end
  else
    self.view:ShowUI(true)
  end
end

function PetMaterialsCtrl:ResetData()
  self.define.CurSelectPropsIndex = 1
  self.define.LastSelectPropsIndex = 0
end

function PetMaterialsCtrl:CloseBtn_OnClick()
  self.view:ShowMaterialsInfo(false)
  self:ResetData()
  GetInst("UIManager"):Close(self.define.uiName)
  if self.define.MaterialsType == 1 then
    GetInst("UIManager"):Open("PetNest")
  end
end

function PetMaterialsCtrl:PetMaterialsBtn_OnClick(btnObj)
  local btn = this or btnObj
  local id = btn:GetClientID()
  local index = id + 1
  if index == self.define.CurSelectPropsIndex then
    return
  end
  self.model:SetCurMaterialsData(index)
  local curData = self.model:GetCurMaterialsData()
  if curData and next(curData) then
    if self.define.MaterialsType == 2 then
      self.view:SetSureBtnEnable(curData and next(curData) and curData.isHave)
    end
    self.define.LastSelectPropsIndex = self.define.CurSelectPropsIndex
    self.define.CurSelectPropsIndex = index
    self.view:UpdateSelectState(this, index)
    self.view:ShowCurMaterialsInfo(curData)
  end
end

function PetMaterialsCtrl:SureBtn_OnClick()
  local curData = self.model:GetCurMaterialsData()
  if curData and next(curData) then
    if self.define.MaterialsType == 1 then
      self.view:ShowMaterialsInfo(false)
      self:ResetData()
      GetInst("PetPlayDataManager"):SetGroomItemData(curData)
      GetInst("UIManager"):Close(self.define.uiName)
      GetInst("UIManager"):GetCtrl("PetNest"):UpdateGroomAddMaterials(curData)
    else
    end
  elseif self.define.MaterialsType == 1 then
    ShowGameTipsWithoutFilter(GetS(41691), 3)
  else
    self.view:ShowMaterialsInfo(false)
    self:ResetData()
    GetInst("UIManager"):Close(self.define.uiName)
  end
  if self.define.MaterialsType == 2 then
    local str = GetS(41628)
    if curData and next(curData) then
      if curData and curData.isHave ~= true then
        ShowGameTipsWithoutFilter(GetS(41646))
        return
      end
      local mapSkill = 0
      local isOk = false
      local isNeedShowConfirmFrame = true
      local itemid = curData.item_id or 0
      local petSkill = 0
      local homeDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemid)
      if homeDef and homeDef.Function1_val1 then
        petSkill = tonumber(homeDef.Function1_val1) or 0
      end
      if self.petExploreTabData then
        mapSkill = tonumber(self.petExploreTabData.specialSkill) or 0
        if 0 < mapSkill then
          local PetExplore = GetInst("UIManager"):GetCtrl("PetExplore")
          if PetExplore and PetExplore.model:isMapNeedOk() then
            isOk = true
            isNeedShowConfirmFrame = true
          else
            isOk = petSkill == mapSkill
            if isOk then
              isNeedShowConfirmFrame = false
            end
          end
        else
          isOk = true
        end
      else
        isOk = true
      end
      if isOk then
        str = GetS(41629)
      end
      if isNeedShowConfirmFrame then
        self:ShowConfirmFrame(true, str, function()
          if isOk then
            GetInst("UIManager"):GetCtrl("PetExplore"):UpdateExploreAddProps(curData)
          end
          GetInst("UIManager"):Close(self.define.uiName)
        end, function()
          GetInst("UIManager"):Close(self.define.uiName)
        end)
      else
        if isOk then
          GetInst("UIManager"):GetCtrl("PetExplore"):UpdateExploreAddProps(curData)
        end
        GetInst("UIManager"):Close(self.define.uiName)
      end
    else
      self:ShowConfirmFrame(false, nil, nil, nil)
      GetInst("UIManager"):Close(self.define.uiName)
    end
  end
end

function PetMaterialsCtrl:TableCellAtIndex(index)
  local data = self.model:GetAllMaterialsData()
  return self.view:TableCellAtIndex(data, index)
end

function PetMaterialsCtrl:NumberOfCellsInTableView()
  local count = self.model:GetAllMaterialsCount()
  if count < self.define.GridCount then
    count = self.define.GridCount
  end
  return self.view:NumberOfCellsInTableView(count)
end

function PetMaterialsCtrl:TableCellSizeForIndex(index)
  return self.view:TableCellSizeForIndex(index)
end

function PetMaterialsCtrl:TableCellWillRecycle(cell)
  if cell then
    cell:Hide()
  end
end

function PetMaterialsCtrl:ShowConfirmFrame(isShow, str, confirmFunc, cancelFunc)
  self.view:ShowConfrimFrame({isShow = isShow, desc = str})
  self.confirmFunc = confirmFunc
  self.cancelFunc = cancelFunc
end

function PetMaterialsCtrl:ConfirmFrameSureBtn_OnClick()
  if self.confirmFunc then
    self.confirmFunc()
  end
  self:ShowConfirmFrame(false, nil, nil, nil)
end

function PetMaterialsCtrl:ConfirmFrameCloseBtn_OnClick()
  self:ShowConfirmFrame(false, nil, nil, nil)
end

function PetMaterialsCtrl:ConfirmFrameCancelBtn_OnClick()
  if self.cancelFunc then
    self.cancelFunc()
  end
  self:ShowConfirmFrame(false, nil, nil, nil)
end
