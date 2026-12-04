local cmdJumpNewerTask = ClassEx("cmdJumpNewerTask", ClassList.cmdBase)

function cmdJumpNewerTask:onInit()
end

function cmdJumpNewerTask:onEnter()
  CheckNewNoviceTask()
  self:endSelf()
end

function cmdJumpNewerTask:onExit()
end

function cmdJumpNewerTask:onReceiveComplete(eventName, param)
  self:endSelf()
end
