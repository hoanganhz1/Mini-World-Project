local MyDemo = ComponentClass("MyDemo")
MyDemo.displayName = "\230\136\145\231\154\132demo"
SexEnum = Mini.Enum({MAN = "\231\148\183", WOMAN = "\229\165\179"})
GroupEnum = Mini.Enum({
  first = "\229\136\154\228\189\147\231\162\176\230\146\158",
  second = "\231\162\176\230\146\158\228\189\147",
  three = "\229\140\186\229\159\159\232\167\166\229\143\145"
})
MyDemo.propertys = {
  checkList = {
    type = Mini.CheckList,
    displayName = "\229\188\128\229\133\179\229\136\151\232\161\168",
    showTitle = true,
    checkListDef = {
      jump = {
        default = true,
        displayName = "\228\186\140\230\174\181\232\183\179",
        resourceId = 10002,
        sort = 1
      },
      replace = {
        default = false,
        displayName = "\229\143\175\230\155\191\230\141\162",
        resourceId = 10001,
        sort = 2
      }
    }
  }
}
MyDemo.fnArgs = {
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

function MyDemo:OnStart()
  self:DoPeriodicTask(function()
    MiniLog("DoPeriodicTask--------------------------")
  end, 2)
  self:AddGlobalEvent(TriggerEvent.PlayerClickBlock, function()
    MiniLog("PlayerClickBlock=========================")
  end)
end

function MyDemo:OnTick()
end

function MyDemo:OnUpdate(dt)
end

function MyDemo:OnDestroy()
  MiniLog("MyDemo---OnDestroy--------------------------")
end

function MyDemo:OnPause()
  MiniLog("MyDemo---OnPause--------------------------")
end

function MyDemo:OnResume()
  MiniLog("MyDemo---OnResume--------------------------")
end

function MyDemo:APITest()
  MiniLog("call MyDemo api---------------", self.address)
end

function MyDemo:APITestDev(a, b)
  MiniLog("call MyDemo api------dev---------", a, b)
  return a + b
end

function MyDemo:OnSave()
  MiniLog("MyDemo:OnSave()---------")
  local data = {}
  data.test = 123
  data.teststr = "\230\181\139\232\175\149\230\149\176\230\141\174123213dsfasdf"
  return data
end

function MyDemo:OnLoad(data)
  MiniLog("MyDemo:OnLoad()---------", data)
  printData(data)
end
