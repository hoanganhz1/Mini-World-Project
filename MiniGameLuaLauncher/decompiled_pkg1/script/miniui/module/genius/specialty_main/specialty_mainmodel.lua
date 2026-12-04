local Specialty_mainModel = Class("Specialty_mainModel", ClassList.UIBaseModel)

function Specialty_mainModel:Create(param)
  return ClassList.Specialty_mainModel.new(param)
end

function Specialty_mainModel:Init(param)
  self.super:Init(param)
end

function Specialty_mainModel:InitGeniusData()
  local tab = {}
  local geniusDef = Genius_Helper:GetOriginGeniusDef()
  for k, v in pairs(geniusDef or {}) do
    if v and v[0] then
      table.insert(tab, v[0])
    end
  end
  table.sort(tab, function(a, b)
    return a.ID < b.ID
  end)
  self.data.geniusData = tab
end

function Specialty_mainModel:GetGeniusDefShow()
  if not self.data.geniusData then
    self:InitGeniusData()
  end
  return self.data.geniusData
end

function Specialty_mainModel:GetInitOperateIdx()
  local curGenius = GetInst("GeniusMgr"):GetCurGeniusType()
  if curGenius and 0 <= curGenius then
    return self:GetIdxByGeniusType(curGenius)
  end
  return 1
end

function Specialty_mainModel:GetCurOperateGeniusType()
  local data = self:GetGeniusDefShow()
  return data[self.define.curOperateIdx].GeniusType or 0
end

function Specialty_mainModel:GetIdxByGeniusType(gType)
  local data = self:GetGeniusDefShow()
  for i, genius in ipairs(data) do
    if genius.GeniusType == gType then
      return i
    end
  end
  return 0
end
