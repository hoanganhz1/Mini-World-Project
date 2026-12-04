local CreatorInterestsModel = Class("CreatorInterestsModel", ClassList.UIBaseModel)

function CreatorInterestsModel:Create(param)
  return ClassList.CreatorInterestsModel.new(param)
end

function CreatorInterestsModel:Init(param)
  self.super:Init(param)
  self.interestsInfo = {}
  self.nameList = {}
  self.rightsList = {}
  self.levelAwardList = {}
  self.activityAwardList = {}
  self.levelCount = 0
  self.levelAwardState = {}
end

function CreatorInterestsModel:InitInterestsInfo(param)
  self.interestsInfo = param
  self.levelCount = #self.interestsInfo
  for i, v in ipairs(self.interestsInfo) do
    self.nameList[i] = v.name
    self.rightsList[i] = v.rightsList
    self.levelAwardList[i] = v.levelAwardList
    self.activityAwardList[i] = v.activityAwardList
  end
end

function CreatorInterestsModel:SetLevelAwardState(param)
  for k, v in pairs(param) do
    self.levelAwardState[k] = {}
    self.levelAwardState[k].status = v.status
    self.levelAwardState[k].id = v.id
  end
end

function CreatorInterestsModel:GetLevelCount()
  return self.levelCount
end

function CreatorInterestsModel:GetNameByIndex(index)
  return self.nameList[index]
end

function CreatorInterestsModel:GetRightsListByIndex(index)
  return self.rightsList[index]
end

function CreatorInterestsModel:GetLevelAwardListByIndex(index)
  return self.levelAwardList[index]
end

function CreatorInterestsModel:GetActivityAwardListByIndex(index)
  return self.activityAwardList[index]
end

function CreatorInterestsModel:GetLevelAwardStateByIndex(index)
  if self.levelAwardState[index] then
    return self.levelAwardState[index]
  end
  return {status = 0}
end

function CreatorInterestsModel:RefreshAwardState(index)
  if self.levelAwardState[index] then
    self.levelAwardState[index].status = 2
  end
end
