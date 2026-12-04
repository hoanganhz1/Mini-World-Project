local MapRuleTeamEditModel = Class("MapRuleTeamEditModel", ClassList.UIBaseModel)

function MapRuleTeamEditModel:Create(param)
  return ClassList.MapRuleTeamEditModel.new(param)
end

function MapRuleTeamEditModel:CreatEmptyItem(id)
  local data = {
    maxPeople = self.define.defaultMax,
    name = self.define.defaultName[id],
    check = false
  }
  return data
end

function MapRuleTeamEditModel:GetTotalLimit()
  local ret = 0
  for index, value in ipairs(self.data) do
    if value.check == true then
      ret = ret + value.maxPeople
    end
  end
  return ret
end

function MapRuleTeamEditModel:IsCheck(id)
  return self.data[id].check
end

function MapRuleTeamEditModel:SetItemCheck(id, b)
  self.data[id].check = b
end

function MapRuleTeamEditModel:SetItemName(id, name)
  self.data[id].name = name
end

function MapRuleTeamEditModel:SetItemMaxPeople(id, num)
  self.data[id].maxPeople = num
end

function MapRuleTeamEditModel:CurEditId()
  return self.curId
end

function MapRuleTeamEditModel:SetCurEditId(id)
  self.curId = id
  local wid = WorldMgr:getWorldId()
  local fwid = WorldMgr:getFromWorldID()
  self.langDesc = EditorLang:getLangByKey(wid, fwid, LangEnum.MapRuleTeamNamePrefix .. id)
end

function MapRuleTeamEditModel:GetLangDesc()
  return self.langDesc
end

function MapRuleTeamEditModel:IsEmpty()
  return self.empty
end

function MapRuleTeamEditModel:CheckEmpty()
  for index = 2, self.define.listMax do
    if self.data[index].check == true then
      self.empty = false
      return
    end
  end
  self.empty = true
  return self.empty
end

function MapRuleTeamEditModel:SetAllUnCheck()
  for index = 2, self.define.listMax do
    self.data[index].check = false
  end
  self.data[1].check = true
end

function MapRuleTeamEditModel:InitData()
  local MainCtrl = GetInst("UIManager"):GetCtrl("BasicSetting")
  for i = 1, self.define.listMax do
    if self.data[i] == nil then
      self.data[i] = self:CreatEmptyItem(i)
      InitDataItem(self, self.data[i], i - 1, MainCtrl)
      if 1 < i and self.data[i].check == true then
        self.empty = false
      end
    else
      self.data[i].maxPeople = self.data[i].maxPeople or self.define.defaultMax
      self.data[i].name = self.data[i].name or self.define.defaultName[i]
      self.data[i].check = self.data[i].check or false
      InitDataItem(self.data[i], i - 1, MainCtrl)
    end
  end
  if self.empty == true then
    self.data[1].check = true
  end
  local wid = G_GetFromMapid()
  if wid then
    local TeamType = self:GetWDescEx(wid, "TeamSetType")
    if TeamType then
      self.data.TeamType = TeamType
    else
      self.data.TeamType = 1
    end
    local TeamNum = self:GetWDescEx(wid, "TeamSetMaxNum")
    if TeamNum then
      self.data.TeamSetNum = TeamNum
      if 3 == TeamType then
        self.data.CustomNum = TeamNum
      end
    else
      self.data.TeamSetNum = 0
      self.data.CustomNum = self:GetDefaultNum()
    end
  end
end

function InitDataItem(self, data, teamId, MainCtrl)
  data.check = MainCtrl:getTeamEnable(teamId)
  data.maxPeople = MainCtrl:getTeamPlayerNum(teamId)
  local nameText = MainCtrl:getTeamName(teamId)
  nameText = GetEditorLangShowText(nameText, LangEnum.MapRuleTeamNamePrefix .. teamId + 1)
  if nameText == "" then
    nameText = self.define.defaultName[teamId + 1]
  end
  data.name = nameText
end

function MapRuleTeamEditModel:GetData()
  return self.data
end

function MapRuleTeamEditModel:CleanData()
  self.data = {}
end

function MapRuleTeamEditModel:GetItemData(id)
  return self.data[id]
end

function MapRuleTeamEditModel:setTeamType(idx)
  if idx then
    local wid = G_GetFromMapid()
    self.data.TeamType = idx
    self:SetWDescEx(wid, "TeamSetType", idx)
    if idx == 1 then
      self:SetWDescEx(wid, "TeamSetMaxNum", 0)
    end
  end
end

function MapRuleTeamEditModel:getTeamType()
  return self.data.TeamType
end

function MapRuleTeamEditModel:GetWDescEx(owid, key)
  if CSOWorldMgr and owid then
    if not CSOWorldMgr:findWDescExt(owid) then
      CSOWorldMgr:loadDescExt(owid)
    end
    return CSOWorldMgr:GetWDescExtValue(owid, key)
  end
  return nil
end

function MapRuleTeamEditModel:SetWDescEx(owid, key, value)
  if CSOWorldMgr and owid then
    if not CSOWorldMgr:findWDescExt(owid) then
      CSOWorldMgr:loadDescExt(owid)
    end
    CSOWorldMgr:UpdateWDescExt(owid, key, value)
  end
end

function MapRuleTeamEditModel:GetLevel()
  local devCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
  if devCtrl then
    return devCtrl:GetLevel()
  else
    return 0
  end
end

function MapRuleTeamEditModel:SetNum(value)
  self.data.TeamSetNum = value
  local wid = G_GetFromMapid()
  self:SetWDescEx(wid, "TeamSetMaxNum", value)
end

function MapRuleTeamEditModel:GetNum()
  return self.data.TeamSetNum
end

function MapRuleTeamEditModel:GetDefaultNum()
  if not self.data.DefaultTeamSetNum then
    self.data.DefaultTeamSetNum = 6
  end
  return self.data.DefaultTeamSetNum
end

function MapRuleTeamEditModel:SetCustomNum(num)
  self.data.CustomNum = num
end

function MapRuleTeamEditModel:GetCustomNum()
  return self.data.CustomNum
end

function MapRuleTeamEditModel:Init()
  self.data = {}
  self.empty = true
  self.langDesc = nil
  self:InitData()
end
