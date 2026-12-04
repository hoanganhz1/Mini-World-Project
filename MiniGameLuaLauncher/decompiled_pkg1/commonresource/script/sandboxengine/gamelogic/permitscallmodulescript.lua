function PermitsCallModuleScript(functionname, ...)
  local modulename = "PermitsMgr"
  
  if _G.PermitsSubSystem then
    modulename = "PermitsSubSystem"
  end
  if not modulename or not functionname then
    MiniLog("modulename is nil or functionname is nil. PermitsCallModuleScript failed")
    assert(0)
    return
  end
  local module = _G[modulename]
  local method = module and module[functionname]
  if not method then
    MiniLog("method is nil. PermitsCallModuleScript failed . method name :" .. functionname)
    assert(0)
    return
  end
  local ret = {
    method(module, ...)
  }
  return ret[1]
end
