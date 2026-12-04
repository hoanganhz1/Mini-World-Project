local MapAndMiniBeansShareModel = Class("MapAndMiniBeansShareModel", ClassList.UIBaseModel)
MapShareType = {
  Map = "SHAREBOX_MAP",
  MiniBeans = "SHAREBOX_MINIBEAN",
  WeekendGift = "WEEKEND_GIFT",
  Treasure = "TREASURE",
  TangPeople = "TANG_PEOPLE",
  BirthdayParty = "BIRTHDAY_PARTY"
}

function MapAndMiniBeansShareModel:Create(param)
  return ClassList.MapAndMiniBeansShareModel.new(param)
end

function MapAndMiniBeansShareModel:Init(param)
end

function MapAndMiniBeansShareModel:InitData()
  if self.data.incomingParam.shareType == MapShareType.Map then
    self:MapInitParam()
    self.data.incomingParam.reportid = "9701"
  elseif self.data.incomingParam.shareType == MapShareType.MiniBeans then
    self:MiniBeansInitParam()
    self.data.incomingParam.reportid = "2103"
  elseif self.data.incomingParam.shareType == MapShareType.WeekendGift then
    self:WeekendGiftInitParam()
  elseif self.data.incomingParam.shareType == MapShareType.Treasure then
    self:TreasureInitParam()
  elseif self.data.incomingParam.shareType == MapShareType.TangPeople then
    self:TangPeopleInitParam()
  end
end

function MapAndMiniBeansShareModel:MapInitParam()
  if AccountManager:getMultiPlayer() == 0 then
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc then
      self.data.incomingParam.worldDesc = worldDesc
    end
  elseif IsInHomeLandMap and IsInHomeLandMap() then
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc then
      self.data.incomingParam.worldDesc = worldDesc
    end
  else
    local owid = 0
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      if WorldMgr and WorldMgr.getFromWorldID then
        owid = WorldMgr:getFromWorldID()
      else
        owid = DeveloperFromOwid
      end
    elseif IsRoomOwner() then
      owid = self:GetIncomingParam().id
      local desc = AccountManager:findWorldDesc(owid)
      if desc then
        owid = desc.fromowid == 0 and desc.worldid or desc.fromowid
      end
    elseif WorldMgr and WorldMgr.getFromWorldID then
      owid = WorldMgr:getFromWorldID()
    else
      owid = DeveloperFromOwid
    end
    ReqMapInfo({owid}, function(maps)
      self:RespGetMapDetailByOwID(maps)
    end)
    HeadFrameCtrl:CurrentHeadFramePic(self.icoFrame)
    HeadCtrl:CurrentIconHead(self.ico)
  end
end

function MapAndMiniBeansShareModel:SetCall(fun)
  self.call = fun
end

function MapAndMiniBeansShareModel:RespGetMapDetailByOwID(maps)
  if maps and 0 < #maps then
    self.data.incomingParam.map = maps[1]
    if self.call then
      self.call(self.data.incomingParam)
    end
    local pic_name = self.data.incomingParam.map.download_thumb_md5 .. ".png_"
    if type(self.data.incomingParam.map.download_thumb_url) == "string" and #self.data.incomingParam.map.download_thumb_url >= 10 then
      pic_name = ns_advert.func.trimUrlFile(self.data.incomingParam.map.download_thumb_url) .. "_"
    end
    local imgPath = GetClientInfo():getDataDir() .. "data/http/thumbs/" .. pic_name
    local title = ""
    local download_num = self.data.incomingParam.map.download_count or 0
    local StrDownNum = ""
    if lang_show_as_K() and 1000 < download_num then
      StrDownNum = string.format("%0.1f", download_num / 1000) .. "K"
    elseif 10000 < download_num then
      StrDownNum = string.format("%0.1f", download_num / 10000) .. GetS(3841)
    else
      StrDownNum = tostring(download_num)
    end
    title = self.data.incomingParam.map.name
    local content = ""
    local mapKinds = GetInst("MapKindMgr"):GetMapKinds(1, 1)
    content = GetS(1000184, StrDownNum, GetS(g_sharedata.mapLabelText[self.data.incomingParam.map.label]))
    SetShareData(imgPath, url, title, content)
  else
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc then
      self.data.incomingParam.worldDesc = worldDesc
      if self.call then
        self.call(self.data.incomingParam)
      end
    end
  end
end

function MapAndMiniBeansShareModel:MiniBeansInitParam()
  local weekday = os.date("%w", AccountManager:getSvrTime())
  if weekday == 0 then
    weekday = 7
  end
  local picKey = "picture" .. weekday
  local picPath = "ui/mobile/texture0/bigtex/jzjm_beijing1.png"
  if ns_shop_config2 and ns_shop_config2.share_cfg and ns_shop_config2.share_cfg[picKey] then
    local filePath = g_download_root .. "activityPic_" .. ns_advert.func.trimUrlFile(ns_shop_config2.share_cfg[picKey])
    if gFunc_isStdioFileExist(filePath) then
      picPath = filePath
    end
  end
  self.data.incomingParam.pixPath = picPath
end

function MapAndMiniBeansShareModel:WeekendGiftInitParam()
  local picPath = "ui/mobile/texture0/bigtex/bg_weekendgiftshare.png"
  self.data.incomingParam.pixPath = picPath
end

function MapAndMiniBeansShareModel:TreasureInitParam()
  local picPath = "ui/mobile/texture0/bigtex/bg_mapplan_share.jpg"
  self.data.incomingParam.pixPath = picPath
end

function MapAndMiniBeansShareModel:TangPeopleInitParam()
end

return MapAndMiniBeansShareModel
