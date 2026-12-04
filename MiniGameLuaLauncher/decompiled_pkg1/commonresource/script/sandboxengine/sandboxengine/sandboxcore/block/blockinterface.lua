function isOpenBlockEventTest()
  return true
end

function CheckCanGenerateBlockByLua(resid)
  return LuaBlockMaterialFactory:checkCanGenerateBlockByLua(resid)
end

function GenerateBlockByLua(resid)
  local mtl = LuaBlockMaterialFactory:generateBlock(resid)
  return mtl
end

function GetBlockTestCfg(strName)
  local dir = LuaInterface:getStdioRoot() .. "data/temp/block_test_cfg/"
  if not gFunc_isStdioDirExist(dir) then
    gFunc_makeStdioDir(dir)
  end
  local hotupdate_file_path = dir .. "Block_Cfg.lua"
  local cfg
  local file = io.open(hotupdate_file_path, "r+")
  if file then
    local str = file:read("*a")
    local global = loadstring(str)()
    file:close()
    cfg = global[strName]
  end
  return cfg
end

function GetVoidBlockTurnRate()
  local hitRate = 100
  local cfg = GetBlockTestCfg("VoidBlock")
  if cfg then
    hitRate = cfg.hitRate
  end
  return hitRate
end
