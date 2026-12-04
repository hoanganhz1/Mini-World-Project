local RoomDetailModel = Class("RoomDetailModel", ClassList.UIBaseModel)

function RoomDetailModel:Create(param)
  return ClassList.RoomDetailModel.new(param)
end

function RoomDetailModel:Init(param)
  self.super:Init(param)
end

function RoomDetailModel:GetReportAptTraceid()
  local incomingParam = self:GetIncomingParam()
  if incomingParam then
    local appendReportInfo = incomingParam.rptInfo
    if "table" == type(appendReportInfo) then
      return appendReportInfo.RptTraceId
    end
  end
  return nil
end
