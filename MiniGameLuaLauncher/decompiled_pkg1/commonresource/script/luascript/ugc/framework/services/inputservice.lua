local InputService = {}
local _inputBeganCon, _inputEndedCon, _keyCodeEvent

function InputService.Init()
  local mode = WorldMgr:getGameMode()
  if mode == WorldType.OWTYPE_GAMEMAKER or Sandbox.game.UserInputService == nil then
    return
  end
  _keyCodeEvent = {}
  
  local function inputEven(inputObj, bGameProcessd)
    if inputObj.UserInputType == Sandbox.Enum.UserInputType.Keyboard.Value and _keyCodeEvent and _keyCodeEvent[inputObj.KeyCode] then
      _keyCodeEvent[inputObj.KeyCode](inputObj.UserInputState == 0)
      return true
    end
    return false
  end
  
  _inputBeganCon = Sandbox.game.UserInputService.InputBegan:Connect(inputEven)
  _inputEndedCon = Sandbox.game.UserInputService.InputEnded:Connect(inputEven)
end

function InputService.OnDestroy()
  _keyCodeEvent = nil
  if _inputBeganCon then
    _inputBeganCon:Disconnect()
    _inputBeganCon = nil
  end
  if _inputEndedCon then
    _inputEndedCon:Disconnect()
    _inputEndedCon = nil
  end
end

function InputService.AddEvent(keyCode, fn)
  if _keyCodeEvent == nil then
    InputService.Init()
  end
  if keyCode and fn then
    _keyCodeEvent[keyCode] = fn
  end
end

function InputService.RemoveEvent(keyCode)
  if _keyCodeEvent and keyCode then
    _keyCodeEvent[keyCode] = nil
  end
end

return InputService
