local CanViewNoticeFineNotice = Class("CanViewNoticeFineNotice")

function CanViewNoticeFineNotice:DealFineNotice(cfg)
  self:saveCfg(cfg)
  self:sortCfg()
  self:setMaxCfgNum()
  if getglobal("ActivityMainFrame") and getglobal("ActivityMainFrame"):IsShown() then
    ActivityMainFrame:sortTable()
  end
end

function CanViewNoticeFineNotice:saveCfg(cfg)
  self.fineCfg = {}
  for i, v in ipairs(cfg) do
    if v.annType == 2 then
      table.insert(self.fineCfg, deep_copy_table(v))
    end
  end
end

function CanViewNoticeFineNotice:setMaxCfgNum()
  if ns_sift.label_max < self.fineCfg then
    for i = ns_sift.label_max, #self.fineCfg do
      self.fineCfg[i] = nil
    end
  end
end

function CanViewNoticeFineNotice:sortCfg()
  table.sort(self.fineCfg, function(cfgA, cfgB)
    if cfgA.properties.orderNum ~= cfgB.properties.orderNum then
      return cfgA.properties.orderNum < cfgB.properties.orderNum
    end
    return cfgA.id < cfgB.id
  end)
  local retCfg = {}
  for i, canViewConfig in ipairs(self.fineCfg) do
    if retCfg[canViewConfig.properties.orderNum] then
      table.insert(retCfg, canViewConfig.properties.orderNum, canViewConfig)
    else
      table.insert(retCfg, canViewConfig)
    end
  end
  self.fineCfg = retCfg
end

function CanViewNoticeFineNotice:getCanPop()
  return false
end

function CanViewNoticeFineNotice:getPopItem()
  for _, v in ipairs(self.fineCfg) do
    if v.properties.popupAnnouncement then
      return v
    end
  end
  return nil
end

function CanViewNoticeFineNotice:Invoke()
  if ns_sift.open_cell_id == 0 then
    ns_sift.open_cell_id = 1
  end
  ActivityMainCtrl:SetSiftData()
end

if not _G.CanViewNoticeFineNotice then
  _G.CanViewNoticeFineNotice = CanViewNoticeFineNotice.new()
end
