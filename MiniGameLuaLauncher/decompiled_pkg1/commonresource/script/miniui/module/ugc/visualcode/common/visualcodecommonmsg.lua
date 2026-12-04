local VisualCodeCommonMsg = ClassEx("VisualCodeCommonMsg")

function VisualCodeCommonMsg:Init()
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function VisualCodeCommonMsg:OnExit()
  self._msgHandler:unregByEventTab(self._EventList)
end

function VisualCodeCommonMsg:EventTab()
  local switch = {
    [VisualCodeDef.msg.PLACE_BLOCK_DATA] = function(eventName, param)
      local cmdMG = GetInst("VisualCodeCmdManager")
      local cmdList = cmdMG:NewCmdBranch()
      local luaBlock = param.luaBlock
      local dragInfo = param.dragInfo
      if dragInfo.isDone then
        return
      end
      print("VisualCodeDef.msg.PLACE_BLOCK_DATA " .. luaBlock:GetId())
      local targetLuaBlock
      if dragInfo.targetLuaBlock then
        targetLuaBlock = dragInfo.targetLuaBlock
        dragInfo.targetBlockId = targetLuaBlock:GetId()
        dragInfo.targetLuaBlock = nil
      end
      local ctrlLuaBlock
      if dragInfo.ctrlLuaBlock then
        ctrlLuaBlock = dragInfo.ctrlLuaBlock
        dragInfo.ctrlBlockId = ctrlLuaBlock:GetId()
        dragInfo.ctrlLuaBlock = nil
      end
      self:PlaySound(dragInfo)
      local blockId = luaBlock:GetId()
      if dragInfo.isNew then
        if dragInfo.baseCfg.id == nil then
          local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
          local vcBlock = MainWorkspace:GetBlockById(blockId)
          if vcBlock then
            dragInfo.baseCfg = vcBlock:ToTable()
          end
        end
        cmdList:AddSubCmd(cmdMG:NewBlock(dragInfo.baseCfg, blockId))
        luaBlock:GetUiNode():retain()
      elseif dragInfo.isPickUp then
        local ret1, ret2 = cmdMG:PickUpBlock(blockId, dragInfo.pickInfo)
        cmdList:AddSubCmd(ret1)
        if ret2 then
          cmdList:AddAndExecteSubCmd(ret2)
        end
        luaBlock:GetUiNode():retain()
        if dragInfo.pickInfo.mergeType == VisualCodeDef.merge.BE_PARAM then
          local block = GetInst("VisualCodeCreater"):GetLuaNode(dragInfo.pickInfo.targetBlockId)
          if block and block.setDataCallback then
            local cmds = block.setDataCallback(luaBlock:GetCfg())
            if cmds then
              for _, cmd in ipairs(cmds) do
                cmdList:AddAndExecteSubCmd(cmd)
              end
            end
          end
        end
      end
      local targetId = dragInfo.targetBlockId
      local stageLayerPos = dragInfo.stageLayerPos
      if dragInfo.mergeType == VisualCodeDef.merge.BE_DELETE then
        local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
        local vcBlock = MainWorkspace:GetBlockById(blockId)
        if vcBlock and vcBlock:GetCreateComments() then
          local pos = vcBlock:GetCommentsPosition()
          local size = vcBlock:GetCommentsSize()
          local luaBlock = GetInst("VisualCodeCreater"):GetLuaNode(blockId)
          local cmdData = {
            id = blockId,
            typ = VisualCodeDef.CommentsType.blockComments,
            status = vcBlock:GetCommentsStatus(),
            text = vcBlock:GetBlockComments(),
            x = pos.x,
            y = pos.y,
            width = size.width,
            height = size.height,
            blockType = luaBlock:GetBlockType()
          }
          cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdDelComments.new(cmdData))
          cmdList:AddAndExecteSubCmd(cmdMG:BeDelete(blockId))
        else
          cmdList:AddAndExecteSubCmd(cmdMG:BeDelete(blockId))
        end
        if dragInfo.isNew then
          return
        end
      elseif dragInfo.mergeType == VisualCodeDef.merge.BE_PRE then
        cmdList:AddAndExecteSubCmd(cmdMG:BePreNode(targetId, blockId, stageLayerPos.x, stageLayerPos.y, ctrlLuaBlock:GetId()))
      elseif dragInfo.mergeType == VisualCodeDef.merge.BE_PARENT then
        cmdList:AddAndExecteSubCmd(cmdMG:BeParent(targetId, blockId, stageLayerPos.x, stageLayerPos.y))
      elseif dragInfo.mergeType == VisualCodeDef.merge.BE_NEXT then
        cmdList:AddAndExecteSubCmd(cmdMG:BeNext(targetId, blockId))
      elseif dragInfo.mergeType == VisualCodeDef.merge.BE_CHILD then
        cmdList:AddAndExecteSubCmd(cmdMG:BeChild(targetId, blockId, dragInfo.extendParam))
      elseif dragInfo.mergeType == VisualCodeDef.merge.BE_TRIGGER_CHILD then
        if dragInfo.triggerRectKey == "nextChildRect" then
          targetId = targetLuaBlock.parent:GetId()
        end
        if dragInfo.groupIdx == VisualCodeDef.triggerGroup.event then
          local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
          local refCfg = MainWorkspace:GetTriggerRefers(blockId) or {}
          for i = 1, #refCfg do
            for j = 1, #refCfg[i].args do
              local paramCfg = MainWorkspace:GetBlockById(refCfg[i].args[j])
              local oldValue = {}
              oldValue.valuetype = paramCfg.valuetype
              oldValue.value = paramCfg.value
              local newParam = {}
              newParam.id = paramCfg.id
              newParam.oldValue = oldValue
              newParam.newValue = {
                valuetype = oldValue.valuetype,
                value = nil
              }
              local cmd = ClassList.VisualCodeCmdSetParam.new(newParam)
              cmdList:AddAndExecteSubCmd(cmd)
            end
          end
        end
        cmdList:AddAndExecteSubCmd(cmdMG:BeTriggerChild(targetId, blockId, dragInfo.groupIdx, dragInfo.childIdx))
      elseif dragInfo.mergeType == VisualCodeDef.merge.BE_PARAM then
        cmdList:AddAndExecteSubCmd(cmdMG:BeParam(targetId, blockId))
        if targetLuaBlock and luaBlock and targetLuaBlock.setDataCallback then
          local cmds = targetLuaBlock.setDataCallback(luaBlock:GetCfg())
          if cmds then
            for _, cmd in ipairs(cmds) do
              cmdList:AddAndExecteSubCmd(cmd)
            end
          end
        end
      else
        cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(blockId, stageLayerPos.x, stageLayerPos.y))
      end
      cmdList:AddAndExecteSubCmd(cmdMG:ArrangeModePlaceBlock(VisualCodeDef.NewBlockType.TOUCHMOVE_BOX_TEMPLATE, param))
      cmdList:Commit()
      if dragInfo and dragInfo.isNew then
        local block = GetInst("VisualCodeCreater"):GetLuaNode(blockId)
        if block and (block:GetBlockType() == VSBlockType.ConditionElse or block:GetBlockType() == VSBlockType.Condition or block:GetBlockType() == VSBlockType.Action or block:GetBlockType() == VSBlockType.Event or block:GetBlockType() == VSBlockType.TriggerBlock) then
          block:OnClick()
        end
      end
      dragInfo.isDone = true
    end
  }
  return switch
end

function VisualCodeCommonMsg:PlaySound(dragInfo)
  if dragInfo.mergeType == nil then
    return
  end
  local mergeType = dragInfo.mergeType
  if mergeType == VisualCodeDef.merge.BE_TRIGGER_CHILD or mergeType == VisualCodeDef.merge.BE_CHILD or mergeType == VisualCodeDef.merge.BE_PARAM or mergeType == VisualCodeDef.merge.BE_NEXT then
    GetMusicManager():PlaySound2D("sounds/misc/code_place.ogg", 1)
  elseif mergeType == VisualCodeDef.merge.BE_DELETE then
    GetMusicManager():PlaySound2D("sounds/misc/code_delete.ogg", 1)
  end
end
