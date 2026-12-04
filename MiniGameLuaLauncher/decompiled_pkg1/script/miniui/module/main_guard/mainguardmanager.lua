local MainGuardManager = Class("MainGuardManager")
local instance, hasInit

function MainGuardManager:GetInst()
  if instance == nil then
    instance = ClassList.MainGuardManager.instance()
  end
  return instance
end

function MainGuardManager:init()
  if hasInit then
    return
  end
  hasInit = 1
  instance.status = {}
  instance:requestGuardStatus(instance:handler(instance, instance.onGuardStatusCallBack))
end

function MainGuardManager:checkRedFlag()
  local redFlag = getglobal("MiniLobbyFrameTopActivityRoomBoxMainGuardBtnRedTag")
  if not redFlag then
    return
  end
  if not instance.status then
    redFlag:Hide()
    return
  end
  if instance.status.join_status == 0 or instance.status.join_status == 3 then
    redFlag:Show()
  elseif instance.status.join_status == 1 and instance.status.sign_status == 1 then
    redFlag:Show()
  else
    redFlag:Hide()
  end
end

function MainGuardManager:requestGuardStatus(call_back)
  local s1 = http_getS1()
  local url = string.format("%sminiw/mission?act=growthguard_status&%s", g_http_root, s1)
  ns_http.func.rpc(url, call_back, nil, nil, true)
end

function MainGuardManager:onGuardStatusCallBack(rec)
  if rec and rec.ret and rec.ret == 0 then
    local msg = rec and rec.msg and rec.msg.status or rec and rec.msg or {}
    instance.status.join_status = msg.join_status or 0
    instance.status.sign_status = msg.sign_status or 0
    instance.status.sign_count = msg.sign_count or 0
    instance.status.finish_time = msg.finish_time or 1632369799
    instance:checkRedFlag()
  end
end

function MainGuardManager:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end
