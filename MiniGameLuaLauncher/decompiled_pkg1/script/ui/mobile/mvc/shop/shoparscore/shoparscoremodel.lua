local ShopARScoreModel = Class("ShopARScoreModel", ClassList.UIBaseModel)

function ShopARScoreModel:Create(param)
  return ClassList.ShopARScoreModel.new(param)
end

function ShopARScoreModel:Init()
  self.Grade = 0
  self.Percent = 0
  self.TagID = 0
  self.TagID1 = 0
  self.TagID2 = 0
  self.NumPlayTime = 3
  self.CloseTime = 5
  self.Play1Stop = false
  self.ProbabilityConfig = {
    Probability = {},
    Percent = {},
    Grade = {},
    TagID = {}
  }
end

function ShopARScoreModel:GetGrade()
  return self.Grade
end

function ShopARScoreModel:GetPercent()
  return self.Percent
end

function ShopARScoreModel:GetTagID()
  return self.TagID
end

function ShopARScoreModel:GetTagID1()
  return self.TagID1
end

function ShopARScoreModel:GetTagID2()
  return self.TagID2
end

function ShopARScoreModel:GetNumPlayTime()
  return self.NumPlayTime
end

function ShopARScoreModel:SetNumPlayTime(time)
  self.NumPlayTime = time
end

function ShopARScoreModel:GetCloseTime()
  return self.CloseTime
end

function ShopARScoreModel:SetCloseTime(time)
  self.CloseTime = time
end

function ShopARScoreModel:GetPlay1Stop()
  return self.Play1Stop
end

function ShopARScoreModel:SetPlay1Stop(isStop)
  self.Play1Stop = isStop
end

function ShopARScoreModel:ResetInfo()
  self.Grade = 0
  self.Percent = 0
  self.TagID = 0
  self.NumPlayTime = 3
  self.CloseTime = 5
  self.Play1Stop = false
end

function ShopARScoreModel:Random()
  local r1 = math.random(1000)
  math.randomseed(math.random(1000))
  local r2 = math.random(1000)
  math.randomseed(os.time() % 1000 + r1 + r2)
  local r3 = math.random(1000)
  local r4 = math.random(r1 * r2) % 100
  if r4 <= 0 then
    r4 = 3
  end
  return r4
end

function ShopARScoreModel:RandomGrade(gIndex)
  local grade, percent
  local gradeGroup = self.ProbabilityConfig.Grade[gIndex]
  local randomGrade = self:Random()
  local gradeIndex = 1
  local k, v
  local n = 0
  if gradeGroup then
    while true do
      if next(gradeGroup, k) then
        k, v = next(gradeGroup, k)
        n = n + 1
        if n == randomGrade then
          gradeIndex = k
          break
        end
      else
        k = nil
      end
    end
    grade = self.ProbabilityConfig.Grade[gIndex][gradeIndex]
    percent = self.ProbabilityConfig.Percent[gIndex][gradeIndex]
  end
  return grade, percent
end

function ShopARScoreModel:RandomTagID(gIndex)
  local tagIndex = 0
  local tagGroup = self.ProbabilityConfig.TagID[gIndex]
  local randomID = self:Random()
  local tagid = 0
  local k, v
  local n = 0
  if tagGroup then
    while true do
      if next(tagGroup, k) then
        k, v = next(tagGroup, k)
        n = n + 1
        if n == randomID then
          tagIndex = k
          break
        end
      else
        k = nil
      end
    end
    tagid = self.ProbabilityConfig.TagID[gIndex][tagIndex]
  end
  return tagid
end

function ShopARScoreModel:SetRandomGrade()
  local grade, percent, tagid
  local randomGroup = self:Random()
  local gNum = 0
  local gIndex = 0
  for i = 1, table.getn(self.ProbabilityConfig.Probability) do
    gNum = gNum + tonumber(self.ProbabilityConfig.Probability[i])
    if randomGroup <= gNum then
      gIndex = i
      break
    end
  end
  print("GetRandomGrade1", gIndex)
  grade, percent = self:RandomGrade(gIndex)
  tagid = self:RandomTagID(gIndex)
  print("GetRandomGrade2", grade, percent, tagid)
  self.Grade = grade
  self.Percent = percent
  self.TagID = tagid
  self.TagID1 = math.random(20260, 20269)
  self.TagID2 = math.random(20270, 20279)
  return
end

function ShopARScoreModel:InitProbabilityConfig()
  local configNum = DefMgr:getARGradeDefSize()
  local tempConfig = {}
  local probabilityConfig = self.ProbabilityConfig
  for i = 1, configNum do
    local config = DefMgr:getARGradeDef(i)
    if config then
      table.insert(tempConfig, config)
    end
  end
  local tempGrade = {}
  for k, v in pairs(tempConfig) do
    if v.Group then
      self.ProbabilityConfig.Probability[v.Group] = v.Probability
      if not self.ProbabilityConfig.Percent[v.Group] then
        self.ProbabilityConfig.Percent[v.Group] = {}
      end
      table.insert(self.ProbabilityConfig.Percent[v.Group], v.Percent)
      if not self.ProbabilityConfig.Grade[v.Group] then
        self.ProbabilityConfig.Grade[v.Group] = {}
      end
      table.insert(self.ProbabilityConfig.Grade[v.Group], v.Grade)
      if not self.ProbabilityConfig.TagID[v.Group] then
        self.ProbabilityConfig.TagID[v.Group] = {}
      end
      if v.WordID and v.WordID ~= 0 then
        table.insert(self.ProbabilityConfig.TagID[v.Group], v.WordID)
      end
    end
  end
  print("InitProbabilityConfig", self.ProbabilityConfig)
end
