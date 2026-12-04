if not SandboxClass then
  assert(false)
  return
end

local function FrameUpdate(context)
  local paramData = context:GetParamData()
end

local playerInputHelper = SandboxClass:Class("LuaPlayerInputHelper", "SandboxLuaObject")

function playerInputHelper:constructor()
  self._super.constructor(self)
  self.KeyDownMark = {
    -1000,
    -1000,
    -1000,
    -1000,
    -1000,
    -1000
  }
  self.RunKeyDownButton = BUTTON_FORWARD
  self.RADS_PER_DEG = 0.017453292519943295
  self.DEGS_PER_RAD = 57.29577951308232
  self.CurPlayerIndex = 1
  self.SpeedUpTimes = 1
  self.MAX_SPEEDUP_TIMES = 4
  self.testCameraCounter = 0
end

function playerInputHelper:destructor()
end

function playerInputHelper:onFrameUpdate(deltaTime)
  if not CurMainPlayer then
    return
  end
  local canControl = CurMainPlayer:canControl()
  local inputInfo = CurMainPlayer:getInputInfo()
  if PlatformUtility:isMobile() then
    local touchCtrl = CurMainPlayer:getTouchControl()
    touchCtrl:update(deltaTime)
    if not canControl then
      inputInfo.moveForward, inputInfo.moveStrafe = 0, 0
      inputInfo.jump, inputInfo.triggerJump, inputInfo.jumpRelease = false, false, false
    else
      inputInfo.moveForward, inputInfo.moveStrafe = touchCtrl:GetDpadValueRaw(0, 0)
      inputInfo.jump = touchCtrl:GetKey(32) or touchCtrl:GetButton(BUTTON_JUMP) or touchCtrl.joystickJump
      inputInfo.triggerJump = touchCtrl:GetButtonDown(BUTTON_JUMP)
      inputInfo.jumpRelease = touchCtrl:GetButtonUp(BUTTON_JUMP)
    end
    if touchCtrl:isRockerMode() then
      inputInfo.dpadValueY, inputInfo.dpadValueX = touchCtrl:GetDpadValue(0, 0)
      if inputInfo.dpadValueY > 1.8 and CurMainPlayer:getRun() then
        inputInfo.triggerRun = true
      else
        inputInfo.triggerRun = false
      end
    else
      if touchCtrl:GetButtonDown(BUTTON_FORWARD) then
        if CommonUtil:getSystemTick() - LuaPlayerInputHelper.KeyDownMark[1] < 250 then
          inputInfo.triggerRun = true
          LuaPlayerInputHelper.RunKeyDownButton = BUTTON_FORWARD
        else
          inputInfo.triggerRun = false
        end
        LuaPlayerInputHelper.KeyDownMark[1] = CommonUtil:getSystemTick()
      elseif CurMainPlayer:getOPWay() ~= PLAYEROP_WAY_BASKETBALLER or LuaPlayerInputHelper.RunKeyDownButton == BUTTON_FORWARD then
        inputInfo.triggerRun = false
      end
      if CurMainPlayer:getViewMode() == CAMERA_TPS_BACK_2 then
        for keyCode = BUTTON_BACK, BUTTON_FORWARDRIGHT do
          if touchCtrl:GetButtonDown(keyCode) then
            if 250 > CommonUtil:getSystemTick() - LuaPlayerInputHelper.KeyDownMark[keyCode - BUTTON_BACK + 2] then
              inputInfo.triggerRun = true
              LuaPlayerInputHelper.RunKeyDownButton = keyCode
            else
              inputInfo.triggerRun = false
            end
          elseif LuaPlayerInputHelper.RunKeyDownButton == keyCode then
            inputInfo.triggerRun = false
          end
        end
      end
    end
    if ActorComponentCallModule(CurMainPlayer, "RiddenComponent", "isVehicleController") then
      local vehicle = CurMainPlayer:getDrivingVehicle()
      local vehicleCtrlInputs = CurMainPlayer:getVehicleControlInputs()
      if vehicle then
        if touchCtrl:isRockerMode() then
          local loc = tolua.cast(vehicle:getLocoMotion(), "PhysicsLocoMotion")
          loc = tolua.cast(loc, "VehicleAssembleLocoMotion")
          local dx = inputInfo.dpadValueX
          local dy = inputInfo.dpadValueY
          if loc and (dx ~= 0 or dy ~= 0) then
            local dir = vehicle:getRiddenBindSeatDir(CurMainPlayer)
            local pos = Rainbow.Vector3f()
            local quat = Rainbow.Quaternionf()
            local pos, quat = InputHelper:getVehiclePhysActorPos(loc, pos, quat)
            local w = quat.w
            local x = quat.y
            local y = quat.x
            local z = quat.z
            local vehicle_Yaw = math.atan2(2 * (w * x + z * y), 1 - 2 * (x * x + y * y)) * LuaPlayerInputHelper.DEGS_PER_RAD
            local camera_Yaw = CurMainPlayer:getCamera().m_RotateY
            local rocker_Yaw = math.atan2(dy, dx) * LuaPlayerInputHelper.DEGS_PER_RAD
            if dir == DIR_NEG_X then
              if 90 <= vehicle_Yaw and vehicle_Yaw <= 180 then
                vehicle_Yaw = vehicle_Yaw - 90
              else
                vehicle_Yaw = vehicle_Yaw + 270
              end
            elseif dir == DIR_POS_X then
              if -90 <= vehicle_Yaw and vehicle_Yaw <= 180 then
                vehicle_Yaw = vehicle_Yaw + 90
              else
                vehicle_Yaw = vehicle_Yaw + 450
              end
            elseif dir == DIR_NEG_Z then
              vehicle_Yaw = vehicle_Yaw + 180
            elseif dir == DIR_POS_Z and vehicle_Yaw < 0 then
              vehicle_Yaw = 360 + vehicle_Yaw
            end
            if rocker_Yaw <= 90 and -180 <= rocker_Yaw then
              rocker_Yaw = 90 - rocker_Yaw
            else
              rocker_Yaw = 450 - rocker_Yaw
            end
            if rocker_Yaw > 360 - camera_Yaw and rocker_Yaw <= 360 then
              rocker_Yaw = camera_Yaw - 360 + rocker_Yaw
            else
              rocker_Yaw = camera_Yaw + rocker_Yaw
            end
            local offset = rocker_Yaw - vehicle_Yaw
            local forward = sqrt(dx * dx + dy * dy)
            local strafe = 0
            if 0 <= offset then
              if offset <= 90 or 270 <= offset then
                strafe = (offset <= 90 and offset or offset - 360) / 90
              else
                forward = -forward
                strafe = (offset - 180) / 90
              end
            elseif -90 <= offset or offset <= -270 then
              strafe = (-90 <= offset and offset or offset + 360) / 90
            else
              forward = -forward
              strafe = (180 + offset) / 90
            end
            local speedFactor = vehicle:getCurSpeedShow() / 10
            if 2 >= math.abs(offset) / speedFactor then
              strafe = 0
            end
            if 0 <= forward then
              if 1 < forward then
                forward = 1
              end
              if not vehicle:hasFuel() then
                forward = 0
              end
              vehicleCtrlInputs:setAccel(forward)
              vehicleCtrlInputs:setBrake(0)
            else
              if forward < -1 then
                forward = -1
              end
              if not vehicle:hasFuel() then
                forward = 0
              end
              vehicleCtrlInputs:setAccel(0)
              vehicleCtrlInputs:setBrake(-forward)
              strafe = -strafe
            end
            vehicleCtrlInputs:setSteer(-strafe)
          else
            vehicleCtrlInputs:setAccel(0)
            vehicleCtrlInputs:setBrake(0)
            vehicleCtrlInputs:setSteer(0)
          end
        else
          local dx = inputInfo.moveStrafe
          local dy = inputInfo.moveForward
          if not vehicle:hasFuel() then
            dy = 0
          end
          if 0 <= dy then
            vehicleCtrlInputs:setAccel(dy)
            vehicleCtrlInputs:setBrake(0)
          else
            vehicleCtrlInputs:setAccel(0)
            vehicleCtrlInputs:setBrake(-dy)
          end
          vehicleCtrlInputs:setSteer(-dx)
        end
      end
    end
    if touchCtrl:GetKeyDown(32) then
      if PlatformUtility:isDevBuild() then
        if 250 > CommonUtil:getSystemTick() - CurMainPlayer.m_LastJumpMark then
          if CurMainPlayer.isNewMoveSyncSwitchOn and CurMainPlayer:isNewMoveSyncSwitchOn() then
            CurMainPlayer:changeMoveFlag(0, not CurMainPlayer:getFlying())
          else
            CurMainPlayer:setFlying(not CurMainPlayer:getFlying())
          end
        end
        CurMainPlayer.m_LastJumpMark = CommonUtil:getSystemTick()
        return
      else
        if (WorldMgr and WorldMgr:isGodMode() or CurMainPlayer:isInSpectatorMode() and CurMainPlayer:getSpectatorType() == SPECTATOR_TYPE_FREE) and 250 > CommonUtil:getSystemTick() - CurMainPlayer.m_LastJumpMark then
          if CurMainPlayer.isNewMoveSyncSwitchOn and CurMainPlayer:isNewMoveSyncSwitchOn() then
            CurMainPlayer:changeMoveFlag(0, not CurMainPlayer:getFlying())
          else
            CurMainPlayer:setFlying(not CurMainPlayer:getFlying())
          end
        end
        CurMainPlayer.m_LastJumpMark = CommonUtil:getSystemTick()
      end
    end
    if touchCtrl.hasTap then
      inputInfo.tap = true
      inputInfo.clickPosX = touchCtrl.tapPosX
      inputInfo.clickPosY = touchCtrl.tapPosY
    else
      inputInfo.tap = false
      inputInfo.clickPosX = -1
      inputInfo.clickPosY = -1
    end
    inputInfo.flyUp = 0
    if touchCtrl:GetButton(BUTTON_FLYUP) or touchCtrl:GetKey(32) then
      inputInfo.flyUp = 1
    elseif touchCtrl:GetButton(BUTTON_FLYDOWN) or touchCtrl:GetKey(16) then
      inputInfo.flyUp = -1
    end
    inputInfo.useAction = touchCtrl:GetButton(BUTTON_ACTION)
    inputInfo.isLongPress = touchCtrl.isLongPress
    inputInfo.triggerLongPress = touchCtrl.triggerLongPress
    inputInfo.longPressEnd = touchCtrl.longPressEnd
    inputInfo.longPressX = touchCtrl.longPressX
    inputInfo.longPressY = touchCtrl.longPressY
    inputInfo.useActionTrigger = touchCtrl:GetButtonDown(BUTTON_ACTION)
    inputInfo.useActionEnd = touchCtrl:GetButtonUp(BUTTON_ACTION)
    inputInfo.reload = touchCtrl:GetButtonDown(BUTTON_GUNRELOAD) or CurMainPlayer.m_isReloadMagazine
    inputInfo.usePassOrCatchBall = touchCtrl:GetButton(BUTTON__PASSBALL_OR_CATCHBALL)
    inputInfo.usePassOrCatchBallEnd = touchCtrl:GetButtonUp(BUTTON__PASSBALL_OR_CATCHBALL)
    CurMainPlayer.m_isReloadMagazine = false
    if not canControl then
      inputInfo.useAction = false
      inputInfo.isLongPress = false
      inputInfo.tap = false
    end
    if touchCtrl:GetKeyDown(13) then
      AccelKey_Chat()
    end
    if touchCtrl:GetKeyDown(122) then
      AccelKey_F11()
    end
    if PlatformUtility:isDevBuild() and touchCtrl:GetKeyDown(123) then
      AccelKey_F12()
    end
    if touchCtrl:GetKeyDown(192) then
      if GetIWorldConfig():getGameData("sight") then
        GetIWorldConfig():setGameData("sight", 0)
      else
        GetIWorldConfig():setGameData("sight", 1)
      end
      GetClientInfo():appalyGameSetData()
      if ClientGameMgr:getCurGame():isInGame() then
        local curGame = tolua.cast(ClientGameMgr:getCurGame(), "SurviveGame")
        if curGame then
          curGame:ResetOperateState()
        end
      end
    end
    if touchCtrl:GetKeyDown(116) then
      CurMainPlayer:setViewMode((CurMainPlayer:getViewMode() + 1) % CurMainPlayer:getViewModeNum())
    end
    if touchCtrl:GetKeyDown(117) then
      LuaPlayerInputHelper.CurPlayerIndex = LuaPlayerInputHelper.CurPlayerIndex + 1
      if 10 < LuaPlayerInputHelper.CurPlayerIndex then
        LuaPlayerInputHelper.CurPlayerIndex = 1
      end
      local playerIndex = CurMainPlayer:composePlayerIndex(LuaPlayerInputHelper.CurPlayerIndex, CurMainPlayer:getBody():getGeniusLv(), CurMainPlayer:getBody():getSkinID())
      CurMainPlayer:changePlayerModel(playerIndex)
    end
    if GetClientInfo():GetAppId() == 999 then
      if touchCtrl:GetKeyDown(119) then
        DebugMgr:toggleRenderInfo()
        local curGame = tolua.cast(ClientGameMgr:getCurGame(), "SurviveGame")
        if curGame then
          curGame.m_OpenCmd = true
        end
      end
      if touchCtrl:GetKeyDown(191) then
        AccelKey_Chat()
      end
      if touchCtrl:GetKeyDown(118) then
        DebugMgr:toggleDebugMenu()
      end
    end
  else
    local pcCtrl = CurMainPlayer:getPCControl()
    local windowWidth, windowHeight = GetClientInfo():getClientWindowSize(0, 0)
    pcCtrl:update(deltaTime)
    InputHelper:triggerPCVehicleControlKeys()
    if ActorComponentCallModule(CurMainPlayer, "RiddenComponent", "isVehicleController") and InputHelper:KeyBanInVehicleMode() then
      return
    end
    if pcCtrl:GetKeyDown(27) then
      local hideUI = GetIWorldConfig():getGameData("hideui")
      AccelKey_Escape(CurMainPlayer:isDead())
      if hideUI and ClientGameMgr:getCurGame():isInGame() then
        local curGame = tolua.cast(ClientGameMgr:getCurGame(), "SurviveGame")
        if curGame then
          curGame:ResetOperateState()
        end
      end
      return
    end
    if PlatformUtility:isPC() then
      for i = 0, 7 do
        if ClientGameMgr:getCurGame() and not ClientGameMgr:getCurGame():isInSetting() then
          if CommonUtil:GetAsyncKeyState(17) then
            if pcCtrl:GetKeyDown(i + 49) then
              AccelKey_CtrlNumber(i + 1)
            end
          elseif not CommonUtil:GetAsyncKeyState(18) and pcCtrl:GetKeyDown(GameSettingsMgr.keyBindShortcut[i]:getCurrentKeyCode()) then
            AccelKey_Number(i + 1)
          end
        end
      end
      for i = 0, 10 do
        if ClientGameMgr:getCurGame() and not ClientGameMgr:getCurGame():isInSetting() and CommonUtil:GetAsyncKeyState(18) and pcCtrl:GetKeyDown(i + 48) then
          AccelKey_MenuNumber(i + 1)
        end
      end
    end
    if pcCtrl:GetKeyDown(78) then
      AccelKey_N()
    end
    if pcCtrl:GetKeyDown(88) then
      AccelKey_X()
    end
    if pcCtrl:GetKeyDown(89) then
      AccelKey_Y()
    end
    if pcCtrl:GetKeyDown(90) then
      AccelKey_Z()
    end
    if pcCtrl:GetKeyDown(82) then
      AccelKey_R()
    end
    if pcCtrl:GetKeyDown(18) then
      AccelKey_Alt()
    end
    if pcCtrl:GetKeyDown(82) and CurMainPlayer:getWorld() and WorldMgr:isGameMakerToolMode() and WorldMgr:isActorToolMode() then
      AccelKey_R_LivingTool()
    end
    local curForwardKeyCode = InputHelper:getCurForwardKeyCode()
    local curLeftKeyCode = GameSettingsMgr.keyBindLeft:getCurrentKeyCode()
    local curBackKeyCode = GameSettingsMgr.keyBindBack:getCurrentKeyCode()
    local curRightKeyCode = GameSettingsMgr.keyBindRight:getCurrentKeyCode()
    if pcCtrl:GetKeyDown(curForwardKeyCode) then
      if CommonUtil:getSystemTick() - LuaPlayerInputHelper.KeyDownMark[1] < 250 then
        inputInfo.triggerRun = true
        LuaPlayerInputHelper.RunKeyDownButton = curForwardKeyCode
      else
        inputInfo.triggerRun = false
      end
      LuaPlayerInputHelper.KeyDownMark[1] = CommonUtil:getSystemTick()
    elseif CurMainPlayer:getOPWay() ~= PLAYEROP_WAY_BASKETBALLER or LuaPlayerInputHelper.RunKeyDownButton == curForwardKeyCode then
      inputInfo.triggerRun = false
    end
    if CurMainPlayer:getViewMode() == CAMERA_TPS_BACK_2 then
      if pcCtrl:GetKeyDown(curLeftKeyCode) then
        if 250 > CommonUtil:getSystemTick() - LuaPlayerInputHelper.KeyDownMark[2] then
          inputInfo.triggerRun = true
          LuaPlayerInputHelper.RunKeyDownButton = curLeftKeyCode
        else
          inputInfo.triggerRun = false
        end
        LuaPlayerInputHelper.KeyDownMark[2] = CommonUtil:getSystemTick()
      elseif LuaPlayerInputHelper.RunKeyDownButton == curLeftKeyCode then
        inputInfo.triggerRun = false
      end
      if pcCtrl:GetKeyDown(curBackKeyCode) then
        if 250 > CommonUtil:getSystemTick() - LuaPlayerInputHelper.KeyDownMark[3] then
          inputInfo.triggerRun = true
          LuaPlayerInputHelper.RunKeyDownButton = curBackKeyCode
        else
          inputInfo.triggerRun = false
        end
        LuaPlayerInputHelper.KeyDownMark[3] = CommonUtil:getSystemTick()
      elseif LuaPlayerInputHelper.RunKeyDownButton == curBackKeyCode then
        inputInfo.triggerRun = false
      end
      if pcCtrl:GetKeyDown(curRightKeyCode) then
        if 250 > CommonUtil:getSystemTick() - LuaPlayerInputHelper.KeyDownMark[4] then
          inputInfo.triggerRun = true
          LuaPlayerInputHelper.RunKeyDownButton = curRightKeyCode
        else
          inputInfo.triggerRun = false
        end
        LuaPlayerInputHelper.KeyDownMark[4] = CommonUtil:getSystemTick()
      elseif LuaPlayerInputHelper.RunKeyDownButton == curRightKeyCode then
        inputInfo.triggerRun = false
      end
    end
    if pcCtrl:GetKey(GameSettingsMgr.keyBindSprint:getCurrentKeyCode()) then
      inputInfo.triggerRun = true
    end
    if not canControl or CurMainPlayer:getOPWay() == PLAYEROP_WAY_BASKETBALLER and CurMainPlayer:getCurOperate() == PLAYEROP_BASKETBALL_OBSTRUCT then
      inputInfo.triggerRun = false
    end
    if pcCtrl:GetKey(GameSettingsMgr.keyBindForward:getCurrentKeyCode()) then
      inputInfo.moveForward = 1
      if pcCtrl:GetKey(GameSettingsMgr.keyBindBack:getCurrentKeyCode()) then
        inputInfo.moveForward = 0
      end
    elseif pcCtrl:GetKey(GameSettingsMgr.keyBindBack:getCurrentKeyCode()) then
      inputInfo.moveForward = -1
      if pcCtrl:GetKey(GameSettingsMgr.keyBindForward:getCurrentKeyCode()) then
        inputInfo.moveForward = 0
      end
    else
      inputInfo.moveForward = 0
    end
    if pcCtrl:GetKey(GameSettingsMgr.keyBindLeft:getCurrentKeyCode()) then
      inputInfo.moveStrafe = -1
      if pcCtrl:GetKey(GameSettingsMgr.keyBindRight:getCurrentKeyCode()) then
        inputInfo.moveStrafe = 0
      end
    elseif pcCtrl:GetKey(GameSettingsMgr.keyBindRight:getCurrentKeyCode()) then
      inputInfo.moveStrafe = 1
      if pcCtrl:GetKey(GameSettingsMgr.keyBindLeft:getCurrentKeyCode()) then
        inputInfo.moveStrafe = 0
      end
    else
      inputInfo.moveStrafe = 0
    end
    if not canControl then
      inputInfo.moveForward = 0
      inputInfo.moveStrafe = 0
    end
    inputInfo.jump = pcCtrl:GetKey(GameSettingsMgr.keyBindJump:getCurrentKeyCode())
    inputInfo.triggerJump = pcCtrl:GetKeyDown(GameSettingsMgr.keyBindJump:getCurrentKeyCode())
    inputInfo.jumpRelease = pcCtrl:GetKeyUp(GameSettingsMgr.keyBindJump:getCurrentKeyCode())
    if not canControl then
      inputInfo.jump = false
      inputInfo.triggerJump = false
      inputInfo.jumpRelease = false
    end
    inputInfo.flyUp = 0
    inputInfo.reload = pcCtrl:GetKeyDown(GameSettingsMgr.keyBindChangeMagazine:getCurrentKeyCode()) or CurMainPlayer.m_isReloadMagazine
    CurMainPlayer.m_isReloadMagazine = false
    if pcCtrl:GetKey(GameSettingsMgr.keyBindJump:getCurrentKeyCode()) then
      inputInfo.flyUp = 1
    elseif not ClientGameMgr:getCurGame():isOperateUI() and pcCtrl:GetKey(GameSettingsMgr.keyBindSneak:getCurrentKeyCode()) then
      inputInfo.flyUp = -1
    end
    if PlatformUtility:isPC() then
      if CommonUtil:GetAsyncKeyState(1) or pcCtrl:GetXInputKey(1) then
        inputInfo.leftClickDown = pcCtrl:GetKeyDown(1)
        inputInfo.leftClick = pcCtrl:GetKey(1)
      else
        inputInfo.leftClickDown = false
        inputInfo.leftClick = false
      end
      if CommonUtil:GetAsyncKeyState(2) or pcCtrl:GetXInputKey(2) then
        inputInfo.rightClickDown = pcCtrl:GetKeyDown(2)
        inputInfo.rightClick = pcCtrl:GetKey(2)
      else
        inputInfo.rightClickDown = false
        inputInfo.rightClick = false
      end
    else
      inputInfo.rightClickDown = pcCtrl:GetKeyDown(2)
      inputInfo.leftClickDown = pcCtrl:GetKeyDown(1)
      inputInfo.leftClick = pcCtrl:GetKey(1)
      inputInfo.rightClick = pcCtrl:GetKey(2)
    end
    inputInfo.leftClickUp = pcCtrl:GetKeyUp(1)
    inputInfo.rightClickUp = pcCtrl:GetKeyUp(2)
    inputInfo.sneak = pcCtrl:GetKey(GameSettingsMgr.keyBindSneak:getCurrentKeyCode())
    inputInfo.dropItem = pcCtrl:GetKeyDown(GameSettingsMgr.keyBindDrop:getCurrentKeyCode())
    inputInfo.clickPosX = 0.5
    inputInfo.clickPosY = 0.5
    if not canControl then
      inputInfo.leftClick = false
      inputInfo.leftClickDown = false
      inputInfo.rightClick = false
      inputInfo.rightClickDown = false
    end
    if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindJump:getCurrentKeyCode()) then
      if PlatformUtility:isDevBuild() then
        if 250 > CommonUtil:getSystemTick() - CurMainPlayer.m_LastJumpMark then
          CurMainPlayer:setFlying(not CurMainPlayer:getFlying())
          return
        end
        CurMainPlayer.m_LastJumpMark = CommonUtil:getSystemTick()
      else
        if (WorldMgr and WorldMgr:isGodMode() or CurMainPlayer:isInSpectatorMode() and CurMainPlayer:getSpectatorType() == SPECTATOR_TYPE_FREE or AccountManager:IsCurrentUserOuterChecker()) and 250 > CommonUtil:getSystemTick() - CurMainPlayer.m_LastJumpMark then
          CurMainPlayer:setFlying(not CurMainPlayer:getFlying())
        end
        CurMainPlayer.m_LastJumpMark = CommonUtil:getSystemTick()
      end
    end
    if not ClientGameMgr:getCurGame():isInSetting() then
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindInventory:getCurrentKeyCode()) then
        AccelKey_Backpack()
      end
      if inputInfo.dropItem then
        AccelKey_G()
      end
      if not ClientGameMgr:getCurGame():isOperateUI() and pcCtrl:GetKeyDown(16) then
        CurMainPlayer:dismountActor()
      end
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindRuleSet:getCurrentKeyCode()) then
        AccelKey_RuleSet()
      end
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindReorganize:getCurrentKeyCode()) then
        AccelKey_SortBackpack()
      end
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindMap:getCurrentKeyCode()) and not CurMainPlayer:isDead() then
        AccelKey_Map()
      end
      if pcCtrl:GetKeyDown(113) then
        AccelKey_KeyDescription()
      end
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindAchievement:getCurrentKeyCode()) then
        AccelKey_Achievement()
      end
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindStoreSkin:getCurrentKeyCode()) then
        AccelKey_StoreSkin()
      end
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindStoreInventory:getCurrentKeyCode()) then
        AccelKey_StoreInventory()
      end
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindStoreChargeMoney:getCurrentKeyCode()) then
        AccelKey_StoreChargeMoney()
      end
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindFriends:getCurrentKeyCode()) then
        AccelKey_Friends()
      end
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindMount:getCurrentKeyCode()) then
        AccelKey_Mount()
      end
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindScore:getCurrentKeyCode()) then
        AccelKey_Battle()
      end
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindBuffStatus:getCurrentKeyCode()) then
        AccelKey_BuffStatus()
      end
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindPlayerList:getCurrentKeyCode()) and AccountManager:getMultiPlayer() ~= 0 then
        AccelKey_PlayerList()
      end
      local curkeyCode = GameSettingsMgr.keyBindChat:getCurrentKeyCode()
      if curkeyCode == 191 and pcCtrl:GetKeyDown(curkeyCode) then
        AccelKey_Chat()
      elseif curkeyCode ~= 191 and pcCtrl:GetKeyDown(curkeyCode) then
        AccelKey_Chat()
      end
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindModelLib:getCurrentKeyCode()) then
        AccelKey_ModelLib()
      end
      if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindDevTool:getCurrentKeyCode()) then
        AccelKey_DeveloperModeSet()
      end
    end
    if PlatformUtility:isDevBuild() then
      if pcCtrl:GetKeyDown(117) then
        LuaPlayerInputHelper.CurPlayerIndex = LuaPlayerInputHelper.CurPlayerIndex + 1
        if LuaPlayerInputHelper.CurPlayerIndex > 10 then
          LuaPlayerInputHelper.CurPlayerIndex = 1
        end
        local playerIndex = CurMainPlayer:composePlayerIndex(LuaPlayerInputHelper.CurPlayerIndex, CurMainPlayer:getBody():getGeniusLv(), CurMainPlayer:getBody():getSkinID())
        CurMainPlayer:changePlayerModel(playerIndex)
      end
      if PlatformUtility:isDebugRender() and pcCtrl:GetKeyDown(118) then
        InputHelper:debugRender()
      end
      if pcCtrl:GetKeyDown(119) then
        AccountManager:setGMMode(true)
        DebugMgr:toggleRenderInfo()
        local curGame = tolua.cast(ClientGameMgr:getCurGame(), "SurviveGame")
        if curGame then
          curGame.m_OpenCmd = true
        end
        return
      end
      if pcCtrl:GetKeyDown(118) then
        DebugMgr:toggleDebugMenu()
      end
      if pcCtrl:GetKeyDown(97) then
        InputHelper:SwitchChannelEngine()
      end
      if pcCtrl:GetKeyDown(98) then
        InputHelper:SwitchChannelWheel()
      end
    end
    if ActorComponentCallModule(CurMainPlayer, "RiddenComponent", "isVehicleController") then
      local vehicle = CurMainPlayer:getDrivingVehicle()
      if vehicle then
        if vehicle:getEngineNum() > 0 and vehicle:hasFuel() then
          if pcCtrl:GetKeyDown(WorldMgr.m_SurviveGameConfig.vehicleconfig.forward_key) then
            CurMainPlayer:getVehicleControlInputs():setAccelKeyPressed(true)
          end
          if pcCtrl:GetKeyUp(gWorldMgr.m_SurviveGameConfig.vehicleconfig.forward_key) then
            CurMainPlayer:getVehicleControlInputs():setAccelKeyPressed(false)
          end
          if pcCtrl:GetKeyDown(WorldMgr.m_SurviveGameConfig.vehicleconfig.backward_key) then
            CurMainPlayer:getVehicleControlInputs():setBrakeKeyPressed(true)
          end
          if pcCtrl:GetKeyUp(WorldMgr.m_SurviveGameConfig.vehicleconfig.backward_key) then
            CurMainPlayer:getVehicleControlInputs():setBrakeKeyPressed(false)
          end
        else
          CurMainPlayer:getVehicleControlInputs():setAccelKeyPressed(false)
          CurMainPlayer:getVehicleControlInputs():setBrakeKeyPressed(false)
        end
        if vehicle:getSteeringSwitch() == true then
          if pcCtrl:GetKeyDown(WorldMgr.m_SurviveGameConfig.vehicleconfig.left_key) then
            CurMainPlayer:getVehicleControlInputs():setSteerLeftKeyPressed(true)
          end
          if pcCtrl:GetKeyUp(WorldMgr.m_SurviveGameConfig.vehicleconfig.left_key) then
            CurMainPlayer:getVehicleControlInputs():setSteerLeftKeyPressed(false)
          end
          if pcCtrl:GetKeyDown(WorldMgr.m_SurviveGameConfig.vehicleconfig.right_key) then
            CurMainPlayer:getVehicleControlInputs():setSteerRightKeyPressed(true)
          end
          if pcCtrl:GetKeyUp(WorldMgr.m_SurviveGameConfig.vehicleconfig.right_key) then
            CurMainPlayer:getVehicleControlInputs():setSteerRightKeyPressed(false)
          end
        end
        if pcCtrl:GetKeyDown(WorldMgr.m_SurviveGameConfig.vehicleconfig.reset_key) then
          vehicle:reset()
        end
      end
    end
    if pcCtrl:GetKeyDown(192) then
      local newSightMode = pcCtrl:isSightMode() and 0 or 1
      pcCtrl:setSightModel(newSightMode)
      if ClientGameMgr:getCurGame():isInGame() then
        AccelKey_OEM_3()
        local curGame = tolua.cast(ClientGameMgr:getCurGame(), "SurviveGame")
        if curGame then
          curGame:ResetOperateState()
        end
        if not AccountManager:getNoviceGuideState("guidekey") then
          AccountManager:setNoviceGuideState("guidekey", true)
          GuideKey_Finish()
        end
      end
    end
    if pcCtrl:GetKeyDown(121) then
      AccelKey_ScreenShot()
    end
    if pcCtrl:GetKeyDown(112) then
      AccelKey_F1()
      if not AccountManager:getNoviceGuideState("guidekey") then
        AccountManager:setNoviceGuideState("guidekey", true)
        GuideKey_Finish()
      end
    end
    if pcCtrl:GetKeyDown(114) then
      AccelKey_F3()
    end
    if pcCtrl:GetKeyDown(113) then
      AccelKey_F2()
    end
    if pcCtrl:GetKeyDown(120) then
      AccelKey_HideUIToggle()
      if ClientGameMgr:getCurGame():isInGame() then
        local curGame = tolua.cast(ClientGameMgr:getCurGame(), "SurviveGame")
        if curGame then
          curGame:ResetOperateState()
        end
      end
    end
    if pcCtrl:GetKeyDown(116) then
      if CurMainPlayer:getGunLogical():getZoom() then
        CurMainPlayer:getGunLogical():setZoom(false)
      end
      local rulemgr = WorldMgr:getBaseSettingManager()
      if not CurMainPlayer:isSittingInStarStationCabin() and not CurMainPlayer:isShapeShift() and (not WorldMgr:isGameMakerRunMode() or rulemgr and (rulemgr:getRuleOptionVal(GMRULE_CAMERA) < 3 or 8 == rulemgr:getRuleOptionVal(GMRULE_CAMERA) or 10 == rulemgr:getRuleOptionVal(GMRULE_CAMERA) or 11 == rulemgr:getRuleOptionVal(GMRULE_CAMERA)) and not rulemgr:isLockViewMode()) then
        local mode = (CurMainPlayer:getViewMode() + 1) % CurMainPlayer:getViewModeNum()
        CurMainPlayer:setViewMode(mode)
        if mode < 4 then
          GetIWorldConfig():setGameData("view", mode + 1)
        end
      else
        GameEventQue:postInfoTips(4897)
      end
    end
    if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindMicroPhone:getCurrentKeyCode()) and AccountManager:getMultiPlayer() > 0 then
      AccelKey_MicSwitch()
    end
    if pcCtrl:GetKeyDown(GameSettingsMgr.keyBindVolume:getCurrentKeyCode()) and AccountManager:getMultiPlayer() > 0 then
      AccelKey_SpeakerSwitch()
    end
    if pcCtrl:GetKeyDown(85) then
      local isOuterChecker = AccountManager:IsCurrentUserOuterChecker()
      if isOuterChecker then
        if LuaPalyerInputHelper.SpeedUpTimes >= LuaPalyerInputHelper.MAX_SPEEDUP_TIMES then
          LuaPalyerInputHelper.SpeedUpTimes = 1
        else
          LuaPalyerInputHelper.SpeedUpTimes = LuaPalyerInputHelper.SpeedUpTimes + 1
        end
        CurMainPlayer:setSpeedUpTimes(LuaPalyerInputHelper.SpeedUpTimes)
      end
    end
    if PlatformUtility:isTestScriptCamera() then
      if pcCtrl:GetKeyDown(187) then
        CameraMgr:addScriptCamera("test")
        CameraMgr:changeScriptCamera("test")
      end
      if pcCtrl:GetKeyDown(9) and CameraMgr:getSpCameraCount() then
        LuaPlayerInputHelper.testCameraCounter = LuaPlayerInputHelper.testCameraCounter % CameraMgr:getSpCameraCount()
        local tmpName = "testcamera" .. testCameraCounter
        CameraMgr:changeScriptCamera(tmpName)
        LuaPlayerInputHelper.testCameraCounter = LuaPlayerInputHelper.testCameraCounter + 1
      end
      if pcCtrl:GetKeyDown(75) then
        CameraMgr:changeMainGameCamera()
      end
    end
    if ClientGameMgr:getCurGame():isOperateUI() or not CurMainPlayer.m_EnableInput then
      inputInfo.leftClickDown = false
      inputInfo.rightClickDown = false
      inputInfo.leftClick = false
      inputInfo.rightClick = false
      inputInfo.leftClickUp = false
      inputInfo.rightClickUp = false
      inputInfo.sneak = false
      inputInfo.dropItem = false
      inputInfo.jump = false
      inputInfo.triggerJump = false
      inputInfo.jumpRelease = false
      inputInfo.moveForward = 0
      inputInfo.moveStrafe = 0
    end
    if not CurMainPlayer.m_EnableMoveInput then
      inputInfo.moveForward = 0
      inputInfo.moveStrafe = 0
    end
    if not CurMainPlayer.m_EnableActionInput then
      inputInfo.leftClickDown = false
      inputInfo.rightClickDown = false
      inputInfo.leftClick = false
      inputInfo.rightClick = false
      inputInfo.leftClickUp = false
      inputInfo.rightClickUp = false
    end
    if not pcCtrl:isSightMode() then
      inputInfo.leftClickDown = false
      inputInfo.rightClickDown = false
      inputInfo.leftClick = false
      inputInfo.rightClick = false
      inputInfo.leftClickUp = false
      inputInfo.rightClickUp = true
    end
    inputInfo.useActionEnd = inputInfo.rightClickUp
  end
  if ClientGameMgr:getCurGame():isOperateUI() then
    inputInfo.useActionEnd = true
  end
end

_G.LuaPlayerInputHelper = SandboxClass.LuaPlayerInputHelper:new()
