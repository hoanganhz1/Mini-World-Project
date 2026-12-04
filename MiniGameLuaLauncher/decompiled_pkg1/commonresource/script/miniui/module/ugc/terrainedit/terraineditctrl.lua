local TerrainEditCtrl = Class("TerrainEditCtrl", ClassList.UIBaseCtrl)

function TerrainEditCtrl:Create(param)
  return ClassList.TerrainEditCtrl.new(param)
end

function TerrainEditCtrl:Init(param)
  self.super:Init(param)
  self.click_tabBtn_keys = {}
end

function TerrainEditCtrl:Start()
  self:RegisterEvents()
  ModEditorMgr:resetCurrentEditMod()
  TerrainParameterBlocks:LoadCustomBlock()
  if g_isTerrainEditFrameFirstShow then
    self.model:LoadFormTerrainListData()
    self.model:LoadSurfaceTerrainListData()
    self.model:LoadMineralListData()
    self.model:UpdateTemporaryData()
  else
    self.model:LoadTemporaryData()
  end
  self.model:LoadMonsterTerrainListData()
  threadpool:work(function()
    self.model:SaveTerrainEditData()
  end)
end

function TerrainEditCtrl:Refresh()
  self.super:Refresh()
  local param = {
    parent = self,
    model = self.model
  }
  param.root = self.view.widgets.formPage
  if not self.TerrainEditFormComponent then
    self.TerrainEditFormComponent = ClassList.TerrainEditFormFrameNode.new(param)
  end
  param.root = self.view.widgets.surfacePage
  if not self.TerrainEditSurfaceComponent then
    self.TerrainEditSurfaceComponent = ClassList.TerrainEditSurfaceFrameNode.new(param)
  end
  param.root = self.view.widgets.monsterPage
  if not self.TerrainEditMonsterComponent then
    self.TerrainEditMonsterComponent = ClassList.TerrainEditMonsterFrameNode.new(param)
  end
  param.root = self.view.widgets.mineralPage
  if not self.TerrainEditMineralComponent then
    self.TerrainEditMineralComponent = ClassList.TerrainEditMineralFrameNode.new(param)
  end
  self.model:SetTabSelectedIndex(1)
  self:RefreshLeftTab()
  self:ShowPage(1)
  g_isTerrainEditFrameFirstShow = false
end

function TerrainEditCtrl:Reset()
  self.super:Reset()
  self.model:ResetData()
end

function TerrainEditCtrl:onRemove()
  self:UnRegisterEvents()
  if self.TerrainEditFormComponent then
    self.TerrainEditFormComponent:OnRemove()
    self.TerrainEditFormComponent = nil
  end
  if self.TerrainEditSurfaceComponent then
    self.TerrainEditSurfaceComponent:OnRemove()
    self.TerrainEditSurfaceComponent = nil
  end
  if self.TerrainEditMonsterComponent then
    self.TerrainEditMonsterComponent:OnRemove()
    self.TerrainEditMonsterComponent = nil
  end
  if self.TerrainEditMineralComponent then
    self.TerrainEditMineralComponent:OnRemove()
    self.TerrainEditMineralComponent = nil
  end
  self.model:ResetData()
  TerrainEditManager:GetInstancePtr():ClearPreView()
end

function TerrainEditCtrl:GetEvents()
  local events = {
    [TerrainEditDef.uiEvent.show_plugin_choose_dlg] = function(eventName, blockType, okCallBack, cancelCallBack)
      self:ShowPluginChooseDlg(blockType, okCallBack, cancelCallBack)
    end
  }
  return events
end

function TerrainEditCtrl:RegisterEvents()
  if self.view.widgets.tablist then
    GetInst("MiniUIComponents"):setCallback(self.view.widgets.tablist, "GList.itemRenderer", function(comp, idx, obj)
      if self.TabListCellRenderer then
        self:TabListCellRenderer(comp, idx, obj)
      end
    end)
  end
  if self.view.widgets.closeBtn then
    self.click_closeBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseUI()
    end)
  end
  if self.view.widgets.resetBtn then
    self.click_resetBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.resetBtn, UIEventType_Click, function(obj, context)
      self:RecoverTerrainEditData()
    end)
  end
  if self.view.widgets.saveBtn then
    self.click_saveBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.saveBtn, UIEventType_Click, function(obj, context)
      self:SaveTerrainEditData()
    end)
  end
  self.eventData = self:GetEvents()
  GetInst("TerrainEditEventHandler"):regByEventTab(self.eventData)
end

function TerrainEditCtrl:UnRegisterEvents()
  if self.eventData then
    GetInst("TerrainEditEventHandler"):unregByEventTab(self.eventData)
    self.eventData = nil
  end
  if self.view.widgets.closeBtn and self.click_closeBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.closeBtn, self.click_closeBtn_key)
    self.click_closeBtn_key = nil
  end
  if self.view.widgets.resetBtn and self.click_resetBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.resetBtn, self.click_resetBtn_key)
    self.click_resetBtn_key = nil
  end
  if self.view.widgets.saveBtn and self.click_saveBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.saveBtn, self.click_saveBtn_key)
    self.click_saveBtn_key = nil
  end
  for k, v in pairs(self.click_tabBtn_keys) do
    if k and v then
      GetInst("MiniUIEventDispatcher"):removeEventListener(k, v)
    end
  end
  self.click_tabBtn_keys = {}
end

function TerrainEditCtrl:CloseUI()
  ModMgr:resetAllocatedIdBase()
  ModEditorMgr:onleaveEditCurrentMod()
  GetInst("MiniUIManager"):CloseUI("TerrainEditAutoGen")
end

function TerrainEditCtrl:SaveTerrainEditData()
  threadpool:work(function()
    self.model:SaveTerrainEditData()
  end)
  self:CloseUI()
end

function TerrainEditCtrl:RecoverTerrainEditData()
  self.model:LoadFormTerrainListData()
  self.model:LoadSurfaceTerrainListData()
  self.model:LoadMineralListData()
  self.model:UpdateTemporaryData()
  self.model:ResetMonsterNum()
  self:ShowPage(self.model:GetTabSelectedIndex())
  ShowGameTips(GetS(10509), 3)
end

function TerrainEditCtrl:RefreshLeftTab()
  if self.view.widgets.tablist and self.model.tabData then
    self.view.widgets.tablist:setNumItems(#self.model.tabData)
    self.view.widgets.tablist:setSelectedIndex(self.model:GetTabSelectedIndex() - 1)
  end
end

function TerrainEditCtrl:TabListCellRenderer(comp, idx, obj)
  local index = idx + 1
  local cellData = self.model.tabData[index]
  if not cellData then
    return
  end
  local cell = tolua.cast(obj, "miniui.GComponent")
  if cell then
    local tabItemNameText = cell:getChild("lbl_name")
    if tabItemNameText and cellData.nameID then
      tabItemNameText:setText(GetS(cellData.nameID))
    end
    self:SetTabCellSelected(cell, index)
    local tabBtn = cell:getChild("btn")
    if tabBtn then
      tabBtn:setCustomData(index)
      if self.click_tabBtn_keys[tabBtn] then
        GetInst("MiniUIEventDispatcher"):removeEventListener(tabBtn, self.click_tabBtn_keys[tabBtn])
        self.click_tabBtn_keys[tabBtn] = nil
      end
      self.click_tabBtn_keys[tabBtn] = GetInst("MiniUIEventDispatcher"):addEventListener(tabBtn, UIEventType_Click, function(obj, context)
        self:OnTabItemClicked(obj:getCustomData())
      end)
    end
  end
end

function TerrainEditCtrl:SetTabCellSelected(cell, index)
  if cell then
    local tabItemNameText = cell:getChild("lbl_name")
    local tabItemSelectedImg = cell:getChild("select")
    if tabItemNameText and tabItemSelectedImg then
      if index == self.model:GetTabSelectedIndex() then
        tabItemNameText:setColor(self.model.tabSelectedColor)
        tabItemSelectedImg:setVisible(true)
      else
        tabItemNameText:setColor(self.model.tabNomalColor)
        tabItemSelectedImg:setVisible(false)
      end
    end
  end
end

function TerrainEditCtrl:OnTabItemClicked(index)
  if not self.view.widgets.tablist then
    return
  end
  if index == self.model:GetTabSelectedIndex() then
    return
  end
  self.model:SetTabSelectedIndex(index)
  self:RefreshLeftTab()
  self:ShowPage(index)
end

function TerrainEditCtrl:ShowPage(page)
  if not page or type(page) ~= "number" then
    return
  end
  if page == TerrainEditDef.terrainEditPage.form then
    if self.TerrainEditFormComponent then
      self.TerrainEditFormComponent:RefreshFormPage()
    end
    self.view:ShowFormPage()
  elseif page == TerrainEditDef.terrainEditPage.surface then
    if self.TerrainEditSurfaceComponent then
      self.TerrainEditSurfaceComponent:RefreshSurfacePage()
    end
    self.view:ShowSurfacePage()
  elseif page == TerrainEditDef.terrainEditPage.monster then
    if self.TerrainEditMonsterComponent then
      self.TerrainEditMonsterComponent:RefreshMonsterPage()
    end
    self.view:ShowMonsterPage()
  elseif page == TerrainEditDef.terrainEditPage.mineral then
    if self.TerrainEditMineralComponent then
      self.TerrainEditMineralComponent:RefreshMineralPage()
    end
    self.view:ShowMineralPage()
  end
end

function TerrainEditCtrl:ShowPluginChooseDlg(blockType, okCallBack, cancelCallBack)
  TerrainParameterBlocks:LoadCustomBlock()
  self.model:SetTabConfigByType(blockType)
  local Parameter = self.model.TerrainEditSelectFrameParam.TabConfig
  if Parameter then
    self.model.TerrainEditSelectFrameParam:Init()
    self.model.TerrainEditSelectFrameParam.blockType = blockType
    for i = 1, #Parameter do
      local t_choose_block = {}
      for j = 1, #Parameter[i].t do
        local blockID = 0
        if type(Parameter[i].t[j]) == "table" then
          blockID = Parameter[i].t[j].ID
        else
          blockID = Parameter[i].t[j]
        end
        local def = ModEditorMgr:getBlockItemDefById(blockID)
        if def == nil then
          def = ModEditorMgr:getItemDefById(blockID)
        end
        if def == nil then
          def = ItemDefCsv:get(blockID)
        end
        if def then
          table.insert(t_choose_block, {
            Type = Parameter[i].EditType,
            Def = def
          })
        end
      end
      table.insert(self.model.TerrainEditSelectFrameParam.Tab, {
        Type = Parameter[i].EditType,
        tabName = Parameter[i].EditTypeStringId,
        BlockList = t_choose_block
      })
    end
    local frameParam = {}
    frameParam.titleName = GetS(Parameter.FrameTitleStringId)
    frameParam.tabListData = self.model.TerrainEditSelectFrameParam.Tab
    frameParam.okCallBack = okCallBack
    frameParam.cancelCallBack = cancelCallBack
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_pluginChooseDlg"
    })
    GetInst("MiniUIManager"):OpenUI("PluginChooseDlg", "miniui/miniworld/ugc_pluginChooseDlg", "PluginChooseOriginalDlgAutoGen", frameParam)
  end
end
