local SvrMapDetailModel = Class("SvrMapDetailModel", ClassList.UIBaseModel)

function SvrMapDetailModel:Create(param)
  return ClassList.SvrMapDetailModel.new(param)
end

function SvrMapDetailModel:Init(param)
  self.super:Init(param)
end

function SvrMapDetailModel:GetReportAptTraceid()
  local incomingParam = self:GetIncomingParam()
  if incomingParam then
    local appendReportInfo = incomingParam.extraParam
    if "table" == type(appendReportInfo) then
      return appendReportInfo.trace_id
    end
  end
  return nil
end

function SvrMapDetailModel:GetAppendDataByName(name)
  local data
  if self:GetIncomingParam() then
    local appendReportInfo = self:GetIncomingParam().extraParam
    if "table" == type(appendReportInfo) then
      data = appendReportInfo[name]
    end
  end
  return data
end

function SvrMapDetailModel:GetRequestID()
  local requestID
  if self:GetIncomingParam() then
    local appendReportInfo = self:GetIncomingParam().extraParam
    if "table" == type(appendReportInfo) then
      requestID = appendReportInfo.rptRequestID
    end
  end
  return requestID
end
