local VisualCodeCmdManager = Class("VisualCodeCmdManager")
local instance

function VisualCodeCmdManager:GetInst()
  if instance == nil then
    instance = ClassList.VisualCodeCmdManager.instance()
  end
  return instance
end

function VisualCodeCmdManager:Init()
  self._cmdTab = {}
  self.curIdx = 0
  self.max_size = 50
end

function VisualCodeCmdManager:InitData()
end

function VisualCodeCmdManager:log(...)
  print(...)
end

function VisualCodeCmdManager:ClearUp()
  self.curIdx = 0
  for index, value in ipairs(self._cmdTab) do
    value:Remove()
  end
  self._cmdTab = {}
end

function VisualCodeCmdManager:AddCmd(cmd)
  if not cmd or not cmd:Enable() then
    return
  end
  if cmd:NotAdd() then
    self:log("VisualCodeCmdManager cmd not add", cmd.className)
    return
  end
  if self.curIdx == self.max_size then
    local firstCmd = self._cmdTab[1]
    self:log("VisualCodeCmdManager cmd Remove", cmd.className)
    firstCmd:Remove()
    table.remove(self._cmdTab, 1)
  else
    if self.curIdx < #self._cmdTab then
      local idx = self.curIdx + 1
      local num = #self._cmdTab
      for index = idx, num do
        self:log("VisualCodeCmdManager cmd Remove", cmd.className)
        self._cmdTab[index]:Remove()
        self._cmdTab[index] = nil
      end
    end
    self.curIdx = self.curIdx + 1
  end
  self._cmdTab[self.curIdx] = cmd
  self:LeftNumUpdate()
end

function VisualCodeCmdManager:AddAndExecuteCmd(cmd)
  if not cmd or not cmd:Enable() then
    return
  end
  self:log("VisualCodeCmdManager cmd Execut", cmd.className)
  local ok, data = pcall(cmd.Execute, cmd)
  if not ok then
    self:log("call fail:", data)
  end
  self:AddCmd(cmd)
end

function VisualCodeCmdManager:Back()
  if self.curIdx == 0 then
    return false
  end
  local curCmd = self._cmdTab[self.curIdx]
  if curCmd then
    self:log("VisualCodeCmdManager cmd Revoke", curCmd.className)
    local ok, data = pcall(curCmd.Revoke, curCmd)
    if not ok then
      self:log("call fail:", data)
    end
    self.curIdx = self.curIdx - 1
    self:LeftNumUpdate()
    return true
  else
    assert(false)
  end
  return false
end

function VisualCodeCmdManager:Forward()
  if self.curIdx >= table.num_pairs(self._cmdTab) then
    return false
  end
  self.curIdx = self.curIdx + 1
  local curCmd = self._cmdTab[self.curIdx]
  if curCmd then
    self:log("VisualCodeCmdManager cmd Execute", curCmd.className)
    local ok, data = pcall(curCmd.Execute, curCmd)
    if not ok then
      self:log("call fail:", data)
    end
    self:LeftNumUpdate()
    return true
  else
    assert(false)
  end
  return false
end

function VisualCodeCmdManager:LeftNumUpdate()
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CMD_LEFT_UPDATE, {
    back = self.curIdx,
    forward = #self._cmdTab - self.curIdx
  })
  self:log("VisualCodeCmdManager cmd left:", self.curIdx, #self._cmdTab - self.curIdx)
end

function VisualCodeCmdManager:ClearBlockCmd()
  self:ClearUp()
  self.curIdx = 0
  self:LeftNumUpdate()
end

function VisualCodeCmdManager:AppendList(tab1, tab2)
  if tab2.Init then
    tab2 = {tab2}
  end
  for _, value in ipairs(tab2) do
    table.insert(tab1, value)
  end
end

function VisualCodeCmdManager:AppendListAndExecute(tab1, tab2)
  if tab2.Init then
    tab2 = {tab2}
  end
  for _, value in ipairs(tab2) do
    value:Execute()
    table.insert(tab1, value)
  end
end

function VisualCodeCmdManager:NewCmdBranch()
  local list = ClassList.VisualCodeCmdList.new()
  return list
end

function VisualCodeCmdManager:NewBlock(cfg, id)
  local addParam = {cfg = cfg, id = id}
  local cmd = ClassList.VisualCodeCmdAddBlock.new(addParam)
  return cmd
end

function VisualCodeCmdManager:PickUpNextNodeBefore(id, pickUpInfo)
  local ret = {}
  local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(id)
  if luaNode.nextNode then
    local oldNextNode = luaNode.nextNode
    local posTab = {
      oldNextNode:GetUiNode():localToGlobal({x = 0, y = 0})
    }
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.TO_STAGELAYER_POS, {tab = posTab})
    if not luaNode.parent and not luaNode.preNode then
      self:AppendList(ret, self:PickUpBlock(oldNextNode:GetId()))
      self:AppendList(ret, self:BeTopBlock(oldNextNode:GetId(), posTab[1].x, posTab[1].y))
    end
  end
  return ret
end

function VisualCodeCmdManager:PickUpNextNodeEnd(id, pickUpInfo)
  local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(id)
  if luaNode.nextNode then
    local ret = {}
    local oldNextNode = luaNode.nextNode
    self:AppendList(ret, self:PickUpBlock(oldNextNode:GetId()))
    if pickUpInfo.mergeType == VisualCodeDef.merge.BE_CHILD then
      self:AppendList(ret, self:BeChild(pickUpInfo.targetBlockId, oldNextNode:GetId(), pickUpInfo.extendParam))
      return ret
    elseif pickUpInfo.mergeType == VisualCodeDef.merge.BE_NEXT then
      self:AppendList(ret, self:BeNext(pickUpInfo.targetBlockId, oldNextNode:GetId()))
      return ret
    end
  end
  return {}
end

function VisualCodeCmdManager:PickUpBlock(id, pickInfo)
  local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(id)
  local pickUpparam = {
    id = id,
    dragInfo = pickInfo or luaNode:PickUpCmdParam()
  }
  local cmd = ClassList.VisualCodeCmdPickUpBlock.new(pickUpparam)
  local excmd
  if pickInfo and pickInfo.foreachgroupnode then
    local parentNode = pickInfo.foreachgroupnode
    if parentNode.cfg and parentNode.cfg.ID == VisualCodeDef.blockUIDef.FOREACH_GROUP then
      local inerid
      if luaNode and luaNode.cfg and luaNode.cfg.ID then
        inerid = luaNode.cfg.ID
      end
      excmd = {}
      local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      local block = MainWorkspace:GetBlockById(parentNode.id)
      local ids = {}
      for i = #block.messages[1].args, 1, -1 do
        if block.messages[1].args[i].name == VCBlockName.ForeachGroupArg and block.messages[1].args[i].id then
          local info = {
            id = block.messages[1].args[i].id,
            name = block.messages[1].args[i].value
          }
          table.insert(ids, info)
        end
      end
      local cmd = ClassList.VisualCodeCmdFunc.new({
        executeFunc = function()
          if parentNode.ReSetForEachGroupMessageBlock then
            parentNode:ReSetForEachGroupMessageBlock(nil)
          end
        end,
        revokeFunc = function(param)
          if parentNode.ReSetForEachGroupMessageBlock then
            parentNode:ReSetForEachGroupMessageBlock(param.paramid, param.ids)
          end
        end,
        revokeParam = {paramid = inerid, ids = ids}
      })
      self:BeRemoveForEachChild(excmd, parentNode.id)
      table.insert(excmd, cmd)
    end
  end
  return cmd, excmd
end

function VisualCodeCmdManager:BeTopBlock(id, posX, posY)
  local placeParam = {
    id = id,
    dragInfo = {
      mergeType = VisualCodeDef.merge.NONE,
      stageLayerPos = {x = posX, y = posY}
    }
  }
  local cmd = ClassList.VisualCodeCmdPlaceBlock.new(placeParam)
  return cmd
end

function VisualCodeCmdManager:BePreNode(targetId, id, posX, posY, endId)
  local ret = {}
  local beTopCmd = self:BeTopBlock(id, posX, posY)
  local pickUpCmd = self:PickUpBlock(targetId)
  local beNextCmd = self:BeNext(endId or id, targetId)
  self:AppendList(ret, beTopCmd)
  self:AppendList(ret, pickUpCmd)
  self:AppendList(ret, beNextCmd)
  return ret
end

function VisualCodeCmdManager:BeNext(targetId, id, ignore)
  local ret = {}
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local targetLuaBlock = GetInst("VisualCodeCreater"):GetLuaNode(targetId)
  local luaBlock = GetInst("VisualCodeCreater"):GetLuaNode(id)
  local oldNextNode = targetLuaBlock.nextNode
  if oldNextNode and luaBlock then
    local oldNextId = oldNextNode:GetId()
    self:AppendList(ret, self:PickUpBlock(oldNextId))
    local beChild = false
    local cfgType = luaBlock:GetBlockType()
    if not ignore and (cfgType == VSBlockType.Condition or cfgType == VSBlockType.ConditionElse) and not luaBlock:GetChildByIdx(1) then
      beChild = true
    end
    if beChild and MainWorkspace:CanBlockPlugToStack(oldNextId, id) then
      self:AppendList(ret, self:BeChild(id, oldNextId, 1))
    else
      local endBlock = luaBlock:GetLinkEnd()
      local endBlockId = endBlock:GetId()
      if MainWorkspace:CanBlockPlugToStack(oldNextId, endBlockId) then
        self:AppendList(ret, self:BeNext(endBlockId, oldNextId))
      else
        local widthDiff = luaBlock:GetSize().width - oldNextNode:GetSize().width
        local root = targetLuaBlock:GetRoot()
        local width = root:GetLinkWidth()
        local pos = root:GetUiNode():localToGlobal({
          x = width + widthDiff,
          y = 0
        })
        local pos1 = oldNextNode:GetUiNode():localToGlobal({x = 0, y = 0})
        local newPos = {
          {
            x = pos.x,
            y = pos1.y
          }
        }
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.TO_STAGELAYER_POS, {tab = newPos})
        self:AppendList(ret, self:BeTopBlock(oldNextId, newPos[1].x, newPos[1].y))
      end
    end
  end
  local param4 = {
    id = id,
    dragInfo = {
      targetBlockId = targetId,
      mergeType = VisualCodeDef.merge.BE_NEXT
    }
  }
  local beNextCmd = ClassList.VisualCodeCmdPlaceBlock.new(param4)
  self:AppendList(ret, beNextCmd)
  return ret
end

function VisualCodeCmdManager:BeChild(targetId, id, childIdx)
  local ret = {}
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local targetLuaBlock = GetInst("VisualCodeCreater"):GetLuaNode(targetId)
  local oldChildNode = targetLuaBlock:GetChildByIdx(childIdx)
  if oldChildNode then
    local oldChildId = oldChildNode:GetId()
    self:AppendList(ret, self:PickUpBlock(oldChildId))
    local luaBlock = GetInst("VisualCodeCreater"):GetLuaNode(id)
    local cfgType = luaBlock:GetBlockType()
    local endBlock = luaBlock:GetLinkEnd()
    local endBlockId = endBlock:GetId()
    local beChild = false
    if (cfgType == VSBlockType.Condition or cfgType == VSBlockType.ConditionElse) and not luaBlock:GetChildByIdx(1) and endBlockId == id then
      beChild = true
    end
    if MainWorkspace:CanBlockPlugToStack(oldChildId, endBlockId) then
      if beChild then
        self:AppendList(ret, self:BeChild(endBlockId, oldChildId, 1))
      else
        self:AppendList(ret, self:BeNext(endBlockId, oldChildId))
      end
    else
      self:AppendList(ret, self:BeTopBlock(oldChildId, 0, 0))
    end
  end
  local param4 = {
    id = id,
    dragInfo = {
      extendParam = childIdx,
      targetBlockId = targetId,
      mergeType = VisualCodeDef.merge.BE_CHILD
    }
  }
  local beChildCmd = ClassList.VisualCodeCmdPlaceBlock.new(param4)
  self:AppendList(ret, beChildCmd)
  return ret
end

function VisualCodeCmdManager:BeParam(targetId, id, removeOld)
  local ret = {}
  local targetLuaBlock = GetInst("VisualCodeCreater"):GetLuaNode(targetId)
  local oldInnerBlock = targetLuaBlock.innerBlock
  if oldInnerBlock then
    local oldInnerBlockId = oldInnerBlock:GetId()
    self:AppendList(ret, self:PickUpBlock(oldInnerBlockId))
    if removeOld then
      self:AppendList(ret, self:BeDelete(oldInnerBlockId))
    else
      local LuaBlock = GetInst("VisualCodeCreater"):GetLuaNode(id)
      local widthDiff = LuaBlock:GetSize().width - oldInnerBlock:GetSize().width
      local root = targetLuaBlock:GetRoot()
      local width = root:GetLinkWidth()
      local pos = root:GetUiNode():localToGlobal({
        x = width + widthDiff,
        y = 0
      })
      local pos1 = oldInnerBlock:GetUiNode():localToGlobal({x = 0, y = 0})
      local newPos = {
        {
          x = pos.x,
          y = pos1.y
        }
      }
      GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.TO_STAGELAYER_POS, {tab = newPos})
      self:AppendList(ret, self:BeTopBlock(oldInnerBlockId, newPos[1].x, newPos[1].y))
    end
  end
  local param4 = {
    id = id,
    dragInfo = {
      targetBlockId = targetId,
      mergeType = VisualCodeDef.merge.BE_PARAM
    }
  }
  local beChildCmd = ClassList.VisualCodeCmdPlaceBlock.new(param4)
  self:AppendList(ret, beChildCmd)
  if targetLuaBlock and targetLuaBlock.owner then
    local parentnode = targetLuaBlock.owner
    if parentnode.cfg and parentnode.cfg.ID == VisualCodeDef.blockUIDef.FOREACH_GROUP then
      local inerid
      local inblock = GetInst("VisualCodeCreater"):GetLuaNode(id)
      if inblock then
        inerid = inblock.cfg.ID
      end
      local oldinerid, ids
      if targetLuaBlock.cfg and targetLuaBlock.cfg.innerBlock then
        oldinerid = targetLuaBlock.cfg.innerBlock.ID
        local param = parentnode.cfg and parentnode.cfg.params and parentnode.cfg.params[1] and parentnode.cfg.params[1].param and parentnode.cfg.params[1].param[1]
        if param then
          ids = {}
          for i = #param, 1, -1 do
            if param[i].name == VCBlockName.ForeachGroupArg then
              local info = {
                id = param[i].id,
                name = param[i].value
              }
              table.insert(ids, info)
            end
          end
        end
      end
      beChildCmd = ClassList.VisualCodeCmdFunc.new({
        executeFunc = function(param)
          if parentnode.ReSetForEachGroupMessageBlock then
            parentnode:ReSetForEachGroupMessageBlock(param.paramid)
          end
        end,
        executeParam = {paramid = inerid},
        revokeFunc = function(param)
          if parentnode.ReSetForEachGroupMessageBlock then
            parentnode:ReSetForEachGroupMessageBlock(param.paramid, param.ids)
          end
        end,
        revokeParam = {paramid = oldinerid, ids = ids}
      })
      self:AppendList(ret, beChildCmd)
      if oldinerid then
        self:BeRemoveForEachChild(ret, parentnode.id)
      end
    end
  end
  return ret
end

function VisualCodeCmdManager:BeParent(targetId, id, posX, posY)
  local ret = {}
  local beTopCmd = self:BeTopBlock(id, posX, posY)
  local pickUpCmd = self:PickUpBlock(targetId)
  local beChildCmd = self:BeChild(id, targetId, 1)
  self:AppendList(ret, beTopCmd)
  self:AppendList(ret, pickUpCmd)
  self:AppendList(ret, beChildCmd)
  return ret
end

function VisualCodeCmdManager:BeDelete(id, isClearAll)
  local ret = {}
  local cfg = {}
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local blockData = MainWorkspace:GetBlockById(id)
  if blockData then
    cfg = blockData:ToTable()
  end
  if not isClearAll and blockData then
    if blockData.blockType == VSBlockType.Function then
      local argids = MainWorkspace:GetReferOfFuncArgDef(id) or {}
      local actionids = MainWorkspace:GetFuncCallRefers(id) or {}
      for _, arg in pairs(argids) do
        local argId = arg.id
        local pickUpInfo = GetInst("VisualCodeCreater"):GetLuaNode(argId):PickUpCmdParam()
        self:AppendListAndExecute(ret, self:PickUpNextNodeBefore(argId, pickUpInfo))
        self:AppendListAndExecute(ret, self:PickUpBlock(argId, pickUpInfo))
        self:AppendListAndExecute(ret, self:PickUpNextNodeEnd(argId, pickUpInfo))
        self:AppendListAndExecute(ret, self:BeDelete(argId))
      end
      for _, actCfg in pairs(actionids) do
        local actId = actCfg.id
        local block = GetInst("VisualCodeCreater"):GetLuaNode(actId)
        if block:GetRoot():GetId() ~= id then
          self:AppendListAndExecute(ret, {
            ClassList.VisualCodeCmdFunc.new({
              executeFunc = function()
                block = GetInst("VisualCodeCreater"):GetLuaNode(actId)
                if block then
                  block:SetSwitchUI(true, true)
                end
              end,
              revokeFunc = function()
                block = GetInst("VisualCodeCreater"):GetLuaNode(actId)
                if block then
                  block:SetSwitchUI(block.cfg.switch)
                end
              end
            })
          })
        end
      end
    elseif blockData.blockType == VSBlockType.TriggerBlock or blockData.blockType == VSBlockType.Event then
      local refCfg = MainWorkspace:GetTriggerRefers(id) or {}
      for i = 1, #refCfg do
        for j = 1, #refCfg[i].args do
          local paramCfg = MainWorkspace:GetBlockById(refCfg[i].args[j])
          local oldValue = {}
          oldValue.valuetype = paramCfg.valuetype
          oldValue.value = paramCfg.value
          local param = {}
          param.id = paramCfg.id
          param.oldValue = oldValue
          param.newValue = {
            valuetype = oldValue.valuetype,
            value = nil
          }
          local cmd = ClassList.VisualCodeCmdSetParam.new(param)
          self:AppendList(ret, cmd)
        end
      end
    end
  end
  local beforeId = MainWorkspace:GetEventTopBlockBeforeId(id)
  local cmd2 = ClassList.VisualCodeCmdRemoveBlock.new({
    id = id,
    cfg = cfg,
    isClearAll = isClearAll,
    beforeId = beforeId
  })
  self:AppendList(ret, cmd2)
  return ret
end

function VisualCodeCmdManager:BeTriggerChild(targetId, id, groupIdx, childIdx)
  local placeParam = {
    id = id,
    dragInfo = {
      groupIdx = groupIdx,
      childIdx = childIdx,
      targetBlockId = targetId,
      mergeType = VisualCodeDef.merge.BE_TRIGGER_CHILD
    }
  }
  local cmd2 = ClassList.VisualCodeCmdPlaceBlock.new(placeParam)
  return cmd2
end

function VisualCodeCmdManager:BeRemoveForEachChild(cmds, blockid)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local block = MainWorkspace:GetBlockById(blockid)
  local oldMsgList = {}
  for i = #block.messages[1].args, 1, -1 do
    if block.messages[1].args[i].name == VCBlockName.ForeachGroupArg and block.messages[1].args[i].id then
      oldMsgList[block.messages[1].args[i].id] = block.messages[1].args[i]
    end
  end
  local luaNode, data
  for key, value in pairs(oldMsgList) do
    local list = MainWorkspace:GetArgRefers(value.id, VCSpecialType.ForeachGroupArg)
    for i = 1, #list do
      luaNode = GetInst("VisualCodeCreater"):GetLuaNode(list[i].id)
      data = luaNode:PickUpCmdParam()
      self:AppendList(cmds, self:PickUpBlock(list[i].id, data))
      self:AppendList(cmds, self:BeDelete(list[i].id))
    end
  end
end

function VisualCodeCmdManager:ArrangeModePlaceBlock(typ, info)
  local param = {typ = typ, info = info}
  local cmd = ClassList.VisualCodeCmdArrangePlaceBlock.new(param)
  return cmd
end

function VisualCodeCmdManager:ArrangeModeCopyBlock(id, beforeId)
  local param = {id = id, beforeId = beforeId}
  local cmd = ClassList.VisualCodeCmdArrangeCopyBlock.new(param)
  return cmd
end
