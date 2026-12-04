local testAIMessage = {}
testAIMessage = {
  owner = nil,
  msg = "A %1 \229\138\160\228\184\138 B %1",
  args = {
    {
      InputType = AIDefine.InputType.Value,
      Value = 100,
      ValueType = AIDefine.ValueType.Number,
      CheckId = 1001
    },
    {
      InputType = AIDefine.InputType.Value,
      Value = 100,
      ValueType = AIDefine.ValueType.Number,
      CheckId = 1001,
      innerOutputer = {
        uuid = 10002,
        InputType = AIDefine.InputType.Value,
        Value = 0,
        ValueType = AIDefine.ValueType.Number,
        CheckId = 1001,
        outerArg = nil,
        messages = {
          msg = "A %1 \229\138\160\228\184\138 B %1",
          args = {
            {
              InputType = AIDefine.InputType.Value,
              Value = 100,
              ValueType = AIDefine.ValueType.Number,
              CheckId = 1001,
              innerOutputer = nil,
              outerArg = nil
            },
            {
              InputType = AIDefine.InputType.Value,
              Value = 100,
              ValueType = AIDefine.ValueType.Number,
              CheckId = 1001,
              innerOutputer = nil,
              outerArg = nil
            }
          }
        }
      }
    }
  }
}
local AIMessage = ClassEx("AIMessage")

function AIMessage:Init(param)
  self.owner = param.owern
  self.msg = ""
  self.args = nil
end

function AIMessage:InitFromTable(cfg, mode)
  if not cfg.args then
    return true
  end
  mode = mode or AIDefine.ProjectCopyMode.Init
  self:CopyMember(cfg, self, mode)
  self.args = {}
  for i = 1, #cfg.args do
    local arg = self:NewArgument()
    arg:InitFromTable(cfg.args[i], mode)
    table.insert(self.args, arg)
  end
  return true
end

function AIMessage:CopyMember(src, desc, mode)
  if not mode or mode == AIDefine.ProjectCopyMode.Init then
  end
  desc.msg = src.msg or desc.msg
end

function AIMessage:GetPosterity(uuid)
  if self.args then
    for i = 0, #self.args do
      if self.args[i] then
        if self.args[i].uuid == uuid then
          return self.args[i]
        end
        local finder = self.args[i]:GetPosterity(uuid)
        if finder then
          return finder
        end
      end
    end
  end
  return nil
end

function AIMessage:NewArgument()
  local param = {}
  local uuid = GetInst("AIUUIDManager"):GenNodeUUID()
  local node = ClassList.AIArgument.new(param)
  node.uuid = uuid
  return node
end
