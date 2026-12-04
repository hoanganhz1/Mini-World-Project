local CloudServerAddModel = Class("CloudServerAddModel", ClassList.UIBaseModel)

function CloudServerAddModel:Create(param)
  return ClassList.CloudServerAddModel.new(param)
end

function CloudServerAddModel:Init()
  self.data.playerList = {
    {
      name = "\231\142\169\229\174\182\231\154\132\228\187\139\231\187\1411",
      uin = "112233",
      icon = "ui/roleicons/1.png",
      type = "\231\148\159\229\173\152"
    },
    {
      name = "\231\142\169\229\174\182\231\154\132\228\187\139\231\187\1412",
      uin = "112233",
      icon = "ui/roleicons/2.png",
      type = "\233\128\187\232\190\145"
    },
    {
      name = "\231\142\169\229\174\182\231\154\132\228\187\139\231\187\1413",
      uin = "112233",
      icon = "ui/roleicons/3.png",
      type = "\232\183\145\233\133\183"
    },
    {
      name = "\231\142\169\229\174\182\231\154\132\228\187\139\231\187\1414",
      uin = "112233",
      icon = "ui/roleicons/4.png",
      type = "\231\171\158\230\138\128"
    },
    {
      name = "\231\142\169\229\174\182\231\154\132\228\187\139\231\187\1415",
      uin = "112233",
      icon = "ui/roleicons/5.png",
      type = "\231\148\159\229\173\152"
    },
    {
      name = "\231\142\169\229\174\182\231\154\132\228\187\139\231\187\1416",
      uin = "112233",
      icon = "ui/roleicons/6.png",
      type = "\230\176\148\230\180\190"
    },
    {
      name = "\231\142\169\229\174\182\231\154\132\228\187\139\231\187\1417",
      uin = "112233",
      icon = "ui/roleicons/7.png",
      type = "\230\136\152\230\150\151"
    },
    {
      name = "\231\142\169\229\174\182\231\154\132\228\187\139\231\187\1418",
      uin = "112233",
      icon = "ui/roleicons/8.png",
      type = "\230\137\147\228\187\151"
    },
    {
      name = "\231\142\169\229\174\182\231\154\132\228\187\139\231\187\1419",
      uin = "112233",
      icon = "ui/roleicons/9.png",
      type = "\231\148\159\229\173\152"
    }
  }
  self.data.selectIndex = 1
  self.data.type = 1
end

function CloudServerAddModel:GetPlayerListData()
  return self.data.playerList
end

function CloudServerAddModel:SetPlayerListData(data)
  if data == nil then
    return
  end
  self.data.playerList = {}
  for k, v in pairs(data) do
    if v.uin ~= 1000 then
      table.insert(self.data.playerList, v)
    end
  end
end

function CloudServerAddModel:GetPlayerDataByIndex(index)
  local id = index
  if index == nil then
    id = self.data.selectIndex
  end
  if self.data.playerList == nil then
    return
  end
  return self.data.playerList[id]
end

function CloudServerAddModel:GetCurrType()
  return self.data.type
end

function CloudServerAddModel:SetCurrType(type)
  if type == nil then
    return
  end
  self.data.type = type
end

function CloudServerAddModel:SetCurrSelectedId(index)
  self.data.selectIndex = index
end

function CloudServerAddModel:GetCurrSelectedId()
  return self.data.selectIndex
end
