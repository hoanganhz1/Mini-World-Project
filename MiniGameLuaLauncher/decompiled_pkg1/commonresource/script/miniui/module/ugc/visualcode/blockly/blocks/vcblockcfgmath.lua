VCBlockCfgMath = {}

function VCBlockCfgMath:Init()
  local group = {}
  group.name = "\230\149\176\229\173\166"
  group.color = {
    r = 255,
    g = 1,
    b = 1
  }
  group.category = "Action"
  group.blocklist = {
    {
      type = "math_add",
      output = VCValueType.Number,
      blockType = VSBlockType.Variable,
      messages = {
        {
          msg = "%1 + %2",
          args = {
            {
              type = "input_value",
              name = "A",
              check = VCValueType.Number,
              value = 0
            },
            {
              type = "input_value",
              name = "B",
              check = VCValueType.Number,
              value = 0
            }
          }
        }
      }
    },
    {
      type = "math_sub",
      output = VCValueType.Number,
      messages = {
        {
          msg = "%1 - %2",
          args = {
            {
              type = "input_value",
              name = "A",
              check = VCValueType.Number,
              value = 0
            },
            {
              type = "input_value",
              name = "B",
              check = VCValueType.Number,
              value = 0
            }
          }
        }
      }
    },
    {
      type = "math_vector3add",
      output = VCValueType.Vector3,
      messages = {
        {
          msg = "%1 +",
          args = {
            {
              type = VCInputType.InputVec3,
              inherit = VCInputType.InputVec3
            }
          }
        },
        {
          msg = "%1",
          args = {
            {
              type = VCInputType.InputVec3,
              inherit = VCInputType.InputVec3
            }
          }
        }
      }
    },
    {
      type = "math_equal",
      id = 2,
      output = VCValueType.Boolean,
      messages = {
        {
          msg = "%1 == %2",
          args = {
            {
              type = VCInputType.InputValue,
              inherit = VCSpecialType.InputNumber
            },
            {
              type = VCInputType.InputValue,
              inherit = VCSpecialType.InputNumber
            }
          }
        }
      }
    }
  }
  return group
end
