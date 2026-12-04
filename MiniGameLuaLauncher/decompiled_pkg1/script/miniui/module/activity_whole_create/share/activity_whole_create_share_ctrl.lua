local ctrl = Class("activityWholeCreateShareCtrl", ClassList.UIBaseCtrl)

function ctrl:Create(param)
  return ClassList[self.className].new(param)
end

function ctrl:Init(param)
  self.super.Init(self, param)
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

function ctrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.fbShare_btn, UIEventType_Click, self.fbShareBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.msgShare_btn, UIEventType_Click, self.msgShareBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.close_btn, UIEventType_Click, self.closeBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.zaloShare_btn, UIEventType_Click, self.zaloShareBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.m2_buttondown, UIEventType_Click, self.buttondownOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.m2_buttonfxDt, UIEventType_Click, self.ShareDynamic, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.save_link_btn, UIEventType_Click, self.saveLinkBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.whatsAppShare_btn, UIEventType_Click, self.whatsAppShareBtnOnClick, self)
end

function ctrl:OnShow()
  self:setQrCode()
  self.view:SetUserInfo()
  self.view:SetShareBG(activity_whole_create_cfg.sharePhotoPath)
  self.view:OnShow()
end

function ctrl:OnRemove()
end

function ctrl:saveLinkBtnOnClick()
  local shareType = self.define.shareType.saveLink
  
  local function onGetShortLinkSuccess()
    local url = self.model.url
    GetClientInfo():clickCopy(url)
    ShowGameTipsWithoutFilter(GetS(55252), 3)
  end
  
  local onGetShortLinkFail = onGetShortLinkSuccess
  self.model:GetShortLinkShareUrl(shareType.urlInfo, onGetShortLinkSuccess, onGetShortLinkFail)
end

function ctrl:closeBtnOnClick()
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  mgr:CloseShareView()
end

function ctrl:msgShareBtnOnClick()
  self:shareByType(self.define.shareType.messenger)
end

function ctrl:fbShareBtnOnClick()
  self:shareByType(self.define.shareType.facebook)
end

function ctrl:zaloShareBtnOnClick()
  self:shareByType(self.define.shareType.zalo)
end

function ctrl:whatsAppShareBtnOnClick()
  self:shareByType(self.define.shareType.whatsapp)
end

function ctrl:shareByType(shareType)
  local function onGetShortLinkSuccess()
    local url = self.model.url
    
    ShareInterface.callSdkOnlineShare(shareType.sdkInfo, "", url, "", "")
  end
  
  local onGetShortLinkFail = onGetShortLinkSuccess
  self.model:GetShortLinkShareUrl(shareType.urlInfo, onGetShortLinkSuccess, onGetShortLinkFail)
end

function ctrl:setQrCode()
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

function ctrl:buttondownOnClick()
  if IsIosPlatform() or Android:IsAndroidChannel() then
    local snapshotPath = GetClientInfo():getDataDir() .. t_share_data.imgPath
    GetClientInfo():scanImage(snapshotPath)
    ShowGameTips(GetS(3940), 3)
  end
  if GetClientInfo():isPC() then
    local svrtime = AccountManager:getSvrTime()
    local filepath = "SnapshotForShare" .. svrtime .. ".png"
    local prefix = GetClientInfo():GetPCDesktopDir() .. "/" .. filepath
    local pngpath = activity_whole_create_cfg.sharePhotoPath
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

function ctrl:ShareDynamic()
  ShareToDynamic:Init()
  getglobal("DynamicPublishFrame"):Show()
  getglobal("DynamicPublishFrameTextEdit"):SetText(GetS(55240))
  getglobal("DynamicPublishFrameEditDefaultTxt"):Hide()
end
