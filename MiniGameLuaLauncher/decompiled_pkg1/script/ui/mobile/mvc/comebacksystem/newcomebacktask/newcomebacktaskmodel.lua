local NewComeBackTaskModel = Class("NewComeBackTaskModel", ClassList.UIBaseModel)

function NewComeBackTaskModel:Create(param)
  return ClassList.NewComeBackTaskModel.new(param)
end

function NewComeBackTaskModel:Init()
  self.data.MissionIndex = {}
end

function NewComeBackTaskModel:GetMissions()
  local NewComeBackMissionInfo = GetInst("UserTaskDataManager").NewComeBackMissions
  local missions = NewComeBackMissionInfo and NewComeBackMissionInfo.msg and NewComeBackMissionInfo.msg.task
  return missions
end

function NewComeBackTaskModel:GetTaskPanelCellCount()
  return self.missionCount
end

function NewComeBackTaskModel:InitMissionIndex()
  self.data.MissionIndex = {}
  self.missionCount = 0
  local missions = self:GetMissions()
  if missions then
    local len = 0
    for k, v in pairs(missions) do
      if type(k) == "string" then
        k = string.gsub(k, "_", ".")
        k = tonumber(k)
      end
      if v.event == 7 then
      else
        for key, value in pairs(v.target_bonus) do
          len = len + 1
          self.missionCount = self.missionCount + 1
          self.data.MissionIndex[len] = {
            value = k * 1000 + key,
            info = value,
            mission = v,
            key = key
          }
        end
      end
    end
  end
  table.sort(self.data.MissionIndex, function(a, b)
    local taskA = a.mission
    local taskInfoA = a.info
    local taskB = b.mission
    local taskInfoB = b.info
    if taskInfoA.status ~= taskInfoB.status then
      if taskInfoA.status == 1 then
        return true
      elseif taskInfoB.status == 1 then
        return false
      end
      return taskInfoA.status < taskInfoB.status
    else
      if taskA.id_order and taskB.id_order then
        if taskA.id_order ~= taskB.id_order then
          return taskA.id_order < taskB.id_order
        elseif taskA.event == taskB.event then
          if taskA.event == 9 then
            return taskInfoA.num < taskInfoB.num
          elseif taskA.event == 2 then
            return taskInfoA.time < taskInfoB.time
          end
        end
      end
      return a.value < b.value
    end
  end)
end

function NewComeBackTaskModel:GetMissionIndex()
  return self.data.MissionIndex
end

function NewComeBackTaskModel:SetComeBackMissionTime(interval)
  self.data.MissionTime = interval or 0
end

function NewComeBackTaskModel:GetComeBackMissionTime()
  return self.data.MissionTime or 0
end

function NewComeBackTaskModel:SetMissionTimerId(timerId)
  self.data.MissionTimerId = timerId
end

function NewComeBackTaskModel:GetMissionTimerId()
  return self.data.MissionTimerId
end
