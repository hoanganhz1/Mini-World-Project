TouchControlLuaBase = ClassNative("TouchControlLuaBase", function()
  return TouchControlLua:new()
end)
local __private = {}

function TouchControlLuaBase:ctor()
  __private.autoBindCallBack(self)
end

function TouchControlLuaBase:RotateCameraCallBack(pContent)
  local param = pContent:GetParamData()
  self:RotateCameraBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:onInputEventCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:onInputEventBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function TouchControlLuaBase:renderUICallBack(pContent)
  local param = pContent:GetParamData()
  self:renderUIBase(param.hideui, param.cursorhandle)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:renderNoviceUIEffectCallBack(pContent)
  local param = pContent:GetParamData()
  self:renderNoviceUIEffectBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:tickCallBack(pContent)
  local param = pContent:GetParamData()
  self:tickBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:updateCallBack(pContent)
  local param = pContent:GetParamData()
  self:updateBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:setSensitivityCallBack(pContent)
  local param = pContent:GetParamData()
  self:setSensitivityBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:setSensitivity2CallBack(pContent)
  local param = pContent:GetParamData()
  self:setSensitivity2Base(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:setReversalYCallBack(pContent)
  local param = pContent:GetParamData()
  self:setReversalYBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:setSightModelCallBack(pContent)
  local param = pContent:GetParamData()
  self:setSightModelBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:setRockerControlCallBack(pContent)
  local param = pContent:GetParamData()
  self:setRockerControlBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:showOperateUICallBack(pContent)
  local param = pContent:GetParamData()
  self:showOperateUIBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:getOperateUIStateCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getOperateUIStateBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function TouchControlLuaBase:IsInControlCallBack(pContent)
  local param = pContent:GetParamData()
  local ret, direction = self:IsInControlBase(param.x, param.y, param.direction)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("direction", direction)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function TouchControlLuaBase:addBeforeDirCallBack(pContent)
  local param = pContent:GetParamData()
  self:addBeforeDirBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:isShowRockerCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:isShowRockerBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function TouchControlLuaBase:isLockCameraCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:isLockCameraBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function TouchControlLuaBase:IsInLeftOrRightCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:IsInLeftOrRightBase(param.x, param.y, param.scale)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function TouchControlLuaBase:canOnclickCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:canOnclickBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function TouchControlLuaBase:canPunchCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:canPunchBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function TouchControlLuaBase:isRockerModeCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:isRockerModeBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function TouchControlLuaBase:setAccumulatorStateCallBack(pContent)
  local param = pContent:GetParamData()
  self:setAccumulatorStateBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:triggerHeadshotTipCallBack(pContent)
  local param = pContent:GetParamData()
  self:triggerHeadshotTipBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:triggerNormalshotTipCallBack(pContent)
  local param = pContent:GetParamData()
  self:triggerNormalshotTipBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:getShootPositionCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getShootPositionBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function TouchControlLuaBase:showUseBtnCallBack(pContent)
  local param = pContent:GetParamData()
  self:showUseBtnBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:showGunBtnsCallBack(pContent)
  local param = pContent:GetParamData()
  self:showGunBtnsBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:showBallUseBtnCallBack(pContent)
  local param = pContent:GetParamData()
  self:showBallUseBtnBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:showBasketBallUseBtnCallBack(pContent)
  local param = pContent:GetParamData()
  self:showBasketBallUseBtnBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:showCrosshairCallBack(pContent)
  local param = pContent:GetParamData()
  self:showCrosshairBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:isSightModeCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:isSightModeBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function TouchControlLuaBase:GetAxisCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:GetAxisBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function TouchControlLuaBase:ResetKeyCallBack(pContent)
  local param = pContent:GetParamData()
  self:ResetKeyBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:ResetAllInputCallBack(pContent)
  local param = pContent:GetParamData()
  self:ResetAllInputBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:GetRockerTouchDyCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:GetRockerTouchDyBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function TouchControlLuaBase:renderDigProgressCallBack(pContent)
  local param = pContent:GetParamData()
  self:renderDigProgressBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:getSensitivityCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getSensitivityBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function TouchControlLuaBase:setVehicleControlUICallBack(pContent)
  local param = pContent:GetParamData()
  self:setVehicleControlUIBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:setBasketBallLockStateCallBack(pContent)
  local param = pContent:GetParamData()
  self:setBasketBallLockStateBase(param.state, param.wx, param.wy)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:renderOverheatProgressCallBack(pContent)
  local param = pContent:GetParamData()
  self:renderOverheatProgressBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function TouchControlLuaBase:setTriggerKeysCallBack(pContent)
  local param = pContent:GetParamData()
  self:setTriggerKeysBase(param.vkey, param.ktype)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function __private:autoBindCallBack()
  local schedulerName = {
    "RotateCamera",
    "onInputEvent",
    "renderUI",
    "renderNoviceUIEffect",
    "tick",
    "update",
    "setSensitivity",
    "setSensitivity2",
    "setReversalY",
    "setSightModel",
    "setRockerControl",
    "showOperateUI",
    "getOperateUIState",
    "IsInControl",
    "addBeforeDir",
    "isShowRocker",
    "isLockCamera",
    "IsInLeftOrRight",
    "canOnclick",
    "canPunch",
    "isRockerMode",
    "setAccumulatorState",
    "triggerHeadshotTip",
    "triggerNormalshotTip",
    "getShootPosition",
    "showUseBtn",
    "showGunBtns",
    "showBallUseBtn",
    "showBasketBallUseBtn",
    "showCrosshair",
    "isSightMode",
    "GetAxis",
    "ResetKey",
    "ResetAllInput",
    "GetRockerTouchDy",
    "renderDigProgress",
    "getSensitivity",
    "setVehicleControlUI",
    "setBasketBallLockState",
    "renderOverheatProgress",
    "setTriggerKeys"
  }
  for k, v in pairs(schedulerName) do
    local __callfuncName = v .. "CallBack"
    if self[__callfuncName] and type(self[__callfuncName]) == "function" then
      SandboxLua.eventDispatcher:CreateEvent(self, v)
      SandboxLua.eventDispatcher:SubscribeEvent(self, v, self, function(pContent)
        return self[__callfuncName](self, pContent)
      end)
    else
      error("TouchControlLua not find callback function" .. v)
    end
  end
end
