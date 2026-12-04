local CreatorFestivalLotteryModel = Class("CreatorFestivalLotteryModel", ClassList.UIBaseModel)

function CreatorFestivalLotteryModel:Create(param)
  return ClassList.CreatorFestivalLotteryModel.new(param)
end

function CreatorFestivalLotteryModel:Init()
  self.data.giftStopIndex = 0
  self.data.rotateIndex = 0
  self.data.wheelUpdateTime = 0
  self.data.rotateStatus = nil
  self.data.times = 0
  self.data.rotateData = nil
  self.data.closeTime = 0
end

function CreatorFestivalLotteryModel:GetMapId(clientId)
  local maplist = GetInst("CreatorFestivalService"):GetMapIds()
  if maplist then
    return maplist[clientId]
  end
  return nil
end

function CreatorFestivalLotteryModel:GetMapClientIdByOwid(owid)
  if owid == nil then
    return nil
  end
  for ci = 1, self.define.MapMax do
    if self:GetMapId(ci) == owid then
      return ci
    end
  end
  return nil
end

function CreatorFestivalLotteryModel:SetGiftStopIndex(giftStopIndex)
  self.data.giftStopIndex = giftStopIndex
end

function CreatorFestivalLotteryModel:GetGiftStopIndex()
  return self.data.giftStopIndex
end

function CreatorFestivalLotteryModel:SetRotateIndex(index)
  self.data.rotateIndex = index
end

function CreatorFestivalLotteryModel:GetRotateIndex()
  return self.data.rotateIndex
end

function CreatorFestivalLotteryModel:SetWheelUpdateTime(time)
  self.data.wheelUpdateTime = time
end

function CreatorFestivalLotteryModel:GetWheelUpdateTime()
  return self.data.wheelUpdateTime
end

function CreatorFestivalLotteryModel:IsRotateWheel()
  return self:GetRotateIndex() >= self:GetGiftStopIndex()
end

function CreatorFestivalLotteryModel:SetRotateStatus(statusTab)
  self.data.rotateStatus = statusTab
end

function CreatorFestivalLotteryModel:GetRotateStatus()
  return self.data.rotateStatus
end

function CreatorFestivalLotteryModel:GetTaskTime()
  if self.data.rotateStatus and self.data.rotateStatus.msg then
    return self.data.rotateStatus.msg.nextTime
  end
  return nil
end

function CreatorFestivalLotteryModel:SetCurTask(task)
  self.data.task = task
end

function CreatorFestivalLotteryModel:GetCurTask()
  return self.data.task
end

function CreatorFestivalLotteryModel:SetTimes(times)
  self.data.times = times or 0
end

function CreatorFestivalLotteryModel:GetTimes()
  return self.data.times
end

function CreatorFestivalLotteryModel:SetRotateData(rotate)
  self.data.rotateData = rotate
end

function CreatorFestivalLotteryModel:GetRotateData()
  return self.data.rotateData
end

function CreatorFestivalLotteryModel:SetCloseTime(time)
  self.data.closeTime = time
end

function CreatorFestivalLotteryModel:GetCloseTime()
  return self.data.closeTime
end
