local SceneEditorCmdManager = Class("SceneEditorCmdManager")
local instance

function SceneEditorCmdManager:GetInst()
  if instance == nil then
    instance = ClassList.SceneEditorCmdManager.instance()
  end
  return instance
end

function SceneEditorCmdManager:Init()
  self._cmdTab = {}
  self.curIdx = 0
  self.max_size = 50
  self.stash_idx = 0
  self.stash_tab = {}
end

function SceneEditorCmdManager:InitData()
end

function SceneEditorCmdManager:log(...)
end

function SceneEditorCmdManager:ClearUp()
  self.curIdx = 0
  for index, value in ipairs(self._cmdTab) do
    value:Remove()
  end
  self._cmdTab = {}
  if MapEditBrushMgr then
    MapEditBrushMgr:ClearCmdDatas()
  end
end

function SceneEditorCmdManager:AddCmd(cmd)
  if not cmd or not cmd:Enable() then
    return
  end
  if cmd:NotAdd() then
    self:log("SceneEditorCmdManager cmd not add", cmd.className)
    return
  end
  if self.curIdx == self.max_size then
    local firstCmd = self._cmdTab[1]
    self:log("SceneEditorCmdManager cmd Remove", cmd.className)
    firstCmd:Remove()
    table.remove(self._cmdTab, 1)
  else
    if self.curIdx < #self._cmdTab then
      local idx = self.curIdx + 1
      local num = #self._cmdTab
      for index = idx, num do
        self:log("SceneEditorCmdManager cmd Remove", cmd.className)
        self._cmdTab[index]:Remove()
        self._cmdTab[index] = nil
      end
    end
    self.curIdx = self.curIdx + 1
  end
  self._cmdTab[self.curIdx] = cmd
  self:LeftNumUpdate()
end

function SceneEditorCmdManager:AddAndExecuteCmd(cmd)
  if not cmd or not cmd:Enable() then
    return
  end
  self:log("SceneEditorCmdManager cmd Execut", cmd.className)
  local ok, data = pcall(cmd.Execute, cmd)
  if not ok then
    self:log("call fail:", data)
  end
  self:AddCmd(cmd)
end

function SceneEditorCmdManager:Back()
  if self.curIdx == 0 then
    return false
  end
  if UGCCmdMgr:IsCmdRunning() then
    print("blockcmd not Ok")
    return false
  end
  local curCmd = self._cmdTab[self.curIdx]
  if curCmd then
    self:log("SceneEditorCmdManager cmd Revoke", curCmd.className)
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

function SceneEditorCmdManager:Forward()
  if self.curIdx >= table.num_pairs(self._cmdTab) then
    return false
  end
  if UGCCmdMgr:IsCmdRunning() then
    print("blockcmd not Ok")
    return false
  end
  self.curIdx = self.curIdx + 1
  local curCmd = self._cmdTab[self.curIdx]
  if curCmd then
    self:log("SceneEditorCmdManager cmd Execute", curCmd.className)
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

function SceneEditorCmdManager:LeftNumUpdate()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.cmd.updata_num, {
    back = self.curIdx,
    forward = #self._cmdTab - self.curIdx
  })
  self:log("SceneEditorCmdManager cmd left:", self.curIdx, #self._cmdTab - self.curIdx)
end

function SceneEditorCmdManager:ClearBlockCmd()
  self:ClearUp()
  self.curIdx = 0
  self:LeftNumUpdate()
end

function SceneEditorCmdManager:GetBackLeftNum()
  return self.curIdx
end

function SceneEditorCmdManager:GetForwardLeftNum()
  return #self._cmdTab - self.curIdx
end

function SceneEditorCmdManager:NotifyRemoveCmd(cmdType, cmdIdx)
  for index, value in ipairs(self._cmdTab) do
    if value._cmdData.cmdType == cmdType and value._cmdData.idx == cmdIdx then
      table.remove(self._cmdTab, index)
      self.curIdx = math.max(0, self.curIdx - 1)
      break
    end
  end
end

function SceneEditorCmdManager:OnEnterPrefabEditScene()
  self.stash_tab = self._cmdTab
  self.stash_idx = self.curIdx
  self._cmdTab = {}
  self.curIdx = 0
end

function SceneEditorCmdManager:OnLeavePrefabEditScene()
  for index, value in ipairs(self._cmdTab) do
    value:Remove()
  end
  self._cmdTab = self.stash_tab
  self.curIdx = self.stash_idx
  self.stash_tab = {}
  self.stash_idx = 0
end

function SceneEditorCmdManager:AddSceneCmd(cmd)
  local tmpTab = self._cmdTab
  local tmpIdx = self.curIdx
  self._cmdTab = self.stash_tab
  self.curIdx = self.stash_idx
  self:AddCmd(cmd)
  self.stash_idx = self.curIdx
  self._cmdTab = tmpTab
  self.curIdx = tmpIdx
end
