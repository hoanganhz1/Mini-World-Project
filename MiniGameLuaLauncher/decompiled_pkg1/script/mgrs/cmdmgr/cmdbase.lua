local cmdBase = ClassEx("cmdBase")
cmdState = {
  onCreate = "onCreate",
  onInit = "onInit",
  onEnter = "onEnter",
  onExit = "onExit"
}

function cmdBase:Init(param)
  self.mParam = param
  self.currentState = cmdState.onCreate
end

function cmdBase:onInit()
  self.currentState = cmdState.onInit
end

function cmdBase:onEnter()
  self.currentState = cmdState.onEnter
end

function cmdBase:onExit()
  self.currentState = cmdState.onExit
end

function cmdBase:registerMsg()
end

function cmdBase:unResgiterMsg()
end

function cmdBase:endSelf()
  self.mCmdMgr:runNextCmd()
end
