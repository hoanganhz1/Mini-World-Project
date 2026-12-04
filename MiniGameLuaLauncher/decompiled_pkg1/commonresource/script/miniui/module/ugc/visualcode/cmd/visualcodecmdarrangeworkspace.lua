local VisualCodeCmdArrangeWorkSpace = ClassEx("VisualCodeCmdArrangeWorkSpace", ClassList.VisualCodeCmdBase)

function VisualCodeCmdArrangeWorkSpace:Init(param)
  if not param.id or not param.typ then
    print("VisualCodeCmdArrangeWorkSpace.param:Warning")
  end
  self._cmdData = param
end

function VisualCodeCmdArrangeWorkSpace:Execute()
  self.super.Execute(self)
  if not GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    return
  end
  if not (self._cmdData and self._cmdData.cmdMG) or not self._cmdData.cmdList then
    return
  end
  GetInst("VisualCodeArrangeWorkSpace"):ArrangeWorkSpace(self._cmdData.cmdMG, self._cmdData.cmdList, self._cmdData.forceNormalBlocks)
end

function VisualCodeCmdArrangeWorkSpace:Revoke()
  self.super.Execute(self)
  if not GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    return
  end
  GetInst("VisualCodeArrangeWorkSpace"):ArrangeWorkSpaceRevert(self._cmdData.forceNormalBlocks)
end
