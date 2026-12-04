local SceneScene = ClassEx("SceneScene", ClassList.SceneNode)

function SceneScene:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Scene.type
  self.name = "NewScene"
  self.project = param.project
end

function SceneScene:SerializeTo(desc, serializetype, force)
  ClassList.SceneObject.SerializeTo(self, desc, serializetype)
  if self.children then
    desc.children = {}
    for i = 1, #self.children do
      local child = self.children[i]
      if child then
        if force then
          child:SetDirty(true)
        end
        local jsonstring = child:GetSerializeString()
        table.insert(desc.children, jsonstring)
      end
    end
  end
end

function SceneScene:UnSerialize(cfg)
  ClassList.SceneObject.UnSerialize(self, cfg)
  if cfg.children then
    self.children = {}
    for i = 1, #cfg.children do
      local child = ClassList.SceneNode.new({})
      local luatable = cfg.children[i]
      local jsonstring
      if "string" == type(luatable) then
        jsonstring = luatable
        luatable = GetInst("SceneTreeFileMgr"):UnSerializeJsonToTable(jsonstring)
      end
      child:UnSerialize(luatable)
      child:InitSerializeString(jsonstring)
      table.insert(self.children, child)
      child.parent = self
    end
  end
end

function SceneScene:ReportDirty()
  self.dirty = true
  if self.project then
    self.project:ReportDirty(true)
  end
end

function SceneScene:InitProject(project)
  self.project = project
end

function SceneScene:GetProject()
  return self.project
end
