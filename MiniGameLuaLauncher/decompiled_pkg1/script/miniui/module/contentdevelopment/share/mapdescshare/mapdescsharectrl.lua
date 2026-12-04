local MapDescShareCtrl = Class("MapDescShareCtrl", ClassList.UIBaseCtrl)

function MapDescShareCtrl:Create(param)
  return ClassList.MapDescShareCtrl.new(param)
end

function MapDescShareCtrl:Init(param)
end

function MapDescShareCtrl:Start()
  local mapParam = self.model:GetIncomingParam()
  if mapParam.map then
    self.openMapId = mapParam.map.owid
  end
  self.view:InitView(self.model:GetIncomingParam())
end

function MapDescShareCtrl:Refresh()
  self:Report("", "view")
end

function MapDescShareCtrl:Reset()
  ShareToDynamic:Reset()
end

function MapDescShareCtrl:FGUIHandleEvent(eventName)
end

function MapDescShareCtrl:ButtondownClick(obj, context)
  self:OnShareMapStandReport(NewShareMainButtonType.Down, 2, true)
  print("MapDescShareCtrl:ButtondownClick")
  self:Report("SaveButton", "click")
  print("MapDescShareCtrl:ButtondownClick2")
  self:DealFx(NewShareMainButtonType.Down)
  print("MapDescShareCtrl:ButtondownClickend")
end

function MapDescShareCtrl:BackComClick(obj, context)
  if obj then
    self:Report("CloseButton", "click")
  end
end

function MapDescShareCtrl:ButtonfxGameClick(obj, context)
  self:OnShareMapStandReport(NewShareMainButtonType.FxGame, 2, true)
  print("MapDescShareCtrl:ButtonfxGameClick")
  self:Report("FriendButton", "click")
  getglobal("MiniWorksShareMapFrame"):Show()
  print("MapDescShareCtrl:ButtonfxGameClickend")
end

function MapDescShareCtrl:ButtonfxGroupClick(obj, context)
  self:Report("GroupButton", "click")
  GetInst("UIManager"):Open("GroupChatShare")
end

function MapDescShareCtrl:ButtonfxWxClick(obj, context)
  self:Share(NewShareMainButtonType.FxWx)
end

function MapDescShareCtrl:ButtonfxPyqClick(obj, context)
  self:Share(NewShareMainButtonType.FxPyq)
end

function MapDescShareCtrl:ButtonfxQQClick(obj, context)
  self:Share(NewShareMainButtonType.FxQQ)
end

function MapDescShareCtrl:ButtonfxQzoneClick(obj, context)
  self:Share(NewShareMainButtonType.FxQzone)
end

function MapDescShareCtrl:ButtonfxFbClick(obj, context)
  self:Share(NewShareMainButtonType.FxFb)
end

function MapDescShareCtrl:ButtonfxTwClick(obj, context)
  self:Share(NewShareMainButtonType.FxTw)
end

function MapDescShareCtrl:ButtonfxWhatsAppClick(obj, context)
  self:Share(NewShareMainButtonType.FxWhatsApp)
end

function MapDescShareCtrl:ButtonfxZaloClick(obj, context)
  self:Share(NewShareMainButtonType.FxZalo)
end

function MapDescShareCtrl:ButtonfxMessengerClick(obj, context)
  self:Share(NewShareMainButtonType.FxFbMsg)
end

function MapDescShareCtrl:ButtonfxDtClick(obj, context)
  self:OnShareMapStandReport(NewShareMainButtonType.FxDt, 2, true)
  self:Report("MoveButton", "click")
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.DYNAMIC_PUBLISH) then
    self:ButtoncloseClick()
    return
  end
  self:DealFx(NewShareMainButtonType.FxDt)
end

function MapDescShareCtrl:ButtoncloseClick(obj, context)
  if obj then
    self:Report("CloseButton", "click")
  end
  GetInst("MiniUIManager"):CloseUI("MapDescShareAutoGen")
end

function MapDescShareCtrl:DealFx(type)
  if self.openMapId then
    self.model:GetIncomingParam().map = mapservice.mapInfoCache[self.openMapId] or self.model:GetIncomingParam().map
    ShareToDynamic:SetActionParameter(25, self.openMapId)
  end
  SetSnapshottypeValue(103)
  local para = self.model:GetIncomingParam()
  para.type = type
  print("MapDescShareCtrl:DealFx")
  GetInst("MiniUIManager"):OpenUI("FullMapDescShare", "miniui/miniworld/share", "FullMapDescShareAutoGen", para)
  print("MapDescShareCtrl:DealFx2")
  GetInst("UserTaskInterface"):UserTaskEventReport("ShareMaps", 1)
end

function MapDescShareCtrl:Share(FxType)
  repeat
    if self.openMapId then
      self.model:GetIncomingParam().map = mapservice.mapInfoCache[self.openMapId]
    end
    ShareOnOptionMenuBtnStandReportEvent(FxType, "click")
    do break end -- pseudo-goto
    if IsAndroidBlockark() and IsProtectMode() then
      ShowGameTips(GetS(20211), 3)
      return
    end
  until true
  local shareClike = GetNewShareStrType(FxType)
  if self.model:GetIncomingParam().map then
    SetShareCurrentType(shareClike, "9702", "SHAREBOX_MAPDETAIL", self.model:GetIncomingParam().map.owid)
  else
    SetShareCurrentType(shareClike, "9702", "SHAREBOX_MAPDETAIL", self.model:GetIncomingParam().mapid)
  end
  if not t_share_data.imgPath then
    t_share_data.imgPath = ""
  end
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.shareType == MapShareType.MiniBeans then
    t_share_data.imgPath = incomingParam.pixPath
  end
  
  local function callback_share()
    local shareUrl = t_share_data.url
    ShareInterface.callSdkOnlineShare(FxType, "", shareUrl, "", "")
    print("share url is", shareUrl)
    CleanShareScene()
    self:OnShareMapStandReport(FxType, 2)
    GetInst("UserTaskInterface"):UserTaskEventReport("ShareMaps", 1)
  end
  
  t_share_data.socialParams = t_share_data.socialParams or {}
  local params = t_share_data.socialParams
  params.source = ShareBtnType2AppName[FxType]
  if not params.map_id then
    params.map_id = incomingParam.map_id
  end
  local shareDesc = ShareScene.MapDesc
  if ClientCurGame and ClientCurGame:isInGame() then
    shareDesc = ShareScene.MapShare
  end
  if GetInst("MiniUIManager"):IsShown("activityWholeCreateVoteAutoGen") then
    local shareParam = {}
    shareParam.mapId = params.map_id
    shareParam.sourceType = params.source
    local mgr = ClassList.activityWholeCreateMgr:GetInst()
    t_share_data.url = mgr:GetShareUrl(shareParam)
  else
    t_share_data.url = ShareInterface.getFullShareUrl(shareDesc, t_share_data.title, t_share_data.text, params)
  end
  print("long url is ", t_share_data.longurl)
  t_share_data.longurl = t_share_data.url
  
  local function callback_shortlink(tRet)
    if tRet.success and tRet.data and tRet.data.shortAddress then
      print("shor url is ", tRet.data.shortAddress)
      t_share_data.url = tRet.data.shortAddress
      if GetInst("MiniUIManager"):GetCtrl("MapDescShare") then
        GetInst("MiniUIManager"):GetCtrl("MapDescShare"):setQrCodeUrl(t_share_data.url)
      end
    end
    callback_share()
  end
  
  local function callback_shortlink_failed(tRet)
    callback_share()
  end
  
  ShareInterface.getShortLink(t_share_data.url, callback_shortlink, callback_shortlink_failed, true)
end

function MapDescShareCtrl:OnShareMapStandReport(ShareType, notsocial, msgtype)
  standReportEvent("48", "MINI_MAP_DETAIL_1", "ShareButton", "active", {
    standby1 = ShareInterface.getSocialShareStandby1(ShareType, notsocial, msgtype)
  })
end

function MapDescShareCtrl:Report(button, type)
  standReportEvent("9702", "SHAREBOX_MAPDETAIL", button, type)
end

function MapDescShareCtrl:setQrCodeUrl(url)
  self.view:setQrCodeUrl(url)
end

function MapDescShareCtrl:SaveShortLink()
  local shareParam = {}
  shareParam.mapId = t_share_data.socialParams.map_id
  shareParam.sourceType = "link_share"
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  t_share_data.url = mgr:GetShareUrl(shareParam)
  
  local function callback_shortlink(tRet)
    if tRet.success and tRet.data and tRet.data.shortAddress then
      print("shor url is ", tRet.data.shortAddress)
      t_share_data.url = tRet.data.shortAddress
      GetClientInfo():clickCopy(t_share_data.url)
      ShowGameTipsWithoutFilter(GetS(55252), 3)
    end
  end
  
  local function callback_shortlink_failed(tRet)
    GetClientInfo():clickCopy(t_share_data.url)
    ShowGameTipsWithoutFilter(GetS(55252), 3)
  end
  
  ShareInterface.getShortLink(t_share_data.url, callback_shortlink, callback_shortlink_failed, true)
end
