local ReplayTheaterPreviewNode = ClassEx("ReplayTheaterPreviewNode")

function ReplayTheaterPreviewNode:Create(param)
  return ClassList.ReplayTheaterPreviewNode.new(param)
end

function ReplayTheaterPreviewNode:Init(param)
  self.root = param.root
  self.parent = param.parent
  if self.parent then
    self.model = self.parent.model
  end
  self.videoHandleParam = {
    bIsPlaying = true,
    sumTime = 0,
    curTime = 0,
    Init = function(self)
      self.sumTime = GetRecordPkgManager():getTotalTime()
      self.curTime = 0
      self.bIsPlaying = true
    end
  }
end

function ReplayTheaterPreviewNode:Start()
  self:LinkUI()
  self:RegisterEvents()
end

function ReplayTheaterPreviewNode:OnShow()
  self.root:setVisible(true)
  self.videoHandleParam:Init()
  local messageBoxFrameMgr = GetInst("MessageBoxFrameMgr")
  if messageBoxFrameMgr:IsShown() then
    messageBoxFrameMgr:CloseUI()
  end
  self:SetTimeView(0)
  self:SetPlayBtnState(false)
  local worldDesc = AccountManager:getCurWorldDesc()
  if worldDesc.realowneruin > 1 and worldDesc.owneruin ~= worldDesc.realowneruin then
    RequestCheckMapsComment(worldDesc.fromowid)
  end
  MapRewardClass:SetMapsReward(worldDesc.fromowid, worldDesc.realowneruin, worldDesc.RealNickName, worldDesc.ownerIconFrame)
  if GetRecordPkgManager():canRecordVideo() and not self.model.mainParam.bIsPreview then
    self.widgets.exportBtn:setVisible(true)
  else
    self.widgets.exportBtn:setVisible(false)
  end
  local tipsTime = getglobal("LoadingFrameTips")
  if GetRecordPkgManager():isRecordVideo() then
    self.widgets.exportBtn:setVisible(false)
    self.widgets.playBtn:setVisible(false)
    tipsTime:SetText(GetS(7587, formatTime(self.model.mainParam.sumTime / 1000)))
    tipsTime:Show()
  else
    tipsTime:Hide()
    self.widgets.playBtn:setVisible(true)
  end
  if IsUserOuterChecker(AccountManager:getUin()) then
    self.widgets.timeTrackFrame:setVisible(true)
    GetRecordPkgManager():setSpeed(self.model.videoRecodParam.curSpeed)
    self:UpdateSpeedUI(self.model.videoRecodParam.curSpeed)
    self:RefreshTimeGridList()
  else
    self.widgets.timeTrackFrame:setVisible(false)
  end
end

function ReplayTheaterPreviewNode:LinkUI()
  self.widgets = {}
  self.widgets.timeTrackFrame = self.root:getChildByPath("videoHandleReplayTheaterFrame")
  self.widgets.timeTrackFrame:setVisible(false)
  self.widgets.timeGridFrame = self.widgets.timeTrackFrame:getChildByPath("TimerShaftFrame.timeGridFrame")
  self.widgets.timeTrackPointerBar = self.widgets.timeTrackFrame:getChildByPath("TimerShaftFrame.pointerBar")
  self.widgets.timeTrackPointerBarGrip = self.widgets.timeTrackPointerBar:getChildByPath("grip")
  self.widgets.addSpeedBtn = self.widgets.timeTrackFrame:getChildByPath("TimerShaftFrame.addSpeedBtn")
  self.widgets.subSpeedBtn = self.widgets.timeTrackFrame:getChildByPath("TimerShaftFrame.subSpeedBtn")
  self.widgets.speedDesc = self.widgets.timeTrackFrame:getChildByPath("TimerShaftFrame.speedDesc")
  self.widgets.exportBtn = self.root:getChildByPath("exportBtn")
  self.widgets.closeBtn = self.root:getChildByPath("closeBtn")
  self.widgets.playBtn = self.root:getChildByPath("playBtn")
end

function ReplayTheaterPreviewNode:RegisterEvents()
  self.evKeyCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnCloseBtnClicked then
      self:OnCloseBtnClicked()
    end
  end)
  self.evKeyPlayBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.playBtn, UIEventType_Click, function(obj, context)
    if self.OnPlayBtnClicked then
      self:OnPlayBtnClicked()
    end
  end)
  self.evKeyExportBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.exportBtn, UIEventType_Click, function(obj, context)
    if self.OnExportBtnClicked then
      self:OnExportBtnClicked()
    end
  end)
  self.evKeyAddSpeedBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.addSpeedBtn, UIEventType_Click, function(obj, context)
    if self.OnAddSpeedBtnClicked then
      self:OnAddSpeedBtnClicked()
    end
  end)
  self.evKeySubSpeedBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.subSpeedBtn, UIEventType_Click, function(obj, context)
    if self.OnSubSpeedBtnClicked then
      self:OnSubSpeedBtnClicked()
    end
  end)
  self.evKeyPointerBarTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.timeTrackPointerBar, UIEventType_TouchBegin, function(obj, context)
    if self.OnPointerBarTouchBegin then
      context:stopPropagation()
      self:OnPointerBarTouchBegin()
    end
  end)
  self.evKeyPointerBarTouchEnd = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.timeTrackPointerBar, UIEventType_TouchEnd, function(obj, context)
    if self.OnPointerBarTouchEnd then
      context:stopPropagation()
      self:OnPointerBarTouchEnd()
    end
  end)
  self.evKeyPointerBarGripTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.timeTrackPointerBarGrip, UIEventType_TouchBegin, function(obj, context)
    if self.OnPointerBarTouchBegin then
      context:stopPropagation()
      self:OnPointerBarTouchBegin()
    end
  end)
  self.evKeyPointerBarGripTouchEnd = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.timeTrackPointerBarGrip, UIEventType_TouchEnd, function(obj, context)
    if self.OnPointerBarTouchEnd then
      context:stopPropagation()
      self:OnPointerBarTouchEnd()
    end
  end)
end

function ReplayTheaterPreviewNode:UnregisterEvents()
  if self.evKeyCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKeyCloseBtnClicked)
    self.evKeyCloseBtnClicked = nil
  end
  if self.evKeyPlayBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.playBtn, self.evKeyPlayBtnClicked)
    self.evKeyPlayBtnClicked = nil
  end
  if self.evKeyExportBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.exportBtn, self.evKeyExportBtnClicked)
    self.evKeyExportBtnClicked = nil
  end
  if self.evKeyAddSpeedBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.addSpeedBtn, self.evKeyAddSpeedBtnClicked)
    self.evKeyAddSpeedBtnClicked = nil
  end
  if self.evKeySubSpeedBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.subSpeedBtn, self.evKeySubSpeedBtnClicked)
    self.evKeySubSpeedBtnClicked = nil
  end
  if self.evKeyPointerBarTouchBegin then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.timeTrackPointerBar, self.evKeyPointerBarTouchBegin)
    self.evKeyPointerBarTouchBegin = nil
  end
  if self.evKeyPointerBarTouchEnd then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.timeTrackPointerBar, self.evKeyPointerBarTouchEnd)
    self.evKeyPointerBarTouchEnd = nil
  end
  if self.evKeyPointerBarGripTouchBegin then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.timeTrackPointerBarGrip, self.evKeyPointerBarGripTouchBegin)
    self.evKeyPointerBarGripTouchBegin = nil
  end
  if self.evKeyPointerBarGripTouchEnd then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.timeTrackPointerBarGrip, self.evKeyPointerBarGripTouchEnd)
    self.evKeyPointerBarGripTouchEnd = nil
  end
end

function ReplayTheaterPreviewNode:Reset()
  self.root:setVisible(false)
  self.widgets.timeGridFrame:removeChildren()
end

function ReplayTheaterPreviewNode:onRemove()
  self:UnregisterEvents()
  self.widgets.timeGridFrame:removeChildren()
end

function ReplayTheaterPreviewNode:OnCloseBtnClicked()
  local text = GetS(7555)
  if GetRecordPkgManager():isRecordVideo() then
    text = GetS(7586)
  end
  g_IsShowVideMessageBox = true
  if self.model.mainParam.bIsPreview then
    MessageBox(5, text, function(btn)
      if btn == "left" then
        self:Reset()
        g_IsShowVideMessageBox = false
        if GetRecordPkgManager():isRecordVideo() then
          MainMenuBtn_OnClick()
        elseif self.parent then
          self.parent:EnterPreview(false)
        end
      elseif btn == "right" then
        g_IsShowVideMessageBox = false
      end
    end)
  else
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc.realowneruin > 1 and worldDesc.owneruin ~= worldDesc.realowneruin then
      RecordQuitOtherMapShowCommentFrame()
    else
      MessageBox(5, text, function(btn)
        if btn == "left" then
          self:Reset()
          local nCurTime = GetRecordPkgManager():getCurrentTime()
          if nCurTime < self.videoHandleParam.sumTime then
            GetRecordPkgManager():stopRecordVedio(true)
          else
            GetRecordPkgManager():stopRecordVedio(false)
          end
          g_IsShowVideMessageBox = false
          MainMenuBtn_OnClick()
          getglobal("PlayMainFrame"):Hide()
          getglobal("LoadingFrame"):SetFrameStrataInt(9)
          getglobal("LoadingFrame"):Hide()
        elseif btn == "right" then
          g_IsShowVideMessageBox = false
        end
      end)
    end
  end
end

function ReplayTheaterPreviewNode:OnPlayBtnClicked()
  local isSelect = self.widgets.playBtn:isSelected()
  self:SetPlayBtnState(not isSelect)
end

function ReplayTheaterPreviewNode:OnExportBtnClicked()
  local worldDesc = AccountManager:getCurWorldDesc()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_common"
  })
  if GetInst("MiniUIManager"):GetCtrl("VideoConversionFrame") then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("VideoConversionFrame")
    ctrl:OnShow(worldDesc, true)
  else
    GetInst("MiniUIManager"):OpenUI("VideoConversionFrame", "miniui/miniworld/ugc_replayTheaterFrame", "VideoConversionFrameAutoGen")
    local ctrl = GetInst("MiniUIManager"):GetCtrl("VideoConversionFrame")
    ctrl:OnShow(worldDesc, true)
  end
end

function ReplayTheaterPreviewNode:OnAddSpeedBtnClicked()
  self:SpeedBtnClicked(1)
end

function ReplayTheaterPreviewNode:OnSubSpeedBtnClicked()
  self:SpeedBtnClicked(-1)
end

function ReplayTheaterPreviewNode:OnPointerBarTouchBegin()
  if not GetRecordPkgManager():isPause() then
    self:SetPlayBtnState(true)
  end
end

function ReplayTheaterPreviewNode:OnPointerBarTouchEnd()
  local value = self.widgets.timeTrackPointerBar:getValue()
  self:RecordGoForwardOrBack(value * 1000)
end

function ReplayTheaterPreviewNode:RecordGoForwardOrBack(gotoTime)
  local sumTime = self.model.mainParam.sumTime
  local curTime = GetRecordPkgManager():getCurrentTime()
  if gotoTime > curTime then
    if GetRecordPkgManager():isPause() then
      self:SetPlayBtnState(false)
    end
    GetRecordPkgManager():executePkgToTick(gotoTime)
  elseif gotoTime < curTime then
    local worldDesc = AccountManager:getCurWorldDesc()
    GetClientGameManagerPtr():gotoGame("none")
    RequestEnterWorld(worldDesc.worldid, false, function(succeed)
      if succeed then
        GetRecordPkgManager():setEdit(false)
        ShowLoadingFrame()
        HideLobby()
        GetRecordPkgManager():executePkgToTick(gotoTime)
      end
    end)
  end
end

function ReplayTheaterPreviewNode:SpeedBtnClicked(delta)
  self.model.videoRecodParam.curSpeed = self.model.videoRecodParam.curSpeed + delta
  if self.model.videoRecodParam.curSpeed < 1 then
    self.model.videoRecodParam.curSpeed = 1
  end
  if self.model.videoRecodParam.curSpeed > 4 then
    self.model.videoRecodParam.curSpeed = 4
  end
  GetRecordPkgManager():setSpeed(self.model.videoRecodParam.curSpeed)
  self:UpdateSpeedUI(self.model.videoRecodParam.curSpeed)
end

function ReplayTheaterPreviewNode:UpdateSpeedUI(_speed)
  if _speed then
    local speed = tonumber(_speed)
    self.model.videoRecodParam.curSpeed = speed
    self.widgets.speedDesc:setText(GetS(7510) .. " X" .. self.model.videoRecodParam.curSpeed)
  end
end

function ReplayTheaterPreviewNode:SetTimeView(_curTime)
  local curTime = os.date("%M:%S", _curTime / 1000)
  local sumTime = os.date("%M:%S", self.videoHandleParam.sumTime / 1000)
  local text = curTime .. "/" .. sumTime
  local timeTxt = self.widgets.playBtn:getChild("timeTxt")
  if timeTxt then
    timeTxt:setText(text)
  end
end

function ReplayTheaterPreviewNode:TogglePlayState()
  local isSelect = self.widgets.playBtn:isSelected()
  if isSelect then
    self.widgets.playBtn:setSelected(false)
    GetRecordPkgManager():setPause(true)
    self.videoHandleParam.bIsPlaying = false
  else
    self.widgets.playBtn:setSelected(true)
    GetRecordPkgManager():setPause(false)
    self.videoHandleParam.bIsPlaying = true
  end
end

function ReplayTheaterPreviewNode:SetPlayBtnState(bIsPause)
  if bIsPause then
    self.widgets.playBtn:setSelected(false)
    GetRecordPkgManager():setPause(true)
    self.videoHandleParam.bIsPlaying = false
  else
    self.widgets.playBtn:setSelected(true)
    GetRecordPkgManager():setPause(false)
    self.videoHandleParam.bIsPlaying = true
  end
end

function ReplayTheaterPreviewNode:OnUpdate()
  if isEducationalVersion then
    return
  end
  if self.videoHandleParam.bIsPlaying or GetRecordPkgManager():isRecordVideo() then
    local sumTime = os.date("%M:%S", self.videoHandleParam.sumTime / 1000)
    local nCurTime = GetRecordPkgManager():getCurrentTime()
    Log("VideoHandleFrame_OnUpdate = nCurTime = " .. nCurTime)
    if nCurTime > self.videoHandleParam.sumTime then
      nCurTime = self.videoHandleParam.sumTime
    end
    local curTime = os.date("%M:%S", nCurTime / 1000)
    local text = curTime .. "/" .. sumTime
    local timeTxt = self.widgets.playBtn:getChild("timeTxt")
    if timeTxt then
      timeTxt:setText(text)
    end
    if nCurTime >= self.videoHandleParam.sumTime then
      self:SetPlayBtnState(true)
      local maxValue = self.widgets.timeTrackPointerBar:getMax()
      self.widgets.timeTrackPointerBar:setValue(maxValue)
      if not self.model.mainParam.bIsPreview then
        if GetRecordPkgManager():isRecordVideo() then
          if GetRecordPkgManager():getEncodeVideoRate() == 100 then
            g_IsShowVideMessageBox = false
            MessageBox(4, GetS(7588), function(btn)
              MainMenuBtn_OnClick()
            end)
          end
        else
          MessageBox(5, GetS(7560), function(btn)
            if btn == "left" then
              local worldDesc = AccountManager:getCurWorldDesc()
              GetClientGameManagerPtr():gotoGame("none")
              RequestEnterWorld(worldDesc.worldid, false, function(succeed)
                if succeed then
                  GetRecordPkgManager():setEdit(false)
                  ShowLoadingFrame()
                  HideLobby()
                  GetRecordPkgManager():executePkgToTick(0)
                end
              end)
            elseif btn == "right" then
              MainMenuBtn_OnClick()
            end
          end)
        end
      end
    end
  end
  if not GetRecordPkgManager():isPause() then
    local curTime = GetRecordPkgManager():getCurrentTime()
    local maxValue = self.widgets.timeTrackPointerBar:getMax()
    local curValue = curTime / self.model.mainParam.sumTime * maxValue
    if maxValue < curValue then
      curValue = maxValue
    end
    self.widgets.timeTrackPointerBar:setValue(curValue)
  end
end

function ReplayTheaterPreviewNode:RefreshTimeGridList()
  local sumTime = self.model.mainParam.sumTime
  local sumSecond = sumTime / 1000
  local sumWidth = self.model.mainParam.sumWidth
  self.singleTime = 1
  if sumSecond <= 60 then
    self.singleTime = 1
  else
    self.singleTime = math.ceil(sumSecond / 60)
  end
  local sumScale = math.floor(sumSecond / self.singleTime)
  self.singleWidth = sumWidth / sumScale
  self:RefreshTimeGridItem(sumScale + 1)
  local timeBar = self.widgets.timeTrackPointerBar
  timeBar:setMin(0)
  timeBar:setMax(sumSecond)
  timeBar:setMouseWheelVelocity(1)
  local curTime = GetRecordPkgManager():getCurrentTime()
  local maxValue = sumSecond
  local curValue = curTime / sumTime * maxValue
  timeBar:setValue(curValue)
end

function ReplayTheaterPreviewNode:RefreshTimeGridItem(numItem)
  for index = 1, numItem do
    local item = UIPackage:createObject("ugc_replayTheaterFrame", "TimeGrid")
    if not item then
      break
    end
    item = tolua.cast(item, "miniui.GComponent")
    if not item then
      break
    end
    self.widgets.timeGridFrame:addChild(item)
    local long = item:getChild("uv1")
    local short = item:getChild("uv2")
    local txt = item:getChild("txt")
    if not (long and short) or not txt then
      return
    end
    if index % 5 == 1 then
      long:setVisible(true)
      short:setVisible(false)
      txt:setVisible(true)
      txt:setText(os.date("%M:%S", self.singleTime * (index - 1)))
      item:setPosition((index - 1) * self.singleWidth, 0)
    else
      long:setVisible(false)
      short:setVisible(true)
      txt:setVisible(false)
      item:setPosition((index - 1) * self.singleWidth, 0)
    end
  end
end
