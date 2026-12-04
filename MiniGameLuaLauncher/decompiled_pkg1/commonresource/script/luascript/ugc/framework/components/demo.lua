local Demo = ComponentClass("Demo")
SexEnum = Mini.Enum({MAN = "\231\148\183", WOMAN = "\229\165\179"})
Demo.propertys = {
  open2 = {
    type = Mini.Bool,
    default = true,
    displayName = "open2",
    url = ""
  },
  jump_jump2 = {
    type = Mini.Bool,
    style = ComponentUIStyle.Jump,
    displayName = "jump_jump2",
    children = {"jump_jump2", "speed"}
  },
  open3 = {
    type = Mini.Bool,
    default = true,
    displayName = "open3",
    children = {"jump_jump1"}
  },
  jump_jump1 = {
    type = Mini.Bool,
    style = ComponentUIStyle.Jump,
    displayName = "jump_jump1",
    children = {"jump_jump2", "position"}
  },
  speed = {
    type = Mini.Number,
    default = 10,
    minValue = -1000,
    maxValue = 1000,
    style = ComponentUIStyle.NumberButton,
    tips = "tips",
    displayName = "\231\167\187\229\138\168\233\128\159\229\186\166"
  },
  speed3 = {
    type = Mini.Number,
    default = 10,
    minValue = -1000,
    maxValue = 1000,
    style = ComponentUIStyle.NumberButton,
    tips = "tips",
    format = "%.2f\231\177\179",
    displayName = "\231\167\187\229\138\168\233\128\159\229\186\1663\231\167\187\229\138\168\233\128\159\229\186\166"
  },
  position = {
    type = Mini.Vec3,
    displayName = "\228\189\141\231\189\174",
    default = {
      x = 0,
      y = 0,
      z = 0
    },
    style = ComponentUIStyle.Vector3Input,
    tips = "tips"
  },
  speedTest = {
    type = Mini.Number,
    default = 0,
    minValue = -1000,
    maxValue = 1000,
    style = ComponentUIStyle.NumberButton,
    tips = "tips",
    format = "%.0f\231\177\179",
    displayName = "\231\167\187\229\138\168\233\128\159\229\186\166"
  },
  name = {
    type = Mini.String,
    default = "hello world",
    tips = "tips",
    maxLength = 5,
    displayName = "\229\141\149\232\161\140\229\174\154\228\185\137\229\144\141\231\167\176",
    multiLine = false
  },
  name2 = {
    type = Mini.String,
    default = "\229\164\154\232\161\140\230\150\135\230\156\172\n textsaf",
    tips = "tips",
    maxLength = 500,
    displayName = "\229\164\154\232\161\140\229\174\154\228\185\137\229\144\141\231\167\176",
    multiLine = true
  },
  name3 = {
    type = Mini.String,
    default = "",
    tips = "tips",
    maxLength = 500,
    displayName = "\229\164\154\232\161\140\231\169\186",
    multiLine = true
  },
  color = {
    type = Mini.Color,
    default = Mini.Color.RED,
    tips = "tips",
    displayName = "\233\162\1562\232\137\178t"
  },
  customMsg = {
    type = Mini.CustomMsg,
    default = "id123123",
    tips = "hi, tips",
    displayName = "\229\185\191\230\146\173"
  },
  checkList = {
    type = Mini.CheckList,
    displayName = "\229\188\128\229\133\179\229\136\151\232\161\168",
    default = Mini.CheckList({jump = true, replace = false}),
    checkListDef = {
      jump = {
        default = true,
        displayName = "\228\186\140\230\174\181\232\183\179",
        resourceId = 10001,
        sort = 1
      },
      replace = {
        default = false,
        displayName = "\229\143\175\230\155\191\230\141\162",
        resourceId = 10001,
        sort = 2
      }
    }
  },
  checkList2 = {
    type = Mini.CheckList,
    displayName = "\229\188\128\229\133\179\229\136\151\232\161\168",
    showTitle = true,
    default = Mini.CheckList({jump = true, replace = false}),
    checkListDef = {
      jump = {
        default = true,
        displayName = "\228\186\140\230\174\181\232\183\179",
        resourceId = 10001,
        sort = 1
      },
      replace = {
        default = false,
        displayName = "\229\143\175\230\155\191\230\141\162",
        resourceId = 10001,
        sort = 2
      }
    }
  },
  Model = {
    type = Mini.Model,
    displayName = "\230\168\161\229\158\139",
    default = "id123123"
  },
  Material = {
    type = Mini.Material,
    default = "id123123",
    displayName = "\230\157\144\232\180\168"
  },
  sex = {
    type = SexEnum,
    enumDef = SexEnum,
    default = "",
    displayName = "\229\141\149\233\128\137\230\158\154\228\184\190",
    style = ComponentUIStyle.EnumDrapdown,
    urls = {
      MAN = {id = 10001},
      WOMAN = {id = 10002}
    }
  }
}
Demo.fnArgs = {
  APITestDev = {
    Mini.String,
    Mini.Number
  }
}

local function printData(tb)
  if type(tb) == "table" then
    for key, value in pairs(tb) do
      MiniLog("tb-------------", key, value)
    end
  end
end

function Demo:OnStart()
end

function Demo:OnTick()
end

function Demo:OnUpdate(dt)
end

function Demo:OnDestroy()
  MiniLog("Demo---OnDestroy--------------------------")
end

function Demo:OnPause()
  MiniLog("Demo---OnPause--------------------------")
end

function Demo:OnResume()
  MiniLog("Demo---OnResume--------------------------")
end

function Demo:APITest()
  MiniLog("call Demo api---------------", self.address)
end

function Demo:APITestDev(a, b)
  MiniLog("call Demo api------dev---------", a, b)
  return a + b
end

function Demo:OnSave()
  MiniLog("Demo:OnSave()---------")
  local data = {}
  data.test = 123
  data.teststr = "\230\181\139\232\175\149\230\149\176\230\141\174123213dsfasdf"
  return data
end

function Demo:OnLoad(data)
  MiniLog("Demo:OnLoad()---------", data)
  printData(data)
end
