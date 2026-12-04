VCBlockCfgControl = {}

function VCBlockCfgControl:Init()
  local group = {}
  group.name = "\230\142\167\229\136\182"
  group.color = {
    r = 255,
    g = 1,
    b = 1
  }
  group.category = "Action"
  group.blocklist = {
    {
      type = VCSpecialType.RepeatExit,
      nextStatement = VSStatementType.Null,
      messages = {
        {
          msg = "\233\128\128\229\135\186\229\190\170\231\142\175"
        }
      }
    },
    {
      type = "control_if",
      messages = {
        {
          msg = "\229\166\130\230\158\156 %1",
          args = {
            {
              type = VCInputType.InputBoolean,
              name = VCBlockName.Condition,
              check = VCValueType.Boolean
            }
          }
        },
        {
          msg = "%1",
          args = {
            {
              type = VCInputType.InputStatement,
              name = VCBlockName.Substack
            }
          }
        }
      }
    },
    {
      type = "control_ifelse",
      messages = {
        {
          msg = "\229\166\130\230\158\156 %1",
          args = {
            {
              type = VCInputType.InputBoolean,
              name = VCBlockName.Condition,
              check = VCValueType.Boolean
            }
          }
        },
        {
          msg = "%1",
          args = {
            {
              type = VCInputType.InputStatement,
              name = VCBlockName.Substack
            }
          }
        },
        {
          msg = GetS(305132)
        },
        {
          msg = "%1",
          args = {
            {
              type = VCInputType.InputStatement,
              name = VCBlockName.Substack
            }
          }
        }
      }
    },
    {
      type = "control_repeat",
      messages = {
        {
          msg = "\233\135\141\229\164\141\230\137\167\232\161\140 %1 \230\172\161",
          args = {
            {
              type = VCInputType.InputValue,
              name = VCBlockName.Condition,
              check = VCValueType.Boolean,
              value = 3,
              min = 0
            }
          }
        },
        {
          msg = "%1",
          args = {
            {
              type = VCInputType.InputStatement,
              name = VCBlockName.Substack
            }
          }
        }
      }
    },
    {
      type = "repeat_forever",
      messages = {
        {
          msg = "\233\135\141\229\164\141\230\137\167\232\161\140"
        },
        {
          msg = "%1",
          args = {
            {
              type = VCInputType.InputStatement,
              name = VCBlockName.Substack
            }
          }
        }
      }
    },
    {
      type = "repeat_until",
      messages = {
        {
          msg = "\233\135\141\229\164\141\230\137\167\232\161\140\231\155\180\229\136\176 %1",
          args = {
            {
              type = VCInputType.InputBoolean,
              name = VCBlockName.Condition,
              check = VCValueType.Boolean,
              value = "false"
            }
          }
        },
        {
          msg = "%1",
          args = {
            {
              type = VCInputType.InputStatement,
              name = VCBlockName.Substack
            }
          }
        }
      }
    }
  }
  return group
end
