local SceneProjectMgr = ClassEx("SceneProjectMgr")
local __private = {}
local instance

function SceneProjectMgr:GetInst()
  if instance == nil then
    instance = ClassList.SceneProjectMgr.instance()
  end
  return instance
end

function SceneProjectMgr:Init(param)
  self.LibDB = {}
  self.logoned = false
  self.uin = nil
  self.curMapDefaultLibDir = nil
  self.curMapDefaultProjUUID = nil
  self.curProject = nil
  self.AllComponentMap = nil
end

function SceneProjectMgr:LogOn(uin)
  if self.logoned then
    return false
  end
  self.logoned = true
  self.uin = uin
  GetInst("SceneTreeUUIDMgr"):LogOn(uin)
  return true
end

function SceneProjectMgr:LogOff()
  self.logoned = false
  self.uin = nil
  GetInst("SceneTreeUUIDMgr"):LogOff()
end

function SceneProjectMgr:PlugMapDefaultLib(owid)
  if not owid then
    return nil
  end
  self:PlugMapPrefabLib(owid)
  local ret = self:PlugLib(self:GenMapDefaultLibDir(owid), UgcAssetType.SCENE)
  if not ret then
    local defaultId = self:GenMapDefaultProjUUID(owid)
    local defaultDir = self:GenMapDefaultLibDir(owid)
    local defaultPath = self:GenProjectFileName(defaultDir, defaultId)
    if gFunc_isStdioFileExist(defaultPath) and gFunc_copyWritePathFileOrDir then
      local backupPath = defaultPath .. "." .. os.time()
      gFunc_copyWritePathFileOrDir(defaultPath, backupPath)
    end
  end
  return ret
end

function SceneProjectMgr:UnPlugMapDefaultLib(owid)
  if not owid then
    return nil
  end
  self:UnPlugMapPrefabLib(owid)
  return self:UnPlugLib(self:GenMapDefaultLibDir(owid))
end

function SceneProjectMgr:OpenMapDefaultProject(owid)
  if not owid then
    return nil
  end
  self.curMapDefaultLibDir = self:GenMapDefaultLibDir(owid)
  self.curMapDefaultProjUUID = self:GenMapDefaultProjUUID(owid)
  local project = self:OpenProject(self.curMapDefaultLibDir, self.curMapDefaultProjUUID)
  if not project then
    project = self:NewProject(false)
    project:SetUUID(self.curMapDefaultProjUUID)
    self:AddProject(self.curMapDefaultLibDir, project)
    self:OnProjectCreated(project)
    self.curProject = project
  end
  return project
end

function SceneProjectMgr:CopyProjectByUUID(srcuuid)
  local srcProject = self:FindProject(srcuuid)
  if not srcProject then
    return nil
  end
  return self:CopyProject(srcProject)
end

function SceneProjectMgr:CopyProject(srcProject)
  if not srcProject then
    return nil
  end
  local project
  local contant = {}
  if GetInst("SceneTreeInterface"):IsSceneProject(srcProject) then
    project = self:NewProject(true)
  else
    project = self:NewPrefab(true)
  end
  srcProject:SerializeTo(contant, SceneTreeDefine.SerializeType.NodeCopy)
  project:UnSerialize(contant)
  self:AddProject(srcProject.libdir, project)
  self:OnProjectCreated(project)
  self:SaveProject(project)
  return project
end

function SceneProjectMgr:PlugMapPrefabLib(owid)
  if not owid then
    return nil
  end
  return self:PlugLib(self:GenMapPrefabDir(owid), UgcAssetType.PREFAB)
end

function SceneProjectMgr:UnPlugMapPrefabLib(owid)
  if not owid then
    return nil
  end
  return self:UnPlugLib(self:GenMapPrefabDir(owid))
end

function SceneProjectMgr:OpenMapPrefab(owid, uuid)
  if not owid then
    return nil
  end
  local dir = self:GenMapPrefabDir(owid)
  local prefab = self:OpenProject(dir, uuid)
  return prefab
end

function SceneProjectMgr:OpenNodeReferPrefab(noderefer)
  if not noderefer then
    return nil
  end
  if not noderefer:GetPrefabRefer() then
    return nil
  end
  local prefab = self:GetNodeReferPrefab(noderefer)
  if not self:DoOpenProject(prefab) then
    return nil
  end
  return prefab
end

function SceneProjectMgr:OpenPrefabByResourceId(resourceid)
  if UgcAssetMgr.ReleaseCache then
    UgcAssetMgr:ReleaseCache(resourceid)
  end
  local prefab = GetInst("SceneProjectMgr"):LoadAssetProject(resourceid, UgcAssetType.PREFAB)
  if prefab then
    self:ReplaceProject(prefab)
    if not self:DoOpenProject(prefab) then
      return nil
    end
  end
  return prefab
end

function SceneProjectMgr:SaveNodeToMapPrefabLib(owid, node, unzip)
  local dir = self:GenMapPrefabDir(owid)
  return self:SaveNodeToPrefab(node, dir, unzip)
end

function SceneProjectMgr:GetNodeReferPrefab(noderefer)
  if not noderefer then
    return nil
  end
  local prefabuuid = noderefer:GetPrefabUUID()
  if not prefabuuid then
    return nil
  end
  return self:FindProject(prefabuuid)
end

function SceneProjectMgr:SaveNodeToPrefab(node, dir, unzip)
  local prefab = self:CreatePrefabFromNode(node, dir)
  if not prefab then
    return nil
  end
  self:SaveProject(prefab, unzip)
  self:SaveCurProject()
  if prefab.SnapShot then
    prefab:SnapShot()
  end
  return prefab
end

function SceneProjectMgr:CreatePrefabFromNode(node, dir)
  if not node then
    return nil
  end
  local prefab = self:NewPrefab(true)
  prefab:CreateFromNode(node)
  self:AddProject(dir, prefab)
  return prefab
end

function SceneProjectMgr:CreateEmptyPrefab(dir)
  local prefab = self:NewPrefab(true)
  self:AddProject(dir, prefab)
  return prefab
end

function SceneProjectMgr:ResetNodeReferFromPrefab(noderefer)
  local prefab = self:GetNodeReferPrefab(noderefer)
  if not prefab then
    return nil
  end
  return prefab:ResetNode(noderefer)
end

function SceneProjectMgr:SyncNodeReferToPrefab(noderefer)
  local prefab = self:GetNodeReferPrefab(noderefer)
  if not prefab then
    return false
  end
  local ret = prefab:SyncFromNode(noderefer)
  if ret then
    self:SaveProject(prefab)
    if prefab.SnapShot then
      prefab:SnapShot()
    end
  end
  return ret
end

function SceneProjectMgr:SyncPrefabToAllNodeRefers(prefab)
end

function SceneProjectMgr:GetCurProject()
  return self.curProject
end

function SceneProjectMgr:DeleteCurProject()
  if not self.curProject then
    return false
  end
  return self:DeleteProject(self.curProject.libdir, self.curProject.uuid)
end

function SceneProjectMgr:SaveCurProject()
  return self:SaveProject(self.curProject)
end

function SceneProjectMgr:PlugLib(libdir, assetType)
  if not self.LibDB then
    self.LibDB = {}
  end
  local projectlib = self.LibDB[libdir]
  if not projectlib or #projectlib == 0 then
    projectlib = self:LoadProjectLib(libdir, assetType)
  end
  return projectlib
end

function SceneProjectMgr:UnPlugLib(libdir)
  self.LibDB[libdir] = nil
end

function SceneProjectMgr:LoadProjectLib(libdir, assetType)
  local resList = GetInst("SceneTreeFileMgr"):GetResListByType(assetType)
  self.LibDB[libdir] = {}
  for i = 1, #resList do
    if resList[i] and resList[i].id then
      local project = self:LoadProject(resList[i].id, assetType, libdir)
      if project then
        self:AddProject(libdir, project)
        self:OnProjectLoaded(project)
      end
    end
  end
  return self.LibDB[libdir]
end

function SceneProjectMgr:ImportProject(resid, assetType, libdir)
  if self:FindProject(resid) then
    return
  end
  local project = self:LoadProject(resid, assetType, libdir)
  if project then
    self:AddProject(libdir, project)
    self:OnProjectLoaded(project)
  end
end

function SceneProjectMgr:LoadProject(resid, assetType, libdir)
  local luaTable = GetInst("SceneTreeFileMgr"):UnSerializeFileToTable(resid, assetType)
  local project = self:UnSerializeObject(luaTable)
  if not project or not project.uuid then
    return nil
  end
  project:UpdateVersion()
  if not project.uin or project.uin ~= self.uin then
    return nil
  end
  return project
end

function SceneProjectMgr:LoadAssetProject(resid, assetType)
  local luaTable = GetInst("SceneTreeFileMgr"):UnSerializeFileToTable(resid, assetType)
  local project = self:UnSerializeObject(luaTable)
  if not project or not project.uuid then
    return nil
  end
  project:OnLoaded()
  return project
end

function SceneProjectMgr:NewSceneTreeByType(classname, newuuid)
  local uuid = 0
  if newuuid then
    uuid = self:GenProjectUUID()
  end
  local param = {}
  param.uuid = uuid
  param.uin = self.uin
  local scenetree = ClassList[classname].new(param)
  return scenetree
end

function SceneProjectMgr:NewProject(newuuid)
  return self:NewSceneTreeByType("SceneProject", newuuid)
end

function SceneProjectMgr:NewPrefab(newuuid)
  return self:NewSceneTreeByType("ScenePrefab", newuuid)
end

function SceneProjectMgr:GenProjectUUID()
  local uuid = GetInst("SceneTreeUUIDMgr"):GenUUIDBase()
  return uuid
end

function SceneProjectMgr:OnProjectLoaded(project)
  project:OnLoaded()
end

function SceneProjectMgr:OnProjectCreated(project)
  project:OnCreated()
end

function SceneProjectMgr:AddProject(libdir, project)
  if not self.LibDB[libdir] then
    self.LibDB[libdir] = {}
  end
  if self.LibDB[libdir][project.uuid] then
    return false
  end
  project:SetLibDir(libdir)
  self.LibDB[libdir][project.uuid] = project
  return true
end

function SceneProjectMgr:OpenProject(libdir, uuid)
  local project = self:GetProjectByUUID(libdir, uuid)
  if not self:DoOpenProject(project) then
    return nil
  end
  return project
end

function SceneProjectMgr:DoOpenProject(project)
  if not project then
    return false
  end
  self:CloseProject()
  self.curProject = project
  return true
end

function SceneProjectMgr:CloseProject()
  if self.curProject then
    self.curProject:SetForceSave(true)
    self:SaveCurProject()
  end
  self.curProject = nil
end

function SceneProjectMgr:DeleteProject(libdir, uuid)
  if not libdir or not uuid then
    return false
  end
  if not self.LibDB[libdir] or not self.LibDB[libdir][uuid] then
    return false
  end
  local project = self.LibDB[libdir][uuid]
  local assetType = self:GetAssetType(project)
  GetInst("SceneTreeFileMgr"):DeleteFile(project.uuid, assetType)
  self.LibDB[libdir][uuid] = nil
end

function SceneProjectMgr:SaveProject(project, unzip)
  if not project then
    return false
  end
  if self.uin ~= project.uin then
    return false
  end
  if GetInst("SceneTreeInterface"):IsScenePrefab(project) and not project:GetRoot() then
    return false
  end
  local contant = self:SerializeObject(project, SceneTreeDefine.SerializeType.NormalSerialize)
  if not contant or not next(contant) then
    return false
  end
  project:CalculateNodeCount()
  local json = GetInst("SceneTreeFileMgr"):table2json(contant)
  local assetType = self:GetAssetType(project)
  return GetInst("SceneTreeFileMgr"):SaveFile(project.uuid, assetType, json, unzip)
end

function SceneProjectMgr:GetProjectByUUID(libdir, uuid)
  if not self.LibDB[libdir] then
    return nil
  end
  return self.LibDB[libdir][uuid]
end

function SceneProjectMgr:FindProject(uuid)
  for dir, lib in pairs(self.LibDB) do
    for __uuid, project in pairs(lib) do
      if __uuid == uuid then
        return project
      end
    end
  end
  return nil
end

function SceneProjectMgr:FindAllNodeRefer(PrefabUUID)
  local NodeList = {}
  for dir, lib in pairs(self.LibDB) do
    for __uuid, project in pairs(lib) do
      project:FindAllNodeRefer(PrefabUUID, NodeList)
    end
  end
  return NodeList
end

function SceneProjectMgr:ReplaceProject(newProject)
  for dir, lib in pairs(self.LibDB) do
    for __uuid, project in pairs(lib) do
      if __uuid == newProject.uuid then
        lib[__uuid] = newProject
      end
    end
  end
end

function SceneProjectMgr:GenProjectFileName(dir, projectuuid)
  if not dir then
    return nil
  end
  if not projectuuid then
    return nil
  end
  return dir .. "/" .. projectuuid .. ".scene"
end

function SceneProjectMgr:GenMapDefaultLibDir(owid)
  return "data/w" .. owid .. "/scenetree/scene"
end

function SceneProjectMgr:GenMapPrefabDir(owid)
  return "data/w" .. owid .. "/scenetree/prefab"
end

function SceneProjectMgr:GenMapDefaultProjUUID(owid)
  local uuid = owid .. "_MapDefault"
  return uuid
end

function SceneProjectMgr:SerializeObject(object, serializetype)
  return self:SerializeObject_2(object, serializetype)
end

function SceneProjectMgr:SerializeObject_2(object, serializetype)
  if not object then
    return nil
  end
  if "table" ~= type(object) then
    return nil
  end
  local desc = {}
  object:SerializeTo(desc, serializetype or SceneTreeDefine.SerializeType.NormalSerialize)
  return desc
end

function SceneProjectMgr:UnSerializeObject(cfg)
  return self:UnSerializeObject_2(cfg)
end

function SceneProjectMgr:UnSerializeObject_2(cfg)
  if not cfg then
    return nil
  end
  local object = self:NewObjectByType(cfg.__type__)
  if object then
    object:UnSerialize(cfg)
  end
  local project = object
  if project and project.__type__ and project.__type__ == SceneTreeDefine.DataType.AssetScene.type then
    project:SetupBindMap()
  end
  return project
end

function SceneProjectMgr:NewObjectByType(type)
  local param = {}
  local cfg = SceneTreeDefine.DataType[type]
  local classname = cfg and cfg.classname or type
  if not ClassList[classname] then
    return nil
  end
  local object = ClassList[classname].new(param)
  return object
end

function SceneProjectMgr:NewDataType(datatype)
  if not datatype then
    return nil
  end
  local classname = SceneTreeDefine.DataType[datatype].classname
  if not ClassList[classname] then
    return nil
  end
  local param = {}
  local object = ClassList[classname].new(param)
  return object
end

function SceneProjectMgr:GetComponentParam(compname)
  if not self.AllComponentMap then
    self.AllComponentMap = UGCGetInst("ComponentsMgr"):GetAllComponentInfoToDev()
  end
  for name, param in pairs(self.AllComponentMap) do
    if name == compname then
      return UgcDeepCopy(param)
    end
  end
  return nil
end

function SceneProjectMgr:GetAssetType(project)
  if project then
    if project.__type__ == SceneTreeDefine.DataType.AssetScene.type then
      return UgcAssetType.SCENE
    elseif project.__type__ == SceneTreeDefine.DataType.AssetPrefab.type then
      return UgcAssetType.PREFAB
    end
  end
  return nil
end
