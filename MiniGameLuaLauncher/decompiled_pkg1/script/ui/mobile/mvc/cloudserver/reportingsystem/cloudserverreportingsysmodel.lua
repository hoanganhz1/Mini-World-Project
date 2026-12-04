local CloudServerReportingSysModel = Class("CloudServerReportingSysModel", ClassList.UIBaseModel)

function CloudServerReportingSysModel:Create(param)
  return ClassList.CloudServerReportingSysModel.new(param)
end

function CloudServerReportingSysModel:Init()
  self.data.curReportType = 0
  self.data.tid = 0
  self.data.opUin = 0
  self.data.nickname = ""
  self.data.wid = 0
  self.data.title = ""
  self.data.roomId = 0
  self.data.screenShot = false
  self.data.content = ""
  self.data.chatType = 0
  self.data.chatTime = 0
  self.data.chatExt = 0
  self.data.hadSetSnapShot = false
  self.data.exitCleaning = false
end

function CloudServerReportingSysModel:GetReportDef(tid)
  if not tid or tid == 0 then
    return nil
  end
  for k, v in pairs(self.define.ReportDef) do
    if v.tid == tid then
      return v.content
    end
  end
  return nil
end

function CloudServerReportingSysModel:GetCurReportType()
  return self.data.curReportType or 0
end

function CloudServerReportingSysModel:SetCurReportType(_type)
  self.data.curReportType = _type
end

function CloudServerReportingSysModel:Reset()
  self:Init()
end
