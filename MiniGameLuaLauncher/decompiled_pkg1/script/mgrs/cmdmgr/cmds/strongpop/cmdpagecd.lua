local cmdPageCD = ClassEx("cmdPageCD", ClassList.cmdBase)

function cmdPageCD:onInit()
end

function cmdPageCD:onEnter()
  self:onWaitComplete()
end

function cmdPageCD:onWaitComplete()
  if self.currentState == cmdState.onExit then
    return
  end
  if not strongPopCheckCanPop:CheckPageCDNext() then
    GetInst("jumpMgr"):stopRuningQueue()
  else
    self:endSelf()
    strongPopQueueSet:AddInfo()
  end
end
