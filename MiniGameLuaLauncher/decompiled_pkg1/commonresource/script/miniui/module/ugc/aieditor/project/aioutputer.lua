local TestOutputer = {
  uuid = 10002,
  InputType = AIDefine.InputType.Value,
  Value = 100,
  CheckId = 1001,
  outerArg = nil
}
local TestOutputer2 = {
  uuid = 10002,
  InputType = AIDefine.InputType.Value,
  Value = 0,
  ValueType = AIDefine.ValueType.Number,
  CheckId = 1001,
  ActionId = 1000001,
  outerArg = nil,
  messages = {
    msg = "A %1 \229\138\160\228\184\138 B %1",
    args = {
      {
        InputType = AIDefine.InputType.Value,
        Value = 100,
        ValueType = AIDefine.ValueType.Number,
        CheckId = 1001,
        innerOutputer = nil
      },
      {
        InputType = AIDefine.InputType.Value,
        Value = 100,
        ValueType = AIDefine.ValueType.Number,
        CheckId = 1001,
        innerOutputer = nil
      }
    }
  }
}
local AIOutputer = ClassEx("AIOutputer")

function AIOutputer:Init(param)
  self.SerializeMembers = {
    "uuid",
    "Name",
    "Desc",
    "Type",
    "Value",
    "ValueType",
    "LeftOrRight",
    "messages",
    "BlockType",
    "Position",
    "ID",
    "referId",
    "comments"
  }
  self.uuid = nil
  self.messages = nil
  self.outerArg = nil
  self.Type = AIDefine.NodeType.Outputer
  self.BlockType = AIDefine.AIBlockType.Variable
  self.Name = nil
  self.Desc = "\232\142\183\229\143\150\232\161\128\233\135\143"
  self.Value = 0
  self.ValueType = AIDefine.ValueType.Number
  self.LeftOrRight = 1
  self.ActionName = nil
  self.RunSort = 1
  self.Position = {x = 10, y = 20}
  self.comments = {}
  self.referId = nil
end

function AIOutputer:ToTable()
  return GetInst("AIFileManager"):SerializeToTable(self)
end

function AIOutputer:InitFromTable(cfg, mode)
  mode = mode or AIDefine.ProjectCopyMode.Init
  self:CopyMember(cfg, self, mode)
  if cfg.messages then
    if not self.messages then
      self.messages = self:NewMessage()
    end
    self.messages:InitFromTable(cfg.messages, mode)
  end
end

function AIOutputer:CopyMember(src, desc, mode)
  if mode and mode == AIDefine.ProjectCopyMode.Init then
    desc.uuid = src.uuid or desc.uuid
  end
  if src.Position then
    desc.Position = UgcDeepCopy(src.Position)
  end
  desc.ID = src.ID or desc.ID
  desc.Name = src.Name or desc.Name
  desc.Type = src.Type or desc.Type
  desc.ValueType = src.ValueType or desc.ValueType
  desc.BlockType = src.BlockType or desc.BlockType
  desc.LeftOrRight = src.LeftOrRight or desc.LeftOrRight
  desc.ActionName = src.ActionName or desc.ActionName
  desc.referId = src.referId or desc.referId
  if src.Value then
    desc.Value = UgcDeepCopy(src.Value)
  end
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
end

function AIOutputer:SetOuterArgDirect(outerArg)
  self.outerArg = outerArg
end

function AIOutputer:GetPosterity(uuid)
  if self.messages then
    return self.messages:GetPosterity(uuid)
  end
  return nil
end

function AIOutputer:SetParent(outerArg)
  if self.outerArg then
    self.outerArg.innerOutputer = nil
  end
  if outerArg then
    if outerArg.innerOutputer then
      outerArg.innerOutputer.outerArg = nil
    end
    outerArg.innerOutputer = self
    self.outerArg = outerArg
  else
    self.outerArg = nil
  end
  return true
end

function AIOutputer:SetType(Type)
  self.Type = Type
end

function AIOutputer:SetPosition(x, y)
  if not x or not y then
    return
  end
  self.Position.x = x
  self.Position.y = y
end

function AIOutputer:GetPosition()
  return self.Position
end

function AIOutputer:NewMessage()
  local param = {owner = self}
  local messages = ClassList.AIMessage.new(param)
  return messages
end

function AIOutputer:SetCreateComments(b)
end

function AIOutputer:GetCreateComments()
  if self.comments.status == VisualCodeDef.CommentsStatus.unfold or self.comments.status == VisualCodeDef.CommentsStatus.packup then
    return true
  end
  return false
end

function AIOutputer:SetBlockComments(text)
  if not text then
    return
  end
  self.comments.text = text
end

function AIOutputer:GetBlockComments()
  return self.comments.text
end

function AIOutputer:SetCommentsPosition(x, y)
  self.comments.x = x
  self.comments.y = y
end

function AIOutputer:GetCommentsPosition()
  return {
    x = self.comments.x,
    y = self.comments.y
  }
end

function AIOutputer:SetCommentsStatus(status)
  if status == VisualCodeDef.CommentsStatus.packup or status == VisualCodeDef.CommentsStatus.unfold then
    self.comments.status = status
  end
end

function AIOutputer:GetCommentsStatus()
  return self.comments.status
end

function AIOutputer:SetCommentsSize(width, height)
  self.comments.width = width
  self.comments.height = height
end

function AIOutputer:GetCommentsSize()
  return {
    width = self.comments.width,
    height = self.comments.height
  }
end

function AIOutputer:GetCommentsData()
  return self.comments
end

function AIOutputer:SetCommentsData(newData)
  self.comments = newData
end
