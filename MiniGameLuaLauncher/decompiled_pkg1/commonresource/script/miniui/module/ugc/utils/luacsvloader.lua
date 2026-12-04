local LuaCsvLoader = Class("LuaCsvLoader")
local instance

function LuaCsvLoader:GetInst()
  if instance == nil then
    instance = ClassList.LuaCsvLoader.instance()
  end
  return instance
end

function LuaCsvLoader:Init()
  self.bLoaded = false
end

function LuaCsvLoader:LoadCsv(name)
  self.bLoaded = LuaDefCsv:LoadCsvTab(name)
  return self.bLoaded
end

function LuaCsvLoader:UnLoadCsv()
  self.bLoaded = false
end

function LuaCsvLoader:GetLineNum()
  if not self.bLoaded then
    return 0
  end
  return LuaDefCsv:GetLineNum()
end

function LuaCsvLoader:GetStrWithRowAndCol(row, col)
  if not self.bLoaded then
    return ""
  end
  return LuaDefCsv:GetStrWithRowAndCol(row, col)
end

function LuaCsvLoader:GetOneLine(row, colsize)
  if not self.bLoaded then
    return nil
  end
  return LuaDefCsv:GetOneLine(row, colsize)
end
