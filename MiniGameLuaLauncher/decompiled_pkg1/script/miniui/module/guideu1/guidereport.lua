local GuideReport = Class("GuideReport")
local instance

local function _DebugGuideLog(...)
  DebugGuideLog("GuideReport", ...)
end

local function _initGuideReport(self)
  self.report_sceneid = "3910"
  self.report_cardid = "GUIDE_PAGE"
end

function GuideReport:GetInst()
  if instance == nil then
    instance = ClassList.GuideReport.instance()
    _initGuideReport(instance)
  end
  return instance
end

function GuideReport:ReportData(compId, eventCode, eventTb)
  local guideconfig = GetInst("GuideConfig")
  if not guideconfig:IsUseOldConfig() then
    standReportEvent(self.report_sceneid, self.report_cardid, compId, eventCode, eventTb)
  end
end

return GuideReport
