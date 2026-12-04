local ExpValueEditModel = Class("ExpValueEditModel", ClassList.UIBaseModel)

function ExpValueEditModel:Create(param)
  return ClassList.ExpValueEditModel.new(param)
end

function ExpValueEditModel:Init()
  self.data.levelList = {}
  self.CurCurveIndex = 0
end

function ExpValueEditModel:Reset()
end

local m_TestDataType = 1

function ExpValueEditModel:LoadLevelListData()
  local testdata = self:CreateFastSetData(m_TestDataType, 1, 50, 10, 1000)
  if m_TestDataType == 1 then
    m_TestDataType = 2
  else
    m_TestDataType = 1
  end
  self.data.levelList = self:CopyData(testdata)
end

function ExpValueEditModel:GetLevelListData()
  return self.data.levelList
end

function ExpValueEditModel:SetLevelListData(levelList)
  self.data.levelList = self:CopyData(levelList)
end

function ExpValueEditModel:InitLevelValueByIndex(index, value)
  self.data.levelList[index] = {}
  self:SetLevelValueByIndex(index, value)
end

function ExpValueEditModel:SetLevelValueByIndex(index, value)
  self.data.levelList[index].value = math.floor(value)
end

function ExpValueEditModel:SetCurveIndex(index)
  self.CurCurveIndex = index
end

function ExpValueEditModel:GetCurveIndex()
  return self.CurCurveIndex
end

function ExpValueEditModel:TestSaveData()
  self.data.TestDatabase = self:CopyData(self.data.levelList)
end

function ExpValueEditModel:TestGetData()
  return self.data.TestDatabase
end

function ExpValueEditModel:CreateFastSetData(fastsetType, nLevel1, nLevel2, nExp1, nExp2)
  local levelList = {}
  if fastsetType == 1 then
    levelList = self:FastSetData1(nLevel1, nLevel2, nExp1, nExp2)
  elseif fastsetType == 2 then
    levelList = self:FastSetData2(nLevel1, nLevel2, nExp1, nExp2)
  elseif fastsetType == 3 then
    levelList = self:FastSetData3(nLevel1, nLevel2, nExp1, nExp2)
  end
  local index = 1
  for i = nLevel1, nLevel2 do
    self.data.levelList[i].value = levelList[index].value
    index = index + 1
  end
  return levelList
end

function ExpValueEditModel:FastSetData1(nLevel1, nLevel2, nExp1, nExp2)
  local ExpData = self:GetInitalExpData()
  if nLevel1 < nLevel2 then
    local a = (nExp1 - nExp2) / (nLevel1 - nLevel2)
    local b = nExp1 - a * nLevel1
    local index = 1
    for i = nLevel1, nLevel2 do
      local exp = a * i + b
      ExpData[index] = {}
      ExpData[index].value = math.floor(exp + 0.5)
      index = index + 1
    end
  end
  return ExpData
end

function ExpValueEditModel:FastSetData2(nLevel1, nLevel2, nExp1, nExp2)
  local ExpData = self:GetInitalExpData()
  if nLevel1 < nLevel2 then
    local a = (nExp1 - nExp2) / (nLevel1 * nLevel1 * nLevel1 - nLevel2 * nLevel2 * nLevel2)
    local b = nExp1 - a * (nLevel1 * nLevel1 * nLevel1)
    local index = 1
    for i = nLevel1, nLevel2 do
      local exp = a * (i * i * i) + b
      ExpData[index] = {}
      ExpData[index].value = math.floor(exp + 0.5)
      index = index + 1
    end
  end
  return ExpData
end

function ExpValueEditModel:FastSetData3(nLevel1, nLevel2, nExp1, nExp2)
  local c = 0.3
  local ExpData = self:GetInitalExpData()
  if nLevel1 < nLevel2 then
    local a = (nExp1 - nExp2) / (nLevel1 ^ c - nLevel2 ^ c)
    local b = nExp1 - a * nLevel1 ^ c
    local index = 1
    for i = nLevel1, nLevel2 do
      local exp = a * i ^ c + b
      ExpData[index] = {}
      ExpData[index].value = math.floor(exp + 0.5)
      index = index + 1
    end
  end
  return ExpData
end

function ExpValueEditModel:CopyData(src)
  local dest = {}
  if src then
    for i = 1, #src do
      dest[i] = {}
      dest[i].value = src[i].value
    end
  end
  return dest
end

function ExpValueEditModel:GetInitalExpData()
  local ExpData = {}
  for i = 1, 50 do
    ExpData[i] = {}
    ExpData[i].value = 100
  end
  return ExpData
end
