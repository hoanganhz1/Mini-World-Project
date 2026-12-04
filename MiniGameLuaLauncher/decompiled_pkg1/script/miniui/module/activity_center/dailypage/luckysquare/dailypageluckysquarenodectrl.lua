local dailyPageLuckySquareNodeCtrl = Class("dailyPageLuckySquareNodeCtrl", ClassList.activityMainPageNodeCtrl)
local LoadingTimeOut = 5

local function LogActLuckySquare(...)
  print("[Act_LuckySquare]", ...)
end

function LuckSquare_ReportEvent(programID, componentID, event_code, ext)
  standReportEvent("2104", programID, componentID, event_code, ext)
end

local instance

function dailyPageLuckySquareNodeCtrl:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageLuckySquareNodeCtrl.instance()
  end
  return instance
end

function dailyPageLuckySquareNodeCtrl:CreateObj()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/daily_check_in"
  })
  local dailyObject = UIPackage:createObject("activity_center_daily", "contentLuckySquare")
  dailyObject:setName("contentLuckySquare")
  local viewClass = ClassList.dailyPageLuckySquareNodeView:GetInst()
  local modelClass = ClassList.dailyPageLuckySquareNodeModel:GetInst()
  return dailyObject, viewClass, modelClass
end

function dailyPageLuckySquareNodeCtrl:AddClickEvent()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btn_help, UIEventType_Click, cc.handler(self, self.OnClickHelp))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btn_start, UIEventType_Click, cc.handler(self, self.OnClickStart))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btn_continue, UIEventType_Click, cc.handler(self, self.OnClickContinue))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btn_free, UIEventType_Click, cc.handler(self, self.onClickFree))
end

function dailyPageLuckySquareNodeCtrl:ReqLuckySquareConfig()
  local temp_url = g_http_root .. "miniw/welfare?"
  local reqParams = {
    act = "lucky_block_data"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, cc.handler(self, self.OnRespLuckySquareConfig), nil, nil, false, true)
  ShowLoadLoopFrame2(true, "ReqLuckySquareConfig", LoadingTimeOut)
end

function dailyPageLuckySquareNodeCtrl:OnRespLuckySquareConfig(ret)
  ShowLoadLoopFrame2(false, "ReqLuckySquareConfig")
  if not ret or type(ret) ~= "table" or type(ret.data) ~= "table" or type(ret.ret) ~= "number" then
    ShowGameTipsWithoutFilter(GetS(70797))
    return
  end
  if ret.ret == 0 and ret.data then
    LuckSquare_ReportEvent("LUCK_BOX_START", "-", "view")
    self.model:OnUpdateData(ret.data)
    self:SetPlayerStatus()
    self:SetAdvert()
    self:SetEnergy()
    self:SetBackground()
    self:OpenScheduler()
  else
    ShowGameTips(GetS(ret.ret))
  end
end

function dailyPageLuckySquareNodeCtrl:SetPlayerStatus()
  if self.model:IsInGame() then
    self.view:SetTaskStatus(self.define.E_PlayerStatus.InGame)
  else
    self.view:SetTaskStatus(self.define.E_PlayerStatus.NotInGame)
  end
end

function dailyPageLuckySquareNodeCtrl:SetEnergy()
  self.view:SetEnergy(self.model:GetCurEnergy(), self.model:GetMaxEnergy())
end

function dailyPageLuckySquareNodeCtrl:SetAdvert()
  self.view:DisplayFreeBtn(false)
  if self.model:IsInGame() then
    return
  end
  if GetClientInfo():isPC() then
    return
  end
  if not self.model:IsAdvertLoaded() then
    return
  end
  local LuckySquareAdvertPos = self.model:GetAdvertPos()
  if IsAdUseNewLogic(LuckySquareAdvertPos) then
    GetInst("AdService"):IsAdCanShow(LuckySquareAdvertPos, function(result, ad_info)
      if result then
        if gIsDailyPageLuckySquareNodeValid() then
          dailyPageLuckySquareNodeCtrl:GetInst():DisplayFreeBtn(true)
        end
        AD_StandReportEventShow(0, LuckySquareAdvertPos)
      end
    end)
  elseif t_ad_data.canShow(LuckySquareAdvertPos, nil, true) then
    if gIsDailyPageLuckySquareNodeValid() then
      dailyPageLuckySquareNodeCtrl:GetInst():DisplayFreeBtn(true)
    end
    AD_StandReportEventShow(0, LuckySquareAdvertPos)
  end
end

function dailyPageLuckySquareNodeCtrl:UpdateCurActivity(dt)
  self.model:UpdateActivityTime()
  self.model:UpdateEnergyRecover()
  self:SetEnergy()
  self.view:SetEnergyRecoverTime(self.model:GetEnergyRecoverTime())
  self.view:SetActivityTime(self.model:GetActivityTime())
end

function dailyPageLuckySquareNodeCtrl:SetBackground()
  local status = self.model:GetActivityStatus()
  local activityData
  local E_PlayerStatus = self.define.E_ActivityStatus
  if status == E_PlayerStatus.NotOpen then
    activityData = self.model:GetLast()
  elseif status == E_PlayerStatus.Open then
    activityData = self.model:GetCurrent()
  elseif status == E_PlayerStatus.Over then
    activityData = self.model:GetCurrent()
  end
  if not activityData then
    return
  end
  if not activityData.url or activityData.url == "" then
    return
  end
  local pictureUrl = self.model:GetBackgroundUrl(activityData)
  if not pictureUrl or pictureUrl == "" then
    self.view:SetBackground("ui/mobile/texture0/bigtex/img_rukou_mh.png")
    return
  end
  local tmpPath = g_download_root .. "lucksquare_" .. ns_advert.func.trimUrlFile(pictureUrl) .. ".tmp"
  local szFilepath = g_download_root .. "lucksquare_" .. ns_advert.func.trimUrlFile(pictureUrl)
  if gFunc_isFileExist(tmpPath) then
    gFunc_deleteStdioFile(tmpPath)
  end
  if not gFunc_isFileExist(szFilepath) then
    local function downloadPng_cb()
      gFunc_renameStdioPath(tmpPath, szFilepath)
      
      if gFunc_isFileExist(szFilepath) then
        self.view:SetBackground(szFilepath)
      end
    end
    
    ns_http.func.downloadPng(pictureUrl, tmpPath, nil, nil, downloadPng_cb)
  else
    self.view:SetBackground(szFilepath)
  end
end

function dailyPageLuckySquareNodeCtrl:OpenScheduler()
  self.schedulerEnergy = GetInst("MiniUIScheduler"):regPrivate(self.view.root, cc.handler(self, self.UpdateCurActivity), 1, -1, 0, false)
end

function dailyPageLuckySquareNodeCtrl:OnClickHelp()
  GetInst("UIManager"):Open("LuckSquarePlayDesc")
end

function dailyPageLuckySquareNodeCtrl:OnClickStart()
  if not self:IsActivityOpen() then
    return
  end
  if self.model:GetCurEnergy() > 0 then
    LuckSquare_ReportEvent("LUCK_BOX_START", "button", "click")
    self:ReqEnterGame(2)
  else
    local function canShowCallBack(result, ad_info)
      LogActLuckySquare("[canShowCallBack]result=", result)
      
      if result then
        local function callback(btnName)
          if btnName == "left" then
            self:onClickFree(true)
          end
        end
        
        LuckSquare_ReportEvent("LACK_STRENGTH_SHOW", "-", "view")
        StrengthNotEnoughMsgBox({
          note = GetS(70696),
          title = GetS(70697),
          btnString = GetS(70662),
          callback = callback
        })
      else
        ShowGameTips(GetS(1571))
      end
    end
    
    local advertPos = self.model:GetAdvertPos()
    if IsAdUseNewLogic(advertPos) then
      GetInst("AdService"):IsAdCanShow(advertPos, canShowCallBack)
    else
      canShowCallBack(t_ad_data.canShow(advertPos, nil, true))
    end
  end
  self:StandbyStartClick()
end

function dailyPageLuckySquareNodeCtrl:RespEnterGame(ret)
  ShowLoadLoopFrame2(false, "ReqEnterGame")
  LogActLuckySquare("[RespEnterGame]ret=", ret)
  if not ret or not ret.ret then
    return
  end
  if ret.ret == 0 and ret.data then
    self.model:SetCurEnergy(ret.data.energy)
    self.model:SetLastFlushTime(ret.data.last_flush_time)
    self.model:SetLayer(1)
    self:SetEnergy()
    self:SetPlayerStatus()
    self:SetAdvert()
    self:EnterGame()
  else
    ShowGameTips(GetS(ret.ret))
  end
end

function dailyPageLuckySquareNodeCtrl:ReqEnterGame(nType)
  LogActLuckySquare("[ReqEnterGame]nType=", nType)
  local temp_url = g_http_root .. "miniw/welfare?"
  local reqParams = {
    act = "lucky_block_enter",
    type = nType
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, cc.handler(self, self.RespEnterGame), nil, nil, false, true)
  ShowLoadLoopFrame2(true, "ReqEnterGame", LoadingTimeOut)
end

function dailyPageLuckySquareNodeCtrl:OnClickContinue()
  LogActLuckySquare("[OnClickContinue]")
  LuckSquare_ReportEvent("LUCK_BOX_START", "continue_button", "click")
  if not self:IsActivityOpen() then
    return
  end
  self:EnterGame()
end

function dailyPageLuckySquareNodeCtrl:EnterGame()
  GetInst("UIManager"):Close("LuckSquareGame")
  GetInst("UIManager"):Open("LuckSquareGame", self.model:GetData())
  LuckSquare_ReportEvent("LUCK_BOX_GAMEING", "-", "view")
end

function dailyPageLuckySquareNodeCtrl:IsActivityOpen()
  local status = self.model:GetActivityStatus()
  local E_PlayerStatus = self.define.E_ActivityStatus
  if status == E_PlayerStatus.NotOpen then
    ShowGameTipsWithoutFilter(GetS(70797))
    return false
  elseif status == E_PlayerStatus.Over then
    ShowGameTipsWithoutFilter(GetS(70798))
    return false
  end
  return true
end

function dailyPageLuckySquareNodeCtrl:onClickFree(bAd_free_button)
  LogActLuckySquare("[onClickFree]bAd_free_button=", bAd_free_button)
  local advertPos = self.model:GetAdvertPos()
  local status = self.model:GetActivityStatus()
  local E_PlayerStatus = self.define.E_ActivityStatus
  if not self:IsActivityOpen() then
    return
  end
  AD_StandReportEventShow(0, advertPos, true)
  local programID = "LUCK_BOX_START"
  local componentID = "ad_button"
  if bAd_free_button then
    programID = "LACK_STRENGTH_SHOW"
    componentID = "ad_free_button"
    LogActLuckySquare("\229\185\191\229\145\138-\231\130\185\229\135\187")
  else
    LogActLuckySquare("\229\185\191\229\145\138-\229\188\185\231\170\151")
  end
  if self.model:IsMaxWatchTime() then
    ShowGameTips(GetS(30120))
    return
  end
  if not self.model:IsAdvertLoaded() then
    ShowGameTips(GetS(4977))
    return
  end
  t_ad_data.positionId = advertPos
  local thiz = self
  ShowLoadLoopFrame2(true, "ReqLuckySquareAdvert", LoadingTimeOut)
  OnReqWatchADLuckSquarePlayAd(advertPos, nil, {
    click = function()
      LogActLuckySquare("\229\185\191\229\145\138-\231\130\185\229\135\187\229\155\158\232\176\131")
      LuckSquare_ReportEvent(programID, componentID, "click", {
        standby1 = thiz.model:GetRemainWatchTime()
      })
    end,
    ad_play = function()
      ShowLoadLoopFrame2(false, "ReqLuckySquareAdvert")
      LogActLuckySquare("\229\185\191\229\145\138-\230\146\173\230\148\190\229\155\158\232\176\131")
      LuckSquare_ReportEvent(programID, componentID, "ad_play", {
        standby1 = thiz.model:GetRemainWatchTime()
      })
    end,
    ad_complete = function()
      LogActLuckySquare("\229\185\191\229\145\138-\229\174\140\230\136\144\229\155\158\232\176\131")
      LuckSquare_ReportEvent(programID, componentID, "ad_complete", {
        standby1 = thiz.model:GetRemainWatchTime()
      })
    end
  })
end

function dailyPageLuckySquareNodeCtrl:Refresh()
  LogActLuckySquare("\232\191\155\229\133\165")
  self.super.Refresh(self)
  self.isValid = true
  GetInst("eventMgr"):register(GameEnum.eEvent.eRefreshData, self.OnNotifyUpdateData, self)
  GetInst("eventMgr"):register(GameEnum.eEvent.ePlayAdvert, self.OnNotifyPlayAdvert, self)
  GetInst("eventMgr"):register(GameEnum.eEvent.eStartGameLuckySquare, self.OnNotifyStartGame, self)
  self.view:OnInit()
  self:ReqLuckySquareConfig()
end

function dailyPageLuckySquareNodeCtrl:onRemove()
  if not self.isValid then
    return
  end
  if self.view then
    self.view:OnDestroy()
  end
  GetInst("eventMgr"):unRegister(GameEnum.eEvent.eRefreshData, self.OnNotifyUpdateData, self)
  GetInst("eventMgr"):unRegister(GameEnum.eEvent.ePlayAdvert, self.OnNotifyPlayAdvert, self)
  GetInst("eventMgr"):unRegister(GameEnum.eEvent.eStartGameLuckySquare, self.OnNotifyStartGame, self)
  self.isValid = false
  self.super.onRemove(self)
  LogActLuckySquare("\231\167\187\233\153\164")
end

function dailyPageLuckySquareNodeCtrl:IsValid()
  return self.isValid
end

function dailyPageLuckySquareNodeCtrl:DisplayFreeBtn(enable)
  self.view:DisplayFreeBtn(enable)
end

function dailyPageLuckySquareNodeCtrl:OnNotifyUpdateData(eventName, param)
  if GameEnum.eEvent.eRefreshData ~= eventName or not param then
    return
  end
  local pageName = param.pageName
  if not pageName then
    return
  end
  if pageName == "LuckSquareGame" then
    self.model:OnUpdateData(param.data)
    self:SetPlayerStatus()
    self:SetAdvert()
    self:SetEnergy()
  end
end

function dailyPageLuckySquareNodeCtrl:OnNotifyPlayAdvert(eventName, param)
  if GameEnum.eEvent.ePlayAdvert ~= eventName or not param then
    return
  end
  if param.IsAdReportUseNewLogic then
    self:RespEnterGame(param.data)
  else
    self:ReqEnterGame(1)
  end
end

function dailyPageLuckySquareNodeCtrl:OnNotifyStartGame(eventName, param)
  if GameEnum.eEvent.eStartGameLuckySquare ~= eventName then
    return
  end
  self:OnClickStart()
end

function dailyPageLuckySquareNodeCtrl:StandbyStartClick()
  local reportInfo = {
    act_id = 4,
    standby1 = self.model.data.last_flush_energy_time ~= 0 and 2 or 1
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "MiniGameStart", "click", reportInfo)
end

function gIsDailyPageLuckySquareNodeValid_New()
  return dailyPageLuckySquareNodeCtrl:GetInst():IsValid()
end
