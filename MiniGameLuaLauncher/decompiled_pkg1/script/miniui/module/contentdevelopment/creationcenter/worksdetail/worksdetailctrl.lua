local WorksDetailCtrl = Class("WorksDetailCtrl", ClassList.UIBaseCtrl)

function WorksDetailCtrl:Create(param)
  return ClassList.WorksDetailCtrl.new(param)
end

function WorksDetailCtrl:Init(param)
  self.super:Init(param)
end

function WorksDetailCtrl:Start()
  self.super:Start()
  local worldid = self.model:GetWorldId()
  local worlddata = self.model:GetWorldData()
  GetInst("lobbyDataManager"):SetCurSelectedArchiveData(worldid)
  if worlddata and worldid and GetInst("InspireDataService"):GetInspireIsOpen() then
    local function callback(pData)
      if GetInst("CreationCenterInterface"):GetMainUIIsClose() then
        return
      end
      if tolua.isnull(self.view.root) then
        return
      end
      if not worlddata.play_count then
        worlddata.play_count = 0
      end
      worlddata.play_count = worlddata.play_count + pData.play_count
      self.view:InitView(worldid, worlddata)
    end
    
    local userData = {
      isPureInspire = true,
      mapId = worldid,
      staticType = 0
    }
    GetInst("InspireDataService"):GetInspireData(callback, userData)
  else
    self.view:InitView(worldid, worlddata)
  end
  self:InitFunc()
  standReportEvent("5", "MINI_CREATIONCENTER_MANAGEMENT_2", "-", "view")
end

function WorksDetailCtrl:Refresh()
  self.super:Refresh()
end

function WorksDetailCtrl:Reset()
  self.super:Reset()
end

function WorksDetailCtrl:MapNameBtnClick(obj, context)
  local worldid = self.model:GetWorldId()
  if worldid then
    local mapState = GetInst("CreationCenterInterface"):GetMapState(worldid)
    if mapState == 3 then
      return
    end
    local mapDesc = AccountManager:findWorldDesc(worldid)
    if mapDesc and not GetInst("lobbyDataManager"):IsDownLoadMapArchive(mapDesc) and (mapDesc.open == 0 or mapDesc.open ~= 0 and (mapState == 5 or mapState == 6)) then
      return
    end
    ShowMiniWorksMapDetailByMapID(worldid)
  end
end

function WorksDetailCtrl:MoreDataBtnClick(obj, context)
  local worldid = self.model:GetWorldId()
  if not worldid then
    return
  end
  GetInst("MiniUIManager"):OpenUI("DataCenterWorkDetail", "miniui/miniworld/CreationCenter", "DataCenterWorkDetailAutoGen", {
    mapId = worldid,
    mapState = GetInst("CreationCenterInterface"):GetMapState(worldid)
  })
  standReportEvent("5", "MINI_CREATIONCENTER_MANAGEMENT_2", "Data", "click")
end

function WorksDetailCtrl:SelfRoomBtnClick(obj, context)
  local worldid = self.model:GetWorldId()
  if worldid and GetInst("lobbyInterface"):GetEnterSecRoomMode(worldid) > 0 then
    GetInst("lobbyInterface"):CreateSecMultRoom(worldid)
  end
  self:CloseBtnClick(true)
end

function WorksDetailCtrl:AppealBtnClick(obj, context)
  local worldid = self.model:GetWorldId()
  if not worldid then
    return
  end
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo and worldInfo.openpushtype >= 4 then
    ShowGameTips(GetS(15), 3)
    return
  end
  if worldInfo and worldInfo.openpushtype == 3 then
    DownLoadWorld(worldInfo, -1)
    return
  end
  ArchiveInfoFrameAppealBtn_OnClick()
  standReportEvent("5", "MINI_CREATIONCENTER_MANAGEMENT_2", "Appeal", "click")
  self:CloseBtnClick(true)
end

function WorksDetailCtrl:BackupBtnClick(obj, context)
  local worldid = self.model:GetWorldId()
  if not worldid then
    return
  end
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo and worldInfo.openpushtype >= 4 then
    ShowGameTips(GetS(15), 3)
    return
  end
  if worldInfo.worldtype == 9 and GetRecordPkgManager():canRecordVideo() then
    if worldInfo.openpushtype == 3 then
      DownLoadWorld(worldInfo, -1)
      return
    end
    VideoWorldDesc = worldInfo
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_common"
    })
    if GetInst("MiniUIManager"):GetUI("VideoConversionFrameAutoGen") then
      GetInst("MiniUIManager"):ShowUI("VideoConversionFrameAutoGen")
    else
      GetInst("MiniUIManager"):OpenUI("VideoConversionFrame", "miniui/miniworld/ugc_replayTheaterFrame", "VideoConversionFrameAutoGen")
    end
  else
    if worldInfo.openpushtype == 1 or worldInfo.openpushtype == 2 then
      ShowGameTips(GetS(3697), 3)
      return
    end
    if worldInfo.openpushtype == 3 then
      DownLoadWorld(worldInfo, -1)
      return
    end
    local owid = worldInfo.worldid
    ShowWorldBackupFrame(owid)
  end
  standReportEvent("5", "MINI_CREATIONCENTER_MANAGEMENT_2", "Recovery", "click")
  self:CloseBtnClick(true)
end

function WorksDetailCtrl:UnshelveBtnClick(obj, context)
  if IsStandAloneMode() then
    return
  end
  local worldid = self.model:GetWorldId()
  if not worldid then
    return
  end
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo and worldInfo.openpushtype >= 4 then
    ShowGameTips(GetS(15), 3)
    return
  end
  if worldInfo.openpushtype == 3 then
    DownLoadWorld(worldInfo, -1)
    return
  end
  MessageBox(5, GetS(776))
  getglobal("MessageBoxFrame"):SetClientString("\229\143\150\230\182\136\229\136\134\228\186\171")
  standReportEvent("5", "MINI_CREATIONCENTER_MANAGEMENT_2", "TakeOff", "click")
  self:CloseBtnClick(true)
end

function WorksDetailCtrl:DeleteBtnClick(obj, context)
  if not CanUseNet() then
    return
  end
  local MessageBoxFrame = getglobal("MessageBoxFrame")
  local worldid = self.model:GetWorldId()
  if not worldid then
    return
  end
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if not worldInfo then
    return
  end
  
  local function messageCallback(messageRet)
  end
  
  if not worldInfo then
    IsNeedReset = true
    MessageBox(1, GetS(17), messageCallback)
    MessageBoxFrame:SetClientString("")
    GetInst("lobbyDataManager"):SetDeleteMapArchiveFlag(true)
    local mapflage = "ExtremityTipsFrame_Space" .. "_" .. worldid
    setkv(mapflage, nil)
    return
  end
  local process = AccountManager:checkLoadWorld(worldInfo.worldid)
  local MessageBoxFrame = getglobal("MessageBoxFrame")
  if worldInfo.openpushtype >= 4 then
    IsNeedReset = true
    MessageBox(1, GetS(16), messageCallback)
    MessageBoxFrame:SetClientString("\229\136\160\233\153\164\230\156\170\228\184\139\232\189\189\229\174\140\230\136\144\229\156\176\229\155\190")
  else
    IsNeedReset = true
    MessageBox(1, GetS(17), messageCallback)
    MessageBoxFrame:SetClientString("\229\136\160\233\153\164\229\156\176\229\155\190")
  end
  GetInst("lobbyDataManager"):SetDeleteMapArchiveFlag(true)
  local mapflage = "ExtremityTipsFrame_Space" .. "_" .. worldInfo.worldid
  setkv(mapflage, nil)
  standReportEvent("5", "MINI_CREATIONCENTER_MANAGEMENT_2", "Delete", "click")
  self:CloseBtnClick(true)
end

function WorksDetailCtrl:CloseBtnClick(noClick)
  GetInst("MiniUIManager"):CloseUI("WorksDetailAutoGen")
  if not noClick then
    local cInterface = GetInst("CreationCenterInterface")
    if cInterface then
      cInterface:RefreshWorksInfo()
    end
    standReportEvent("5", "MINI_CREATIONCENTER_MANAGEMENT_2", "Close", "click")
  end
end

function WorksDetailCtrl:InitFunc()
  local worldid = self.model:GetWorldId()
  local worlddata = self.model:GetWorldData()
  local mapInfo = self.model:GetMapInfo()
  local isNotUpload = self.model:GetIsNotUpload()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if isNotUpload and isNotUpload(worldInfo) then
    self.view.widgets.shareBtn:setVisible(false)
  end
  local mapState = GetInst("CreationCenterInterface"):GetMapState(worldid)
  if mapState == 2 or mapState == 3 or mapState == 4 or mapState == 5 or mapState == 6 then
    self.view.widgets.shareBtn:setVisible(false)
  end
  if self.view.widgets.shareBtn:isVisible() then
    standReportEvent("5", "MINI_CREATIONCENTER_MANAGEMENT_2", "Share", "view", {cid = worldid})
  end
  self.view.widgets.createTime:setText("-")
  if mapInfo and mapInfo.createtime and mapInfo.createtime > 0 then
    self.view.widgets.createTime:setText(os.date("%Y-%m-%d ", mapInfo.createtime) .. GetS(1062))
  end
  self.allWidth = 0
  for i = 0, 9 do
    local item = self.view.widgets.tagList:getChildAt(i)
    item:setVisible(false)
  end
  
  local function showList()
    if worlddata and worlddata.tag_list then
      self.tagData = nil
      local tagList = utils.split(worlddata.tag_list, ",")
      GetInst("MapBindTagsInterface"):ReqContentByTagIds(tagList, nil, function(ret)
        if tolua.isnull(self.view.root) then
          return
        end
        if 0 == ret.code then
          self.tagData = ret.data
          if self.tagData then
            local num = #self.tagData
            if 9 < num then
              num = 9
            end
            for idx = 1, num do
              local item = self.view.widgets.tagList:getChildAt(idx)
              local data = self.tagData[idx]
              if data then
                item:setVisible(true)
                item:setText(data.content)
                self.allWidth = self.allWidth + item:getWidth() + 8
              end
            end
            if 0 < self.allWidth and self.allWidth < 465 then
              self.view.widgets.tagNumCtrl:setSelectedIndex(1)
            elseif self.allWidth > 460 and self.allWidth < 930 then
              self.view.widgets.tagNumCtrl:setSelectedIndex(2)
            else
              self.view.widgets.tagNumCtrl:setSelectedIndex(3)
            end
          end
        end
      end)
    elseif self.allWidth > 0 then
      self.view.widgets.tagNumCtrl:setSelectedIndex(1)
    end
  end
  
  local btn = self.view.widgets.tagList:getChildAt(0)
  
  local function RespCb(data)
    if tolua.isnull(self.view.root) then
      return
    end
    if data then
      self.raceData = data
      if data.worksState then
        if data.worksState == 0 then
          btn:setVisible(false)
          btn:setWidth(0)
        else
          if data.eventName then
            btn:setText(data.eventName)
          end
          btn:setVisible(true)
          self.allWidth = self.allWidth + btn:getWidth() + 8
          btn:getController("racestatus_ctrl"):setSelectedIndex(data.worksState - 1)
        end
      end
    else
      btn:setVisible(false)
      btn:setWidth(0)
    end
    showList()
  end
  
  self.raceData = nil
  GetInst("SelectRaceService"):ReqMapRaceInfo(worldid, RespCb)
  GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    self:RaceStatusBtnClick(obj, context)
  end)
end

function WorksDetailCtrl:RaceStatusBtnClick(obj, context)
  if self.raceData and self.raceData.webUrl then
    open_http_link(self.raceData.webUrl, "posting")
  end
end

function WorksDetailCtrl:ShareBtnClick(obj, context)
  local worldid = self.model:GetWorldId()
  local MiniWorksMapShare_CurrentWid = worldid
  local worldDesc = AccountManager:findWorldDesc(MiniWorksMapShare_CurrentWid)
  local MiniWorksMapShare_CurrentUserUin = worldDesc.realowneruin or 0
  local MiniWorksMapShare_CurrentMap
  
  local function share()
    Log("MiniWorksMapShare_CurrentUserUin\239\188\154" .. MiniWorksMapShare_CurrentUserUin)
    if AccountManager:getUin() == MiniWorksMapShare_CurrentUserUin then
      SetShareScene("map|1")
    else
      SetShareScene("map|2")
    end
    if not MiniWorksMapShare_CurrentMap then
      return
    end
    local map = MiniWorksMapShare_CurrentMap
    local pic_name = map.download_thumb_md5 .. ".png_"
    if type(map.download_thumb_url) == "string" and #map.download_thumb_url >= 10 then
      pic_name = ns_advert.func.trimUrlFile(map.download_thumb_url) .. "_"
    end
    local imgPath = GetClientInfo():getDataDir() .. "data/http/thumbs/" .. pic_name
    local url = "http://www.miniworldgame.com/openMiniWorld.html?type=m&i=" .. tostring(map.owid)
    local title = ""
    local connoisseurCount = tonumber(map.push_up3)
    local content = ""
    if 0 < connoisseurCount then
      content = GetS(1501, map.name, map.download_count, map.push_up3)
    else
      content = GetS(1500, map.name, map.download_count)
    end
    connoisseurCount = nil
    SetShareData(imgPath, url, title, content)
    local tShareParams = {}
    tShareParams.shareType = t_share_data.ShareType.MAP
    tShareParams.fromowid = MiniWorksMapShare_CurrentWid
    t_share_data:SetMiniShareParameters(tShareParams)
    local para = {}
    para.BackIco = ""
    para.mapid = map.name
    para.author = map.author_name
    para.authorid = getShortUin(map.author_uin)
    para.map = map
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_miniwork",
      "miniui/miniworld/c_minilobby"
    })
    GetInst("MiniUIManager"):OpenUI("MapDescShare", "miniui/miniworld/share", "MapDescShareAutoGen", para)
    ShareToDynamic:SetActionParameter(25, map.owid)
  end
  
  ReqMapInfo({worldid}, function(maps)
    if maps and 0 < #maps then
      local map = maps[1]
      MiniWorksMapShare_CurrentMap = map
      if worldDesc then
        local mapOwnerUin = worldDesc.owneruin
        local selfUin = AccountManager:getUin()
        if mapOwnerUin == selfUin then
          if ShareArchiveInfoFrameCanShare(true, GetS(344)) then
            share()
          end
        else
          share()
        end
      else
        share()
      end
    end
  end)
  standReportEvent("5", "MINI_CREATIONCENTER_MANAGEMENT_2", "Share", "click", {cid = worldid})
end
