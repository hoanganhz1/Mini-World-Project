local MiniUICommonShareCtrl = Class("MiniUICommonShareCtrl", ClassList.UIBaseCtrl)
local curTime = 0

function MiniUICommonShareCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUICommonShareCtrl:Init(param)
  self.saveImagePath = ""
  self.super.Init(self, param)
  self:initShareInfo()
  GetInst("MiniUICommonShareMgr"):addEventListener()
end

function MiniUICommonShareCtrl:Refresh()
end

function MiniUICommonShareCtrl:ShowShareView()
  local pic_url = self.model:GetBackgroundUrl()
  if pic_url then
    GetInst("imageDownloadMgr"):downImage(pic_url)
  end
  local showPic = self.model:GetShowPic()
  if showPic then
    self.view:RefreshPicture(showPic)
    self.saveImagePath = showPic
  end
  local isCanPublicDynamtic = self.model:GetIsShowDynamticBtn()
  self.view:ShowDynamticBtn(isCanPublicDynamtic)
end

function MiniUICommonShareCtrl:initShareInfo()
  self.define.shareType = {}
  local shareType = self.define.shareType
  shareType.facebook = {
    urlInfo = "Facebook",
    sdkInfo = NewShareMainButtonType.FxFb
  }
  shareType.zalo = {
    urlInfo = "Zalo",
    sdkInfo = NewShareMainButtonType.FxZalo
  }
  shareType.messenger = {
    urlInfo = "messenger",
    sdkInfo = NewShareMainButtonType.FxFbMsg
  }
  shareType.whatsapp = {
    urlInfo = "whatsapp",
    sdkInfo = NewShareMainButtonType.FxWhatsApp
  }
  shareType.image = {urlInfo = "QRcode", sdkInfo = "Image"}
  shareType.saveLink = {urlInfo = "link_share", sdkInfo = "Image"}
end

function MiniUICommonShareCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_facebook, UIEventType_Click, self.fbShareBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_messenger, UIEventType_Click, self.msgShareBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.closeBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_zalo, UIEventType_Click, self.zaloShareBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.m2_buttondown, UIEventType_Click, self.buttondownOnClick2, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.m2_buttonfxDt, UIEventType_Click, self.ShareDynamic, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.save_link_btn, UIEventType_Click, self.saveLinkBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_whatsapp, UIEventType_Click, self.whatsAppBtnOnClick, self)
end

function MiniUICommonShareCtrl:OnShow()
  print("MiniUICommonShareCtrl:OnShow")
  GetInst("eventMgr"):register(GameEnum.eEvent.eImageDownloaded, self.onDownLoadEvent, self)
  self:ShowShareView()
  self:setQrCode()
  self.view:SetUserInfo()
  self.view:OnShow()
  GetInst("MiniUICommonShareMgr"):reportEvent("-", "view")
end

function MiniUICommonShareCtrl:OnRemove()
  print("MiniUICommonShareCtrl:OnRemove")
  GetInst("eventMgr"):unRegister(GameEnum.eEvent.eImageDownloaded, self.onDownLoadEvent, self)
end

function MiniUICommonShareCtrl:onDownLoadEvent(eventName, param)
  print("MiniUICommonShareCtrl:onDownLoadEvent(eventName, param)", eventName, param)
  if param.imagePath then
    self.view:RefreshPicture(param.imagePath)
    self.saveImagePath = param.imagePath
  end
end

function MiniUICommonShareCtrl:saveLinkBtnOnClick()
  local shareType = self.define.shareType.saveLink
  
  local function onGetShortLinkSuccess()
    local url = self.model.url
    GetClientInfo():clickCopy(url)
    ShowGameTipsWithoutFilter(GetS(55252), 3)
    GetInst("MiniUICommonShareMgr"):setJumpSocialAppState(true)
  end
  
  local onGetShortLinkFail = onGetShortLinkSuccess
  self.model:GetShortLinkShareUrl(shareType.urlInfo, onGetShortLinkSuccess, onGetShortLinkFail)
end

function MiniUICommonShareCtrl:closeBtnOnClick()
  GetInst("MiniUICommonShareMgr"):setJumpSocialAppState(false)
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:CloseUI("MiniUICommonShareAutoGen")
end

function MiniUICommonShareCtrl:msgShareBtnOnClick()
  self:shareByType(self.define.shareType.messenger)
end

function MiniUICommonShareCtrl:fbShareBtnOnClick()
  self:shareByType(self.define.shareType.facebook)
end

function MiniUICommonShareCtrl:zaloShareBtnOnClick()
  self:shareByType(self.define.shareType.zalo)
end

function MiniUICommonShareCtrl:whatsAppBtnOnClick()
  self:shareByType(self.define.shareType.whatsapp)
end

function MiniUICommonShareCtrl:shareByType(shareType)
  ShowNoTransparentLoadLoop()
  
  local function onGetShortLinkSuccess()
    HideNoTransparentLoadLoop()
    local url = self.model.url
    GetInst("MiniUICommonShareMgr"):setJumpSocialAppState(true)
    local showPic = self.model:GetShowPic()
    if showPic and shareType == self.define.shareType.facebook then
      local sharePath = LuaInterface:getStdioRoot() .. showPic
      ShareInterface.callSdkOnlineShare(shareType.sdkInfo, sharePath, url, self.model:GetShareTitle(), self.model:GetShareText())
    else
      ShareInterface.callSdkOnlineShare(shareType.sdkInfo, "", url, "", "")
    end
  end
  
  if shareType == self.define.shareType.zalo then
    local url = self.model:GetLongLinkShareUrl(shareType.urlInfo)
    GetInst("MiniUICommonShareMgr"):setJumpSocialAppState(true)
    HideNoTransparentLoadLoop()
    ShareInterface.callSdkOnlineShare(shareType.sdkInfo, "", url, "", "")
  else
    local onGetShortLinkFail = onGetShortLinkSuccess
    self.model:GetShortLinkShareUrl(shareType.urlInfo, onGetShortLinkSuccess, onGetShortLinkFail)
  end
  GetInst("MiniUICommonShareMgr"):reportEvent("ShareTo", "click", shareType.urlInfo)
end

function MiniUICommonShareCtrl:setQrCode()
  if not self.model.url then
    local function onGetShortLinkSuccess()
      print("invoke set qr code url")
      
      local url = self.model.url
      self.view:SetQrCodeUrl(url)
    end
    
    local onGetShortLinkFail = onGetShortLinkSuccess
    self.model:GetShortLinkShareUrl(self.define.shareType.image.urlInfo, onGetShortLinkSuccess, onGetShortLinkFail)
  end
end

function MiniUICommonShareCtrl:buttondownOnClick()
  if self.saveImagePath == "" then
    return
  end
  if IsIosPlatform() or Android:IsAndroidChannel() then
    local photoPath = self.saveImagePath
    local snapshotPath = GetClientInfo():getDataDir() .. photoPath
    print("snapshotPath = ", snapshotPath)
    GetClientInfo():scanImage(snapshotPath)
    ShowGameTips(GetS(3940), 3)
  end
  if GetClientInfo():isPC() then
    local svrtime = AccountManager:getSvrTime()
    local filepath = "SnapshotForShare" .. svrtime .. ".png"
    local prefix = GetClientInfo():GetPCDesktopDir() .. "/" .. filepath
    local pngpath = GetClientInfo():getDataDir() .. self.saveImagePath
    local sourcefile = io.open(pngpath, "rb")
    local ff = io.open(prefix, "wb")
    if ff and sourcefile then
      ff:write(sourcefile:read("*all"))
      ff:close()
      sourcefile:close()
    end
    ShowGameTips(GetS(3940), 3)
  end
end

function MiniUICommonShareCtrl:buttondownOnClick2()
  local showPic = self.model:GetShowPic()
  if showPic then
    self.saveImagePath = showPic
    self:buttondownOnClick()
    return
  end
  local filepath = g_photo_root .. "SnapshotForCommonShare" .. ".png"
  if gFunc_isStdioFileExist(filepath) then
    gFunc_deleteStdioFile(filepath)
  end
  print("snapshot filepath = ", filepath)
  SnapshotForShare:requestSaveSnapshot(1)
  threadpool:work(function()
    local i = 1
    while i < 10 do
      if SnapshotForShare:isSnapshotFinished() then
        if SnapshotForShare:saveSnapshot(filepath) then
          self.saveImagePath = filepath
          self:buttondownOnClick()
          break
        end
        ShowGameTips("saveSnapshot err")
        break
      end
      threadpool:wait(0.1)
      i = i + 1
    end
  end)
end

function MiniUICommonShareCtrl:ShareDynamic()
  ShareToDynamic:Init()
  getglobal("DynamicPublishFrame"):Show()
  getglobal("DynamicPublishFrameTextEdit"):SetText(GetS(55240))
  getglobal("DynamicPublishFrameEditDefaultTxt"):Hide()
end
