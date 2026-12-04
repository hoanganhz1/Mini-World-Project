local GameHallMergeReport = ClassEx("GameHallMergeReport")

function GameHallMergeReport:Init(param)
  param = param or {}
  self.RptSceneID = param.RptSceneID
  self.cacheData = {}
  self.check_gen = nil
  self.report_delay = 1
  self.merge_max = 10
  self.merge_info_key = {
    standby1 = true,
    standby2 = true,
    standby3 = true,
    slot = true,
    cid = true,
    button_state = true,
    alg_inter = true
  }
end

function GameHallMergeReport:AddRptData(tk, cID, oID, event, eventTb)
  if tk and cID and oID and event and eventTb then
    local RptRequestID = eventTb.RptRequestID or ""
    self.cacheData[cID] = self.cacheData[cID] or {}
    self.cacheData[cID][oID] = self.cacheData[cID][oID] or {}
    self.cacheData[cID][oID][event] = self.cacheData[cID][oID][event] or {}
    self.cacheData[cID][oID][event][RptRequestID] = self.cacheData[cID][oID][event][RptRequestID] or {}
    self.cacheData[cID][oID][event][RptRequestID][tk] = eventTb or {}
    self:TickReportDelay()
  end
end

function GameHallMergeReport:TickReportDelay()
  threadpool:work(function()
    if self.check_gen or not next(self.cacheData) then
      return
    end
    
    local function callFunc()
      local cacheData = self.cacheData
      self.cacheData = {}
      self:ReportCaches(cacheData)
      self.check_gen = nil
      self:TickReportDelay()
    end
    
    self.check_gen = threadpool:timer(self.report_delay, self.report_delay, nil, callFunc)
  end)
end

function GameHallMergeReport:ReportNow()
  local cacheData = self.cacheData
  self.cacheData = {}
  self:ReportCaches(cacheData)
end

function GameHallMergeReport:ReportCaches(cacheData)
  if "table" == type(cacheData) then
    for cID, tabA in pairs(cacheData) do
      for oID, tabB in pairs(tabA) do
        for event, tabC in pairs(tabB) do
          for RptRequestID, tabD in pairs(tabC) do
            local dirty = false
            local cnt = 0
            local tmp = {}
            for _, eventTb in pairs(tabD) do
              if "table" == type(eventTb) then
                for key, value in pairs(eventTb) do
                  if self.merge_info_key[key] then
                    tmp[key] = tmp[key] or {}
                    table.insert(tmp[key], tostring(value))
                  end
                end
                cnt = cnt + 1
                if cnt < self.merge_max then
                  dirty = true
                else
                  local eventTb = {}
                  for key, value in pairs(tmp) do
                    eventTb[key] = table.concat(value, ",")
                  end
                  tmp = {}
                  cnt = 0
                  eventTb.RptRequestID = RptRequestID
                  self:StandbyReport(cID, oID, event, eventTb)
                  dirty = false
                end
              end
            end
            if dirty then
              local eventTb = {}
              for key, value in pairs(tmp) do
                eventTb[key] = table.concat(value, ",")
              end
              tmp = {}
              eventTb.RptRequestID = RptRequestID
              self:StandbyReport(cID, oID, event, eventTb)
              dirty = false
            end
          end
        end
      end
    end
  end
end

function GameHallMergeReport:StandbyReport(cID, oID, event, eventTb)
  if self.RptSceneID and cID and oID then
    GetInst("GameHallToolInterface"):StandbyReport(self.RptSceneID, cID, oID, event, eventTb)
  end
end
