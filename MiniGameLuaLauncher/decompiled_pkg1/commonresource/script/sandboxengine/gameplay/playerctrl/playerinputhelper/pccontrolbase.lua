PCControlLuaBase = ClassNative("PCControlLuaBase", function()
  return PCControlLua:new()
end)
local __private = {}

function PCControlLuaBase:ctor()
  __private.autoBindCallBack(self)
end

function PCControlLuaBase:ResetKeyCallBack(pContent)
  local param = pContent:GetParamData()
  self:ResetKeyBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:ResetAllInputCallBack(pContent)
  local param = pContent:GetParamData()
  self:ResetAllInputBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:GetMouseButtonCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:GetMouseButtonBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PCControlLuaBase:GetMouseButtonUpCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:GetMouseButtonUpBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PCControlLuaBase:GetMouseButtonDownCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:GetMouseButtonDownBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PCControlLuaBase:onInputEventCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:onInputEventBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PCControlLuaBase:renderUICallBack(pContent)
  local param = pContent:GetParamData()
  self:renderUIBase(param.hideui, param.cursorhandle)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:tickCallBack(pContent)
  local param = pContent:GetParamData()
  self:tickBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:updateCallBack(pContent)
  local param = pContent:GetParamData()
  self:updateBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:setSensitivityCallBack(pContent)
  local param = pContent:GetParamData()
  self:setSensitivityBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:setSensitivity2CallBack(pContent)
  local param = pContent:GetParamData()
  self:setSensitivity2Base(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:setReversalYCallBack(pContent)
  local param = pContent:GetParamData()
  self:setReversalYBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:setSightModelCallBack(pContent)
  local param = pContent:GetParamData()
  self:setSightModelBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:showOperateUICallBack(pContent)
  local param = pContent:GetParamData()
  self:showOperateUIBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:getOperateUIStateCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getOperateUIStateBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PCControlLuaBase:addBeforeDirCallBack(pContent)
  local param = pContent:GetParamData()
  self:addBeforeDirBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:isLockCameraCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:isLockCameraBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PCControlLuaBase:canOnclickCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:canOnclickBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PCControlLuaBase:canPunchCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:canPunchBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PCControlLuaBase:setAccumulatorStateCallBack(pContent)
  local param = pContent:GetParamData()
  self:setAccumulatorStateBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:showUseBtnCallBack(pContent)
  local param = pContent:GetParamData()
  self:showUseBtnBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:isSightModeCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:isSightModeBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PCControlLuaBase:triggerHeadshotTipCallBack(pContent)
  local param = pContent:GetParamData()
  self:triggerHeadshotTipBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:triggerNormalshotTipCallBack(pContent)
  local param = pContent:GetParamData()
  self:triggerNormalshotTipBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:GetAxisCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:GetAxisBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function PCControlLuaBase:getSensitivityCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getSensitivityBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function PCControlLuaBase:setBasketBallLockStateCallBack(pContent)
  local param = pContent:GetParamData()
  self:setBasketBallLockStateBase(param.state, param.wx, param.wy)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:setTriggerKeysCallBack(pContent)
  local param = pContent:GetParamData()
  self:setTriggerKeysBase(param.vkey, param.ktype)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:setAllKeyStateCallBack(pContent)
  local param = pContent:GetParamData()
  self:setAllKeyStateBase(param.isLock)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function PCControlLuaBase:setAppointKeyStateCallBack(pContent)
  local param = pContent:GetParamData()
  self:setAppointKeyStateBase(param.isLock, param.vkey)
  local auto_result = MNSandbox.SandboxResult(self, true)
  return auto_result
end

function __private:autoBindCallBack()
  local schedulerName = {
    "ResetKey",
    "ResetAllInput",
    "GetMouseButton",
    "GetMouseButtonUp",
    "GetMouseButtonDown",
    "onInputEvent",
    "renderUI",
    "tick",
    "update",
    "setSensitivity",
    "setSensitivity2",
    "setReversalY",
    "setSightModel",
    "showOperateUI",
    "getOperateUIState",
    "addBeforeDir",
    "isLockCamera",
    "canOnclick",
    "canPunch",
    "setAccumulatorState",
    "showUseBtn",
    "isSightMode",
    "triggerHeadshotTip",
    "triggerNormalshotTip",
    "GetAxis",
    "getSensitivity",
    "setBasketBallLockState",
    "setTriggerKeys",
    "setAllKeyState",
    "setAppointKeyState"
  }
  for k, v in pairs(schedulerName) do
    local __callfuncName = v .. "CallBack"
    if self[__callfuncName] and type(self[__callfuncName]) == "function" then
      SandboxLua.eventDispatcher:CreateEvent(self, v)
      SandboxLua.eventDispatcher:SubscribeEvent(self, v, self, function(pContent)
        return self[__callfuncName](self, pContent)
      end)
    else
      error("PCControlLua not find callback function" .. v)
    end
  end
end
