local ResourceCenterPluginPkgImportSelectCtrl = Class("ResourceCenterPluginPkgImportSelectCtrl", ClassList.UIBaseCtrl)

function ResourceCenterPluginPkgImportSelectCtrl:Create(param)
  return ClassList.ResourceCenterPluginPkgImportSelectCtrl.new(param)
end

function ResourceCenterPluginPkgImportSelectCtrl:Init(param)
  self.IsManage = false
  self.IsSearch = false
  self.define.SelectTypeName = {
    GetS(3820),
    GetS(418),
    GetS(419),
    GetS(20112)
  }
  self.define.SelectNum = 4
  self.define.MapTypeName = {
    GetS(418),
    GetS(419),
    GetS(3187),
    GetS(1053),
    GetS(3807),
    GetS(3806),
    GetS(413),
    "",
    "",
    "\229\189\149\229\131\143"
  }
  self.selectOwid = nil
  UITemplateBaseFuncMgr:registerFunc("ResourceCenterPluginPkgImportSelectCloseBtn", function()
    GetInst("UIManager"):Close("ResourceCenterPluginPkgImportSelect")
  end)
end

function ResourceCenterPluginPkgImportSelectCtrl:SelectClick()
  self.view:UpdateSelectContent(self.model:GetCurSelectType())
end

function ResourceCenterPluginPkgImportSelectCtrl:SelectItemClick(id)
  if this ~= nil and not id then
    id = this:GetClientID()
  end
  if self.view:UpdateSelectTop(id) == true then
    self.view:UpdateSelectContent(id, true)
    self.model:SetCurSelectType(id)
    self:RefreshList()
  end
end

function ResourceCenterPluginPkgImportSelectCtrl:SelectItemEnter()
  local id = 1
  if this ~= nil then
    id = this:GetClientID()
  end
  if id ~= self.model:GetCurSelectType() then
    self.view:SelectLeave(self.model:GetCurSelectType())
  end
  self.view:SelectEnter(id)
end

function ResourceCenterPluginPkgImportSelectCtrl:SelectItemLeave()
  if this ~= nil then
    id = this:GetClientID()
  end
  self.view:SelectLeave(id)
end

function ResourceCenterPluginPkgImportSelectCtrl:OnFocusLost()
  if GetClientInfo():isMobile() then
    self:UpdateSearchInput()
  end
  local text = self.view:GetSearchInputText()
  if text == nil or text == "" then
    self.view:SetDelBtnState(false)
  else
    self.view:SetDelBtnState(true)
  end
end

function ResourceCenterPluginPkgImportSelectCtrl:OnFocusGained()
  self.view:SetDelBtnState(true)
end

function ResourceCenterPluginPkgImportSelectCtrl:OnEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
  self:UpdateSearchInput()
end

function ResourceCenterPluginPkgImportSelectCtrl:SearchInputBtn_OnClick()
  self:UpdateSearchInput()
end

function ResourceCenterPluginPkgImportSelectCtrl:UpdateSearchInput()
  local text = self.view:GetSearchInputText()
  if text == nil or text == "" then
    ShowGameTips(GetS(21739), 3)
    return
  end
  self.IsSearch = true
  self:RefreshList()
end

function ResourceCenterPluginPkgImportSelectCtrl:DelBtnClick()
  self:SelectItemClick(self.model:GetCurSelectType())
  self.view:SetDelBtnState(false)
  self.IsSearch = false
  self:RefreshList()
end

function ResourceCenterPluginPkgImportSelectCtrl:FilterData()
  if self.IsSearch then
    local text = self.view:GetSearchInputText()
    return self.model:FilterData(self.model:GetCurSelectType(), text)
  else
    return self.model:FilterData(self.model:GetCurSelectType())
  end
end

function ResourceCenterPluginPkgImportSelectCtrl:RefreshList()
  return self.view:RefreshList(self:FilterData())
end

function ResourceCenterPluginPkgImportSelectCtrl:ListItemClick()
  local id = this:GetParentFrame():GetClientID()
  local gridId = this:GetClientID()
  self.selectOwid = this:GetClientString()
  self.view:RefreshSelect(id, gridId)
end

function ResourceCenterPluginPkgImportSelectCtrl:ImportClick()
  if self.selectOwid == nil then
    ShowGameTips(GetS(33217), 3)
    return
  end
  if not self:IsValidMap() then
    ShowGameTips(GetS(3632), 3)
    return
  end
  GetInst("ResourceDataManager"):SetResourceCenterMapSelect(tonumber(self.selectOwid))
  if not self.model:IsOut() then
    local uuid = self.model:GetModId()
    local sucessCall = self.model:GetSucessCallBack()
    local failCall = self.model:GetFailCallBack()
    if uuid == nil then
      ShowGameTips(GetS(9708), 3)
      GetInst("UIManager"):Close("ResourceCenterPluginPkgImportSelect")
      return
    end
    PkgMgrImportPluginPkg(uuid, self.selectOwid, function()
      GetInst("UIManager"):Close("ResourceCenterPluginPkgImportSelect")
      sucessCall()
    end, function()
      GetInst("UIManager"):Close("ResourceCenterPluginPkgImportSelect")
      failCall()
    end)
  else
    GetInst("UIManager"):Close("ResourceCenterPluginPkgImportSelect")
    local close = self.model:GetCloseCallBack()
    close(self.selectOwid)
  end
end

function ResourceCenterPluginPkgImportSelectCtrl:Refresh()
  self.view:SetDelBtnState(false)
  self.IsSearch = false
  self.IsManage = false
  self.selectOwid = nil
  self.model:InitData()
  self.view:InitList(self.model:GetItemData())
  self:SelectItemClick(1)
  GetInst("ResourceDataManager"):ClearResourceCenterMapSelect()
end

function ResourceCenterPluginPkgImportSelectCtrl:IsValidMap()
  local ret = true
  local worldInfo = AccountManager:findWorldDesc(self.selectOwid)
  if worldInfo then
    local checkwid = worldInfo.fromowid
    if checkwid == 0 then
      checkwid = worldInfo.worldid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkwid)
    if mapIsBreakLaw == 1 then
      ret = false
    elseif mapIsBreakLaw == 2 then
      ret = false
    end
    if worldInfo.OpenSvr == 4 or worldInfo.OpenSvr == 14 then
      ret = false
    end
  else
    ret = false
  end
  return ret
end

function ResourceCenterPluginPkgImportSelectContentBottomListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgImportSelect").view:UpdatePartCell(tableView, index + 1)
end

function ResourceCenterPluginPkgImportSelectContentBottomListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgImportSelect").view:GetPartCellCount()
end

function ResourceCenterPluginPkgImportSelectContentBottomListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgImportSelect").view:GetPartCellSize(index)
end

function ResourceCenterPluginPkgImportSelectContentBottomListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
