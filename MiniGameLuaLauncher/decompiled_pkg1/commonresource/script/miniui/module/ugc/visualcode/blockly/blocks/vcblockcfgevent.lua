VCBlockCfgEvent = {}

function VCBlockCfgEvent:Init()
  local group = {}
  group.name = "\228\186\139\228\187\182"
  group.color = {
    r = 255,
    g = 1,
    b = 1
  }
  group.category = "Action"
  group.blocklist = {
    {
      type = "EventClickBlock",
      name = VCBlockName.Event,
      eventName = "Player.ClickBlock",
      preStatement = VSStatementType.Null,
      nextStatement = VSStatementType.Input,
      messages = {
        {
          msg = "\228\187\187\230\132\143\231\142\169\229\174\182\231\130\185\229\135\187\230\150\185\229\157\151"
        }
      }
    },
    {
      type = "EventMoveOneBlockSize",
      name = VCBlockName.Event,
      eventName = "Player.MoveOneBlockSize",
      preStatement = VSStatementType.Null,
      nextStatement = VSStatementType.Input,
      messages = {
        {
          msg = "\228\187\187\230\132\143\231\142\169\229\174\182\231\167\187\229\138\168\228\184\128\230\160\188"
        }
      }
    }
  }
  return group
end
