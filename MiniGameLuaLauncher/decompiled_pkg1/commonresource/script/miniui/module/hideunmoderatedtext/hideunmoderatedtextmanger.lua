function GetServerCurrentTime()
  local ltime = getServerTime()
  
  print("hx GetServerCurrentTime", type(ltime))
  return tonumber(ltime)
end

function CheckEnableShow(changetime)
  if ClientCurGame ~= nil and not ClientCurGame:isInGame() then
    return true
  end
  if AccountManager:getMultiPlayer() == 0 then
    return true
  elseif utils.env >= 10 then
    return true
  elseif IsInHomeLandMap and IsInHomeLandMap() then
    return true
  elseif ROOM_SERVER_RENT == GetClientInfo():getRoomHostType() then
    return true
  elseif IsRoomOwner() then
    local playernum = WorldMgr and WorldMgr:getAllPlayersNum() or 0
    if 1 < playernum then
      if IsArchiveMapCollaborationMode() then
        return GetInst("HideUnmoderatedTextManger"):CheckUploadTime(changetime, true)
      else
        return GetInst("HideUnmoderatedTextManger"):CheckUploadTime(changetime)
      end
    else
      return true
    end
  elseif IsArchiveMapCollaborationMode() then
    return GetInst("HideUnmoderatedTextManger"):CheckUploadTime(changetime, true)
  else
    return GetInst("HideUnmoderatedTextManger"):CheckUploadTime(changetime)
  end
  return false
end

function GetFilterHideUnmoderatedText(fontType)
  if fontType then
    if fontType == 0 then
      return GetS(321000)
    else
      return GetS(321001)
    end
  end
  return ""
end

function GetMapExamineTime()
  return GetInst("HideUnmoderatedTextManger"):GetMapUploadTime()
end

local HideUnmoderatedTextManger = ClassEx("HideUnmoderatedTextManger")
local instance

function HideUnmoderatedTextManger:GetInst()
  if instance == nil then
    instance = ClassList.HideUnmoderatedTextManger.instance()
  end
  return instance
end

function HideUnmoderatedTextManger:Init()
  self.currentMapUploadDate = 0
  self.needInitData = false
end

function HideUnmoderatedTextManger:InGame()
  self.currentMapUploadDate = 0
  self.needInitData = true
  self.needInitReshText = true
end

function HideUnmoderatedTextManger:initData()
  if self.needInitData then
    self.needInitData = false
    local wdesc = AccountManager:getCurWorldDesc()
    local fromid = 0
    self.authorUin = 0
    if wdesc then
      if wdesc.fromowid == 0 then
        fromid = wdesc.worldid
        self.authorUin = AccountManager:getUin()
      else
        fromid = wdesc.fromowid
        self.authorUin = getFromOwid(wdesc.fromowid)
      end
    else
      fromid = G_GetFromMapid()
      self.authorUin = getFromOwid(fromid)
    end
    self:ReqCheckTime(fromid)
  end
  if self.needInitReshText and ClientCurGame then
    self.needInitReshText = false
    self.ownerUin = 0
    if WorldMgr and WorldMgr.getWorldOwnerUin then
      self.ownerUin = WorldMgr.getWorldOwnerUin()
    end
    self:RestText()
  end
end

function HideUnmoderatedTextManger:GetMapUploadTime()
  return self.currentMapUploadDate
end

function HideUnmoderatedTextManger:CheckUploadTime(changeTime, isoldForceCheck)
  if not changeTime then
    return false
  end
  if 0 < changeTime then
    if changeTime < self.currentMapUploadDate then
      return true
    end
  elseif isoldForceCheck then
    return false
  elseif not self:OldVesionIsNoShow() then
    return true
  end
  return false
end

function HideUnmoderatedTextManger:OldVesionIsNoShow()
  if self.ownerUin == self.authorUin and ns_version and ns_version.hide_unmoderated_text_old_version and ns_version.hide_unmoderated_text_old_version.open then
    return true
  end
  return false
end

function HideUnmoderatedTextManger:RestText()
  if CurWorld and CurWorld.ReshWorldSignsContainer then
    CurWorld:ReshWorldSignsContainer()
  end
  if CurMainPlayer then
    local itemid = CurMainPlayer:getCurToolID()
    if itemid == ITEM_LETTERS then
      local playerAttr = CurMainPlayer:getPlayerAttrib()
      local shotcut = playerAttr:getCurShotcut()
      CurMainPlayer:onSetCurShortcut(shotcut)
    end
  end
end

function HideUnmoderatedTextManger:PlayerEnter(uin)
  self:RestText()
end

function HideUnmoderatedTextManger:PlayerLeave(uin)
  self:RestText()
end

function HideUnmoderatedTextManger:ReqCheckTime(owid)
  local url = mapservice.getserver() .. "/miniw/map/?act=map_ost_info&wid=" .. owid
  url = UrlAddAuth(url)
  
  local function callfun(ret, data)
    if ret and ret.ret == 0 then
      if ret.info and ret.info.last_time then
        if ret.info.open_svr and ret.info.open_svr == 10 then
          MiniLog("ReqCheckTime \229\174\161\230\160\184\233\128\154\232\191\135")
        else
          MiniLog("ReqCheckTime \229\174\161\230\160\184\230\178\161\230\156\137\233\128\154\232\191\135  open_svr", ret.info.open_svr)
        end
        MiniLog("ReqCheckTime time ", ret.info.last_time or 0)
        self.currentMapUploadDate = ret.info.last_time
      else
      end
    elseif ret then
      MiniLog("ReqCheckTime err errcode", ret.ret)
    else
      MiniLog("ReqCheckTime err ")
    end
    if ClientCurGame then
      self:RestText()
    end
  end
  
  ns_http.func.rpc(url, callfun, nil, nil, true)
end
