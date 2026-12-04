local cmdJumpFineActivity = ClassEx("cmdJumpFineActivity", ClassList.cmdBase)

function cmdJumpFineActivity:onInit()
  self.super:onInit()
end

function cmdJumpFineActivity:onEnter()
  self.super:onEnter()
  self.mParam.callBack(self.mParam.param)
  if getglobal("SiftFrame"):IsShown() then
    return
  end
  ActivityMainCtrl:Init()
  ActivityMainCtrl:Active(ActivityMainCtrl.def.type.sift, false)
end

function cmdJumpFineActivity:registerMsg()
  self.super:registerMsg()
  GetInst("eventMgr"):register(EnumGameEvent.FineActivityCmdClose, self.endSelf, self)
end

function cmdJumpFineActivity:unResgiterMsg()
  self.super:unResgiterMsg()
  GetInst("eventMgr"):unRegister(EnumGameEvent.FineActivityCmdClose, self.endSelf, self)
end
