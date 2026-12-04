local SceneEditorProjectManager = ClassEx("SceneEditorProjectManager")
local __private = {}
local instance

function SceneEditorProjectManager:GetInst()
  if instance == nil then
    instance = ClassList.SceneEditorProjectManager.instance()
  end
  return instance
end

function SceneEditorProjectManager:Init(param)
  __private:Init()
end

function SceneEditorProjectManager:EnterWorld(worldid)
  print("SceneEditorProjectManager:EnterWorld:worldid = ", worldid)
  __private:Init()
  __private.worldid = worldid
  __private:LoadLib(SceneEditorProjectLibType.Scene)
  __private:LoadLib(SceneEditorProjectLibType.Prefab)
end

function SceneEditorProjectManager:LeaveWorld()
  __private:ReleaseLib()
end

function SceneEditorProjectManager:CreateProject(ProjectType)
  __private.CurProjectType = ProjectType
  local Project = __private:CreateProjectByType(ProjectType)
  return Project
end

function SceneEditorProjectManager:OpenProject(ProjectType, ProjectId)
  __private.CurProjectType = ProjectType
  __private.CurProjectId = ProjectId
  local Project = self:GetProjectById(ProjectType, ProjectId)
  __private:ConstructObjectsByProject(Project)
  return Project
end

function SceneEditorProjectManager:CloseProject()
end

function SceneEditorProjectManager:SaveProject(TempProject)
  return __private:SaveProject(TempProject)
end

function SceneEditorProjectManager:GetProjectCount(ProjectType)
  return __private:GetProjectCount(ProjectType)
end

function SceneEditorProjectManager:GetProjectByIndex(ProjectType, index)
  local Project = __private:GetProjectByIndex(ProjectType, index)
  return Project
end

function SceneEditorProjectManager:GetProjectById(ProjectType, ProjectId)
  local Project = __private:GetProjectById(ProjectType, ProjectId)
  return Project
end

function SceneEditorProjectManager:SaveNode2Prefab(Node)
  local Prefab = self:CreateProject(SceneEditorProjectLibType.Prefab)
  local Member = Node:SaveMember()
  local NodeType = Node:GetType()
  local FirstNode = Prefab:CreateNode(Prefab:GetRoot(), NodeType)
  local FirstNodeId = FirstNode:GetId()
  FirstNode:ParseByParam(Member)
  FirstNode:SetId(FirstNodeId)
  local bResult = self:SaveProject(Prefab)
  return bResult, Prefab
end

function SceneEditorProjectManager:DeletePrefab(PrefabId)
  return __private:DeleteProject(SceneEditorProjectLibType.Prefab, PrefabId)
end

function SceneEditorProjectManager:OpenPrefabFrame()
  print("OpenPrefabFrame:")
  local data = {}
  local count = self:GetProjectCount(SceneEditorProjectLibType.Prefab)
  print("count = ", count)
  for i = 1, count do
    local Prefab = self:GetProjectByIndex(SceneEditorProjectLibType.Prefab, i)
    table.insert(data, {
      isFolder = false,
      filename = Prefab:GetName()
    })
  end
  GetInst("MiniUIManager"):OpenUI("FileTree", "miniui/miniworld/ugc_fileTree", "FileTreeAutoGen", {data = data})
end

function __private:Init(param)
  self.LibMap = {}
end

function __private:GetLibDirByType(ProjectType)
  local LibDir = ""
  if ProjectType == SceneEditorProjectLibType.Scene then
    LibDir = "data/w" .. self.worldid .. "/SceneEditor/Scene"
  elseif ProjectType == SceneEditorProjectLibType.Prefab then
    LibDir = "data/w" .. self.worldid .. "/SceneEditor/Prefab"
  end
  return LibDir
end

function __private:NewLib(ProjectType)
  local LibDir = __private:GetLibDirByType(ProjectType)
  local param = {LibDir = LibDir, ProjectType = ProjectType}
  local ProjectLib = ClassList.SceneEditorProjectLib.new(param)
  return ProjectLib
end

function __private:AddLib(ProjectType, ProjectLib)
  self.LibMap[ProjectType] = ProjectLib
end

function __private:LoadLib(ProjectType)
  local ProjectLib = self:NewLib(ProjectType)
  ProjectLib:Load()
  self:AddLib(ProjectType, ProjectLib)
end

function __private:ReleaseLib()
  self.LibMap = nil
end

function __private:ConstructObjectsByProject(Project)
  local RootNode = Project:GetRoot()
  if RootNode then
    local ChildCount = RootNode:GetChildrenCount()
    for i = 1, ChildCount do
      local ChildNode = RootNode:GetChildByIndex(i)
      if ChildNode then
        GetInst("PrefabMgr"):CreateGameObjectByPrefab(ChildNode, true)
      end
    end
  end
end

function __private:SaveProject(TempProject)
  local ProjectType = TempProject:GetType()
  local Lib = self.LibMap[ProjectType]
  if Lib then
    return Lib:SaveProject(TempProject)
  end
  return false
end

function __private:CreateProjectByType(ProjectType)
  local Project = self.LibMap[ProjectType] and self.LibMap[ProjectType]:CreateProject() or nil
  return Project
end

function __private:DeleteProject(ProjectType, ProjectId)
  if self.LibMap[ProjectType] then
    return self.LibMap[ProjectType]:DeleteProjectById(ProjectId)
  end
  return false
end

function __private:GetProjectCount(ProjectType)
  local count = self.LibMap[ProjectType] and self.LibMap[ProjectType]:GetProjectCount() or 0
  return count
end

function __private:GetProjectByIndex(ProjectType, index)
  local Project = self.LibMap[ProjectType] and self.LibMap[ProjectType]:GetProjectByIndex(index) or nil
  return Project
end

function __private:GetProjectById(ProjectType, ProjectId)
  local Project = self.LibMap[ProjectType] and self.LibMap[ProjectType]:GetProjectById(ProjectId) or nil
  return Project
end
