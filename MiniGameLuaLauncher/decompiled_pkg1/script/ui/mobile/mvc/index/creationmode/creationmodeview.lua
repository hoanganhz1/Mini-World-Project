local CreationModeView = Class("CreationModeView", ClassList.UIBaseView)

function CreationModeView:Create(param)
  return ClassList.CreationModeView.new(param)
end

function CreationModeView:Init()
end

function CreationModeView:SetTitle()
  getglobal("CreationModeTitleName"):SetText("CREATA")
end

function CreationModeView:RuleBoxResetOffsetPos()
  getglobal("CreationRuleBox"):resetOffsetPos()
end

function CreationModeView:ShowDefaultNickName()
  local nickName = ReplaceFilterString(AccountManager:getNickName())
  getglobal("CreationRuleBoxMapNameEdit"):SetDefaultText(nickName .. GetS(755))
end

function CreationModeView:IsShowRegulationsTipsFrame()
  if IsShowRegulationsTips then
    getglobal("RegulationsTipsFrame"):Show()
    IsShowRegulationsTips = false
  end
end

function CreationModeView:SetLandformsPoint(index, xpos, ypos)
  getglobal("CreationRuleBoxLandforms" .. index):SetPoint("topleft", "CreationRuleBoxLandforms", "topleft", xpos, ypos)
end

function CreationModeView:SetLandformsName(index, landformsName)
  getglobal("CreationRuleBoxLandforms" .. index .. "Name"):SetText(landformsName)
end

function CreationModeView:SetMonsterPoint(index, xpos, ypos)
  getglobal("CreationRuleBoxMonster" .. index):SetPoint("topleft", "CreationRuleBoxMonster", "topleft", xpos, ypos)
end

function CreationModeView:SetMonsterName(index, monsterName)
  getglobal("CreationRuleBoxMonster" .. index .. "Name"):SetText(monsterName)
end

function CreationModeView:SetTerrainName(index, terrainName)
  getglobal("CreationRuleBoxTerrain" .. index .. "Name"):SetText(terrainName)
end

function CreationModeView:UpdateMapModInfo(creatingWorldModInfo)
  if creatingWorldModInfo then
    getglobal("CreationRuleBoxModDesc1"):SetText(GetS(4099, creatingWorldModInfo.componentCount))
    getglobal("CreationRuleBoxModDesc2"):SetText(GetS(4100, creatingWorldModInfo.modCount))
  else
    getglobal("CreationRuleBoxModDesc1"):SetText(GetS(4099, 0))
    getglobal("CreationRuleBoxModDesc2"):SetText(GetS(4100, 0))
  end
end

function CreationModeView:SetTerrainCheckBtnName(index, name)
  getglobal("CreationRuleBoxTerrainFlatTerrainParamFrameCheckbox" .. index .. "Name"):SetText(name)
end

function CreationModeView:IsShowTerrainCheckBtnTick(index, isShow)
  if isShow then
    getglobal("CreationRuleBoxTerrainFlatTerrainParamFrameCheckbox" .. index .. "Tick"):Show()
  else
    getglobal("CreationRuleBoxTerrainFlatTerrainParamFrameCheckbox" .. index .. "Tick"):Hide()
  end
end

function CreationModeView:SetWorldTerrainByIndex(index)
  for i = 1, 4 do
    local check = getglobal("CreationRuleBoxTerrain" .. i .. "Check")
    if i == index then
      check:Show()
    else
      check:Hide()
    end
  end
end

function CreationModeView:UpdateTerrainSetBtn(curTerrainIndex, paramFrames)
  local parentUI = "CreationRuleBoxTerrain"
  for i = 1, 4 do
    local btnUI = parentUI .. i
    local btn = getglobal(btnUI)
    local btnPushedTexture = getglobal(btnUI .. "Check")
    local paramFrameUI = paramFrames[i]
    if curTerrainIndex == i then
      btnPushedTexture:Show()
      if 3 ~= i then
        getglobal(paramFrameUI):Show()
      end
    else
      btnPushedTexture:Hide()
      if 3 ~= i then
        getglobal(paramFrameUI):Hide()
      end
    end
  end
end
