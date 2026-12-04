local main_shareCtrl = Class("main_shareCtrl", ClassList.UIBaseCtrl)

function main_shareCtrl:Create(param)
  return ClassList.main_shareCtrl.new(param)
end

function main_shareCtrl:Init(param)
  self.super:Init(param)
end

function main_shareCtrl:Start()
  self.model:SetCall(function(param)
    self.view:SetMapInfo(param)
  end)
end

function main_shareCtrl:Refresh()
  self.model:InitData()
  self.shareType = self.model:GetIncomingParam().shareType
  local param = self.model:GetIncomingParam()
  self.view:InitView(param)
  if param.showInActivityFrame then
    self.view.root:SetFrameStrata(FS_HIGH)
    self.view.root:SetFrameLevel(5003)
  end
  standReportEvent("9705", "SHAREBOX_MAP", "-", "view")
  self.fileMd5 = nil
end

function main_shareCtrl:Reset()
  if ClientCurGame and ClientCurGame:isInGame() then
    ClientCurGame:setOperateUI(false)
  end
end

function main_shareCtrl:BackComClick(obj, context)
  self:ButtoncloseClick(obj, context)
end

function main_shareCtrl:DealShare(type)
  SetSnapshottypeValue(103)
  local para = self.model:GetIncomingParam()
  para.type = type
  GetInst("MiniUIManager"):OpenUI("FullMapAndMiniBeansShare", "miniui/miniworld/share", "FullMapAndMiniBeansShareAutoGen", para)
end

function main_shareCtrl:ButtonfxFriendClick(obj, context)
  self:Report("FriendButton", "click")
  getglobal("MiniWorksShareMapFrame"):Show()
end

function main_shareCtrl:ButtondownClick()
  self:Report("SaveButton", "click")
  self:DealSnapEnd(NewShareMainButtonType.Down)
end

function main_shareCtrl:ButtonfxWxClick()
  self:Report("WechatButton", "click")
  self:doUpload(function()
    self:Share(NewShareMainButtonType.FxWx)
  end)
end

function main_shareCtrl:ButtonfxPyqClick()
  self:Share(NewShareMainButtonType.FxPyq)
end

function main_shareCtrl:ButtonfxQQClick()
  self:Report("QQButton", "click")
  self:doUpload(function()
    self:Share(NewShareMainButtonType.FxQQ)
  end)
end

function main_shareCtrl:ButtonfxQzoneClick()
  self:Share(NewShareMainButtonType.FxQzone)
end

function main_shareCtrl:ButtonfxDtClick(obj, context)
  self:Report("MoveButton", "click")
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.DYNAMIC_PUBLISH) then
    return
  end
  self:DealSnapEnd(NewShareMainButtonType.FxDt)
end

function main_shareCtrl:ButtoncloseClick(obj, context)
  if obj then
    self:Report("CloseButton", "click")
  end
  GetInst("MiniUIManager"):CloseUI("main_shareAutoGen")
end

function main_shareCtrl:Share(ShareType)
  t_share_data.url = self:GetShareUrl()
  t_share_data.imgPath = ""
  t_share_data.title = GetS(140014)
  t_share_data.text = GetS(140015)
  SdkManager:startOnlineShare(ShareType, t_share_data.imgPath, t_share_data.url, t_share_data.title, t_share_data.text)
  CleanShareScene()
end

function main_shareCtrl:GetShareUrl()
  local param = self.model:GetIncomingParam()
  local url = GetSnapshotShareUrl()
  url = url .. "type=join_quickup_room"
  url = url .. "&uin=" .. AccountManager:getUin()
  url = url .. "&zb_wid=" .. param.id
  url = url .. "&zb_time=" .. getServerTime()
  url = url .. "&headdIndex=" .. GetHeadIconIndex()
  url = url .. "&cdnPath=" .. self.cdnPath
  url = url .. "&filemd5=" .. self.cdnFileMd5
  local roomid = GetCurrentCSRoomId()
  if roomid and roomid ~= "" then
    url = url .. "&csroomid=" .. roomid
  end
  
  local function urlEncode(s)
    s = string.gsub(s, "([^%w%.%- _])", function(c)
      return string.format("%%%02X", string.byte(c))
    end)
    return string.gsub(s, " ", "+")
  end
  
  url = url .. "&nickname=" .. urlEncode(AccountManager:getNickName())
  return url
end

function main_shareCtrl:Report(button, type)
  standReportEvent("9705", "SHAREBOX_MAP", button, type)
end

function main_shareCtrl:doUpload(callBack)
  local imagePath = self.model:GetIncomingParam().imagePath
  if not imagePath then
    ShowGameTips("path error")
    return
  end
  local fileMd5 = gFunc_getBigFileMd5(imagePath)
  if self.fileMd5 == fileMd5 then
    if callBack then
      callBack()
    end
    return
  end
  ShowGameTips(GetS(140016))
  if self.bUploading then
    return
  end
  
  local function faildCallBack()
    self.bUploading = false
    ShowLoadLoopFrame(false)
    ShowGameTips(GetS(140017))
  end
  
  local function uploadMd5FileCallback(ret, token)
    if ret == 200 and token and string.sub(token, 1, 3) == "ok:" then
      local sub_token = string.sub(token, 4)
      sub_token = string_trim(sub_token)
      print("[" .. sub_token .. "]")
      ns_http.func.take_photo_upload(imagePath, sub_token, function(ret)
        self.bUploading = false
        ShowLoadLoopFrame(false)
        if ret and string.sub(ret, 1, 3) == "ok:" then
          local fileMd5 = gFunc_getBigFileMd5(imagePath)
          self.fileMd5 = fileMd5
          self.cdnPath = string.sub(ret, 4)
          self.cdnPath = string.gsub(self.cdnPath, "\n", "")
          local param = self.model:GetIncomingParam()
          local mapid = param.id or ""
          local privateKey = "3dbc5f33add11d1af78ba2af365e0952"
          local md5 = gFunc_getmd5(mapid .. self.cdnPath .. privateKey)
          self.cdnFileMd5 = md5
          if callBack then
            callBack()
          end
        else
        end
      end)
    else
      self.bUploading = false
      ShowLoadLoopFrame(false)
    end
  end
  
  local function uploadMd5FilePreCallback(ret)
    if ret and string.sub(ret, 1, 3) == "ok:" then
      local upload_url = string.sub(ret, 4)
      upload_url = string_trim(upload_url)
      local result = ns_http.func.upload_md5_file(imagePath, upload_url, uploadMd5FileCallback)
      if result == 0 then
        faildCallBack()
      end
    else
      faildCallBack()
    end
  end
  
  threadpool:work(function()
    if not gFunc_isStdioFileExist(imagePath) then
      threadpool:wait(2)
    end
    if gFunc_isStdioFileExist(imagePath) and not self.bUploading then
      self.bUploading = true
      ShowLoadLoopFrame(true, "func:main_shareCtrl:doUpload")
      ns_http.func.upload_md5_file_pre(uploadMd5FilePreCallback)
    end
  end)
end

function main_shareCtrl:DealSnapEnd(type)
  self.buttontype = type
  if self.fpsbutton then
    DebugMgr:setRenderInfoFPS(false)
  end
  if self.buttontype == NewShareMainButtonType.Down then
    if IsIosPlatform() or Android:IsAndroidChannel() then
      local snapshotPath = GetClientInfo():getDataDir() .. t_share_data.imgPath
      GetClientInfo():scanImage(snapshotPath)
      ShowGameTips(GetS(3940), 3)
    end
    if GetClientInfo():isPC() then
      local prefix = GetClientInfo():GetPCDesktopDir() .. "/" .. t_share_data.imgPath
      local pngpath = GetClientInfo():getDataDir() .. "/" .. t_share_data.imgPath
      local sourcefile = io.open(pngpath, "rb")
      local ff = io.open(prefix, "wb")
      if ff and sourcefile then
        ff:write(sourcefile:read("*all"))
        ff:close()
        sourcefile:close()
      end
      ShowGameTips(GetS(3940), 3)
    end
  elseif self.buttontype == NewShareMainButtonType.FxDt then
    self:FxDtSnapEnd()
  end
end

function main_shareCtrl:FxDtSnapEnd()
  ShareToDynamic:Init()
  getglobal("DynamicPublishFrame"):Show()
  if t_share_data.text and t_share_data.text ~= "" then
    getglobal("DynamicPublishFrameTextEdit"):SetText(t_share_data.text)
    getglobal("DynamicPublishFrameEditDefaultTxt"):Hide()
  end
end

return main_shareCtrl
