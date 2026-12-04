local UIEvtHook = ClassEx("UIEvtHook")
local instance

function UIEvtHook:GetInst()
  instance = instance or ClassList.UIEvtHook:instance()
  return instance
end

function UIEvtHook:Init()
  self.m_supportEvts = {}
  self.m_supportEvts.GIE_UPDATE_ROOM = true
  self.m_supportEvts.GIE_RSCONNECT_RESULT = true
  self.m_supportEvts.GIE_RSCONNECT_RENT_RESULT = true
  self.m_equalEvtHook = {}
  self.m_prefixEvtHook = {}
  setmetatable(self.m_equalEvtHook, {
    __index = function(t, k)
      if rawget(t, k) == nil then
        rawset(t, k, {})
      end
      return t[k]
    end
  })
  setmetatable(self.m_prefixEvtHook, {
    __index = function(t, k)
      if rawget(t, k) == nil then
        rawset(t, k, {})
      end
      return t[k]
    end
  })
end

function UIEvtHook:RegisterEventEqualHook(evt, genkey)
  if evt and self.m_supportEvts[evt] then
    self.m_equalEvtHook[evt][genkey] = true
  end
end

function UIEvtHook:UNRegisterEventEqualHook(evt, genkey)
  if evt then
    self.m_equalEvtHook[evt][genkey] = nil
  end
end

function UIEvtHook:RegisterEventPrefixHook(evt, genPrefix)
  if evt and self.m_supportEvts[evt] then
    self.m_prefixEvtHook[evt][genPrefix] = true
  end
end

function UIEvtHook:UNRegisterEventPrefixHook(evt, genPrefix)
  if evt then
    self.m_prefixEvtHook[evt][genPrefix] = nil
  end
end

function UIEvtHook:EventHook(evt, ge, curgen)
  local hooked = false
  curgen = curgen or ""
  if evt and 0 < #evt and ge and self.m_supportEvts[evt] then
    local genkey = ge.genid
    if 0 < #genkey then
      if self.m_equalEvtHook[evt][genkey] then
        hooked = genkey ~= curgen
      else
        local genPrefix, genPosfix = self:ParsePrefixGenKey(genkey)
        if genPosfix and self.m_prefixEvtHook[evt][genPrefix] then
          hooked = genPrefix ~= curgen
        end
      end
    else
      hooked = genkey ~= curgen
    end
  end
  return hooked
end

function UIEvtHook:GenKeyWithPrefix(genPrefix)
  local posfix = "" .. gen_gid()
  return genPrefix .. "*" .. posfix, posfix
end

function UIEvtHook:ParsePrefixGenKey(genkey)
  local list = split(genkey, "*")
  if #list == 1 then
    return list[1], nil
  else
    return table.concat(list, "", 1, #list - 1), list[#list]
  end
end
