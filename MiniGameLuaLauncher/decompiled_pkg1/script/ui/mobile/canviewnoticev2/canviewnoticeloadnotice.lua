local CanViewNoticeLoadNotice = Class("CanViewNoticeLoadNotice")

function CanViewNoticeLoadNotice:DealNotice(cfg)
  self:saveCfg(cfg)
  self:sortCfg()
end

function CanViewNoticeLoadNotice:saveCfg(cfg)
  self.cfg = {}
  for i, v in ipairs(cfg) do
    if v.annType == 3 then
      table.insert(self.cfg, deep_copy_table(v))
    end
  end
end

function CanViewNoticeLoadNotice:sortCfg()
  table.sort(self.cfg, function(cfgA, cfgB)
    return cfgB < cfgA
  end)
end

function CanViewNoticeLoadNotice:Invoke()
  if IsPushEnter() and IsAutoLogin() and ABTestMgr.IsABHitExpAccount("work_home_push_nologin") then
    return
  end
  LoadingNotice()
end

if not _G.CanViewNoticeLoadNotice then
  _G.CanViewNoticeLoadNotice = CanViewNoticeLoadNotice:new()
end
