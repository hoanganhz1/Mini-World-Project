local VisualCodeCmdArrangePlaceBlock = ClassEx("VisualCodeCmdArrangePlaceBlock", ClassList.VisualCodeCmdBase)

function VisualCodeCmdArrangePlaceBlock:Init(param)
  if not param or not param.typ then
    print("VisualCodeCmdArrangePlaceBlock.param:Error")
  end
  self._cmdData = param
end

function VisualCodeCmdArrangePlaceBlock:Execute()
  self.super.Execute(self)
  if not GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    return
  end
  if not self._cmdData.info or not self._cmdData.info.luaBlock then
    return
  end
  local luaBlock = self._cmdData.info.luaBlock
  if luaBlock then
    self._cmdData.oldIdx = GetInst("VisualCodeArrangeWorkSpace"):GetBlockIdx(luaBlock.id)
  end
  GetInst("VisualCodeArrangeWorkSpace"):PlaceBlockData(self._cmdData.info)
end

function VisualCodeCmdArrangePlaceBlock:Revoke()
  self.super.Execute(self)
  if not GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    return
  end
  if not self._cmdData.info or not self._cmdData.info.luaBlock then
    return
  end
  GetInst("VisualCodeArrangeWorkSpace"):PlaceBlockDataRevert(self._cmdData, self._cmdData.oldIdx)
  GetInst("VisualCodeArrangeWorkSpace"):RefreshAllEventBlocks()
end
