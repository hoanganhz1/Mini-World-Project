local CloudServerAddCtrl = Class("CloudServerAddCtrl", ClassList.UIBaseCtrl)

function CloudServerAddCtrl:Create(param)
  return ClassList.CloudServerAddCtrl.new(param)
end

function CloudServerAddCtrl:Init(param)
  self.define.listCount = 30
  self.define.playerSliderHeight = 410
  self.define.playerSliderOffset = 10
  self.define.playerViewHeight = 98
  self.define.Type = {Friend = 1, BlackList = 2}
end

function CloudServerAddCtrl:Start()
end

function CloudServerAddCtrl:Refresh()
end

function CloudServerAddCtrl:Reset()
end

function CloudServerAddCtrl:SetShowData(data)
  if data == nil then
    return
  end
  local onData = {}
  for i = 1, #data do
    if data[i].is_online then
      table.insert(onData, data[i])
    end
  end
  self.model:SetPlayerListData(onData)
end

function CloudServerAddCtrl:ShowAddPanel()
  local playerData = self.model:GetPlayerListData()
  self.view:SetAllPlayerView(playerData, self.model:GetCurrType())
end

function CloudServerAddCtrl:PlayerItemAddBtnClick()
  local id = this:GetParentFrame():GetClientID()
  local data = self.model:GetPlayerDataByIndex(id)
  local type = self.model:GetCurrType()
  if type == self.define.Type.Friend then
    local function callback(ret, data)
      self:RespAddFriendToCloudServer(ret, data)
    end
    
    GetInst("UIManager"):GetCtrl("CloudServerPlayer"):ReqServerAddWhitePlayer(data.uin, false, callback, data)
  elseif type == self.define.Type.BlackList then
    local function callback(ret, data)
      self:RespAddBlackListToCloudServer(ret, data)
    end
    
    GetInst("UIManager"):GetCtrl("CloudServerPlayer"):ReqServerAddBlackPlayer(data.uin, false, callback, data)
  end
  local lastIndex = self.model:GetCurrSelectedId()
  self.model:SetCurrSelectedId(id)
  self.view:SetPlayerSelected(id, lastIndex)
end

function CloudServerAddCtrl:BatchAddBtnClick()
  local type = self.model:GetCurrType()
  local data = self.model:GetPlayerListData()
  if data == nil then
    return
  end
  local uins = {}
  for k, v in pairs(data) do
    table.insert(uins, v.uin)
  end
  if type == self.define.Type.Friend then
    local function callback(ret, data)
      self:RespBatchFriendCallBack(ret, data)
    end
    
    GetInst("UIManager"):GetCtrl("CloudServerPlayer"):ReqServerBatchAdditionWhiteList(uins, callback, false, data)
  elseif type == self.define.Type.BlackList then
    local function callback(ret, data)
      self:RespBatchBlacklistCallBack(ret, data)
    end
    
    GetInst("UIManager"):GetCtrl("CloudServerPlayer"):ReqServerBatchAdditionBlackList(uins, callback, false, data)
  end
end

function CloudServerAddCtrl:RespAddFriendToCloudServer(ret, data)
  if ret.ret == 0 then
    local playerData = {
      name = data.name,
      uin = data.uin,
      icon = "ui/roleicons/2.png",
      type = 2
    }
    GetInst("UIManager"):GetCtrl("CloudServerPlayer"):SaveFriendPlayerData(playerData, 3)
    GetInst("UIManager"):GetCtrl("CloudServerPlayer"):ShowCurPageView()
    ShowGameTips("\230\183\187\229\138\160\229\136\176\231\153\189\229\144\141\229\141\149\230\136\144\229\138\159")
  else
    ShowGameTips("\230\183\187\229\138\160\229\136\176\231\153\189\229\144\141\229\141\149\229\164\177\232\180\165")
  end
end

function CloudServerAddCtrl:RespAddBlackListToCloudServer(ret, data)
  if ret.ret == 0 then
    local playerData = {
      name = data.name,
      uin = data.uin,
      icon = "ui/roleicons/2.png",
      type = 3
    }
    GetInst("UIManager"):GetCtrl("CloudServerPlayer"):SaveFriendPlayerData(playerData, 2)
    GetInst("UIManager"):GetCtrl("CloudServerPlayer"):ShowCurPageView()
    ShowGameTips("\230\183\187\229\138\160\229\136\176\233\187\145\229\144\141\229\141\149\230\136\144\229\138\159")
  else
    ShowGameTips("\230\183\187\229\138\160\229\136\176\233\187\145\229\144\141\229\141\149\229\164\177\232\180\165")
  end
end

function CloudServerAddCtrl:RespBatchFriendCallBack(ret, data)
  if ret.ret == 0 then
    for k, v in pairs(data) do
      local playerData = {
        name = v.name,
        uin = v.uin,
        icon = "ui/roleicons/2.png",
        type = 2
      }
      GetInst("UIManager"):GetCtrl("CloudServerPlayer"):SaveFriendPlayerData(playerData, 3)
    end
    GetInst("UIManager"):GetCtrl("CloudServerPlayer"):ShowCurPageView()
    ShowGameTips(GetS(4079))
  else
    ShowGameTips(GetS(9708))
  end
end

function CloudServerAddCtrl:RespBatchBlacklistCallBack(ret, data)
  if ret.ret == 0 then
    for k, v in pairs(data) do
      local playerData = {
        name = v.name,
        uin = v.uin,
        icon = "ui/roleicons/2.png",
        type = 3
      }
      GetInst("UIManager"):GetCtrl("CloudServerPlayer"):SaveFriendPlayerData(playerData, 2)
    end
    GetInst("UIManager"):GetCtrl("CloudServerPlayer"):ShowCurPageView()
    ShowGameTips(GetS(4079))
  else
    ShowGameTips(GetS(9708))
  end
end

function CloudServerAddCtrl:SetCurrType(type)
  self.model:SetCurrType(type)
end
