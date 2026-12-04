VCBlockCfgAction = {}

function VCBlockCfgAction:Init()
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
      type = "ActionSendSystemMsg",
      name = VCBlockName.Action,
      actionName = "Chat:sendSystemMsg",
      messages = {
        {
          msg = "\229\143\145\233\128\129\232\129\138\229\164\169\228\191\161\230\129\175: %1",
          args = {
            {
              type = VCInputType.InputValue,
              name = "MSG",
              check = VCValueType.String,
              value = "\228\189\160\229\165\189"
            }
          }
        }
      }
    },
    {
      type = "ActonSetHours",
      name = VCBlockName.Action,
      actionName = "World:setHours",
      messages = {
        {
          msg = "\232\174\190\231\189\174\230\151\182\233\151\180\228\184\186 %1",
          args = {
            {
              type = VCInputType.InputValue,
              name = "HOUR",
              check = VCValueType.Number,
              value = 7
            }
          }
        }
      }
    },
    {
      type = "SetPlayerPosition",
      name = VCBlockName.Action,
      actionName = "Player:setPosition",
      messages = {
        {
          msg = "\232\174\190\231\189\174\231\142\169\229\174\182\228\189\141\231\189\174%1",
          args = {
            {
              type = VCInputType.InputVec3,
              inherit = VCInputType.InputVec3
            }
          }
        }
      }
    }
  }
  return group
end
