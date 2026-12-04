local SceneEditorComponent = ClassEx("SceneEditorComponent")

function SceneEditorComponent:Init(param)
  self.Id = 0
  self.Name = "NewComponent"
  self.Type = "xxx"
  self.Owner = nil
  self.DisplayName = "\231\187\132\228\187\182"
  self.ScriptParam = {}
end

function SceneEditorComponent:ParseBySerializeStr(SerializeStr)
end

function SceneEditorComponent:ParseByParam(param)
  self.Id = param.Id
  self.Name = param.Name
  self.Type = param.Type
  self.DisplayName = param.DisplayName
  self.ScriptParam = SceneEditorDeepCopy(param.ScriptParam)
end

function SceneEditorComponent:SaveMember()
  local MemberList = {}
  MemberList.Id = self.Id
  MemberList.Name = self.Name
  MemberList.Type = self.Type
  MemberList.DisplayName = self.DisplayName
  MemberList.ScriptParam = SceneEditorDeepCopy(self.ScriptParam)
  return MemberList
end

function SceneEditorComponent:SetParam(key, value)
  if self.ScriptParam[key] == nil then
    print("SetParam:Invalid Key!")
    return
  end
  self.ScriptParam[key] = value
  if self.Owner then
    self.Owner:OnComponentParamModified(self.Name, key, value)
  end
end

function SceneEditorComponent:SetName(Name)
  self.Name = Name
end

function SceneEditorComponent:SetId(Id)
  self.Id = Id
end

function SceneEditorComponent:GetId()
  return self.Id
end

function SceneEditorComponent:SetType(Type)
  self.Type = Type
end

function SceneEditorComponent:SetDisplayName(DisplayName)
  self.DisplayName = DisplayName
end

function SceneEditorComponent:SetScriptParam(ScriptParam)
  self.ScriptParam = ScriptParam
end

function SceneEditorComponent:SetOwner(OwnerNode)
  self.Owner = OwnerNode
end
