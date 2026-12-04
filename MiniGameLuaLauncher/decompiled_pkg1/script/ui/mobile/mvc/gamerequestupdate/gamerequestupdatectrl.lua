local GameRequestUpdateCtrl = Class("GameRequestUpdateFrameCtrl", ClassList.UIBaseCtrl)
local apk_size = 0
local apk_url = ""
local apk_name = ""
local apk_md5 = ""
local progress = 0
local task_id
local start_time = 0

function GameRequestUpdateCtrl:Create(param)
  return ClassList.GameRequestUpdateFrameCtrl.new(param)
end

function GameRequestUpdateCtrl:Init()
  self.define.id = GetClientInfo():getDeviceID() or nil
  self.define.lang = get_game_lang()
  local platform
  if GetClientInfo():isPC() then
    platform = 3
  elseif GetClientInfo():isAndroid() then
    platform = 1
  elseif GetClientInfo():isApple() then
    platform = 2
  else
    platform = 0
  end
  self.define.platform = platform
  self.define.error = {32104, 146}
  self.define.errorId = {1, 2}
end

function GameRequestUpdateCtrl:Start()
end

function GameRequestUpdateCtrl:Refresh()
  local updatebtn_config = ns_version.updatebtn
  if updatebtn_config then
    local apiid = GetClientInfo():GetAppId()
    local cur_config = updatebtn_config[apiid]
    if cur_config then
      apk_url = cur_config.url
      apk_size = tonumber(cur_config.apk_size)
      apk_name = cur_config.apk_name
      apk_md5 = string.upper(cur_config.apk_md5)
    end
  end
  self.view:SetRequestSize(apk_size)
  self.view:Show()
  statisticsGameEventNew(807, self.define.lang, self.define.platform, self.define.id)
end

function GameRequestUpdateCtrl:OkOnClick()
  if apk_name then
    local md5 = string.upper(gFunc_getBigFileMd5(apk_name))
    if md5 == apk_md5 then
      if GetClientInfo():isAndroid() then
        InvocationBuilder():setSignature("(Ljava/lang/String;)V"):setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("installApk"):addString(apk_name):build():invokeStatic()
      end
      self:OnClose()
      return
    end
  end
  local netState = GetClientInfo():getNetworkState()
  statisticsGameEventNew(808, self.define.lang, netState, self.define.id)
  if netState == 0 then
    ShowGameTips(GetS(3516))
    return
  end
  local phone_storage = 0
  if GetClientInfo():isAndroid() then
    phone_storage = InvocationBuilder():setSignature("()I"):setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("getAvailableStorage"):build():invokeStatic():getInt()
  end
  if phone_storage < apk_size then
    self.view:FailedShow(GetS(32104))
    statisticsGameEventNew(804, self.define.lang, self.define.errorId[1], 0, self.define.id)
    return
  end
  if HttpFileUpDownMgr.downloadFile and apk_url then
    start_time = os.time()
    task_id = HttpFileUpDownMgr:downloadFile(apk_url, apk_name)
  end
  self.view:UpdateShow()
end

function GameRequestUpdateCtrl:Hide()
  self.view:Hide()
  local popup = container:load_from_file("update_btn_popup_already")
  if popup == true then
    LoginScreenFrameNoticeBtn_OnClick()
  end
  GetInst("UIManager"):Close("GameRequestUpdateFrame")
end

function GameRequestUpdateCtrl:CancelOnClick()
  statisticsGameEventNew(803, self.define.lang, self.define.id)
  self:Hide()
end

function GameRequestUpdateCtrl:OnUpdate()
  if self.view:IsUpdateShow() and task_id then
    local lastPro = progress
    progress = HttpFileUpDownMgr:getTaskProgress(task_id)
    if progress < 0 then
      self.view.FailedShow(GetS(146))
      statisticsGameEventNew(804, self.define.lang, self.define.errorId[2], lastPro, self.define.id)
      self:OnClose()
      return
    else
      self.view:UpdatePos(progress)
      local md5 = string.upper(gFunc_getBigFileMd5(apk_name))
      if progress == 100 and md5 == apk_md5 then
        statisticsGameEventNew(805, self.define.lang, self.define.id)
        self:OnClose()
        if GetClientInfo():isAndroid() then
          InvocationBuilder():setSignature("(Ljava/lang/String;)V"):setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("installApk"):addString(apk_name):build():invokeStatic()
        end
      end
    end
  end
end

function GameRequestUpdateCtrl:OnClose()
  if HttpFileUpDownMgr.stopTask and task_id and progress < 100 then
    HttpFileUpDownMgr:stopTask(task_id)
  end
  self.view:ResetBar()
  local time = os.time() - start_time
  if 100 <= progress then
    statisticsGameEventNew(806, self.define.lang, 1, time, self.define.id)
    self:Hide()
  else
    statisticsGameEventNew(806, self.define.lang, 0, time, self.define.id)
    self.view:UpdateHide()
  end
end

function GameRequestUpdateCtrl:FailedOnClick()
  self.view:FailedHide()
  self.view:ResetBar()
  self:Hide()
end
