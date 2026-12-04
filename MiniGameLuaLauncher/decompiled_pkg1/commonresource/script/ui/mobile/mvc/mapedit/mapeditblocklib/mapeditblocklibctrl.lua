local MapEditBlockLibCtrl = Class("MapEditBlockLibCtrl", ClassList.UIBaseCtrl)

function MapEditBlockLibCtrl:Create(param)
  print("MapEditBlockLibCtrl:Create:")
  return ClassList.MapEditBlockLibCtrl.new(param)
end

function MapEditBlockLibCtrl:Init(param)
  print("MapEditBlockLibCtrl:Init:")
end

function MapEditBlockLibCtrl:Start()
end

function MapEditBlockLibCtrl:Reset()
  self.view:Reset()
end

function MapEditBlockLibCtrl:Refresh()
  print("MapEditBlockLibCtrl:Refresh():")
  local LibraryType = 1
  local param = self.model:GetIncomingParam()
  if LibraryType and 0 < LibraryType then
    local Library = self.model:SelectLibraryByType(LibraryType)
    local titleName = self.model:GetTitle(param.isReplaceBlock)
    local isOnlyFillAtmosphere = self.model:GetIsOnlyFillAtmosphere()
    self.view:UpdateLibraryData(Library, LibraryType)
    self.view:UpdateTitle(titleName)
    self.view:UpdateView(param.isReplaceBlock)
    self:TabBtnClicked(1)
    self.view:SetOkBtnStat(false)
    if param.isReplaceBlock then
      local num = MapEditManager:GetCurAreaBlockNum()
      if 0 < num then
        self.view:UpdateReplaceBlock()
        local bockId = MapEditManager:GetCurAreaBlockIdByIndex(0)
        self.model:UpadeReplaceBlockIds(bockId, true)
      end
    end
    if param.isTick then
      self.view:UpdateTickView(isOnlyFillAtmosphere, GetS(25020))
      self.view:ShowTickView(true)
    else
      self.view:ShowTickView(false)
    end
  end
end

function MapEditBlockLibCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function MapEditBlockLibCtrl:OKBtnClicked()
  local ID = self.model:GetCurSelectID()
  local IsFillAtmosphere = self.model:GetIsOnlyFillAtmosphere()
  local placeBlockIds = self.model:GetReplaceBlockIds()
  local param = self.model:GetIncomingParam()
  local callback = param.callback
  callback(ID, placeBlockIds, IsFillAtmosphere)
  self:CloseBtnClicked()
  self.model:ClearReplaceBlockIds()
end

function MapEditBlockLibCtrl:TickBtnClicked()
  local curIsFillAtmosphere = self.model:GetIsOnlyFillAtmosphere()
  self.model:SetIsOnlyFillAtmosphere(not curIsFillAtmosphere)
  self.view:UpdateTickView(not curIsFillAtmosphere)
end

function MapEditBlockLibCtrl:TabBtnClicked(index)
  local index = index or this:GetClientID()
  self.model:SetClass(index)
  self.view:UpdateTabBtnState(index)
  self.view:UpdatePartListView()
  self.view:UpdateListState(0)
  self.view:SetOkBtnStat(false)
end

function MapEditBlockLibCtrl:CellBtnClicked()
  print("MapEditBlockLibCtrl:CellBtnClicked:")
  local index = this:GetClientID() + 1
  if self.view:UpdateListState(index) then
    self.view:SetOkBtnStat(true)
    self.model:SetCurSelectID(index)
  end
end

function MapEditBlockLibCtrl:SelectBtnClicked()
  print("MapEditBlockLibCtrl:CellBtnClicked:")
  local index = this:GetClientID()
  local bockId = MapEditManager:GetCurAreaBlockIdByIndex(index - 1)
  local isSelect = self.view:UpdateSelectListState(index)
  local placeBlockIds = self.model:GetReplaceBlockIds()
  if not isSelect and #placeBlockIds == 1 then
    self.view:UpdateSelectListState(index)
    return
  end
  self.model:UpadeReplaceBlockIds(bockId, isSelect)
end

function MapEditBlockLibCtrl:UpdateBlockCell(blockIndex)
  local tabIndex = self.model:GetClass()
  return self.view:UpdateBlockCell(tabIndex, blockIndex)
end

function MapEditBlockLibCtrl:GetBlockCellCount()
  local tabIndex = self.model:GetClass()
  return #self.view.curLibrary.Class[tabIndex].defList
end

function MapEditBlockLibCtrl:GetBlockCellSize(blockIndex)
  local def = {}
  local cellIndex = math.mod(blockIndex, self.view.row)
  def.width = self.view.blockListView:GetRealWidth2()
  def.offsetX = 84
  def.offsetY = 0
  def.cellWidth = 84
  def.cellHeight = 84
  def.startOffsetX = 0
  if self.view.row == 6 then
    def.startOffsetX = 17
  end
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end
