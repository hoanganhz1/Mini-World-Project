local OverallManager = Class("OverallManager")
local instance

function OverallManager:GetInst()
  if instance == nil then
    instance = ClassList.OverallManager.instance()
  end
  return instance
end

function OverallManager:Init()
  self.m_report_request_id_index = 1
end

function OverallManager:generateRequestID()
  self.m_report_request_id_index = self.m_report_request_id_index and self.m_report_request_id_index + 1 or 1
  local val = GetClientInfo():getDeviceID() .. os.time() .. self.m_report_request_id_index
  return gFunc_getmd5(val)
end
