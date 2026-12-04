local cmdWaitPageClose = ClassEx("cmdWaitPageClose", ClassList.cmdBase)

function cmdWaitPageClose:onInit()
end

function cmdWaitPageClose:onEnter()
  self.mPageName = self.mParam.pageName
  GetInst("eventMgr"):register(GameEnum.eEvent.ePageClose, self.onPageClose, self)
end

function cmdWaitPageClose:onExit()
  GetInst("eventMgr"):unRegister(GameEnum.eEvent.ePageClose, self.onPageClose, self)
end

function cmdWaitPageClose:onPageClose(eventName, param)
  if param.pageName == self.mPageName or param.pageName == GameEnum.eConstant.eForceEndCmdWaitPageFlag then
    self:endSelf()
    return
  end
  if self.mPageName == "StrongPopup" and not GetInst("UIManager"):GetOpenCtrl("StrongPopup") then
    threadpool:delay(strongPopQueueCfg.pageCd, function()
      self:endSelf()
    end)
    return
  end
end
