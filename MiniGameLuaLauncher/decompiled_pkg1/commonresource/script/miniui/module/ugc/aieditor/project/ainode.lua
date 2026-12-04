local AINode = ClassEx("AINode")
local testnodecfg = {
  uuid = "123456789_122456478",
  Name = "\231\167\187\229\138\168\229\136\176",
  NodeName = "GoToPosition",
  Type = AIDefine.NodeType.TaskLua,
  messages = {
    msg = "\228\187\165\233\128\159\229\186\166%1\231\167\187\229\138\168\229\136\176\228\189\141\231\189\174%2",
    args = {}
  }
}

function AINode:Init(param)
  self.SerializeMembers = {
    "uuid",
    "Name",
    "NodeName",
    "Desc",
    "ID",
    "Type",
    "BlockType",
    "children",
    "messages",
    "Script",
    "RunSort",
    "Position",
    "Decorators",
    "comments"
  }
  self.uuid = nil
  self.parent = nil
  self.children = nil
  self.messages = nil
  self.Script = nil
  self.ID = nil
  self.Type = AIDefine.NodeType.Undefine
  self.BlockType = AIDefine.AIBlockType.Combine
  self.Name = nil
  self.NodeName = "UnDefine"
  self.Desc = ""
  self.RunSort = 0
  self.Position = {x = 10, y = 20}
  self.Decorators = {}
  self.comments = {}
end

function AINode:ToTable()
  return GetInst("AIFileManager"):SerializeToTable(self)
end

function AINode:InitFromTable(cfg, mode)
  mode = mode or AIDefine.ProjectCopyMode.Init
  self:CopyMember(cfg, self, mode)
  if cfg.messages then
    if not self.messages then
      self.messages = self:NewMessage()
    end
    self.messages:InitFromTable(cfg.messages, mode)
  end
  if cfg.children then
    self.children = {}
    for i = 1, #cfg.children do
      local node = self:NewNode()
      node:InitFromTable(cfg.children[i], mode)
      node:SetParentSimple(self)
    end
  end
  if cfg.Decorators and cfg.Decorators[1] then
    self.Decorators = {}
    for i = 1, #cfg.Decorators do
      local node = self:NewNode()
      node:InitFromTable(cfg.Decorators[i], mode)
      table.insert(self.Decorators, node)
      node.parent = self
    end
  end
  return true
end

function AINode:ConstructTreeFromTable(cfg)
  local mode = AIDefine.ProjectCopyMode.Init
  self:CopyMember(cfg, self, mode)
  if cfg.messages then
    if not self.messages then
      self.messages = self:NewMessage()
    end
    self.messages:InitFromTable(cfg.messages, mode)
  end
  if cfg.children then
    self.children = {}
    for i = 1, #cfg.children do
      local ParentDecorator
      if cfg.children[i].Decorators and cfg.children[i].Decorators[1] then
        ParentDecorator = self:NewNode()
        ParentDecorator:InitFromTable(cfg.children[i].Decorators[1], mode)
        ParentDecorator:SetParentSimple(self)
        for j = 2, #cfg.children[i].Decorators do
          local temp = self:NewNode()
          temp:InitFromTable(cfg.children[i].Decorators[j], mode)
          temp:SetParentSimple(ParentDecorator)
          ParentDecorator = temp
        end
      end
      local child = self:NewNode()
      child:ConstructTreeFromTable(cfg.children[i])
      if ParentDecorator then
        child:SetParentSimple(ParentDecorator)
      else
        child:SetParentSimple(self)
      end
    end
  end
end

function AINode:CopyMember(src, desc, mode)
  if mode and mode == AIDefine.ProjectCopyMode.Init then
    desc.uuid = src.uuid or desc.uuid
  end
  if src.Position then
    desc.Position = UgcDeepCopy(src.Position)
  end
  desc.ID = src.ID or desc.ID
  desc.Name = src.Name or desc.Name
  desc.NodeName = src.NodeName or desc.NodeName
  desc.Type = src.Type or desc.Type
  desc.BlockType = src.BlockType or desc.BlockType
  desc.Desc = src.Desc or desc.Desc
  desc.Script = src.Script or desc.Script
  desc.comments = {}
  if src.comments then
    desc.comments = {
      x = src.comments.x,
      y = src.comments.y,
      width = src.comments.width,
      height = src.comments.height,
      status = src.comments.status,
      text = src.comments.text
    }
  end
  if AITaskProxy.AINodeName[desc.ID] then
    desc.Script = AITaskProxy.AINodeName[desc.ID]
  end
end

function AINode:SetParentSimple(parent)
  if not parent then
    return false
  end
  if not parent.children then
    parent.children = {}
  end
  table.insert(parent.children, self)
  self.parent = parent
end

function AINode:SetParent(parent, index)
  return self:SetParentBase("children", parent, index)
end

function AINode:DecoratorSetParent(parent, index)
  return self:SetParentBase("Decorators", parent, index)
end

function AINode:SetParentBase(container, parent, index)
  if self.parent then
    self.parent:RemoveChild(container, self)
  end
  if parent then
    if parent:AddChild(container, self, index) then
      self.parent = parent
      return true
    end
    return false
  else
    self.parent = nil
  end
  return true
end

function AINode:MoveChild(container, childuuid, toIndex)
  if not (childuuid and toIndex) or toIndex <= 0 then
    return false
  end
  if not self[container] or toIndex > #self[container] + 1 then
    return false
  end
  local node, nodeindex = self:GetChildIndex(container, childuuid)
  if not node then
    return false
  end
  if toIndex == nodeindex then
    return false
  end
  local deleteindex = toIndex > nodeindex and nodeindex or nodeindex + 1
  table.insert(self[container], toIndex, node)
  table.remove(self[container], deleteindex)
  return true
end

function AINode:SetRunSort(sort)
  if self.Decorators and self.Decorators[1] then
    for i = 1, #self.Decorators do
      self.Decorators[i]:SetRunSortSimple(sort)
      sort = sort + 1
    end
  end
  self:SetRunSortSimple(sort)
  if self.children and self.children[1] then
    for i = 1, #self.children do
      sort = sort + 1
      sort = self.children[i]:SetRunSort(sort)
    end
  end
  return sort
end

function AINode:SetRunSortSimple(RunSort)
  self.RunSort = RunSort
end

function AINode:SetType(Type)
  self.Type = Type
end

function AINode:GetPosterity(uuid)
  if self.children then
    for i = 0, #self.children do
      if self.children[i] then
        if self.children[i].uuid == uuid then
          return self.children[i]
        end
        local finder = self.children[i]:GetPosterity(uuid)
        if finder then
          return finder
        end
      end
    end
  end
  if self.Decorators then
    for i = 0, #self.Decorators do
      if self.Decorators[i] and self.Decorators[i].uuid == uuid then
        return self.Decorators[i]
      end
    end
  end
  if self.messages then
    local finder = self.messages:GetPosterity(uuid)
    if finder then
      return finder
    end
  end
  return nil
end

function AINode:SetPosition(x, y)
  if not x or not y then
    return
  end
  self.Position.x = x
  self.Position.y = y
end

function AINode:GetPosition()
  return self.Position
end

function AINode:SetDesc(desc)
  self.Desc = desc
end

function AINode:AddChild(container, child, index)
  if not child then
    return false
  end
  if self:IsChild(container, child.uuid) then
    return false
  end
  if not self[container] then
    self[container] = {}
  end
  if index and 0 < index and index <= #self[container] then
    table.insert(self[container], index, child)
  else
    table.insert(self[container], child)
  end
  return true
end

function AINode:RemoveChild(container, child)
  for i = 1, #self[container] do
    local node = self[container][i]
    if node and node.uuid == child.uuid then
      table.remove(self[container], i)
      child.parent = nil
      if self[container] and self[container][1] == nil then
        self[container] = nil
      end
      return true
    end
  end
  return false
end

function AINode:GetChildIndex(container, childuuid)
  if not self[container] or self[container][1] == nil then
    return nil, 0
  end
  for i = 1, #self[container] do
    if self[container][i].uuid == childuuid then
      return self[container][i], i
    end
  end
  return nil, 0
end

function AINode:IsChild(container, childuuid)
  if not self[container] or not self[container][1] then
    return false
  end
  for i = 1, #self[container] do
    local child = self[container][i]
    if child and child.uuid == childuuid then
      return true
    end
  end
  return false
end

function AINode:NewMessage()
  local param = {owner = self}
  local messages = ClassList.AIMessage.new(param)
  return messages
end

function AINode:NewNode()
  local param = {}
  local node = ClassList.AINode.new(param)
  local uuid = GetInst("AIUUIDManager"):GenNodeUUID()
  node.uuid = uuid
  return node
end

function AINode:SetCreateComments(b)
end

function AINode:GetCreateComments()
  if self.comments.status == VisualCodeDef.CommentsStatus.unfold or self.comments.status == VisualCodeDef.CommentsStatus.packup then
    return true
  end
  return false
end

function AINode:SetBlockComments(text)
  if not text then
    return
  end
  self.comments.text = text
end

function AINode:GetBlockComments()
  return self.comments.text
end

function AINode:SetCommentsPosition(x, y)
  self.comments.x = x
  self.comments.y = y
end

function AINode:GetCommentsPosition()
  return {
    x = self.comments.x,
    y = self.comments.y
  }
end

function AINode:SetCommentsStatus(status)
  if status == VisualCodeDef.CommentsStatus.packup or status == VisualCodeDef.CommentsStatus.unfold then
    self.comments.status = status
  end
end

function AINode:GetCommentsStatus()
  return self.comments.status
end

function AINode:SetCommentsSize(width, height)
  self.comments.width = width
  self.comments.height = height
end

function AINode:GetCommentsSize()
  return {
    width = self.comments.width,
    height = self.comments.height
  }
end

function AINode:GetCommentsData()
  return self.comments
end

function AINode:SetCommentsData(newData)
  self.comments = newData
end
