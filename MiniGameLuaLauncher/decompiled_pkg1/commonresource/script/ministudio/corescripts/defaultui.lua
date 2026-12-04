local CoreUi = game:GetService("CoreUi")
local Players = game:WaitForChild("Players")
repeat
  wait(0.5)
until Players.LocalPlayer
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer.PlayerGui
local StarterGui = game:GetService("StarterGui")
local DefaultUi = {}
local MicAlpha = 1
local HornAlpha = 1
if PlayerGui.DefaultUIMain then
  DefaultUi.DefaultUiList = {
    [Enum.CoreUiComponent.BtnExit] = PlayerGui.DefaultUIMain.BtnExit,
    [Enum.CoreUiComponent.BtnMsg] = PlayerGui.DefaultUIMain.BtnChatFrame,
    [Enum.CoreUiComponent.BtnRoomInfo] = PlayerGui.DefaultUIMain.BtnRoomInfo,
    [Enum.CoreUiComponent.BtnSet] = PlayerGui.DefaultUIMain.BtnSetting,
    [Enum.CoreUiComponent.BtnMic] = PlayerGui.DefaultUIMain.BtnMicrophone,
    [Enum.CoreUiComponent.BtnLoudSpeaker] = PlayerGui.DefaultUIMain.BtnHorn
  }
  
  function DefaultUi:RefleshUIVisableWithOutFunction()
    if CoreUi:CheckEnv(true) then
      if not CoreUi:CheckCoreUiHide(Enum.CoreUiComponent.BtnMic) then
        if not CoreUi.MicUnMute then
          DefaultUi.btnMicMute.Visible = true
          DefaultUi.btnMicUnMute.Visible = false
        else
          DefaultUi.btnMicMute.Visible = false
          DefaultUi.btnMicUnMute.Visible = true
        end
      end
      if not CoreUi:CheckCoreUiHide(Enum.CoreUiComponent.BtnLoudSpeaker) then
        if not CoreUi.HornUnMute then
          DefaultUi.btnHornMute.Visible = true
          DefaultUi.btnHornUnMute.Visible = false
        else
          DefaultUi.btnHornMute.Visible = false
          DefaultUi.btnHornUnMute.Visible = true
        end
      end
    else
      PlayerGui.DefaultUIMain.BtnMicrophone.Visible = false
      PlayerGui.DefaultUIMain.BtnHorn.Visible = false
    end
    for key, ui in pairs(DefaultUi.DefaultUiList) do
      local isHide = CoreUi:CheckCoreUiHide(key)
      if isHide then
        ui.Visible = not isHide
      end
    end
  end
  
  function DefaultUi:RefleshUIVisable()
    if CoreUi:CheckEnv(true) then
      if not CoreUi:CheckCoreUiHide(Enum.CoreUiComponent.BtnMic) then
        if not CoreUi.MicUnMute then
          DefaultUi.btnMicMute.Visible = true
          DefaultUi.btnMicUnMute.Visible = false
        else
          DefaultUi.btnMicMute.Visible = false
          DefaultUi.btnMicUnMute.Visible = true
        end
      end
      if not CoreUi:CheckCoreUiHide(Enum.CoreUiComponent.BtnLoudSpeaker) then
        if not CoreUi.HornUnMute then
          DefaultUi.btnHornMute.Visible = true
          DefaultUi.btnHornUnMute.Visible = false
        else
          DefaultUi.btnHornMute.Visible = false
          DefaultUi.btnHornUnMute.Visible = true
        end
      end
    else
      CoreUi:HideCoreUi(Enum.CoreUiComponent.BtnMic)
      CoreUi:HideCoreUi(Enum.CoreUiComponent.BtnLoudSpeaker)
    end
    for key, ui in pairs(DefaultUi.DefaultUiList) do
      local isHide = CoreUi:CheckCoreUiHide(key)
      if isHide then
        ui.Visible = not isHide
      end
    end
  end
  
  function DefaultUi:InitUi()
    if DefaultUi.root then
      DefaultUi.root.Parent = nil
    end
    DefaultUi.btnExit = PlayerGui.DefaultUIMain.BtnExit.icon
    DefaultUi.btnExit.Click:connect(function()
      CoreUi:ExitGame()
    end)
    DefaultUi.btnMicUnMute = PlayerGui.DefaultUIMain.BtnMicrophone.icon
    DefaultUi.btnMicMute = PlayerGui.DefaultUIMain.BtnMicrophone.IconOff
    DefaultUi.btnHornUnMute = PlayerGui.DefaultUIMain.BtnHorn.icon
    DefaultUi.btnHornMute = PlayerGui.DefaultUIMain.BtnHorn.IconOff
    if CoreUi:CheckEnv(true) then
      DefaultUi.btnMicUnMute.Click:connect(function()
        DefaultUi.btnMicMute.Visible = true
        DefaultUi.btnMicUnMute.Visible = false
        CoreUi:MicSwitchBtn()
      end)
      DefaultUi.btnMicMute.Click:connect(function()
        DefaultUi.btnMicMute.Visible = false
        DefaultUi.btnMicUnMute.Visible = true
        CoreUi:MicSwitchBtn()
      end)
      DefaultUi.btnHornUnMute.Click:connect(function()
        DefaultUi.btnHornMute.Visible = true
        DefaultUi.btnHornUnMute.Visible = false
        CoreUi:HornSwitchBtn()
      end)
      DefaultUi.btnHornMute.Click:connect(function()
        DefaultUi.btnHornMute.Visible = false
        DefaultUi.btnHornUnMute.Visible = true
        CoreUi:HornSwitchBtn()
      end)
    end
    DefaultUi.btnMsg = PlayerGui.DefaultUIMain.BtnChatFrame.icon
    DefaultUi.btnMsg.Click:connect(function()
      if StarterGui.ChatFrameVisible then
        CoreUi:ShowChatView()
        StarterGui.ChatFrameVisible = StarterGui.ChatFrameVisible
      end
    end)
    DefaultUi.btnRoomInfo = PlayerGui.DefaultUIMain.BtnRoomInfo.icon
    DefaultUi.btnRoomInfo.Click:connect(function()
      CoreUi:ShowRoomInfoView()
    end)
    DefaultUi.btnSetting = PlayerGui.DefaultUIMain.BtnSetting.icon
    DefaultUi.btnSetting.Click:connect(function()
      CoreUi:ShowSettingButton()
    end)
    DefaultUi:RefleshUIVisable()
  end
  
  CoreUi.NotifyUiChange:connect(function()
    DefaultUi:RefleshUIVisableWithOutFunction()
  end)
  DefaultUi:InitUi()
else
  local BtnBgPath = "sandboxSysId://ministudio/ui/img_icon_board.png"
  local ExitBtnPath = "sandboxSysId://ministudio/ui/icon_exit.png"
  local RoominfoBtnPath = "sandboxSysId://ministudio/ui/icon_room_information.png"
  local ChatBtnPath = "sandboxSysId://ministudio/ui/icon_chat.png"
  local SetBtnPath = "sandboxSysId://ministudio/ui/icon_set.png"
  local MicUnMutePath = "sandboxSysId://ministudio/ui/icon_voice.png"
  local MicMutePath = "sandboxSysId://ministudio/ui/icon_voice_no.png"
  local HornUnMutePath = "sandboxSysId://ministudio/ui/icon_horn.png"
  local HornMutePath = "sandboxSysId://ministudio/ui/icon_horn_no.png"
  local DefaultUi = {}
  
  function DefaultUi:CommonBtnAdd(parent, btnName, imgPath, btnFunc)
    local btn = SandboxNode.new("UIImage")
    btn.Name = btnName
    btn.Pivot = Vector2.New(1, 0)
    btn.Size = Vector2.New(50, 50)
    btn.IsAutoSize = true
    btn.Icon = BtnBgPath
    btn.LayoutHRelation = Enum.LayoutHRelation.Right
    btn.LayoutVRelation = Enum.LayoutVRelation.Top
    btn.Parent = parent
    btn.Click:connect(btnFunc)
    btn.ClickPass = false
    self:CommonImgAdd(btn, imgPath, Vector2.New(btn.Size.x / 2, btn.Size.y / 2))
    local WorldService = game:GetService("WorldService")
    local viewSize = WorldService:GetUISize()
    local btnOffset = 10
    if self.satrtX == 0 then
      self.satrtX, self.startY = viewSize.x - 17, 6
    else
      self.satrtX, self.startY = self.satrtX - btn.Size.x - btnOffset, self.startY
    end
    btn.Position = Vector2.New(self.satrtX, self.startY)
    return btn
  end
  
  function DefaultUi:CommonImgAdd(parent, iconPath, position)
    local img = SandboxNode.new("UIImage")
    img.IsAutoSize = true
    img.LayoutHRelation = Enum.LayoutHRelation.Middle
    img.LayoutVRelation = Enum.LayoutVRelation.Middle
    img.Icon = iconPath
    img.Parent = parent
    img.Position = position
    img.IsNotifyEventStop = false
    img.ClickPass = false
  end
  
  function DefaultUi:InitUi()
    if DefaultUi.root then
      DefaultUi.root.Parent = nil
    end
    self.satrtX, self.startY = 0, 0
    local uiRoot = SandboxNode.new("UIRoot")
    uiRoot.Parent = PlayerGui
    uiRoot.Name = "DefaultUi"
    uiRoot.RenderIndex = 999
    DefaultUi.root = uiRoot
    local isFirst = true
    if not CoreUi.HideBtnExit then
      local btnExit = self:CommonBtnAdd(uiRoot, "BtnExit", ExitBtnPath, function()
        CoreUi:ExitGame()
      end)
    end
    if CoreUi:CheckEnv(true) then
      DefaultUi.btnMicUnMute = self:CommonBtnAdd(uiRoot, "BtnMicUnMute", CoreUi.MicUnMute == true and MicUnMutePath or MicMutePath, function()
        if CoreUi.MicUnMute == true then
          DefaultUi.btnMicUnMute.Icon = MicMutePath
        else
          DefaultUi.btnMicUnMute.Icon = MicUnMutePath
        end
      end)
      DefaultUi.btnHornUnMute = self:CommonBtnAdd(uiRoot, "BtnHornUnMute", CoreUi.HornUnMute == true and HornUnMutePath or HornMutePath, function()
        if CoreUi.HornUnMute == true then
          DefaultUi.btnHornUnMute.Icon = HornMutePath
        else
          DefaultUi.btnHornUnMute.Icon = HornUnMutePath
        end
      end)
    end
    if not CoreUi.HideBtnMsg then
      local btnMsg = self:CommonBtnAdd(uiRoot, "btnMsg", ChatBtnPath, function()
        CoreUi:ShowChatView()
      end)
    end
    if not CoreUi.HideViewRoomInfo then
      local btnRoomInfo = self:CommonBtnAdd(uiRoot, "BtnRoomInfo", RoominfoBtnPath, function()
        CoreUi:ShowRoomInfoView()
      end)
    end
    local btnSetting = CoreUi.HideBtnSet or self:CommonBtnAdd(uiRoot, "BtnSetting", SetBtnPath, function()
      CoreUi:ShowSettingButton()
    end)
  end
  
  CoreUi.NotifyUiChange:connect(function()
    DefaultUi:InitUi()
  end)
  DefaultUi:InitUi()
end
