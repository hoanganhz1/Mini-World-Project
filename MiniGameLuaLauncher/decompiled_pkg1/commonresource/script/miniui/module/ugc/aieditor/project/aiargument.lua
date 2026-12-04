local testArgDemo
testArgDemo = {
  InputType = AIDefine.InputType.Value,
  Value = 100,
  ValueType = AIDefine.ValueType.Number,
  CheckId = 1001,
  innerOutputer = {
    uuid = 10002,
    InputType = AIDefine.InputType.Value,
    Value = 100,
    ValueType = AIDefine.ValueType.Number,
    CheckId = 1001,
    outerArg = testArgDemo
  }
}
local AIArgument = ClassEx("AIArgument")

function AIArgument:Init(param)
  self.SerializeMembers = {
    "uuid",
    "Name",
    "Desc",
    "Key",
    "Type",
    "innerOutputer",
    "Value",
    "ValueType",
    "LeftOrRight",
    "InputType",
    "CheckId",
    "ParamType",
    "referId",
    "BlockType"
  }
  self.uuid = nil
  self.innerOutputer = nil
  self.Type = AIDefine.NodeType.Argument
  self.InputType = AIDefine.InputType.Value
  self.Value = 0
  self.ValueType = AIDefine.ValueType.Number
  self.ParamType = nil
  self.CheckId = 1001
  self.Name = nil
  self.Key = "minDistance"
  self.Desc = "\229\143\130\230\149\1761"
  self.LeftOrRight = 1
  self.referId = nil
end

function AIArgument:InitFromTable(cfg, mode)
  mode = mode or AIDefine.ProjectCopyMode.Init
  self:CopyMember(cfg, self, mode)
  if cfg.innerOutputer and next(cfg.innerOutputer) then
    self.innerOutputer = self:NewOutputer()
    self.innerOutputer:InitFromTable(cfg.innerOutputer, mode)
    self.innerOutputer:SetOuterArgDirect(self)
  end
end

function AIArgument:CopyMember(src, desc, mode)
  if mode and mode == AIDefine.ProjectCopyMode.Init then
    desc.uuid = src.uuid or desc.uuid
  end
  desc.Name = src.Name or desc.Name
  desc.Type = src.Type or desc.Type
  desc.BlockType = src.BlockType or desc.BlockType
  desc.ValueType = src.ValueType or desc.ValueType
  desc.LeftOrRight = src.LeftOrRight or desc.LeftOrRight
  desc.InputType = src.InputType or desc.InputType
  desc.CheckId = src.CheckId or desc.CheckId
  desc.ParamType = src.ParamType or desc.ParamType
  desc.referId = src.referId
  if src.Value then
    desc.Value = UgcDeepCopy(src.Value)
  end
end

function AIArgument:GetPosterity(uuid)
  return nil
end

function AIArgument:SetType(Type)
  self.Type = Type
end

function AIArgument:SetArgValue(value, ParamType)
  self.Value = value
  self.ParamType = ParamType
end

function AIArgument:NewOutputer()
  local param = {}
  local outputer = ClassList.AIOutputer.new(param)
  local uuid = GetInst("AIUUIDManager"):GenNodeUUID()
  outputer.uuid = uuid
  return outputer
end
