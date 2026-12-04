VCBlockCfgTemplate = {}

function VCBlockCfgTemplate:Init()
  local group = {}
  group.name = "\232\161\140\228\184\186"
  group.color = {
    r = 255,
    g = 1,
    b = 1
  }
  group.category = "Action"
  group.blocklist = {
    {
      type = VCSpecialType.InputNumber,
      check = VCValueType.Number,
      value = 0
    },
    {
      type = VCSpecialType.InputString,
      check = VCValueType.String,
      value = ""
    },
    {
      type = VCSpecialType.InputBoolean,
      check = VCValueType.Boolean,
      value = "true"
    },
    {
      type = VCInputType.InputVec3,
      name = VCBlockName.Vector3,
      check = VCValueType.Vector3,
      value = {
        0,
        0,
        0
      },
      messages = {
        {
          msg = "X%1 Y%2 Z%3",
          args = {
            {
              type = VCInputType.InputValue,
              name = "X",
              check = VCValueType.Number,
              value = 0
            },
            {
              type = VCInputType.InputValue,
              name = "Y",
              check = VCValueType.Number,
              value = 0
            },
            {
              type = VCInputType.InputValue,
              name = "Z",
              check = VCValueType.Number,
              value = 0
            }
          }
        }
      }
    },
    {
      type = VCSpecialType.StringValue,
      name = "",
      output = VCValueType.String,
      messages = {
        {msg = "\229\143\130\230\149\176"}
      }
    },
    {
      type = VCSpecialType.StringBoolean,
      name = "",
      output = VCValueType.Boolean,
      messages = {
        {msg = "\229\143\130\230\149\1762"}
      }
    }
  }
  return group
end
