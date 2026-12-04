local AIEditorCmdManager = Class("AIEditorCmdManager")
local instance

function AIEditorCmdManager:GetInst()
  if instance == nil then
    instance = ClassList.AIEditorCmdManager.instance()
  end
  return instance
end

function AIEditorCmdManager:Init()
  self._cmdTab = {}
  self.curIdx = 0
  self.max_size = 50
end

function AIEditorCmdManager:InitData()
end

function AIEditorCmdManager:log(...)
  print(...)
end

function AIEditorCmdManager:ClearUp()
  self.curIdx = 0
  for index, value in ipairs(self._cmdTab) do
    value:Remove()
  end
  self._cmdTab = {}
end

function AIEditorCmdManager:AddCmd(cmd)
  if not cmd or not cmd:Enable() then
    return
  end
  if cmd:NotAdd() then
    self:log("AIEditorCmdManager cmd not add", cmd.className)
    return
  end
  if self.curIdx == self.max_size then
    local firstCmd = self._cmdTab[1]
    self:log("AIEditorCmdManager cmd Remove", cmd.className)
    firstCmd:Remove()
    table.remove(self._cmdTab, 1)
  else
    if self.curIdx < #self._cmdTab then
      local idx = self.curIdx + 1
      local num = #self._cmdTab
      for index = idx, num do
        self:log("AIEditorCmdManager cmd Remove", cmd.className)
        self._cmdTab[index]:Remove()
        self._cmdTab[index] = nil
      end
    end
    self.curIdx = self.curIdx + 1
  end
  self._cmdTab[self.curIdx] = cmd
  self:LeftNumUpdate()
end

function AIEditorCmdManager:AddAndExecuteCmd(cmd)
  if not cmd or not cmd:Enable() then
    return
  end
  self:log("AIEditorCmdManager cmd Execut", cmd.className)
  local ok, data = pcall(cmd.Execute, cmd)
  if not ok then
    self:log("call fail:", data)
  end
  self:AddCmd(cmd)
end

function AIEditorCmdManager:Back()
  if self.curIdx == 0 then
    return false
  end
  local curCmd = self._cmdTab[self.curIdx]
  if curCmd then
    self:log("AIEditorCmdManager cmd Revoke", curCmd.className)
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

function AIEditorCmdManager:Forward()
  if self.curIdx >= table.num_pairs(self._cmdTab) then
    return false
  end
  self.curIdx = self.curIdx + 1
  local curCmd = self._cmdTab[self.curIdx]
  if curCmd then
    self:log("AIEditorCmdManager cmd Execute", curCmd.className)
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

function AIEditorCmdManager:LeftNumUpdate()
  GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.CMD_LEFT_UPDATE, {
    back = self.curIdx,
    forward = #self._cmdTab - self.curIdx
  })
  self:log("AIEditorCmdManager cmd left:", self.curIdx, #self._cmdTab - self.curIdx)
end

function AIEditorCmdManager:ClearBlockCmd()
  self:ClearUp()
  self.curIdx = 0
  self:LeftNumUpdate()
end

function AIEditorCmdManager:AppendList(tab1, tab2)
  if tab2.Init then
    tab2 = {tab2}
  end
  for _, value in ipairs(tab2) do
    table.insert(tab1, value)
  end
end

function AIEditorCmdManager:AppendListAndExecute(tab1, tab2)
  if tab2.Init then
    tab2 = {tab2}
  end
  for _, value in ipairs(tab2) do
    value:Execute()
    table.insert(tab1, value)
  end
end

function AIEditorCmdManager:NewCmdBranch()
  local list = ClassList.AIEditorCmdList.new()
  return list
end

function AIEditorCmdManager:NewBlock(cfg, uuid)
  local addParam = {cfg = cfg, uuid = uuid}
  local cmd = ClassList.AIEditorCmdAddBlock.new(addParam)
  return cmd
end

function AIEditorCmdManager:PickUpBlock(uuid, pickInfo)
  local luaNode = GetInst("AIEditorFactory"):GetLuaNode(uuid)
  local pickUpparam = {
    uuid = uuid,
    dragInfo = pickInfo or luaNode:PickUpCmdParam()
  }
  local cmd = ClassList.AIEditorCmdPickUpBlock.new(pickUpparam)
  return cmd
end

function AIEditorCmdManager:BeTopBlock(uuid, posX, posY)
  local placeParam = {
    uuid = uuid,
    dragInfo = {
      mergeType = AIDefine.merge.None,
      stageLayerPos = {x = posX, y = posY}
    }
  }
  local cmd = ClassList.AIEditorCmdPlaceBlock.new(placeParam)
  return cmd
end

function AIEditorCmdManager:BeParam(targetId, uuid, removeOld)
  local ret = {}
  local targetLuaBlock = GetInst("AIEditorFactory"):GetLuaNode(targetId)
  local oldInnerBlock = targetLuaBlock.innerBlock
  if oldInnerBlock then
    local oldInnerBlockId = oldInnerBlock:GetUUID()
    self:AppendList(ret, self:PickUpBlock(oldInnerBlockId))
    if removeOld then
      self:AppendList(ret, self:BeDelete(oldInnerBlockId))
    else
      local LuaBlock = GetInst("AIEditorFactory"):GetLuaNode(uuid)
      local widthDiff = LuaBlock:GetSize().width - oldInnerBlock:GetSize().width
      local root = targetLuaBlock:GetRoot()
      local width = root:GetWidth()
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
      GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.TO_STAGELAYER_POS, {tab = newPos})
      self:AppendList(ret, self:BeTopBlock(oldInnerBlockId, newPos[1].x, newPos[1].y))
    end
  end
  local param4 = {
    uuid = uuid,
    dragInfo = {
      targetBlockId = targetId,
      mergeType = AIDefine.merge.Be_param
    }
  }
  local beChildCmd = ClassList.AIEditorCmdPlaceBlock.new(param4)
  self:AppendList(ret, beChildCmd)
  return ret
end

function AIEditorCmdManager:BeDelete(uuid, isClearAll)
  local ret = {}
  local cfg = {}
  local project = GetInst("AIProjectManager"):GetCurProject()
  local blockData = project:FindNodeFast(uuid)
  if blockData then
    cfg = blockData:ToTable()
  end
  local cmd2 = ClassList.AIEditorCmdRemoveBlock.new({
    uuid = uuid,
    cfg = cfg,
    isClearAll = isClearAll
  })
  self:AppendList(ret, cmd2)
  return ret
end

function AIEditorCmdManager:BeDecoraor(targetId, blockId, index, targetId2)
  local ret = {}
  local param4 = {
    uuid = blockId,
    dragInfo = {
      targetBlockId = targetId,
      targetBlockId2 = targetId2,
      mergeType = AIDefine.merge.Be_Decorator,
      index = index
    }
  }
  local beChildCmd = ClassList.AIEditorCmdPlaceBlock.new(param4)
  self:AppendList(ret, beChildCmd)
  return ret
end
