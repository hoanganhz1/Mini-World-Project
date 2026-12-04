local UgcFileSystem = Class("UgcFileSystem")
local instance

function UgcFileSystem:GetInst()
  if instance == nil then
    instance = ClassList.UgcFileSystem.instance()
  end
  return instance
end

function UgcFileSystem:Init()
end

function UgcFileSystem:Json2Table(json)
  local luaTable = json2table(json)
  return luaTable
end

function UgcFileSystem:Table2Json(luaTable)
  local json = JSON:encode(luaTable)
  return json
end

function UgcFileSystem:ReadFile(filename)
  local content
  if UGCModeMgr and UGCModeMgr.ReadFile then
    content = UGCModeMgr:ReadFile(filename)
  else
    content = gFunc_readTxtFile(filename)
  end
  return content
end

function UgcFileSystem:ReadAssetFile(filename)
  local content
  if UGCModeMgr and UGCModeMgr.ToAssetFilePath then
    local path = UGCModeMgr:ToAssetFilePath(filename)
    if path then
      return gFunc_readTxtByFullPath(path)
    end
  end
  return content
end

function UgcFileSystem:SaveFile(filename, strContant)
  if not strContant or strContant == "" then
    return
  end
  if UGCModeMgr and UGCModeMgr.SaveFileAsync then
    UGCModeMgr:SaveFileAsync(filename, strContant)
  else
    gFunc_writeTxtFile(filename, strContant)
  end
end

function UgcFileSystem:RenameFile(from, to)
  if UGCModeMgr and UGCModeMgr.RenameFile then
    UGCModeMgr:RenameFile(from, to)
  else
    gFunc_renameStdioPath(from, to)
  end
end

function UgcFileSystem:IsFileExisted(filename)
  if UGCModeMgr and UGCModeMgr.IsFileExisted then
    return UGCModeMgr:IsFileExisted(filename)
  else
    return gFunc_isFileExist(filename)
  end
end

function UgcFileSystem:IsStdioFileExisted(filepath)
  if UGCModeMgr and UGCModeMgr.IsStdioFileExisted then
    return UGCModeMgr:IsStdioFileExisted(filepath)
  else
    return gFunc_isStdioFileExist(filepath)
  end
end

function UgcFileSystem:DeleteFile(filename)
  if UGCModeMgr and UGCModeMgr.DeleteFile1 then
    UGCModeMgr:DeleteFile1(filename)
  else
    gFunc_deleteStdioFile(filename)
  end
end

function UgcFileSystem:IsDirExisted(dir)
  return gFunc_isStdioDirExist(dir)
end

function UgcFileSystem:MakeDir(dir)
  gFunc_makeStdioDir(dir)
end

function UgcFileSystem:DeleteDir(dir)
  gFunc_deleteStdioDir(dir)
end
