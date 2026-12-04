local BPMissionPushModel = Class("BPMissionPushModel", ClassList.UIBaseModel)

function BPMissionPushModel:Create(param)
  return ClassList.BPMissionPushModel.new(param)
end

function BPMissionPushModel:Init(param)
  print("kgq BPMissionPushModel", param)
  self.PushList = {}
end

function BPMissionPushModel:PopMission()
  if self.PushList[1] then
    return self.PushList[1]
  end
  return nil
end

function BPMissionPushModel:RemoveMission()
  if self.PushList[1] then
    table.remove(self.PushList, 1)
  end
end

function BPMissionPushModel:InsertPushList(list)
  for key, value in pairs(list) do
    table.insert(self.PushList, value)
  end
end
