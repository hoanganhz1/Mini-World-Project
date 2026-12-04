local ExitGameMenuModel = Class("ExitGameMenuModel", ClassList.UIBaseModel)

function ExitGameMenuModel:Create(param)
  return ClassList.ExitGameMenuModel.new(param)
end

function ExitGameMenuModel:Init(param)
  self.super:Init(param)
  self.owid = 0
  self.worldid = 0
  self.maptype = -1
  self.authorUin = 0
  self.mapname = ""
  self.authorname = ""
  self.reportParam = {}
end

function ExitGameMenuModel:MapInitParam()
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      self.wdescinfo = wdesc
      self.owid = wdesc.fromowid
      self.worldid = wdesc.worldid
      self.authorUin = getFromOwid(wdesc.fromowid)
      self.mapname = wdesc.worldname
      self.authorname = wdesc.realNickName
      if wdesc.fromowid == 0 then
        self.owid = wdesc.worldid
        self.authorUin = AccountManager:getUin()
      end
      self.reportParam.standby2 = self.authorUin
      self.reportParam.cid = self.owid
      self.reportParam.standby13 = wdesc.worldtype
      if wdesc.realowneruin == wdesc.owneruin then
        self.reportParam.standby11 = 1
        if AccountManager:getMultiPlayer() == 0 then
          self.reportParam.standby12 = 1
          if CurWorld:isCreativeMode() then
            self.maptype = 6
          elseif CurWorld:isCreateRunMode() then
            self.maptype = 7
          elseif CurWorld:isGameMakerMode() then
            self.maptype = 5
          elseif CurWorld:isGameMakerRunMode() then
            self.maptype = 11
          else
            self.maptype = 14
          end
        elseif IsArchiveMapCollaborationMode() then
          self.reportParam.standby12 = 3
          self.maptype = 8
        else
          self.reportParam.standby12 = 2
          self.maptype = 9
        end
        if self.call then
          self.call(self)
        end
      else
        self.reportParam.standby11 = 2
        local needReq = false
        if AccountManager:getMultiPlayer() == 0 then
          self.reportParam.standby12 = 1
          local _isTempMap = SetMenuFrame_CanAsTempCreate(CurWorld:getOWID())
          if _isTempMap then
            self.maptype = 3
            needReq = true
          else
            self.maptype = 0
            needReq = true
          end
        else
          self.reportParam.standby12 = 2
          self.maptype = 1
          needReq = true
        end
        if needReq then
          ReqMapInfo({
            self.owid
          }, function(maps)
            self:RespGetMapDetailByOwID(maps)
          end)
        elseif self.call then
          self.call(self)
        end
      end
    end
  elseif IsInHomeLandMap and IsInHomeLandMap() then
  else
    self.owid = G_GetFromMapid()
    self.authorUin = getFromOwid(self.owid)
    self.reportParam.standby2 = self.authorUin
    self.reportParam.cid = self.owid
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      self.reportParam.standby12 = 4
      self.reportParam.standby11 = 2
      if self.authorUin == AccountManager:getUin() then
        self.reportParam.standby11 = 1
        self.maptype = 10
      else
        self.reportParam.standby11 = 2
        self.maptype = 2
      end
    elseif IsArchiveMapCollaborationMode() then
      self.reportParam.standby12 = 3
      if self.authorUin == AccountManager:getUin() then
        self.reportParam.standby11 = 1
      else
        self.reportParam.standby11 = 2
      end
      self.maptype = 4
    else
      self.reportParam.standby11 = 2
      self.reportParam.standby12 = 2
      if self.authorUin == AccountManager:getUin() then
        self.reportParam.standby11 = 1
        self.maptype = 13
      else
        self.reportParam.standby11 = 2
        self.maptype = 12
      end
    end
    ReqMapInfo({
      self.owid
    }, function(maps)
      self:RespGetMapDetailByOwID(maps)
    end)
  end
end

function ExitGameMenuModel:GetOwid()
  return self.owid
end

function ExitGameMenuModel:GetMapName()
  return self.mapname
end

function ExitGameMenuModel:GetType()
  return self.maptype
end

function ExitGameMenuModel:RespGetMapDetailByOwID(maps)
  if maps and 0 < #maps then
    local map = maps[1]
    self.mapinfo = map
    self.mapname = map.name
    self.authorname = map.author_name
    self.ArchiveWorldDesc = CreateWorldDescFromMap(map)
    self.reportParam.standby13 = self.ArchiveWorldDesc.worldtype
    local MiniWorksMapShare_CurrentWid = GetMiniWorksInfo("MiniWorksMapShare_CurrentWid")
    local MiniWorksMapShare_CurrentUserUin = GetMiniWorksInfo("MiniWorksMapShare_CurrentUserUin")
    MiniWorksMapShare_CurrentWid = self.ArchiveWorldDesc.worldid or 0
    MiniWorksMapShare_CurrentUserUin = self.ArchiveWorldDesc.realowneruin or 0
    SetMiniWorksInfo("MiniWorksMapShare_CurrentWid", MiniWorksMapShare_CurrentWid)
    SetMiniWorksInfo("MiniWorksMapShare_CurrentUserUin", MiniWorksMapShare_CurrentUserUin)
    local pic_name = map.download_thumb_md5 .. ".png_"
    if type(map.download_thumb_url) == "string" and #map.download_thumb_url >= 10 then
      pic_name = ns_advert.func.trimUrlFile(map.download_thumb_url) .. "_"
    end
    local imgPath = GetClientInfo():getDataDir() .. "data/http/thumbs/" .. pic_name
    if self.call then
      self.call(self)
    end
  else
    self.call(nil)
  end
end

function ExitGameMenuModel:SetCall(fun)
  self.call = fun
end

function ExitGameMenuModel:SetLike(isLike)
  self.like = isLike
end

function ExitGameMenuModel:GetLike()
  return self.like
end

function ExitGameMenuModel:SetDislike(isLike)
  self.dislike = isLike
end

function ExitGameMenuModel:GetDislike()
  return self.dislike
end
