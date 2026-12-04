local SurvivalModeView = Class("SurvivalModeView", ClassList.UIBaseView)

function SurvivalModeView:Create(param)
  return ClassList.SurvivalModeView.new(param)
end

function SurvivalModeView:Init()
  print("SurvivalModeView:Init()")
end

function SurvivalModeView:ShowBigPic(name, desc, icon)
  local btnUI = "SurvivalModeParamFrame1" .. "BigPic"
  getglobal(btnUI .. "Name"):SetText(GetS(name))
  getglobal(btnUI .. "Desc"):SetText(GetS(desc))
  getglobal(btnUI .. "Icon"):SetTexture(icon)
end

function SurvivalModeView:ShowParamFrame(curParamFrame)
  curParamFrame:Show()
end

function SurvivalModeView:SetDefaultEditName(curParamFrame, docName)
  getglobal(curParamFrame:GetName() .. "NameEdit"):SetDefaultText(docName)
end

function SurvivalModeView:SetTitle()
  getglobal("SurvivalModeTitleName"):SetText("MINI WORLD")
end

function SurvivalModeView:SetPluginTipsDesc()
  getglobal("SurvivalModeParamFrame1FreeModeParamFrameTipDesc"):SetText(GetS(9010), 61, 69, 70)
end

function SurvivalModeView:CustomTerrainParam(curParamFrame, isShow)
  local terraineditFrame = getglobal(curParamFrame:GetName() .. "TerrainEditTerrainParamFrame")
  if isShow then
    terraineditFrame:Show()
  else
    terraineditFrame:Hide()
  end
end

function SurvivalModeView:FlatTerrainParam(curParamFrame, isFlatTerrain, flatTerrainTb, flatTerrainIndex)
  local flatFrame = getglobal(curParamFrame:GetName() .. "FlatTerrainParamFrame")
  if isFlatTerrain then
    for i = 1, 4 do
      local check = getglobal(curParamFrame:GetName() .. "FlatTerrainParamFrameCheckbox" .. i .. "Tick")
      local name = getglobal(curParamFrame:GetName() .. "FlatTerrainParamFrameCheckbox" .. i .. "Name")
      if i == 4 then
        getglobal(curParamFrame:GetName() .. "FlatTerrainParamFrameCheckbox" .. i):Hide()
      else
        getglobal(curParamFrame:GetName() .. "FlatTerrainParamFrameCheckbox" .. i):Show()
      end
      name:SetText(GetS(flatTerrainTb[i]))
      if flatTerrainIndex == i then
        check:Show()
      else
        check:Hide()
      end
    end
    flatFrame:Show()
  else
    flatFrame:Hide()
  end
end

function SurvivalModeView:RandomTerrainParam(curParamFrame, IsRandomTerrain, IsUseSeed)
  local randomFrame = getglobal(curParamFrame:GetName() .. "RandomTerrainParamFrame")
  if IsRandomTerrain then
    local seedFrame = getglobal(curParamFrame:GetName() .. "RandomTerrainParamFrameSeedEditFrame")
    local switchName = getglobal(curParamFrame:GetName() .. "RandomTerrainParamFrameSeedSwitch")
    if not IsUseSeed then
      TemplateSwitchBtn_SetState(switchName:GetName(), 0, true)
      seedFrame:Hide()
    else
      TemplateSwitchBtn_SetState(switchName:GetName(), 1, true)
      seedFrame:Show()
    end
    randomFrame:Show()
  else
    randomFrame:Hide()
  end
end

function SurvivalModeView:FreeModeFrame(curParamFrame, isFreeDifficultyMode, modInfo)
  local freeModeFrame = getglobal(curParamFrame:GetName() .. "FreeModeParamFrame")
  if isFreeDifficultyMode then
    freeModeFrame:Show()
    if modInfo then
      getglobal(freeModeFrame:GetName() .. "Desc1"):SetText(GetS(4099, modInfo.componentCount))
      getglobal(freeModeFrame:GetName() .. "Desc2"):SetText(GetS(4100, modInfo.modCount))
    else
      getglobal(freeModeFrame:GetName() .. "Desc1"):SetText(GetS(4099, 0))
      getglobal(freeModeFrame:GetName() .. "Desc2"):SetText(GetS(4100, 0))
    end
  else
    freeModeFrame:Hide()
  end
end

function SurvivalModeView:AdvancedPhysicsFrame(curParamFrame, isUsePhysx)
  local switchName1 = getglobal(curParamFrame:GetName() .. "AdvancedPhysicsFrameSwitch")
  local switchPoint1 = getglobal(switchName1:GetName() .. "Point")
  if not isUsePhysx then
    switchPoint1:SetPoint("left", switchName1:GetName(), "left", 4, -3)
  else
    switchPoint1:SetPoint("right", switchName1:GetName(), "right", -6, -3)
  end
  _G.physx_config.enable = isUsePhysx
  Log("physxconfig.enable:" .. tostring(_G.physx_config.enable))
end

function SurvivalModeView:ButtonSetting(curParamFrame, btnNameTb, curDifficultyIndex, typeNameTb, curTerrainIndex, terrainNameTb)
  for i = 1, 6 do
    local btn = getglobal(curParamFrame:GetName() .. "Btn" .. i)
    local btnPushedTexture = getglobal(btn:GetName() .. "Pushed")
    local btnNormalTexture = getglobal(btn:GetName() .. "Normal")
    local name = getglobal(btn:GetName() .. "Name")
    name:SetText(GetS(btnNameTb[i].StringId))
    if curDifficultyIndex ~= -1 and 1 <= i and i <= 3 then
      if curDifficultyIndex == i then
        local desc = getglobal(curParamFrame:GetName() .. "DifficultyDesc")
        desc:SetText(GetS(typeNameTb[curDifficultyIndex]))
        btnPushedTexture:Show()
        btnNormalTexture:Hide()
      else
        btnPushedTexture:Hide()
        btnNormalTexture:Show()
      end
    elseif curTerrainIndex ~= -1 and 4 <= i and i <= 6 then
      if curTerrainIndex == i then
        local desc = getglobal(curParamFrame:GetName() .. "TerrainDesc")
        desc:SetText(GetS(terrainNameTb[curTerrainIndex]))
        btnPushedTexture:Show()
        btnNormalTexture:Hide()
      else
        btnPushedTexture:Hide()
        btnNormalTexture:Show()
      end
    end
    if i == 3 then
      local retTag = getglobal(btn:GetName() .. "RedTag")
      if not AccountManager:getNoviceGuideState("createmapHighMode") then
        retTag:Show()
      else
        retTag:Hide()
      end
    end
  end
end

function SurvivalModeView:IsShowCustomBtn(isShow)
  if isShow then
    getglobal("SurvivalModeParamFrame1Btn6"):Show()
  else
    getglobal("SurvivalModeParamFrame1Btn6"):Hide()
  end
end

function SurvivalModeView:IsShowTipDescFrame(isShow)
  local tip = getglobal("SurvivalModeParamFrame1FreeModeParamFrameTipFrame")
  if isShow then
    tip:Show()
  else
    tip:Hide()
  end
end

function SurvivalModeView:CheckBoxAddDefaultMod_OnClick()
  local tick = getglobal("SurvivalModeParamFrame1FreeModeParamFrameCheckboxAddDefaultModTick")
  if tick:IsShown() then
    tick:Hide()
  else
    tick:Show()
  end
end

function SurvivalModeView:ShowModTick()
  local tick = getglobal("SurvivalModeParamFrame1FreeModeParamFrameCheckboxAddDefaultModTick")
  if not tick:IsShown() then
    tick:Show()
  end
end

function SurvivalModeView:TipFrame_OnClick()
  local tip = getglobal("SurvivalModeParamFrame1FreeModeParamFrameTipFrame")
  if tip:IsShown() then
    tip:Hide()
  else
    tip:Show()
  end
end
