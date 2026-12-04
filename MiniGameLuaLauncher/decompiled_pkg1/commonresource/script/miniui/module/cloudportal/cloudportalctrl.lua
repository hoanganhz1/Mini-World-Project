local CloudPortalCtrl = Class("CloudPortalCtrl", ClassList.UIBaseCtrl)

function CloudPortalCtrl:Create(param)
  return ClassList.CloudPortalCtrl.new(param)
end

function CloudPortalCtrl:Init(param)
  self.super:Init(param)
end

function CloudPortalCtrl:Start()
  self.super:Start()
  local textInput = self.view.widgets.label1TmplInput
  GetInst("MiniUIEventDispatcher"):addEventListener(textInput, UIEventType_LostFocus, function(obj, context)
    self.needReload = true
    local mapIdText = textInput:getText()
    self.model:SetMapId(mapIdText)
  end)
  local textInput = self.view.widgets.label3TmplInput
  GetInst("MiniUIEventDispatcher"):addEventListener(textInput, UIEventType_LostFocus, function(obj, context)
    local mapPosText = textInput:getText()
    self.model:SetMapPos(mapPosText)
  end)
  local showMapList = self.view.root:getChild("line_showList")
  GetInst("MiniUIEventDispatcher"):addEventListener(showMapList, UIEventType_Click, function(obj, context)
    standReportEvent(403, "CPORTAL_SETTING", "CheckList", "click")
    if self.ListBtnClick then
      self:ListBtnClick()
    end
  end)
end

function CloudPortalCtrl:Refresh()
  self.super:Refresh()
  self.needReload = false
  self.model:RefreshData()
  self.view:UpdateInfo(self.model:GetMapInfo())
  standReportEvent(403, "CPORTAL_SETTING", "-", "view")
  if isAbroadEvn() and IsOpenWikiBtnShow(WikiConfigEnum.CloudPortal) then
    self.view.widgets.openWikiBtn:setVisible(true)
  end
end

function CloudPortalCtrl:Reset()
  self.super:Reset()
end

function CloudPortalCtrl:FGUIHandleEvent(eventName)
end

function CloudPortalCtrl:SaveBtnClick()
  local function RespMapInfo(aMaps, userdata)
    threadpool:work(function()
      self.needReload = false
      
      local mapName = aMaps and aMaps[1] and aMaps[1].name
      if not mapName then
        mapName = ""
        ShowGameTips(GetS(111715))
      end
      self.model:SetMapName(mapName)
      self.view:updateMapName(mapName)
    end)
  end
  
  if self.needReload then
    local currMapId = self.model:GetMapId()
    ReqMapInfo({currMapId}, RespMapInfo)
  else
    self:SaveMapInfo()
    self:CloseBtnClick()
  end
end

function CloudPortalCtrl:IsCurrRoomHost()
  if WorldMgr ~= nil then
    local currUin = AccountManager:getUin()
    local ownerUin = WorldMgr:getWorldOwnerUin()
    return ownerUin == currUin
  end
  return false
end

function CloudPortalCtrl:SaveMapInfo()
  local opX, opY, opZ = self.model:GetBlockPos()
  local containerMgr = CurWorld and CurWorld:getContainerMgr()
  if not containerMgr then
    return
  end
  local content = self.model:GetStrInfo()
  local container = containerMgr:getStringContainer(opX, opY, opZ)
  if container then
    container:setText(content or "")
  end
  if GetGameInfo():GetRoomHostType() == ROOM_SERVER_RENT or not self:IsCurrRoomHost() then
    local sendContent = {
      mapInfo = content,
      posx = opX,
      posy = opY,
      posz = opZ
    }
    SandboxLuaMsg.sendToHost("PB_TELEPORT_SAVE_MAPINFO_CH", sendContent)
  end
  local mapInfo = self.model:GetMapInfo()
  local ok, mapPos = pcall(JSON.encode, JSON, mapInfo.mapPos)
  local reportObj = {
    cid = mapInfo.mapId,
    standby1 = ok and mapPos or ""
  }
  standReportEvent(403, "CPORTAL_SETTING", "CportalSave", "click", reportObj)
end

function CloudPortalCtrl:ShowCallBack(mapId, mapName)
  self.model:SetMapId(mapId)
  self.view:updateMapId(mapId)
  self.model:SetMapName(mapName)
  self.view:updateMapName(mapName)
end

function CloudPortalCtrl:CloseBtnClick()
  GetInst("MiniUIManager"):CloseUI("CloudPortalAutoGen")
end

function CloudPortalCtrl:ListBtnClick()
  local pkgpath = "miniui/miniworld/cloudportal"
  GetInst("MiniUIManager"):OpenUI("ChooseMap", pkgpath, "ChooseMapAutoGen")
end

function CloudPortalCtrl:OpenWikiBtnClick()
  OpenWiki(WikiConfigEnum.CloudPortal)
end
