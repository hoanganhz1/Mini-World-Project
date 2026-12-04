local CloudServerBlackListCtrl = Class("CloudServerBlackListCtrl", ClassList.UIBaseCtrl)

function CloudServerBlackListCtrl:Create(param)
  return ClassList.CloudServerBlackListCtrl.new(param)
end

function CloudServerBlackListCtrl:Init(param)
  self.define.listOffsetX = 0
  self.define.maxCount = 50
  self.define.playerInfoHeight = 78
  self.define.playerInfoOffsetY = 10
  self.define.playerInfoPlaneHeight = 416
end

function CloudServerBlackListCtrl:Start()
end

function CloudServerBlackListCtrl:Refresh()
  self:ReqBlacklistPlayer()
end

function CloudServerBlackListCtrl:Reset()
end

function CloudServerBlackListCtrl:ReqBlacklistPlayer()
  self:ResetBlacklistPanel()
  local roomId = GetGameInfo():GetCurrentRentRoomId()
  local room_uin = GetGameInfo():GetCurrentRentRoomUin()
  self.model:SetByKey("room_id", roomId)
  
  local function callback(ret)
    self:RespBlacklistPlayer(ret)
  end
  
  CloudServerNetMgr:GetAllPlayerList(roomId, callback, nil, true, room_uin)
end

function CloudServerBlackListCtrl:RespBlacklistPlayer(ret)
  if ret.ret == 0 and ret.data and ret.data.b then
    self:GetPlayersProfile(ret.data.b)
  else
  end
end

function CloudServerBlackListCtrl:GetPlayersProfile(uins)
  if uins == nil then
    return
  end
  
  local function callback(ret)
    self:RespPlayersProfile(ret)
    ShowLoadLoopFrame(false)
  end
  
  local uins_str = table.concat(uins, ",")
  local myuin = AccountManager:getUin()
  local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&op_uin_list=" .. uins_str .. "&" .. http_getS1Map(myuin)
  ShowLoadLoopFrame(true, "file:CloudServerBlackListCtrl -- func:GetPlayersProfile")
  ns_http.func.rpc(url, callback, nil, nil, true)
end

function CloudServerBlackListCtrl:RespPlayersProfile(ret)
  if ret then
    for k, v in pairs(ret) do
      self.model:SetPlayerDetailInfo(v.uin, v.profile.RoleInfo)
    end
  end
  self:ShowBlacklistView()
end

function CloudServerBlackListCtrl:ResetBlacklistPanel()
  self.model:SetByKey("playerInfoData", {})
  self.view:SetBlacklistPanelEmpty()
end

function CloudServerBlackListCtrl:ShowBlacklistView()
  local curTabIndex = self.model:GetByKey("selectIndex")
  local param = self.model:GetByKey("playerInfoData")
  self.view:SetPlayerPageDetail(curTabIndex, param)
end

function CloudServerBlackListCtrl:RemoveBlacklistBtnClicked()
  local id = this:GetParentFrame():GetClientID()
  self.model:SetByKey("selectIndex", id)
  self.view:SetCurCellSelected(id)
  local uin = this:GetParentFrame():GetClientUserData(0)
  if uin == nil or uin == AccountManager:getUin() then
    return
  end
  local roomId = GetGameInfo():GetCurrentRentRoomId()
  local room_uin = GetGameInfo():GetCurrentRentRoomUin()
  
  local function callback(ret)
    self.model:RemovePlayerDataByUin(uin)
    self:ShowBlacklistView()
  end
  
  CloudServerNetMgr:ServerAddBlackPlayer(roomId, uin, true, callback, nil, room_uin)
end
