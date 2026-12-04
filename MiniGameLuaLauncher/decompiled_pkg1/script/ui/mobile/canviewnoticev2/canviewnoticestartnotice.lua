local CanViewNoticeStartNotice = Class("CanViewNoticeStartNotice")

function CanViewNoticeStartNotice:DealNotice(cfg)
  self:saveCfg(cfg)
  self:sortCfg()
  self:setData()
end

function CanViewNoticeStartNotice:setData()
  local cfg = self.cfg[1]
  if cfg then
    ns_start_notice.txt = CanViewNotice:GetContent(cfg)
    ns_start_notice.brief = CanViewNotice:GetScrollerText(cfg)
  else
    ns_start_notice.txt = ""
    ns_start_notice.brief = ""
  end
  ActiveMiniLobbyRotateNotice()
end

function CanViewNoticeStartNotice:saveCfg(cfg)
  self.cfg = {}
  for i, v in ipairs(cfg) do
    if v.annType == 4 then
      table.insert(self.cfg, deep_copy_table(v))
    end
  end
end

function CanViewNoticeStartNotice:sortCfg()
  table.sort(self.cfg, function(cfgA, cfgB)
    local bOrderNum = cfgB.properties.orderNum
    local aOrderNum = cfgA.properties.orderNum
    if bOrderNum ~= aOrderNum then
      return bOrderNum > aOrderNum
    end
    return cfgA.id > cfgB.id
  end)
end

function CanViewNoticeStartNotice:CheckCanShowBrief()
  if not self.cfg or not self.cfg[1] then
    return
  end
  local cfg = self.cfg[1]
  local lastFixNum = getkv("startNotice_fixNum" .. cfg.id) or 0
  local fixnum = cfg.properties.popSecond
  local now_ = getServerTime()
  if fixnum < now_ - lastFixNum then
    local rich = getglobal("MiniLobbyFrameBottomNoticeText")
    rich:Show()
    return true
  end
  return false
end

function CanViewNoticeStartNotice:SetHasShowBrief()
  if ns_start_notice.brief and ns_start_notice.brief ~= "" then
    local cfg = self.cfg[1]
    setkv("startNotice_fixNum" .. cfg.id, getServerTime())
  end
end

function CanViewNoticeStartNotice:Invoke()
end

if not _G.CanViewNoticeStartNotice then
  _G.CanViewNoticeStartNotice = CanViewNoticeStartNotice:new()
end
