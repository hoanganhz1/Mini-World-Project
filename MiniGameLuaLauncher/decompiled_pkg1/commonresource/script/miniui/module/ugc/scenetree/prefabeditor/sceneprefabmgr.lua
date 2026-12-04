local ScenePrefabMgr = ClassEx("ScenePrefabMgr")
local instance

function ScenePrefabMgr:GetInst()
  if instance == nil then
    instance = ClassList.ScenePrefabMgr.instance()
  end
  return instance
end

function ScenePrefabMgr:Init(param)
  self.LibDB = {}
  self.logoned = false
  self.uin = nil
  self.curMapDefaultLibDir = nil
  self.curMapDefaultProjUUID = nil
  self.curPrefab = nil
  self.SerializeType = {
    NormalSerialize = 1,
    UnSerialize = 2,
    DirectSerialize = 3
  }
  self.AllComponentList = nil
end

function ScenePrefabMgr:LogOn(uin)
  if self.logoned then
    return false
  end
  self.logoned = true
  self.uin = uin
  GetInst("SceneTreeUUIDMgr"):LogOn(uin)
  return true
end

function ScenePrefabMgr:LogOff()
  self.logoned = false
  self.uin = nil
  GetInst("SceneTreeUUIDMgr"):LogOff()
end

function ScenePrefabMgr:PlugMapDefaultLib(owid)
  if not owid then
    return nil
  end
  return self:PlugLib(self:GenMapDefaultLibDir(owid))
end

function ScenePrefabMgr:UnPlugMapDefaultLib(owid)
  if not owid then
    return nil
  end
  return self:UnPlugLib(self:GenMapDefaultLibDir(owid))
end

function ScenePrefabMgr:OpenMapDefaultLibPrefab(owid, prefabuuid)
  if not owid then
    return nil
  end
  self.curMapDefaultLibDir = self:GenMapDefaultLibDir(owid)
  local prefab = self:OpenPrefab(self.curMapDefaultLibDir, prefabuuid)
  return prefab
end

function ScenePrefabMgr:GetCurPrefab()
  return self.curPrefab
end

function ScenePrefabMgr:DeleteCurPrefab()
  if not self.curPrefab then
    return false
  end
  return self:DeletePrefab(self.curPrefab.libdir, self.curPrefab.uuid)
end

function ScenePrefabMgr:SaveCurPrefab()
  return self:SavePrefab(self.curPrefab)
end

function ScenePrefabMgr:PlugLib(libdir)
  if not self.LibDB then
    self.LibDB = {}
  end
  local lib = self.LibDB[libdir]
  if not lib or #lib == 0 then
    lib = self:LoadPrefabLib(libdir)
  end
  return lib
end

function ScenePrefabMgr:UnPlugLib(libdir)
  self.LibDB[libdir] = nil
end

function ScenePrefabMgr:LoadPrefabLib(libdir)
  local resList = GetInst("SceneTreeFileMgr"):GetResListByType(UgcAssetType.PREFAB)
  self.LibDB[libdir] = {}
  for i = 1, #resList do
    if resList[i] and not resList[i].id then
      local prefab = self:LoadPrefab(resList[i].id)
      if prefab then
        self:AddPrefab(libdir, prefab)
        self:OnPrefabLoaded(prefab)
      end
    end
  end
  return self.LibDB[libdir]
end

function ScenePrefabMgr:LoadPrefab(resid)
  local luaTable = GetInst("SceneTreeFileMgr"):UnSerializeFileToTable(resid, UgcAssetType.PREFAB)
  local prefab = self:UnSerializeObject(luaTable)
  if not prefab or not prefab.uuid then
    return nil
  end
  if not prefab.uin or prefab.uin ~= self.uin then
    return nil
  end
  return prefab
end

function ScenePrefabMgr:NewPrefab(newuuid)
  local uuid = 0
  if newuuid then
    uuid = self:GenPrefabUUID()
  end
  local param = {}
  param.uuid = uuid
  param.uin = self.uin
  local prefab = ClassList.ScenePrefab.new(param)
  return prefab
end

function ScenePrefabMgr:GenPrefabUUID()
  local uuid = GetInst("SceneTreeUUIDMgr"):GenUUIDBase()
  return uuid
end

function ScenePrefabMgr:CreatePrefab(dir)
  local prefab = self:NewPrefab(true)
end

function ScenePrefabMgr:OnPrefabLoaded(prefab)
end

function ScenePrefabMgr:OnPrefabCreated(prefab)
  prefab:OnCreated()
end

function ScenePrefabMgr:AddPrefab(libdir, prefab)
  if not self.LibDB[libdir] then
    self.LibDB[libdir] = {}
  end
  if self.LibDB[libdir][prefab.uuid] then
    return false
  end
  prefab:SetLibDir(libdir)
  self.LibDB[libdir][prefab.uuid] = prefab
  return true
end

function ScenePrefabMgr:OpenPrefab(libdir, uuid)
  local prefab = self:GetPrefabByUUID(libdir, uuid)
  if prefab then
    self:ClosePrefab()
    self.curPrefab = prefab
  end
  return prefab
end

function ScenePrefabMgr:ClosePrefab()
  if self.curPrefab then
    self:SaveCurPrefab()
  end
  self.curPrefab = nil
end

function ScenePrefabMgr:DeletePrefab(libdir, uuid)
  if not libdir or not uuid then
    return false
  end
  if not self.LibDB[libdir] or not self.LibDB[libdir][uuid] then
    return false
  end
  local prefab = self.LibDB[libdir][uuid]
  GetInst("SceneTreeFileMgr"):DeleteFile(prefab.uuid, UgcAssetType.PREFAB)
  self.LibDB[libdir][uuid] = nil
end

function ScenePrefabMgr:SavePrefab(prefab)
  if not prefab then
    return false
  end
  if self.uin ~= prefab.uin then
    return false
  end
  local json = GetInst("SceneTreeFileMgr"):table2json(self:SerializeObject(prefab))
  return GetInst("SceneTreeFileMgr"):SaveFile(prefab.uuid, UgcAssetType.PREFAB, json)
end

function ScenePrefabMgr:GetPrefabByUUID(libdir, uuid)
  if not self.LibDB[libdir] then
    return nil
  end
  return self.LibDB[libdir][uuid]
end

function ScenePrefabMgr:GenPrefabFileName(dir, prefabuuid)
  if not dir then
    return nil
  end
  if not prefabuuid then
    return nil
  end
  return dir .. "/" .. prefabuuid .. ".uprefab"
end

function ScenePrefabMgr:GenMapDefaultLibDir(owid)
  return "data/w" .. owid .. "/scenetree/prefab"
end
