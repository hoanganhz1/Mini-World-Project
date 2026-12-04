local ScriptDeveloperResourceLibView = Class("ScriptDeveloperResourceLibView", ClassList.UIBaseView)

function ScriptDeveloperResourceLibView:Create(param)
  print("ScriptDeveloperResourceLibView | Create")
  return ClassList.ScriptDeveloperResourceLibView.new(param)
end

function ScriptDeveloperResourceLibView:Init(param)
  print("ScriptDeveloperResourceLibView | Init")
  self.title = self:GetChild("TitleFrameName")
  self.tabsPlane = self:GetChild("TabsPlane")
  self.tabGroup = {}
  for i = 1, 15 do
    local tabBtn = self:GetChild("Tabstab" .. i)
    tabBtn:SetPoint("top", "ScriptDeveloperResourceLibTabsPlane", "top", 0, (i - 1) * 71)
    table.insert(self.tabGroup, tabBtn)
  end
  self.bkgBody = self:GetChild("BkgBody")
  self.listView = self:GetChild("List")
  self.particleBg = self:GetChild("Stage")
  self.particleEffect = self:GetChild("BkgEffect", self.particleBg)
  self.loopIcon = self:GetChild("LoopIcon", self.particleBg)
  self.loopText = self:GetChild("LoopText", self.particleBg)
  self.bkgBodyParticle = self:GetChild("BkgBody2")
  self.listViewParticle = self:GetChild("ParticleList")
  self.tipsFrame = self:GetChild("TipsFrame")
end

function ScriptDeveloperResourceLibView:Refresh()
  print("ScriptDeveloperResourceLibView | Refresh")
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.particleEffect:detachActorBody()
  else
  end
  self.particleBg:Hide()
  self.loopIcon:Hide()
  self.loopText:Hide()
  self.bkgBodyParticle:Hide()
  self.listViewParticle:Hide()
  self.bkgBody:Hide()
  self.listView:Hide()
  self.tipsFrame:Hide()
end

function ScriptDeveloperResourceLibView:UpdateContentUI(nLibraryType)
  if nLibraryType == self.define.LibraryTypeDef.ParticleEffect then
    self.define.ListDef.list_width = 450
    self.define.ListDef.cell_rows = 4
    self.define.ListDef.tableView = self.listViewParticle
    self.define.ListDef.view_name = "ScriptDeveloperResourceLibParticleList"
  else
    self.define.ListDef.list_width = 752
    self.define.ListDef.cell_rows = 9
    self.define.ListDef.tableView = self.listView
    self.define.ListDef.view_name = "ScriptDeveloperResourceLibList"
  end
  self.define.ListDef.tableView:initData(self.define.ListDef.list_width, self.define.ListDef.list_height, self.define.ListDef.cell_cols, self.define.ListDef.cell_rows)
  self.define.ListDef.tableView:setCurOffsetY(0)
end

function ScriptDeveloperResourceLibView:UpdateUI(nLibraryType)
  print("ScriptDeveloperResourceLibView | UpdateUI curLibraryType", nLibraryType)
  if nLibraryType == self.define.LibraryTypeDef.ParticleEffect then
    self.particleBg:Show()
    self.bkgBodyParticle:Show()
    self.listViewParticle:Show()
  else
    self.bkgBody:Show()
    self.listView:Show()
  end
end

function ScriptDeveloperResourceLibView:UpdateTitle(titleName)
  print("ScriptDeveloperResourceLibView:UpdateTitle: titleName = ", titleName)
  if not self.title then
    self.title = self:GetChild("TitleFrameName")
  end
  if self.title then
    self.title:SetText(titleName or "")
  end
end

function ScriptDeveloperResourceLibView:UpdateTabs(curLibraryClass, tabIndex)
  print("ScriptDeveloperResourceLibView | UpdateTabs, selected tab index ", tabIndex)
  local tabCount = #curLibraryClass
  for i = 1, 15 do
    local tab = self.tabGroup[i]
    if i <= tabCount then
      local btnName = self:GetChild("Name", tab)
      local checked = self:GetChild("Checked", tab)
      local str = GetS(curLibraryClass[i].TabBtnStrId) or ""
      btnName:SetText(str)
      tab:Show()
      tab:Enable(false)
      if i == tabIndex then
        checked:Show()
        btnName:SetTextColor(76, 76, 76)
      else
        checked:Hide()
        btnName:SetTextColor(55, 54, 48)
      end
    else
      tab:Hide()
    end
  end
  self:GetChild("TabsPlane"):SetHeight(5 < tabCount and tabCount * 71 or 385)
  GetMusicManager():SetMusicPause(true)
end

function ScriptDeveloperResourceLibView:SelectTabsByIndex(lastClassIndex, curClassIndex)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.particleEffect:detachActorBody()
  else
  end
  local lastTab = self.tabGroup[lastClassIndex]
  self:GetChild("Checked", lastTab):Hide()
  self:GetChild("Name", lastTab):SetTextColor(55, 54, 48)
  lastTab:Enable(true)
  local curTab = self.tabGroup[curClassIndex]
  self:GetChild("Checked", curTab):Show()
  self:GetChild("Name", curTab):SetTextColor(76, 76, 76)
  curTab:Enable(false)
end

function ScriptDeveloperResourceLibView:ResetCellItemData(datainfo, cellItem, index, lastCellIndex)
  local itemIcon = self:GetChild("Icon", cellItem)
  if datainfo.SetIconFunc then
    datainfo:SetIconFunc(itemIcon)
  end
  local itemCheck = self:GetChild("Checked", cellItem)
  if itemCheck ~= nil then
    if index == lastCellIndex then
      itemCheck:Show()
    else
      itemCheck:Hide()
    end
  end
  local indexTip = self:GetChild("Index", cellItem)
  if indexTip ~= nil then
    if self.define.ListDef.isShowIndex then
      indexTip:SetText(index)
      indexTip:Show()
    else
      indexTip:Hide()
    end
  end
end

function ScriptDeveloperResourceLibView:PlaySoundEffect(path)
  if path and gFunc_isFileExist(path) then
    GetMusicManager():SetMusicPause(true)
    GetMusicManager():PlayTriggerSound2D(path)
  else
    ShowGameTips(GetS(15396), 3)
  end
end

function ScriptDeveloperResourceLibView:StopSoundEffect(path)
  if path and gFunc_isFileExist(path) then
    GetMusicManager():PlayTriggerSound2D(nil)
  end
end

function ScriptDeveloperResourceLibView:SetLoopMode(playMode)
  if playMode and playMode == 1 then
    self.loopIcon:Show()
    self.loopText:Show()
  else
    self.loopIcon:Hide()
    self.loopText:Hide()
  end
end

function ScriptDeveloperResourceLibView:PlayEffect(oldEffectName, effectName)
  if oldEffectName then
    local path = GetValidEffectPath(oldEffectName)
    if gFunc_isFileExist(path) then
      self.particleEffect:deleteBackgroundEffect(path)
    end
  end
  if effectName then
    local path = GetValidEffectPath(effectName)
    if gFunc_isFileExist(path) then
      self.particleEffect:addBackgroundEffect(path, 0, 20, 50)
    else
      ShowGameTips(GetS(15387), 3)
    end
  end
end

function ScriptDeveloperResourceLibView:ResetCell(lastCellIndex, curCellIndex)
  if lastCellIndex and 0 < lastCellIndex then
    local lastcell = self.define.ListDef.tableView:cellAtIndex(lastCellIndex - 1)
    if lastcell then
      local checked = self:GetChild("Checked", lastcell)
      if checked then
        checked:Hide()
      end
    end
  end
  if curCellIndex and 0 < curCellIndex then
    local curcell = self.define.ListDef.tableView:cellAtIndex(curCellIndex - 1)
    if curcell then
      local checked = self:GetChild("Checked", curcell)
      if checked then
        checked:Show()
      end
    end
  end
end

function ScriptDeveloperResourceLibList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("ScriptDeveloperResourceLib"):tableCellAtIndex(tableView, idx)
end

function ScriptDeveloperResourceLibList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ScriptDeveloperResourceLib"):numberOfCellsInTableView(tableView)
end

function ScriptDeveloperResourceLibList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("ScriptDeveloperResourceLib"):tableCellSizeForIndex(tableView, idx)
end

function ScriptDeveloperResourceLibList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ScriptDeveloperResourceLib"):tableCellWillRecycle(tableView, cell)
end

function ScriptDeveloperResourceLibParticleList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("ScriptDeveloperResourceLib"):tableCellAtIndex(tableView, idx)
end

function ScriptDeveloperResourceLibParticleList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ScriptDeveloperResourceLib"):numberOfCellsInTableView(tableView)
end

function ScriptDeveloperResourceLibParticleList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("ScriptDeveloperResourceLib"):tableCellSizeForIndex(tableView, idx)
end

function ScriptDeveloperResourceLibParticleList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ScriptDeveloperResourceLib"):tableCellWillRecycle(tableView, cell)
end

function ScriptDeveloperResourceLibView:SetTipVisible(isShow)
  if isShow then
    if self.tipsFrame:IsShown() then
      return
    end
    self.tipsFrame:Show()
  else
    self.tipsFrame:Hide()
  end
end

function ScriptDeveloperResourceLibView:UpdateTipsInfo(cellInfo, cellName)
  local nameNode = self:GetChild("Name", self.tipsFrame)
  local IDNode = self:GetChild("ID", self.tipsFrame)
  local line = self:GetChild("Line", self.tipsFrame)
  local DescNode = self:GetChild("Desc", self.tipsFrame)
  if cellInfo then
    if nameNode and cellInfo.Name then
      nameNode:SetText(cellInfo.Name)
    end
    if IDNode and cellInfo.ID then
      IDNode:SetText("ID\239\188\154" .. cellInfo.ID)
    end
    if DescNode and cellInfo.Desc then
      if cellInfo.Desc ~= "" then
        line:Show()
        DescNode:Show()
        DescNode:SetText(cellInfo.Desc)
        local width = DescNode:GetTextExtentWidth(cellInfo.Desc)
        local count = CalculateStringReturnCount(cellInfo.Desc)
        local heigh = math.ceil(CalculateStringWidth(cellInfo.Desc) * 9 / 162)
        self.tipsFrame:SetHeight(100 + (heigh + count) * 30)
      else
        self.tipsFrame:SetHeight(88)
        line:Hide()
        DescNode:Hide()
      end
    end
    self.tipsFrame:SetPoint("topleft", cellName, "bottom", 0, 0)
  end
end
