local cmdJumpStrongPopup = ClassEx("cmdJumpStrongPopup", ClassList.cmdBase)

function cmdJumpStrongPopup:onInit()
end

function cmdJumpStrongPopup:onEnter()
  logForTestServer("binks StrongPopup cmdJumpStrongPopup:onEnter")
  self.mParam.callBack(self.mParam.param)
  self:endSelf()
end

function cmdJumpStrongPopup:onExit()
end
