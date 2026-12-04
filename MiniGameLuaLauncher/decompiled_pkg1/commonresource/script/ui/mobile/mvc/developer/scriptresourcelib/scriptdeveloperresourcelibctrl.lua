local ScriptDeveloperResourceLibCtrl = Class("ScriptDeveloperResourceLibCtrl", ClassList.UIBaseCtrl)

function ScriptDeveloperResourceLibCtrl:Create(param)
  print("ScriptDeveloperResourceLibCtrl | Create")
  return ClassList.ScriptDeveloperResourceLibCtrl.new(param)
end

function ScriptDeveloperResourceLibCtrl:Init(param)
  print("ScriptDeveloperResourceLibCtrl | Init")
  self.define.LibraryTypeDef = {
    Block = 1,
    Props = 2,
    Creature = 3,
    ParticleEffect = 4,
    SoundEffect = 5,
    GeneralBuff = 6,
    Enchant = 7,
    Expression = 8
  }
  self.define.ListDef = {
    list_width = 752,
    list_height = 374,
    cell_rows = 9,
    cell_cols = 5,
    cell_width = 84,
    cell_height = 84,
    cell_tmpl = "ScriptDeveloperResourceLib_CellTemplate",
    view_name = "ScriptDeveloperResourceLibList",
    tableView = nil,
    isShowIndex = false
  }
  self.define.TypeName = {
    "block",
    "item",
    "actor",
    "ParticleEffect",
    "SoundEffect",
    "status",
    "Enchant",
    "Expression"
  }
  self.define.isEditModPacket = false
end

function ScriptDeveloperResourceLibCtrl:Reset()
end

function ScriptDeveloperResourceLibCtrl:Refresh()
  print("ScriptDeveloperResourceLibCtrl | Refresh")
  self.define.isEditModPacket = false
  local CurEditMod = ModEditorMgr and ModEditorMgr:getCurrentEditMod()
  if CurEditMod then
    self.define.isEditModPacket = CurEditMod:isExportMod()
  end
  self.model:Refresh()
  self.view:Refresh()
  local param = self.model:GetIncomingParam()
  local LibraryType = param.useLibrary
  local LibraryClass = param.LibraryClass
  if LibraryType and 0 < LibraryType and LibraryClass then
    self.model:SetLibraryData(LibraryClass)
    self.model:SetCurLibraryType(LibraryType)
    self.model:SetCurClassIndex(1)
    local libraryName = self.model:GetLibraryNameByType(LibraryType)
    self.view:UpdateTitle(libraryName)
    self.view:UpdateTabs(LibraryClass.Class, 1)
    self.view:UpdateUI(LibraryType)
    if LibraryType == self.define.LibraryTypeDef.SoundEffect or LibraryType == self.define.LibraryTypeDef.ParticleEffect then
      self.model:SetLastCellIndex(-1)
      self.model:SetCurCellIndex(1)
      self.define.ListDef.isShowIndex = true
      self.view:UpdateContentUI(LibraryType)
      self:CellBtnClicked(-1, 1)
    else
      self.define.ListDef.isShowIndex = false
      self.model:SetLastCellIndex(-1)
      self.model:SetCurCellIndex(0)
      self.view:UpdateContentUI(LibraryType)
    end
  end
end

function ScriptDeveloperResourceLibCtrl:ResetParticle()
  local LibraryType = self.model:GetCurLibraryType()
  local curCellIndex = self.model:GetCurCellIndex()
  if 0 < curCellIndex and LibraryType == self.define.LibraryTypeDef.ParticleEffect then
    local oldEffectName = self.model:GetEffectNameByIndex(curCellIndex)
    self.view:PlayEffect(oldEffectName)
  end
end

function ScriptDeveloperResourceLibCtrl:CloseBtnClicked()
  print("ScriptDeveloperResourceLibCtrl | CloseBtnClicked")
  self:ResetParticle()
  GetInst("UIManager"):Close(self.define.uiName)
  local ScriptCtrl = GetInst("MiniUIManager"):GetCtrl("DeveloperScriptEditor")
  if ScriptCtrl and ScriptCtrl.OnIDSelectReturn then
    ScriptCtrl:OnIDSelectReturn()
  end
end

function ScriptDeveloperResourceLibCtrl:InsertBtnClicked()
  print("ScriptDeveloperResourceLibCtrl | InsertBtnClicked")
  local ID, level = self.model:GetCurCellID()
  local defStruct = self.model:GetCurCell()
  if defStruct and defStruct.ObjDef and (defStruct.ObjDef.gamemod or defStruct.ObjDef.ModDescInfo) and defStruct.ObjDef.CopyID and defStruct.ObjDef.CopyID > 0 then
    local PluginAllocate = SSMgrResource:GetPluginAllocate()
    if PluginAllocate then
      local curLibraryType = self.model:GetCurLibraryType()
      local typename = self.define.TypeName[curLibraryType] or ""
      if typename and typename ~= "" then
        local modpackedid = defStruct.ObjDef.gamemod and defStruct.ObjDef.gamemod:getUUID() or defStruct.ObjDef.ModDescInfo.uuid
        ID = typename == "status" and ScriptSupportFunc:Buff2Csvid(ID) or ID
        if modpackedid ~= "" then
          local gamemod
          if ModMgr and ModMgr.getModByUUID then
            gamemod = ModMgr:getModByUUID(modpackedid)
          end
          if gamemod and gamemod:isExportMod() and self.define.isEditModPacket then
            ID = PluginAllocate:TransfomCurrent2Origin(modpackedid, typename, ID, true)
          end
        end
      end
    end
  end
  local param = self.model:GetIncomingParam()
  local callback = param.callback
  if callback and ID and 0 < ID then
    callback(ID, level)
  end
  self:CloseBtnClicked()
end

function ScriptDeveloperResourceLibCtrl:TabBtnClicked()
  print("ScriptDeveloperResourceLibCtrl | TabBtnClicked")
  self:ResetParticle()
  local lastClassIndex = self.model:GetCurClassIndex()
  local curClassindex = this:GetClientID()
  if lastClassIndex == curClassindex then
    return
  end
  if lastClassIndex and 0 < lastClassIndex then
    self.model:SetLastClassIndex(lastClassIndex)
  end
  self.model:SetCurClassIndex(curClassindex)
  self.view:SelectTabsByIndex(lastClassIndex, curClassindex)
  local LibraryType = self.model:GetCurLibraryType()
  if LibraryType == self.define.LibraryTypeDef.SoundEffect or LibraryType == self.define.LibraryTypeDef.ParticleEffect then
    self.model:SetLastCellIndex(-1)
    self.model:SetCurCellIndex(1)
    self.define.ListDef.isShowIndex = true
    self.view:UpdateContentUI(LibraryType)
    self:CellBtnClicked(-1, 1)
  else
    self.define.ListDef.isShowIndex = false
    self.model:SetLastCellIndex(-1)
    self.model:SetCurCellIndex(0)
    self.view:UpdateContentUI(LibraryType)
  end
end

function ScriptDeveloperResourceLibCtrl:CellBtnClicked(lastcellIndex, cellIndex)
  print("ScriptDeveloperResourceLibCtrl | CellBtnClicked")
  local lastCellIndex = lastcellIndex or self.model:GetCurCellIndex()
  local curCellindex = cellIndex or this:GetClientID() + 1
  if lastCellIndex == curCellindex then
    return
  end
  if lastCellIndex and 0 < lastCellIndex then
    self.model:SetLastCellIndex(lastCellIndex)
  end
  self.model:SetCurCellIndex(curCellindex)
  self.view:ResetCell(lastCellIndex, curCellindex)
  local curLibraryType = self.model:GetCurLibraryType()
  if curLibraryType == self.define.LibraryTypeDef.SoundEffect then
    local path = self.model:GetSoundPathByIndex(curCellindex)
    self.view:PlaySoundEffect(path)
  elseif curLibraryType == self.define.LibraryTypeDef.ParticleEffect then
    local oldEffectName = self.model:GetEffectNameByIndex(lastCellIndex)
    local effectName = self.model:GetEffectNameByIndex(curCellindex)
    local playmode = self.model:GetPlayMode(curCellindex)
    self.view:SetLoopMode(playmode)
    self.view:PlayEffect(oldEffectName, effectName)
  end
end

function ScriptDeveloperResourceLibCtrl:OnMouseEnter_PC()
  local index = this:GetClientID()
  local name = this:GetName()
  local cellInfo = self.model:GetCellInfoByIndex(index + 1)
  local curLibraryType = self.model:GetCurLibraryType()
  local typename = self.define.TypeName[curLibraryType]
  self.view:UpdateTipsInfo(cellInfo, name)
  self.view:SetTipVisible(true)
end

function ScriptDeveloperResourceLibCtrl:OnMouseLeave_PC()
  self.view:SetTipVisible(false)
end

function ScriptDeveloperResourceLibCtrl:tableCellAtIndex(tableView, idx)
  local view_name = self.define.ListDef.view_name
  local cell_tmpl = self.define.ListDef.cell_tmpl
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local cell_name = view_name .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Button", cell_name, cell_tmpl, view_name)
  else
    cell:Show()
  end
  local datainfo = self.model:GetCellByIndex(idx + 1)
  local lastCellIndex = self.model:GetLastCellIndex()
  self.view:ResetCellItemData(datainfo, cell, idx + 1, lastCellIndex)
  return cell
end

function ScriptDeveloperResourceLibCtrl:numberOfCellsInTableView(tableView)
  return self.model:GetCurClassCellCount()
end

function ScriptDeveloperResourceLibCtrl:tableCellSizeForIndex(tableView, idx)
  local colidx = math.mod(idx, self.define.ListDef.cell_rows)
  return 1 + colidx * self.define.ListDef.cell_width, 2, self.define.ListDef.cell_width, self.define.ListDef.cell_height
end

function ScriptDeveloperResourceLibCtrl:tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
