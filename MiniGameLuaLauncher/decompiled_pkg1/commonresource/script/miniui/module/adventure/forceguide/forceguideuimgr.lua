local ForceGuideUIMgr = Class("ForceGuideUIMgr")
ForceGuideUIMgr.GuideUI = {}
ForceGuideUIMgr.GuideUIMain = nil
ForceGuideUIMgr.GuideUIEyeFrame = nil
ForceGuideUIMgr.UIControl = nil
ForceGuideUIMgr.listenerList = {}
ForceGuideUIMgr.Callback = nil
ForceGuideUIMgr.ShowItemSelect = nil
ForceGuideUIMgr.ShowDirBtn = nil
ForceGuideUIMgr.GuideDirTween = {}
local instance

function ForceGuideUIMgr:GetInst()
  if instance == nil then
    instance = ClassList.ForceGuideUIMgr.instance()
    instance:Init()
  end
  return instance
end

function ForceGuideUIMgr:Init()
end

function ForceGuideUIMgr:OnGuideBegin()
  UIPackage:addPackage("miniui/miniworld/Novice_guidance")
  GetInst("MiniUIManager"):OpenUI("main", "Novice_guidance", "ForseGuideMain")
  self.GuideUIMain = GetInst("MiniUIManager"):GetUI("ForseGuideMain"):GetRootNode()
  local size = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode():getSize()
  self.GuideUIMain:setSize(size.width, size.height)
  self.GuideUIMain:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.GuideDirTween[1] = self.GuideUIMain:getTransition("W")
  self.GuideDirTween[2] = self.GuideUIMain:getTransition("S")
  self.GuideDirTween[3] = self.GuideUIMain:getTransition("A")
  self.GuideDirTween[4] = self.GuideUIMain:getTransition("D")
  self.GuideUI.SelectFrame = self.GuideUIMain:getChild("n53")
  self.GuideUIEyeFrame = self.GuideUIMain:getChild("n52")
  self.GuideUI.Wink = tolua.cast(self.GuideUIEyeFrame:getChild("n0"), "miniui.GMovieClip")
  self.GuideUI.Wink2 = tolua.cast(self.GuideUIEyeFrame:getChild("n2"), "miniui.GMovieClip")
  self.GuideUI.EyeOpen = tolua.cast(self.GuideUIEyeFrame:getChild("n1"), "miniui.GMovieClip")
  self.UIControl = self.GuideUIMain:getController("c1")
  self.UIControl:setSelectedIndex(0)
  for k, v in pairs(self.GuideUI) do
    if v then
      v:retain()
      v:setVisible(false)
    else
      MiniLog("ForceGuideUIMgr:Init ERROR:", k)
    end
  end
  SandboxLua.eventDispatcher:CreateEvent(nil, "RESET_SCREENSIZE")
  self.screenSizeChangeHandle = SandboxLua.eventDispatcher:SubscribeEvent(nil, "RESET_SCREENSIZE", function(context)
    local paramData = context:GetParamData()
    if not self.delayRefreshSelectFrameFuncId then
      self.delayRefreshSelectFrameFuncId = threadpool:delay(0.5, function()
        self:RefreshSelectFrame()
        self.delayRefreshSelectFrameFuncId = nil
      end)
    end
  end)
end

function ForceGuideUIMgr:OnGuideEnd()
  GetInst("MiniUIManager"):CloseUI("BotConversationsFrameAutoGen")
  for k, v in pairs(self.GuideUI) do
    if v then
      v:release()
    end
  end
  self.GuideUI = {}
  if self.listenerList then
    for i, v in ipairs(self.listenerList) do
      GetInst("MiniUIEventDispatcher"):removeEventListener(v.obj, v.key)
    end
    self.listenerList = nil
  end
  GetInst("MiniUIManager"):CloseUI("ForseGuideMain")
  local guideControl = GetInst("ForceGuideStepControl")
  if guideControl then
    guideControl:SetNeedForceGuide(false)
  end
  self.SelectFrame_alignObj = nil
  if self.screenSizeChangeHandle then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "RESET_SCREENSIZE", self.screenSizeChangeHandle)
    self.screenSizeChangeHandle = nil
  end
  if self.delayRefreshSelectFrameFuncId then
    threadpool:kick(self.delayRefreshSelectFrameFuncId)
    self.delayRefreshSelectFrameFuncId = nil
  end
end

function ForceGuideUIMgr:MainSkip_OnClick()
  self:GuideShowAllUI()
end

function ForceGuideUIMgr:GuideHideAllUI()
  HpBarFrame_ShowStBar(false)
  HpBarFrame_ShowHuBar(false)
  HpBarFrame_ShowHpBar(false)
  getglobal("PlayerOxygenBar"):Hide()
  getglobal("PlayerExpBar"):Hide()
  getglobal("PlayerBuff"):Hide()
  getglobal("TaskTrackFrame"):Hide()
  getglobal("PlayMainFrameSneak"):Hide()
  getglobal("PlayMainFrameBackpack"):Hide()
  getglobal("PlayMainFrameFly"):Hide()
  getglobal("PlayMainFrameRide"):Hide()
  getglobal("PlayMainFrameBed"):Hide()
  getglobal("RideHPBar"):Hide()
  getglobal("Compass"):Hide()
  getglobal("ArchiveGradeBtn"):Hide()
  getglobal("PlayAchievementBtn"):Hide()
  getglobal("AdventureNoteBtn"):Hide()
  getglobal("GongNengFrame"):Hide()
  getglobal("PlayShortcut"):Hide()
  getglobal("AccRideCallBtn"):Hide()
  getglobal("MultiPlayerInfo"):Hide()
  getglobal("MultiChatBtn"):Hide()
  getglobal("MicSwitchBtn"):Hide()
  getglobal("SpeakerSwitchBtn"):Hide()
  getglobal("ReceiveVoiceBtn"):Hide()
  getglobal("GVoiceJoinRoomBtn"):Hide()
  getglobal("PlayShortcutBackpackBkg"):Hide()
  getglobal("PlayShortcutActionBkg"):Hide()
  getglobal("CharacterActionRedTag"):Hide()
  getglobal("CharacterActionBtn"):Hide()
  getglobal("AccRideChangeBtn"):Hide()
  getglobal("AccSummonBtn"):Hide()
  getglobal("AccChangeColorBtn"):Hide()
  GetInst("MiniUIManager"):HideUI("TaskTrackCtrl")
  GetInst("MiniUIManager"):HideUI("chat_viewAutoGen")
  if GetClientInfo():isMobile() then
    local touchCtrl = CurMainPlayer:getTouchControl()
    touchCtrl:HideRockerUi(true)
    touchCtrl:HideJumpUi(true)
    touchCtrl:showUseBtn(false)
  end
  PixelMapInterface:HideCompass()
  self.BtnSkip = self.GuideUIMain:getChildByPath("n54")
  self.BtnSkip:setVisible(false)
  if WorldMgr:getGameMode() ~= g_WorldType.OWTYPE_CREATE then
    self.BtnSkip:setVisible(true)
    local key1 = GetInst("MiniUIEventDispatcher"):addEventListener(self.BtnSkip, UIEventType_Click, function()
      self:OnSkipButtonClick()
    end)
    table.insert(self.listenerList, {
      key = key1,
      obj = self.BtnSkip
    })
  end
end

function ForceGuideUIMgr:GuideShowAllUI()
  GetInst("MiniUIManager"):HideUI("ForseGuideMain")
  ShowMainFrame()
  getglobal("PlayShortcutBackpackBkg"):Show()
  getglobal("PlayShortcutActionBkg"):Show()
  getglobal("CharacterActionBtn"):Show()
  getglobal("CharacterActionRedTag"):Show()
  ClientCurGame:setOperateUI(false)
  if GetClientInfo():isMobile() then
    local touchCtrl = CurMainPlayer:getTouchControl()
    touchCtrl:HideRockerUi(false)
    touchCtrl:HideJumpUi(false)
    touchCtrl:showUseBtn(true)
  end
  PixelMapInterface:ShowCompass()
end

function ForceGuideUIMgr:ShowEyeOpen(value, objname, TimeScale, Callback)
  if not self.GuideUI[objname] then
    return
  end
  if value then
    self.UIControl:setSelectedIndex(1)
    getglobal("PcGuideKeySightMode"):Hide()
    local name = objname
    local endIndex = 0
    if objname == "EyeOpen" then
      endIndex = -1
    end
    GetInst("MiniUIComponents"):setCallback(self.GuideUI[name], "GMovieClip.setPlaySettings", function()
      Callback()
      GetInst("MiniUIComponents"):clearCallback(self.GuideUI[name], "GMovieClip.setPlaySettings")
    end, 0, endIndex, 1, -1)
    self.GuideUI[name]:setTimeScale(TimeScale)
    self.GuideUI[name]:setVisible(true)
    self.GuideUI[name]:setFrame(0)
  else
    self.GuideUI[objname]:setVisible(false)
    self.GuideUI[objname]:setPlaying(false)
    if objname == "EyeOpen" then
      if not GetClientInfo():isMobile() then
        local sightmode = getglobal("PcGuideKeySightMode")
        if CurMainPlayer and not CurMainPlayer:isSightMode() then
          sightmode:Show()
        else
          sightmode:Hide()
        end
      end
      self.GuideUIEyeFrame:setVisible(false)
    end
  end
end

function ForceGuideUIMgr:SetEyePlaying(value, objname)
  if self.GuideUI[objname] then
    self.GuideUI[objname]:setPlaying(value)
  end
end

function ForceGuideUIMgr:ShowHPSelect(value)
  if value then
    self.UIControl:setSelectedIndex(0)
    HpBarFrame_ShowStBar(true)
    HpBarFrame_ShowHpBar(true)
  end
  self.GuideUI.SelectFrame:setVisible(false)
end

function ForceGuideUIMgr:ShowItemSelect_Mobile(value, index)
  if value then
    self.UIControl:setSelectedIndex(0)
    getglobal("PlayShortcut"):Show()
    local ToolShortcut = getglobal("ToolShortcut" .. index)
    if ToolShortcut then
      self:RefreshSelectFrame({2, ToolShortcut})
      return
    end
  end
  self.GuideUI.SelectFrame:setVisible(false)
end

function ForceGuideUIMgr:ShowUseBtn_Mobile(value)
  local touchCtrl = CurMainPlayer:getTouchControl()
  if value then
    touchCtrl:showUseBtn(true)
  else
    touchCtrl:showUseBtn(false)
  end
end

function ForceGuideUIMgr:ShowDirBtn_Mobile(value, dir)
  local touchCtrl = CurMainPlayer:getTouchControl()
  if value then
    self.UIControl:setSelectedIndex(10)
    touchCtrl:HideRockerUi(false)
  else
    touchCtrl:HideRockerUi(true)
    self.UIControl:setSelectedIndex(0)
  end
end

function ForceGuideUIMgr:ShowJumpBtn_Mobile(value)
  local touchCtrl = CurMainPlayer:getTouchControl()
  if value then
    touchCtrl:HideJumpUi(false)
  else
    touchCtrl:HideJumpUi(true)
  end
end

function ForceGuideUIMgr:ShowSneakBtn_Mobile(value)
  if value then
    getglobal("PlayMainFrameSneak"):Show()
    getglobal("PlayMainFrameSneak"):DisChecked()
  else
    getglobal("PlayMainFrameSneak"):Hide()
    getglobal("PlayMainFrameSneak"):DisChecked()
    CurMainPlayer:setSneaking(false)
  end
end

function ForceGuideUIMgr:ShowItemSelect_PC(value, index)
  if value then
    self.UIControl:setSelectedIndex(0)
    getglobal("PlayShortcut"):Show()
    local ToolShortcut = getglobal("ToolShortcut" .. index)
    if ToolShortcut then
      self:RefreshSelectFrame({3, ToolShortcut})
      return
    end
  end
  self.GuideUI.SelectFrame:setVisible(false)
end

function ForceGuideUIMgr:ShowUseBtn_PC(value)
  if value then
    self.UIControl:setSelectedIndex(5)
    if CurMainPlayer and not CurMainPlayer:isSightMode() then
      CurMainPlayer:setSightMode(true)
    end
  else
    self.UIControl:setSelectedIndex(0)
  end
end

function ForceGuideUIMgr:ShowDirBtn_PC(value, dir)
  if value then
    self.UIControl:setSelectedIndex(2)
    for i = 1, 4 do
      if i == dir + 1 then
        self.GuideDirTween[i]:play(-1, 0)
      else
        self.GuideDirTween[i]:stop()
      end
    end
  else
    self.UIControl:setSelectedIndex(0)
    for i = 1, 4 do
      self.GuideDirTween[i]:stop()
    end
  end
end

function ForceGuideUIMgr:ShowJumpBtn_PC(value)
  local touchCtrl = CurMainPlayer:getTouchControl()
  if value then
    self.UIControl:setSelectedIndex(4)
  else
    self.UIControl:setSelectedIndex(0)
  end
end

function ForceGuideUIMgr:ShowSneakBtn_PC(value)
  if value then
    self.UIControl:setSelectedIndex(3)
  else
    self.UIControl:setSelectedIndex(0)
  end
end

function ForceGuideUIMgr:ShowTaskSelect(value)
  if value then
    self.UIControl:setSelectedIndex(0)
    GetInst("MiniUIManager"):ShowUI("TaskTrackCtrl")
    local taskTrack = GetInst("MiniUIManager"):GetUI("TaskTrackCtrl")
    if not taskTrack or not taskTrack.rootNode then
      return
    end
    self.GuideUIMain:addChild(self.GuideUI.SelectFrame)
    self:RefreshSelectFrame({
      4,
      taskTrack.rootNode
    })
  else
    self.GuideUI.SelectFrame:setVisible(false)
  end
end

function ForceGuideUIMgr:ShowTurnTo(value, dir)
  if value then
    if dir == 0 then
      self.UIControl:setSelectedIndex(8)
    elseif dir == 1 then
      self.UIControl:setSelectedIndex(6)
    elseif dir == 2 then
      self.UIControl:setSelectedIndex(9)
    else
      self.UIControl:setSelectedIndex(7)
    end
  else
    self.UIControl:setSelectedIndex(0)
  end
end

function ForceGuideUIMgr:OnTurnToAnimFinish()
end

function ForceGuideUIMgr:OnSkipButtonClick()
  MessageBox(5, GetS(86034), function(btn)
    if btn == "left" then
      local guideControl = GetInst("ForceGuideStepControl")
      if guideControl then
        guideControl:ExitGuide()
      end
    end
  end)
end

function ForceGuideUIMgr:RefreshSelectFrame(alignObj)
  if alignObj then
    self.SelectFrame_alignObj = alignObj
  end
  if self.GuideUI.SelectFrame and self.SelectFrame_alignObj and self.SelectFrame_alignObj[2] then
    local alignObj = self.SelectFrame_alignObj[2]
    if self.SelectFrame_alignObj[1] == 1 then
      local HPBar = alignObj
      local posx = HPBar:GetRealLeft()
      local posy = HPBar:GetRealTop()
      local height = HPBar:GetHeight()
      local width = HPBar:GetWidth()
      self.GuideUI.SelectFrame:setPosition(posx - 10, posy - 10)
      self.GuideUI.SelectFrame:setSize(width + 20, height * 2 + 20)
      self.GuideUI.SelectFrame:setVisible(true)
    elseif self.SelectFrame_alignObj[1] == 2 then
      local ToolShortcut = alignObj
      local x = ToolShortcut:GetRealLeft()
      local y = ToolShortcut:GetRealTop()
      local height = ToolShortcut:GetHeight()
      local width = ToolShortcut:GetWidth()
      self.GuideUI.SelectFrame:setPosition(x - 5, y - 5)
      self.GuideUI.SelectFrame:setSize(width + 10, height + 10)
      self.GuideUI.SelectFrame:setVisible(true)
    elseif self.SelectFrame_alignObj[1] == 3 then
      local ToolShortcut = alignObj
      local x = ToolShortcut:GetRealLeft()
      local y = ToolShortcut:GetRealTop()
      local height = ToolShortcut:GetHeight()
      local width = ToolShortcut:GetWidth()
      self.GuideUI.SelectFrame:setPosition(x - 5, y - 5)
      self.GuideUI.SelectFrame:setSize(width + 10, height + 10)
      self.GuideUI.SelectFrame:setVisible(true)
    elseif self.SelectFrame_alignObj[1] == 4 then
      local taskTrack_rootNode = alignObj
      local pos = taskTrack_rootNode:getPosition()
      local size = taskTrack_rootNode:getSize()
      self.GuideUI.SelectFrame:setPosition(pos.x - 10, pos.y - 10)
      self.GuideUI.SelectFrame:setSize(280, 150)
      self.GuideUI.SelectFrame:setVisible(true)
    end
  end
end

local ForseGuideMain = Class("ForseGuideMain", ClassList.MiniUICommonNodeClass)

function ForseGuideMain:GetRootNode()
  return self.rootNode
end

function ForseGuideMain:onRemove()
  local guideControl = GetInst("ForceGuideStepControl")
  if guideControl and guideControl:IsGuiding() then
    guideControl:ExitGuide()
  end
end

function ForseGuideMain:onHide()
  local guideControl = GetInst("ForceGuideStepControl")
  if guideControl and guideControl:IsGuiding() then
    guideControl:ExitGuide()
  end
end
