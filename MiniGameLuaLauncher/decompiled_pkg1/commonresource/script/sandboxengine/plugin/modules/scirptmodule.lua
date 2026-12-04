function script_module_init()
  return
end

function CallModuleScript(modulename, functionname, ...)
  print("CallModuleScript")
  print("modulename :", modulename)
  print("functionname :", functionname)
  print(...)
  print("CallModuleScript .....")
  if not modulename or not functionname then
    print("modulename is nil or functionname is nil. CallModuleScript failed")
    assert(0)
    return
  end
  local module = _G[modulename]
  local method = module and module[functionname]
  if not method then
    print("method is nil. CallModuleScript failed")
    assert(0)
    return
  end
  local ret = {
    method(module, ...)
  }
  if not ret[1] then
    print("CallModuleScript failed")
    assert(0)
    return
  end
  print("CallModuleScript success")
end
