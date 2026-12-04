local cmdJumpCommon = ClassEx("cmdJumpCommon", ClassList.cmdBase)

function cmdJumpCommon:onInit()
end

function cmdJumpCommon:onEnter()
  GetInst("jumpMgr"):skipAnyGuide()
  self.mParam.callBack(self.mParam.param)
  self:endSelf()
end
