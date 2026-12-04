local HomeEventRecordModel = Class("HomeEventRecordModel", ClassList.UIBaseModel)

function HomeEventRecordModel:Create(param)
  return ClassList.HomeEventRecordModel.new(param)
end

function HomeEventRecordModel:Init()
end

function HomeEventRecordModel:UpdateData(comm_data)
  self.data.RecordData = comm_data.event_visit or {}
  self.data.RemindData = comm_data.event_home or {}
end

function HomeEventRecordModel:GetRecordDataByIdx(idx)
  return self.data.RecordData[idx]
end

function HomeEventRecordModel:GetRecordData()
  return self.data.RecordData
end

function HomeEventRecordModel:GetRecordDataCount()
  return #self.data.RecordData
end

function HomeEventRecordModel:GetRemindDataByIdx(idx)
  return self.data.RemindData[idx]
end

function HomeEventRecordModel:GetRemindData()
  return self.data.RemindData
end

function HomeEventRecordModel:GetRemindDataCount()
  return #self.data.RemindData
end
