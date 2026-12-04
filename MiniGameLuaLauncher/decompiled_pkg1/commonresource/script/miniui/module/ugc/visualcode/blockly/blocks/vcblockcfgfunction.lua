VCBlockCfgFunction = {}

function VCBlockCfgFunction:Init()
  local group = {}
  group.name = "\229\135\189\230\149\176"
  group.color = {
    r = 50,
    g = 50,
    b = 1
  }
  group.category = "Function"
  group.blocklist = {
    {
      type = "StatementReturn",
      name = VCBlockName.Return,
      nextStatement = VSStatementType.Null,
      messages = {
        {
          msg = "\232\191\148\229\155\158 %1",
          args = {
            {
              type = VCInputType.InputValue,
              check = VCValueType.Number,
              value = 0
            }
          }
        }
      }
    }
  }
  return group
end
