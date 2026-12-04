local CanViewNoticeStrongPop = Class("CanViewNoticeStrongPop")

function CanViewNoticeStrongPop:DealStrongPop(cfg)
  self:saveCfg(cfg)
  if #self.mArray_strongPopupConfig < 0 then
    return
  end
end

function CanViewNoticeStrongPop:saveCfg(cfg)
  self.mArray_strongPopupConfig = {}
  for i, v in ipairs(cfg) do
    if v.annType == 1 and self:checkRegTime(v.properties.targetUser) then
      table.insert(self.mArray_strongPopupConfig, deep_copy_table(v))
    end
  end
end

function CanViewNoticeStrongPop:sortCfg()
  table.sort(self.mArray_strongPopupConfig, function(a, b)
    if a == nil or b == nil then
      return false
    end
    local orderNumA = CanViewNotice:GetOrderNum(a)
    local orderNumB = CanViewNotice:GetOrderNum(b)
    if orderNumA ~= orderNumB then
      return orderNumA < orderNumB
    end
    local aStartTime = CanViewNotice:GetCfgTime(a)
    local bStartTime = CanViewNotice:GetCfgTime(b)
    if bStartTime ~= aStartTime then
      return aStartTime < bStartTime
    end
    return a.id > b.id
  end)
end

function CanViewNoticeStrongPop:setMaxNum()
  local validConfig = self.mArray_strongPopupConfig
  for i = #validConfig, 1, -1 do
    if i > GameEnum.eConstant.eMaxStrongPopupQueueLength then
      table.remove(validConfig, i)
    end
  end
end

function CanViewNoticeStrongPop:Invoke()
end

function CanViewNoticeStrongPop:checkRegTime(regInfo)
  if regInfo and tonumber(regInfo.type) == 0 then
    local start_time = 0
    local end_time = 878400
    start_time = regInfo.time or start_time
    end_time = regInfo.timeEnd or end_time
    local regTime = {startTime = start_time, endTime = end_time}
    local isNewUser = self:IsNewUser(regTime)
    return isNewUser
  end
  return true
end

function CanViewNoticeStrongPop:IsNewUser(regTime)
  if regTime then
    if AccountManager.get_account_create_time then
      local time_ = AccountManager:get_account_create_time() or 0
      if 0 < time_ then
        local hour = math.floor((getServerNow() - time_) / 86400 * 24)
        if hour >= regTime.startTime and hour < regTime.endTime then
          return true
        else
          return false
        end
      end
    else
      return false
    end
  end
  return false
end

if not _G.CanViewNoticeStrongPop then
  _G.CanViewNoticeStrongPop = CanViewNoticeStrongPop.new()
end
