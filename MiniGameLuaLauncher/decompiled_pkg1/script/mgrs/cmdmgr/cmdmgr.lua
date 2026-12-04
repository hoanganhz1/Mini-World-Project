local cmdMgr = ClassEx("cmdMgr")
local eRunType = {
  eNormal = 0,
  eReverse = 1,
  eForever = 2,
  eRunOnlyOne = 3
}
local Const_MaxRepeatTime = 99999999999999

function cmdMgr:Init()
  self.mRunType = eRunType.eNormal
  self.mRuningCmd = nil
  self.mCmdArray = {}
  self.mEndCallBack = nil
  self.mCmdIndex = 0
  self.mNowRepeatTime = 0
  self.mMaxRepeatTimes = 0
end

function cmdMgr:run(endCall)
  MiniLog("cmdMgr invoke run cmd array length is", #self.mCmdArray)
  for index, value in ipairs(self.mCmdArray) do
    MiniLog("cmdMgr invoke run cmd array content is", value.className)
  end
  if self.mRuningCmd then
    return
  end
  MiniLog("self.mRuningCmd is nil")
  self.mRunType = eRunType.eNormal
  self.mEndCallBack = endCall
  self:_onRun()
end

function cmdMgr:runReverse(endCall)
  if self.mRuningCmd then
    return
  end
  self.mRunType = eRunType.eReverse
  self.mEndCallBack = endCall
  self:_onRun()
end

function cmdMgr:runRepeat(times, endCall)
  if self.mRuningCmd then
    return
  end
  if times == nil then
    times = Const_MaxRepeatTime
  end
  self.mMaxRepeatTimes = times
  self.mRunType = eRunType.eForever
  self.mCmdIndex = 1
  self.mEndCallBack = endCall
  self:_onRun()
end

function cmdMgr:runOnlyOne()
  if self.mRuningCmd then
    return
  end
  self.mRunType = eRunType.eRunOnlyOne
  self:_onRun()
end

function cmdMgr:stop()
  self:_onStop(false)
end

function cmdMgr:pushCmd(cmd)
  if self.mCmdArray == nil then
    self.mCmdArray = {}
  end
  cmd.mCmdMgr = self
  table.insert(self.mCmdArray, cmd)
end

function cmdMgr:insertCmd(cmd, index)
  index = index or 1
  if self.mCmdArray == nil then
    self.mCmdArray = {}
  end
  cmd.mCmdMgr = self
  table.insert(self.mCmdArray, index, cmd)
end

function cmdMgr:isRuning()
  if self.mRuningCmd then
    return true
  end
  return false
end

function cmdMgr:getCmdCount()
  if self.mCmdArray then
    return #self.mCmdArray
  end
  return 0
end

function cmdMgr:_onRun()
  if self.mCmdArray and #self.mCmdArray > 0 then
    if self.mRunType == eRunType.eNormal then
      self.mRuningCmd = self.mCmdArray[1]
      table.remove(self.mCmdArray, 1)
    elseif self.mRunType == eRunType.eReverse then
      self.mRuningCmd = self.mCmdArray[#self.mCmdArray - 1]
      table.remove(self.mCmdArray, #self.mCmdArray)
    elseif self.mRunType == eRunType.eForever then
      if self.mNowRepeatTime >= self.mMaxRepeatTimes then
        self:_onStop(true)
        return
      end
      self.mRuningCmd = self.mCmdArray[self.mCmdIndex]
      if self.mCmdIndex >= #self.mCmdArray then
        self.mCmdIndex = 1
        self.mNowRepeatTime = self.mNowRepeatTime + 1
      else
        self.mCmdIndex = self.mCmdIndex + 1
      end
    elseif self.mRunType == eRunType.eRunOnlyOne then
      self.mRuningCmd = self.mCmdArray[1]
      table.remove(self.mCmdArray, 1)
    end
    MiniLog("cmdMgr invoke mRuningCmd is", self.mRuningCmd.className)
    self.mRuningCmd:onInit()
    self.mRuningCmd:registerMsg()
    self.mRuningCmd:onEnter()
  end
end

function cmdMgr:_onStop(isRunEnd)
  self.mCmdArray = {}
  if self.mRuningCmd then
    self.mRuningCmd:unResgiterMsg()
    self.mRuningCmd:onExit()
    self.mRuningCmd = nil
  end
  if self.mEndCallBack then
    self.mEndCallBack(isRunEnd)
    self.mEndCallBack = nil
  end
  self.mRunType = eRunType.eNormal
end

function cmdMgr:runNextCmd()
  if self.mRuningCmd then
    self.mRuningCmd:unResgiterMsg()
    self.mRuningCmd:onExit()
    self.mRuningCmd = nil
  end
  if self.mCmdArray and #self.mCmdArray > 0 then
    if self.mRunType ~= eRunType.eRunOnlyOne then
      self:_onRun()
    end
  else
    self:_onStop(true)
  end
end

function cmdMgr:endCurrentCmd()
  if self.mRuningCmd then
    self.mRuningCmd:unResgiterMsg()
    self.mRuningCmd:onExit()
    self.mRuningCmd = nil
  end
  if not self.mCmdArray or not (#self.mCmdArray > 0) then
    self:_onStop(true)
  end
end
