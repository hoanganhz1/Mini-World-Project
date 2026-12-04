local contextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local WorldService = game:GetService("WorldService")
local UserInputService = game:GetService("UserInputService")
local WorkSpace = game:GetService("WorkSpace")
local StarterGui = game:GetService("StarterGui")
local IsRockerEnable = StarterGui.IsRockerEnable
repeat
  wait(0.5)
until Players.LocalPlayer
local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer.PlayerGui
local touchGuiRoot, touchMoveControl, btnJump
local TouchPos = Vector2.New(89, 90)
local WalkZone = 1
local rockerAlpha = 1
local rockerDotAlpha = 1
local inactiveAlpha = 1
local dotStartPos = Vector2.New(0, 0)
local checkrocker = playerGui.TouchUIMain

local function checkInitMovementControlByStarterGui(enable)
  if touchMoveControl == nil and enable then
    WalkZone = StarterGui.WalkZone
    inactiveAlpha = StarterGui.InactiveAlpha
    local imgTouchBg = playerGui.TouchUIMain.Rocker
    local imgDot = playerGui.TouchUIMain.Rocker.RockerDot
    rockerAlpha = imgTouchBg.Alpha
    rockerDotAlpha = imgDot.Alpha
    TouchPos = imgTouchBg.Position
    dotStartPos = imgDot.Position
    imgTouchBg.Alpha = inactiveAlpha
    imgDot.Alpha = inactiveAlpha
    touchMoveControl = {
      TouchUIMain = playerGui.TouchUIMain
    }
    
    local function getUIPos(inputObj)
      local worldpos = inputObj.Position
      local uiscale = WorldService:GetUIScale()
      return {
        x = worldpos.x * uiscale.x,
        y = worldpos.y * uiscale.y
      }
    end
    
    local function isValidTouchPos(pos)
      local viewSize = WorldService:GetUISize()
      if pos.x < viewSize.x / 2 then
        return true
      end
      return false
    end
    
    local function resetTouchPos()
      imgTouchBg.Position = TouchPos
      imgDot.Position = dotStartPos
      if LocalPlayer.Character ~= nil then
        LocalPlayer.Character:Move(Vector3.New(0, 0, 0), true)
      end
    end
    
    local isTouchBegin = false
    local touchBeginPos
    local moveId = -1
    if UserInputService.TouchEnabled then
      UserInputService.TouchStarted:Connect(function(inputObj, gameprocessed)
        local pos = getUIPos(inputObj)
        if isValidTouchPos(pos) and playerGui.TouchUIMain.Visible and playerGui.TouchUIMain.Rocker.Visible then
          isTouchBegin = true
          touchBeginPos = pos
          imgTouchBg.Position = Vector2.New(pos.x, pos.y)
          imgTouchBg.Alpha = rockerAlpha
          imgDot.Alpha = rockerDotAlpha
          moveId = inputObj.TouchId
        end
      end)
      UserInputService.TouchMoved:Connect(function(inputObj, gameprocessed)
        local pos = getUIPos(inputObj)
        if isTouchBegin and moveId == inputObj.TouchId and playerGui.TouchUIMain.Rocker.Visible then
          local dir = {
            x = pos.x - touchBeginPos.x,
            y = pos.y - touchBeginPos.y
          }
          local size = imgTouchBg.Size
          local scale = imgTouchBg.Scale
          local Rockersize = {
            x = size.x * scale.x,
            y = size.y * scale.y
          }
          local rad = Rockersize.x / 2
          if Rockersize.y > Rockersize.x then
            rad = Rockersize.y / 2
          end
          if 0 < rad then
            local WalkLength = rad * WalkZone
            local Dis = math.sqrt(dir.x * dir.x + dir.y * dir.y)
            local DirNormalize = Dis / WalkLength
            local uidir = {
              x = dir.x,
              y = dir.y
            }
            if rad < Dis then
              uidir.x = uidir.x * rad / Dis
              uidir.y = uidir.y * rad / Dis
            end
            imgDot.Position = Vector2.New(dotStartPos.x + uidir.x, dotStartPos.y + uidir.y)
            if DirNormalize < 1 then
              dir.x = dir.x / WalkLength
              dir.y = dir.y / WalkLength
            else
            end
          end
          if LocalPlayer.Character ~= nil then
            LocalPlayer.Character:Move(Vector3.New(dir.x, 0, -dir.y), true)
          end
        end
      end)
      UserInputService.TouchEnded:Connect(function(inputObj, gameprocessed)
        if isTouchBegin and moveId == inputObj.TouchId then
          isTouchBegin = false
          inactiveAlpha = StarterGui.InactiveAlpha
          imgTouchBg.Alpha = inactiveAlpha
          imgDot.Alpha = inactiveAlpha
          resetTouchPos()
        end
      end)
    elseif UserInputService.MouseEnabled then
      UserInputService.InputBegan:Connect(function(inputObj, gameprocessed)
        if inputObj.UserInputType == 0 then
          local pos = getUIPos(inputObj)
          if isValidTouchPos(pos) and playerGui.TouchUIMain.Visible and playerGui.TouchUIMain.Rocker.Visible then
            isTouchBegin = true
            touchBeginPos = pos
            imgTouchBg.Position = Vector2.New(pos.x, pos.y)
            imgTouchBg.Alpha = rockerAlpha
            imgDot.Alpha = rockerDotAlpha
            moveId = inputObj.TouchId
          end
        end
      end)
      UserInputService.InputChanged:Connect(function(inputObj, gameprocessed)
        if inputObj.UserInputType == 4 then
          local pos = getUIPos(inputObj)
          if isTouchBegin and moveId == inputObj.TouchId and playerGui.TouchUIMain.Rocker.Visible then
            local dir = {
              x = pos.x - touchBeginPos.x,
              y = pos.y - touchBeginPos.y
            }
            local size = imgTouchBg.Size
            local scale = imgTouchBg.Scale
            local Rockersize = {
              x = size.x * scale.x,
              y = size.y * scale.y
            }
            local rad = Rockersize.x / 2
            if Rockersize.y > Rockersize.x then
              rad = Rockersize.y / 2
            end
            if 0 < rad then
              local WalkLength = rad * WalkZone
              local Dis = math.sqrt(dir.x * dir.x + dir.y * dir.y)
              local DirNormalize = Dis / WalkLength
              local uidir = {
                x = dir.x,
                y = dir.y
              }
              if rad < Dis then
                uidir.x = uidir.x * rad / Dis
                uidir.y = uidir.y * rad / Dis
              end
              imgDot.Position = Vector2.New(dotStartPos.x + uidir.x, dotStartPos.y + uidir.y)
              if DirNormalize < 1 then
                dir.x = dir.x / WalkLength
                dir.y = dir.y / WalkLength
              else
              end
            end
            if LocalPlayer.Character ~= nil then
              LocalPlayer.Character:Move(Vector3.New(dir.x, 0, -dir.y), true)
            end
          end
        end
      end)
      UserInputService.InputEnded:Connect(function(inputObj, gameprocessed)
        if inputObj.UserInputType == 0 and isTouchBegin and moveId == inputObj.TouchId then
          isTouchBegin = false
          inactiveAlpha = StarterGui.InactiveAlpha
          imgTouchBg.Alpha = inactiveAlpha
          imgDot.Alpha = inactiveAlpha
          resetTouchPos()
        end
      end)
    end
  elseif enable == false and touchMoveControl then
    touchMoveControl.TouchUIMain.Visible = false
  end
  if touchMoveControl then
    touchMoveControl.enable = enable
  end
end

function RefreshGuiSetting(propname)
  if propname == "WalkZone" then
    WalkZone = StarterGui.WalkZone
  elseif propname == "InactiveAlpha" and touchMoveControl and touchMoveControl.imgDot and touchMoveControl.imgTouchBg then
    local alpha = StarterGui.InactiveAlpha
    touchMoveControl.imgDot.Alpha = alpha
    touchMoveControl.imgTouchBg.Alpha = alpha
  elseif propname == "IsRockerEnable" and touchMoveControl and touchMoveControl.imgTouchBg then
    touchMoveControl.imgTouchBg.Visible = StarterGui.IsRockerEnable
  elseif propname == "JumpIconShow" and btnJump then
    btnJump.Visible = StarterGui.JumpIconShow
  end
end

local function checkInitJumpBtn(enable)
  if btnJump == nil and enable then
    local btn = playerGui.TouchUIMain.BtnJump
    btn.TouchBegin:Connect(function()
      LocalPlayer.Character:Jump(true)
    end)
    btn.TouchEnd:Connect(function()
      LocalPlayer.Character:Jump(false)
    end)
    btnJump = btn
  end
end

function addTouchGuiRootNode()
  if touchGuiRoot == nil then
    touchGuiRoot = SandboxNode.new("UIRoot")
    touchGuiRoot.Parent = playerGui
    touchGuiRoot.Name = "TouchGui"
  end
end

local function checkInitOldControl(enable)
  if touchMoveControl == nil and enable then
    addTouchGuiRootNode()
    local viewSize = WorldService:GetUISize()
    local imgTouchBg = SandboxNode.new("UIImage")
    imgTouchBg.Parent = touchGuiRoot
    imgTouchBg.Name = "touchBg"
    imgTouchBg.LayoutHRelation = Enum.LayoutHRelation.Left
    imgTouchBg.LayoutVRelation = Enum.LayoutVRelation.Bottom
    imgTouchBg.Size = Vector2.New(193, 193)
    imgTouchBg.Icon = "sandboxSysId://ministudio/ui/touch_operate_steering_wheel.png"
    imgTouchBg.ClickPass = false
    imgTouchBg.Active = false
    local imgDot = SandboxNode.new("UIImage")
    imgDot.Parent = imgTouchBg
    imgDot.Name = "imgDot"
    imgDot.Size = Vector2.New(89, 90)
    imgDot.Icon = "sandboxSysId://ministudio/ui/operating_dot.png"
    imgDot.ClickPass = false
    imgDot.Active = false
    
    local function resetTouchPos()
      imgTouchBg.Position = Vector2.New(173, viewSize.y - 120)
      imgDot.Position = Vector2.New(97, 95)
    end
    
    resetTouchPos()
    touchMoveControl = {imgTouchBg = imgTouchBg, imgDot = imgDot}
    
    local function getUIPos(inputObj)
      local worldpos = inputObj.Position
      local uiscale = WorldService:GetUIScale()
      return {
        x = worldpos.x * uiscale.x,
        y = worldpos.y * uiscale.y
      }
    end
    
    local function isValidTouchPos(pos)
      if not touchMoveControl.enable then
        return false
      end
      local viewSize = WorldService:GetUISize()
      if pos.x < viewSize.x / 4 then
        return true
      end
      return false
    end
    
    local function resetTouchPos()
      imgTouchBg.Position = Vector2.New(173, viewSize.y - 120)
      imgDot.Position = Vector2.New(97, 95)
      if LocalPlayer.Character ~= nil then
        LocalPlayer.Character:Move(Vector3.New(0, 0, 0), true)
      end
    end
    
    local isTouchBegin = false
    local touchBeginPos
    local moveId = -1
    UserInputService.TouchStarted:Connect(function(inputObj, gameprocessed)
      local pos = getUIPos(inputObj)
      if isValidTouchPos(pos) then
        isTouchBegin = true
        touchBeginPos = pos
        imgTouchBg.Position = Vector2.New(pos.x, pos.y)
        moveId = inputObj.TouchId
      end
    end)
    UserInputService.TouchMoved:Connect(function(inputObj, gameprocessed)
      local pos = getUIPos(inputObj)
      if isTouchBegin and moveId == inputObj.TouchId then
        local dir = {
          x = pos.x - touchBeginPos.x,
          y = pos.y - touchBeginPos.y
        }
        imgDot.Position = Vector2.New(97 + dir.x, 95 + dir.y)
        if LocalPlayer.Character ~= nil then
          LocalPlayer.Character:Move(Vector3.New(dir.x, 0, -dir.y), true)
        end
      end
    end)
    UserInputService.TouchEnded:Connect(function(inputObj, gameprocessed)
      if isTouchBegin and moveId == inputObj.TouchId then
        isTouchBegin = false
        resetTouchPos()
      end
    end)
  end
  if touchMoveControl then
    touchMoveControl.enable = enable
    touchMoveControl.imgTouchBg.Visible = enable
  end
end

local function checkInitOldJumpBtn(enable)
  if btnJump == nil and enable then
    addTouchGuiRootNode()
    local viewSize = WorldService:GetUISize()
    local btn = SandboxNode.new("UIButton")
    btn.Name = "BtnJump"
    btn.Parent = touchGuiRoot
    btn.Title = ""
    btn.Icon = "sandboxSysId://ministudio/ui/touchJump.png"
    btn.Size = Vector2.New(117, 119)
    btn.FillColor = ColorQuad.New(255, 255, 255, 0)
    btn.LayoutHRelation = Enum.LayoutHRelation.Right
    btn.LayoutVRelation = Enum.LayoutVRelation.Bottom
    btn.DownEffect = Enum.DownEffect.ColorEffect
    btn.Position = Vector2.New(viewSize.x - 117, viewSize.y - 100)
    btn.TouchBegin:Connect(function()
      if LocalPlayer.Character ~= nil then
        LocalPlayer.Character:Jump(true)
      end
    end)
    btn.TouchEnd:Connect(function()
      if LocalPlayer.Character ~= nil then
        LocalPlayer.Character:Jump(false)
      end
    end)
    btnJump = btn
  end
  if btnJump then
    btnJump.Visible = enable
  end
end

function CanUIShow()
  if UserInputService.TouchEnabled or StarterGui:CanShowSystemUI() then
    return true
  end
  return false
end

if checkrocker then
  if LocalPlayer.TouchMovementMode == Enum.DevTouchMovementMode.Thumbstick and CanUIShow() then
    checkInitMovementControlByStarterGui(true)
    checkInitJumpBtn(true)
  else
    checkInitMovementControlByStarterGui(false)
    checkInitJumpBtn(false)
  end
  LocalPlayer.NotifyAttributeChanged:Connect(function(propName)
    if propName == "TouchMovementMode" and CanUIShow() then
      local enable = LocalPlayer.TouchMovementMode == Enum.DevTouchMovementMode.Thumbstick
      checkInitMovementControlByStarterGui(enable)
      checkInitJumpBtn(enable)
    end
  end)
  StarterGui.NotifyMainUIChange:Connect(function(propname)
    RefreshGuiSetting(propname)
  end)
elseif UserInputService.TouchEnabled and LocalPlayer.TouchMovementMode == Enum.DevTouchMovementMode.Thumbstick then
  if StarterGui.IsRockerEnable then
    checkInitOldControl(true)
  end
  if StarterGui.JumpIconShow then
    checkInitOldJumpBtn(true)
  end
  LocalPlayer.NotifyAttributeChanged:Connect(function(propName)
    if propName == "TouchMovementMode" then
      local enable = LocalPlayer.TouchMovementMode == Enum.DevTouchMovementMode.Thumbstick
      if StarterGui.IsRockerEnable then
        checkInitOldControl(enable)
      end
      if StarterGui.JumpIconShow then
        checkInitOldJumpBtn(enable)
      end
    end
  end)
  StarterGui.NotifyMainUIChange:Connect(function(propname)
    RefreshGuiSetting(propname)
  end)
end
