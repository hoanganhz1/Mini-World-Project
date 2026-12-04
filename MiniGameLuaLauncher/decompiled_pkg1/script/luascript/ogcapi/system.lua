local function _system_report_log(mapEvent, standyTb)
  local eventTb = {}
  
  eventTb.cid = tostring(getReportGameCid())
  eventTb.standby1 = tostring(mapEvent)
  for i = 2, 10 do
    local key = "standby" .. tostring(i)
    if standyTb and standyTb[key] then
      if type(standyTb[key]) == "string" then
        eventTb[key] = standyTb[key]
      elseif type(standyTb[key]) == "table" then
        local ok, jsonstr = pcall(JSON.encode, JSON, standyTb[key])
        if ok and jsonstr then
          eventTb[key] = jsonstr
        end
      else
        eventTb[key] = tostring(standbyTb[key])
      end
    end
  end
  standReportEvent(1003, "OGC_MAP_ACTION", "OgcEvent", "active", eventTb)
end

local function _system_open_browser_url(_url, _type)
  local newJumpUrl = GetInst("MutualParamsMgr"):ConvertUrl(_url) or _url
  local defaultType = _type or 2
  http_openBrowserUrl(newJumpUrl, defaultType)
end

OgcApiSystemReg("reportLog", _system_report_log, "\230\151\165\229\191\151\228\184\138\230\138\165", 0)
OgcApiSystemReg("openBrowserUrl", _system_open_browser_url, "\230\137\147\229\188\128\231\189\145\233\161\181", 0)
