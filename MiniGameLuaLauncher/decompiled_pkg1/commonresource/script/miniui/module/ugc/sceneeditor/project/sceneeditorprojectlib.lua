local SceneEditorProjectLib = ClassEx("SceneEditorProjectLib")

function SceneEditorProjectLib:Init(param)
  self.ProjectMap = {}
  if param and param.LibDir and param.ProjectType then
    self.LibDir = param.LibDir
    self.ProjectType = param.ProjectType
  else
    print("SceneEditorProjectLib:Init:Param Error!")
  end
end

function SceneEditorProjectLib:Load()
  self.ProjectMap = {}
  local ProjectPathList = SceneEditorScanDir(self.LibDir)
  for i = 1, #ProjectPathList do
    if ProjectPathList[i] and not ProjectPathList[i].bIsDir then
      local param = {}
      param.LibDir = self.LibDir
      param.ProjectType = self.ProjectType
      param.ProjectId = self:ParseProjectIdFromFileName(ProjectPathList[i].name)
      local Project = ClassList.SceneEditorProject.new(param)
      Project:Load()
      self:AddProject(Project)
    end
  end
end

function SceneEditorProjectLib:Release()
end

function SceneEditorProjectLib:CreateProject()
  local ProjectId = self:GenProjectId()
  local param = {
    ProjectId = ProjectId,
    LibDir = self.LibDir,
    ProjectType = self.ProjectType
  }
  local Project = ClassList.SceneEditorProject.new(param)
  self:AddProject(Project)
  return Project
end

function SceneEditorProjectLib:DeleteProjectById(ProjectId)
  if self.ProjectMap[ProjectId] then
    self.ProjectMap[ProjectId] = nil
    return true
  end
  return false
end

function SceneEditorProjectLib:SaveProject(TempProject)
  local ProjectId = TempProject:GetId()
  if self.ProjectMap[ProjectId] then
    return self.ProjectMap[ProjectId]:Save(TempProject)
  end
  return false
end

function SceneEditorProjectLib:GetProjectCount()
  local count = 0
  for Id, Project in pairs(self.ProjectMap) do
    if Id and Project then
      count = count + 1
    end
  end
  return count
end

function SceneEditorProjectLib:GetProjectByIndex(index)
  local CurIndex = 0
  for Id, Project in pairs(self.ProjectMap) do
    if Id and Project then
      CurIndex = CurIndex + 1
      if CurIndex == index then
        return Project
      end
    end
  end
  return nil
end

function SceneEditorProjectLib:GetProjectById(Id)
  local Project = self.ProjectMap[Id]
  return Project
end

function SceneEditorProjectLib:GenProjectId()
  local Id = UGCModeMgr:GenProjectId()
  return Id
end

function SceneEditorProjectLib:ParseProjectIdFromFileName(filename)
  if not filename then
    print("ParseProjectIdFromFileName:Error filename!")
    return nil
  end
  local start, last = string.find(filename, "%.")
  if start <= 1 then
    print("ParseProjectIdFromFileName:Error pos!")
    return nil
  end
  local Id = string.sub(filename, 1, start - 1)
  return Id
end

function SceneEditorProjectLib:AddProject(Project)
  local ProjectId = Project:GetId()
  self.ProjectMap[ProjectId] = Project
end
