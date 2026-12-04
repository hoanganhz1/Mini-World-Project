local CreateWorldView = Class("CreateWorldView", ClassList.UIBaseView)

function CreateWorldView:Create(param)
  return ClassList.CreateWorldView.new(param)
end

function CreateWorldView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(501)
  self.curDisplayIndex = 0
end

function CreateWorldView:InitView(ctrl, model)
  self.ctrl = ctrl
  self.model = model
  if self.widgets.ParamFrame[3].EnvContrl then
    self.widgets.ParamFrame[3].EnvContrl:setSelectedIndex(isAbroadEvn() and 1 or 0)
    if not isAbroadEvn() then
      self.widgets.ParamFrame[3].olddev:setIcon("")
    end
  end
end

function CreateWorldView:GetCurViewIndex()
  return self.curDisplayIndex
end

function CreateWorldView:SetCurDisplayInterface(index)
  self.curDisplayIndex = index
  self.widgets.mainController:setSelectedIndex(self.curDisplayIndex)
  if self.widgets.ParamFrame[self.curDisplayIndex] and self.widgets.ParamFrame[self.curDisplayIndex].AnimCtrl then
    self.widgets.ParamFrame[self.curDisplayIndex].AnimCtrl:setSelectedIndex(0)
  end
  if self.curDisplayIndex == 0 then
  elseif self.curDisplayIndex == 3 then
    self.model:InitMapData(function()
      self.widgets.ParamFrame[3].tablist:setNumItems(#self.model.data.tabCfg)
      self.widgets.ParamFrame[3].tablist:setSelectedIndex(0)
      self.model:SetMode(1)
      self:ResetModeMapList()
      self.ctrl:OnDevTempMapSelect(1)
    end)
  elseif self.curDisplayIndex == 4 then
    self:InitParamNameEdit()
    self:InitParamTerrain()
    self:InitParamLandformsSet()
    self:InitParamMonster()
    self:InitMapSizeEditBox()
    self:UpdateMapModInfo(0, 0)
    self:InitParamSeedEdit()
    self:CheckParamContrl()
  else
    self:InitParamView()
    self:UpdateMapModInfo(0, 0)
    self:CheckParamContrl()
  end
  if self.widgets.ParamFrame[self.curDisplayIndex] and self.widgets.ParamFrame[self.curDisplayIndex].AnimCtrl then
    if index == 1 then
      self.widgets.ParamFrame[self.curDisplayIndex].AnimCtrl:setSelectedIndex(2)
    else
      self.widgets.ParamFrame[self.curDisplayIndex].AnimCtrl:setSelectedIndex(1)
    end
  end
  if self:NeedGuideCreateWorld() and index == 0 then
    self.widgets.CloseBtn:setVisible(false)
  else
    self.widgets.CloseBtn:setVisible(true)
  end
end

function CreateWorldView:CheckParamContrl()
  local curdiff = self.model:GetDifficulty()
  local curterr = self.model:GetTerrain()
  local curSeed = self.model:GetSeed()
  local id = self.curDisplayIndex
  if 0 < id then
    local node = self.widgets.ParamFrame[id]
    if node then
      if node.DifficultyCtrl then
        node.DifficultyCtrl:setSelectedIndex(curdiff - 1)
      end
      if node.TerrainCtrl then
        node.TerrainCtrl:setSelectedIndex(curterr - 1)
        if curterr - 1 == 1 and node.FlatTerrainList then
          node.FlatTerrainList:setNumItems(#self.define[id].FlatTerrain)
          node.FlatTerrainList:setSelectedIndex(0)
        end
        if node.TerrainDesc and self.define[id].Terrain then
          if self.define[id].Terrain[curterr] then
            node.TerrainDesc:setText(GetS(self.define[id].Terrain[curterr].DescId))
          else
            node.TerrainDesc:setText("")
          end
        end
      end
      if node.SeedCtrl then
        node.SeedCtrl:setSelectedIndex(curSeed and 1 or 0)
      end
    end
  end
end

function CreateWorldView:InitMainNode()
  for i = 1, 3 do
    local node = self.widgets.mainnode[i]
    if node then
      local data = self.define[i]
      self.ctrl:RenderItem(data, i - 1, node)
    end
  end
end

function CreateWorldView:InitParamView()
  self:InitParamLeftNode()
  self:InitParamNameEdit()
  self:InitParamDifficulty()
  self:InitParamTerrain()
  self:InitParamSeed()
  self:InitParamSeedEdit()
  self:InitParamCopyDefaultMod()
  self:InitParamGuideSwitch()
end

function CreateWorldView:InitParamLeftNode()
  local id = self.curDisplayIndex
  if (id == 1 or id == 2) and self.widgets.ParamFrame[id].leftnode then
    self.ctrl:RenderItem(self.define[id], id, self.widgets.ParamFrame[id].leftnode)
  end
end

function CreateWorldView:InitParamNameEdit()
  local id = self.curDisplayIndex
  if 0 < id and id < 5 then
    local strid = 59
    if id == 1 then
      strid = 59
    elseif id == 2 then
      strid = 60
    else
      strid = 674
    end
    local nodes = self.widgets.ParamFrame[id]
    local defaultName = AccountManager:getNickName() .. GetS(strid)
    if nodes and nodes.NameEdit then
      nodes.NameEdit:setPrompt(defaultName)
      if FunctionLimitCtrl:IsNormalBtnClick(FunctionType.RSET_MAPNAME) then
      else
        nodes.NameEdit:setTouchable(false)
      end
    end
  end
end

function CreateWorldView:InitParamDifficulty()
  local id = self.curDisplayIndex
  if id == 1 and self.define[id].Difficulty then
    local nodes = self.widgets.ParamFrame[id]
    if nodes then
      local curvalue = self.model:GetDifficulty() or 1
      if nodes.DifficultyList then
        nodes.DifficultyList:setNumItems(#self.define[id].Difficulty)
        nodes.DifficultyList:setSelectedIndex(curvalue - 1)
      end
      if nodes.DifficultyDesc then
        nodes.DifficultyDesc:setText(GetS(self.define[id].Difficulty[curvalue].DescId))
      end
      curvalue = self.model:GetSubDifficulty() or 1
      if nodes.SubDifficultyList then
        nodes.SubDifficultyList:setNumItems(#self.define[id].SubDifficulty)
        nodes.SubDifficultyList:setSelectedIndex(curvalue - 1)
      end
    end
  end
end

function CreateWorldView:InitParamTerrain()
  local id = self.curDisplayIndex
  if 0 < id and id < 5 and self.define[id].Terrain then
    local nodes = self.widgets.ParamFrame[id]
    if nodes then
      local curvalue = self.model:GetTerrain() or 1
      if nodes.TerrainList then
        local icount = #self.define[id].Terrain
        if id == 1 then
          local curdiff = self.model:GetDifficulty() or 1
          if curdiff ~= 3 then
            icount = 1
          end
        end
        if curvalue >= icount then
          curvalue = 1
          self.model:SetTerrain(1)
        end
        nodes.TerrainList:setNumItems(icount)
        nodes.TerrainList:setSelectedIndex(curvalue - 1)
        if curvalue == 2 and nodes.FlatTerrainList and self.define[id].FlatTerrain then
          nodes.FlatTerrainList:setNumItems(#self.define[id].FlatTerrain)
          local flatix = self.model:GetFlatTerrain() or 0
          nodes.FlatTerrainList:setSelectedIndex(flatix)
        end
      end
      if nodes.TerrainDesc then
        nodes.TerrainDesc:setText(GetS(self.define[id].Terrain[curvalue].DescId))
      end
    end
  end
end

function CreateWorldView:InitParamSeed()
  local id = self.curDisplayIndex
  if 0 < id and id < 5 and id ~= 3 then
    local nodes = self.widgets.ParamFrame[id]
    if nodes then
      self.model:SetSeed(false)
      local curSeed = false
      if nodes.Seedswitch then
        nodes.Seedswitch:setSelected(curSeed)
      end
    end
  end
end

function CreateWorldView:InitParamSeedEdit()
  local id = self.curDisplayIndex
  if 0 < id and id < 5 and id ~= 3 then
    local nodes = self.widgets.ParamFrame[id]
    if nodes and nodes.SeedEditInput then
      nodes.SeedEditInput:setPrompt(GetS(6307))
      self:ResetSeedEdit()
    end
  end
end

function CreateWorldView:InitParamCopyDefaultMod()
  local id = self.curDisplayIndex
  if id == 1 then
    local nodes = self.widgets.ParamFrame[id]
    if nodes and nodes.CopyDefaultMod then
      local state = self.model:GetSurCopyMod() or false
      nodes.CopyDefaultMod:setSelected(state)
    end
  end
end

function CreateWorldView:InitParamPhysicsSwitch()
  local id = self.curDisplayIndex
  if 0 < id and id < 5 and id ~= 3 then
    local nodes = self.widgets.ParamFrame[id]
    if nodes and nodes.PhysicsSwitch and GetClientInfo():GetAppId() ~= 999 then
      nodes.PhysicsSwitch:setVisible(false)
    end
  end
end

function CreateWorldView:InitParamGuideSwitch()
  local id = self.curDisplayIndex
  if id == 1 then
    local nodes = self.widgets.ParamFrame[id]
    if nodes and nodes.GuideSwitch then
      if LuaConstants:get().forceGuideOpen and self.model:GetDifficulty() == 1 then
        nodes.GuideSwitch:setVisible(true)
        nodes.GuideSwitchTitle:setVisible(true)
        local bopen = false
        local guideControl = GetInst("ForceGuideStepControl")
        if guideControl then
          bopen = guideControl:GetOpenForceGuide() or false
        end
        nodes.GuideSwitch:setSelected(bopen)
        self.model:SetGudieSwitch(bopen)
      else
        nodes.GuideSwitchTitle:setVisible(false)
        nodes.GuideSwitch:setVisible(false)
      end
    end
  end
end

function CreateWorldView:ResetSeedEdit()
  local id = self.curDisplayIndex
  if 0 < id and id < 5 and id ~= 3 then
    local nodes = self.widgets.ParamFrame[id]
    if nodes and nodes.SeedEditInput then
      nodes.SeedEditInput:setText("")
    end
  end
end

function CreateWorldView:InitParamLandformsSet()
  local id = 4
  if id == 4 and self.define[id].LandformsSetSid then
    local nodes = self.widgets.ParamFrame[id]
    if nodes and nodes.LandformsList then
      nodes.LandformsList:setNumItems(#self.define[id].LandformsSetSid)
      self:RefreshLandformset()
    end
  end
end

function CreateWorldView:RefreshLandformset()
  local id = 4
  if id == 4 then
    local nodes = self.widgets.ParamFrame[id]
    if nodes and nodes.LandformsList then
      local curmodel = self.model:GetTerrain()
      if curmodel == 1 or curmodel == 4 then
        nodes.LandformsList:selectAll()
      elseif curmodel == 2 then
        nodes.LandformsList:setSelectedIndex(-1)
      else
        nodes.LandformsList:setSelectedIndex(2)
      end
    end
  end
end

function CreateWorldView:InitParamMonster()
  local id = 4
  if id == 4 and self.define[id].MosterSetSid then
    local nodes = self.widgets.ParamFrame[id]
    if nodes and nodes.MonsterList then
      nodes.MonsterList:setNumItems(#self.define[id].MosterSetSid)
      if self.model:GetTerrain() == 1 or self.model:GetTerrain() == 3 then
        self:RefreshMonsterDefaultSet(1)
      else
        self:RefreshMonsterDefaultSet(2)
      end
    end
  end
end

function CreateWorldView:RefreshMonsterDefaultSet(worldparam)
  local id = 4
  if id == 4 and self.define[id].MosterSetSid then
    local nodes = self.widgets.ParamFrame[id]
    if nodes and nodes.MonsterList then
      if worldparam == 1 or worldparam == 6 then
        nodes.MonsterList:selectAll()
      else
        nodes.MonsterList:setSelectedIndex(-1)
      end
    end
  end
end

function CreateWorldView:UpdateMapModInfo(plugincount, modpkgcount)
  local id = self.curDisplayIndex
  if id == 1 or id == 4 then
    local nodes = self.widgets.ParamFrame[id]
    if nodes and nodes.ChooseDesc then
      plugincount = plugincount or 0
      modpkgcount = modpkgcount or 0
      local str = GetS(4099, plugincount) .. " , " .. GetS(4100, modpkgcount)
      nodes.ChooseDesc:setText(str)
    end
  end
end

function CreateWorldView:ResetModeMapList()
  local id = self.curDisplayIndex
  if id == 3 then
    self.widgets.ParamFrame[id].maplist:setNumItems(#self.model.data.showData)
    self.widgets.ParamFrame[id].maplist:setSelectedIndex(0)
  end
end

function CreateWorldView:InitMapSizeEditBox()
  local id = self.curDisplayIndex
  if id == 4 then
    self.widgets.ParamFrame[id].longEdit:setText("")
    self.widgets.ParamFrame[id].widthEdit:setText("")
    self.widgets.ParamFrame[id].longEdit:setPrompt(GetS(680))
    self.widgets.ParamFrame[id].widthEdit:setPrompt(GetS(680))
  end
end

function CreateWorldView:CheckNewbieCreateWorldGuide()
  local guideController = self.root:getController("guide")
  if self:NeedGuideCreateWorld() then
    guideController:setSelectedIndex(1)
  else
    guideController:setSelectedIndex(0)
  end
end

function CreateWorldView:NeedGuideCreateWorld()
  if NewbieGuideManager then
    return not NewbieGuideManager:GetGuideFinishFlag(NewbieGuideManager.GUIDE_ARCHIVE_CHOSEMODEL) and not NewbieGuideManager:GetGuideFinishFlag(NewbieGuideManager.GUIDE_HOMEPAGE_HALL)
  end
  return false
end

return CreateWorldView
