local VisualCodeCmdArrangeCopyBlock = ClassEx("VisualCodeCmdArrangeCopyBlock", ClassList.VisualCodeCmdBase)

function VisualCodeCmdArrangeCopyBlock:Init(param)
  if not param.id or not param.typ then
    print("VisualCodeCmdArrangeCopyBlock.param")
  end
  self._cmdData = param
end

function VisualCodeCmdArrangeCopyBlock:Execute()
  self.super.Execute(self)
  if not GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    return
  end
  if not self._cmdData or not self._cmdData.id then
    return
  end
  GetInst("VisualCodeArrangeWorkSpace"):CopyBlock(self._cmdData.id, self._cmdData.beforeId)
end

function VisualCodeCmdArrangeCopyBlock:Revoke()
  self.super.Execute(self)
  if not GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    return
  end
  if not self._cmdData or not self._cmdData.id then
    return
  end
  local Mainworkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local vcBlock = Mainworkspace:GetBlockById(self._cmdData.id)
  if not vcBlock then
    return
  end
  local blockType = vcBlock.blockType
  if blockType ~= VSBlockType.Event and blockType ~= VSBlockType.Function and blockType ~= VSBlockType.TriggerBlock then
    return
  end
  GetInst("VisualCodeArrangeWorkSpace"):RefreshAllEventBlocks()
end
