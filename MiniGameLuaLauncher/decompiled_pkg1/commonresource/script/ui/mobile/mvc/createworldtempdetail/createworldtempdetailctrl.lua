local createWorldTempDetailCtrl = Class("createWorldTempDetailCtrl", ClassList.UIBaseCtrl)

function createWorldTempDetailCtrl:Create(param)
  return ClassList.createWorldTempDetailCtrl.new(param)
end

function createWorldTempDetailCtrl:Start()
  local t_MosterSetSid = {696, 697}
  for i = 1, 2 do
    local moster = getglobal("createWorldTempDetailMonster" .. i)
    local name = getglobal("createWorldTempDetailMonster" .. i .. "Name")
    moster:SetPoint("topleft", "createWorldTempDetailMonster", "topleft", (i - 1) * 200 + 125, 13)
    name:SetText(GetS(t_MosterSetSid[i]))
  end
end

function createWorldTempDetailCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  self.setData = GetTempleteTerrData(param.data.worldParam)
  local mapName = getglobal("WorldRuleBoxMapNameEdit"):GetText()
  getglobal("createWorldTempDetailMapNameEdit"):SetText(mapName)
  local defname = getglobal("WorldRuleBoxMapNameEdit"):GetDefaultText()
  getglobal("createWorldTempDetailMapNameEdit"):SetDefaultText(defname)
  local longValue = getglobal("WorldRuleBoxMapSizeLongEdit"):GetText()
  getglobal("createWorldTempDetailMapSizeLongEdit"):SetText(longValue)
  local widthValue = getglobal("WorldRuleBoxMapSizeWidthEdit"):GetText()
  getglobal("createWorldTempDetailMapSizeWidthEdit"):SetText(widthValue)
  for i = 1, 2 do
    local tick = getglobal("createWorldTempDetailMonster" .. i .. "Tick")
    if self.setData["monster" .. i] then
      tick:Show()
    else
      tick:Hide()
    end
  end
end

function createWorldTempDetailCtrl:MapNameOnFocusLost()
  local nameEdit = getglobal("createWorldTempDetailMapNameEdit")
  if nameEdit:GetText() ~= "" and nameEdit:GetText() ~= nameEdit:GetDefaultText() then
    StatisticsTools:gameEvent("ModifyWorldName")
  end
  getglobal("WorldRuleBoxMapNameEdit"):SetText(nameEdit:GetText())
  self.setData.name = nameEdit:GetText()
end

function createWorldTempDetailCtrl:MapNameOnEnterPressed()
  self:MapNameOnClick()
end

function createWorldTempDetailCtrl:MapNameOnClick()
  if FunctionLimitCtrl:IsNormalBtnClick(FunctionType.RSET_MAPNAME) then
  else
    this:enableEdit(false)
    return
  end
end

function createWorldTempDetailCtrl:MapSizeLongEditOnFocusLost()
  local edit = getglobal("createWorldTempDetailMapSizeLongEdit")
  local text = edit:GetText()
  if text ~= "" then
    local num = tonumber(text)
    if not num then
      ShowGameTips(GetS(699), 3)
      edit:Clear()
    elseif num == 0 then
      edit:Clear()
    end
  end
  getglobal("WorldRuleBoxMapSizeLongEdit"):SetText(edit:GetText())
  self.setData.long = edit:GetText()
end

function createWorldTempDetailCtrl:MapSizeWidthEditOnFocusLost()
  local edit = getglobal("createWorldTempDetailMapSizeWidthEdit")
  local text = edit:GetText()
  if text ~= "" then
    local num = tonumber(text)
    if not num then
      ShowGameTips(GetS(699), 3)
      edit:Clear()
    elseif num == 0 then
      edit:Clear()
    end
  end
  getglobal("WorldRuleBoxMapSizeWidthEdit"):SetText(edit:GetText())
  self.setData.width = edit:GetText()
end

function createWorldTempDetailCtrl:CheckBtnTemplateOnClick()
  local btnName = this:GetName()
  local tick = getglobal(this:GetName() .. "Tick")
  local id = this:GetClientID()
  local tick1 = getglobal("WorldRuleBoxMonster" .. id .. "Tick")
  if tick:IsShown() then
    tick:Hide()
    tick1:Hide()
    SetMonsterStatus(id, false)
    self.setData["monster" .. id] = false
  else
    tick:Show()
    tick1:Show()
    SetMonsterStatus(id, true)
    self.setData["monster" .. id] = true
  end
end
