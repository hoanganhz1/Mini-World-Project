local VisualCodeEventListModel = ClassEx("VisualCodeEventListModel")

function VisualCodeEventListModel:Create(param)
  return ClassList.VisualCodeEventListModel.new(param)
end

function VisualCodeEventListModel:Init(param)
  print("VisualCodeEventListModel:init")
  self.incomingParam = param.incomingParam or {}
  self._dataManager = GetInst("VisualCodeDataManager")
  self.data = {}
  self.data.curStatus = 1
  self.data.listData = {}
  self.data.actorId = param.id or "testActorId"
  self.data._isInitData = false
  self.data.ids = {}
  self.data.curWorkSpaceId = 0
  self.data.isShrink = false
end

function VisualCodeEventListModel:ChangeStatus()
  self.data.curStatus = self.data.curStatus == 0 and 1 or 0
end

function VisualCodeEventListModel:SetStatus(status)
  status = (status == 0 or status == 1) and status or 0
  self.data.curStatus = status
end

function VisualCodeEventListModel:GetDefualtname(blockType)
  return blockType == VSBlockType.Event and GetS(13012) or GetS(13001)
end

function VisualCodeEventListModel:SyncTopBlocks()
  local mainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local topBlockDB = mainWorkspace:GetTopBlockDB()
  local creater = GetInst("VisualCodeCreater")
  local name
  self.data.listData = {}
  for id, blockData in pairs(topBlockDB) do
    local blockType = blockData.blockType
    if blockType == VSBlockType.Event or blockType == VSBlockType.TriggerBlock or blockType == VSBlockType.Function then
      table.insert(self.data.listData, self:GetDataFromBlock(blockData))
    end
  end
  table.insert(self.data.listData, {
    id = 0,
    name = "",
    switch = true,
    idx = 1.0E19
  })
  table.sort(self.data.listData, function(a, b)
    return a.idx < b.idx
  end)
end

function VisualCodeEventListModel:UpdateBlockData(blockId)
  local mainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local creater = GetInst("VisualCodeCreater")
  for index, value in ipairs(self.data.listData) do
    if value.id == blockId then
      local blockData = mainWorkspace:GetBlockById(blockId)
      local luaBlock = creater:GetLuaNode(blockId)
      if blockData and luaBlock then
        self.data.listData[index] = self:GetDataFromBlock(blockData, luaBlock)
        return self.data.listData[index]
      end
    end
  end
end

function VisualCodeEventListModel:GetDataFromBlock(blockData)
  local blockType = blockData.blockType
  local name = blockData:GetExtraParam(VisualCodeDef.ExtraParamKey.Name) or self:GetDefualtname(blockType)
  if blockType == VSBlockType.Function then
    name = blockData.messages[1].args[1].value
  end
  local timeS = tonumber(string.sub(blockData.id, 2))
  local ret = {
    name = name,
    id = blockData.id,
    blockType = blockType,
    switch = blockData:GetSwitch(),
    idx = timeS
  }
  local blockTmpCfg
  local isFunction = false
  local cfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(blockData)
  local blockType = cfg.type
  if blockType == VSBlockType.TriggerBlock then
    blockTmpCfg = GetInst("VisualCodeUIHelper"):TriggerEventCfg()
  elseif blockType == VSBlockType.Function then
    blockTmpCfg = UgcDeepCopy(cfg)
    local old = blockTmpCfg.params[1][1]
    old.id = 0
    blockTmpCfg.params = {
      {old}
    }
    isFunction = true
  else
    blockTmpCfg = UgcDeepCopy(cfg)
    local blockDefId = cfg.ID
    local def = GetInst("VisualCodeDataManager"):GetBlockDef(blockDefId, cfg.menuType)
    blockTmpCfg.blockName = def and def.BlockName
  end
  blockTmpCfg.id = 0
  if blockTmpCfg.params then
    for i = 1, #blockTmpCfg.params do
      for j = 1, #blockTmpCfg.params[i] do
        blockTmpCfg.params[i][j].id = 0
        blockTmpCfg.params[i][j].childParentId = 0
        blockTmpCfg.params[i][j].innerBlock = 0
      end
    end
  end
  blockTmpCfg.nextBlock = nil
  ret.isFunction = isFunction
  ret.blockTmpCfg = blockTmpCfg
  return ret
end

function VisualCodeEventListModel:InitActorData()
  if not self.data._isInitData then
    self.data._isInitData = true
    self.data.curActor = GetInst("VisualCodeUIHelper"):GetVCActor()
    self.data.actorId = self.data.curActor:GetId()
  end
end

function VisualCodeEventListModel:LoadActorWorkSpaces()
  self:InitActorData()
  local vcActor = self.data.curActor
  local num = vcActor:GetWorkspaceCount()
  local workSpaceList = {}
  for i = 1, num do
    local tmpWorkSpace = vcActor:GetWorkspaceByIndex(i)
    if not vcActor:IsInDeletedWorkspaceIds(tmpWorkSpace.id) then
      table.insert(workSpaceList, tmpWorkSpace)
    end
  end
  table.sort(workSpaceList, function(a, b)
    if a.modifyTime ~= b.modifyTime then
      return a.modifyTime < b.modifyTime
    elseif a.index and b.index then
      return a.index < b.index
    end
  end)
  local workSpaceIds = {}
  for index, value in ipairs(workSpaceList) do
    table.insert(workSpaceIds, value.id)
    if vcActor.curWorkspaceId == value.id and value.uin ~= AccountManager:getUin() and not value.visible then
      local newSelectId
      for i = 1, #workSpaceList do
        local info = workSpaceList[i]
        if info.visible then
          newSelectId = info.id
          break
        end
      end
      if newSelectId ~= nil then
        GetInst("VisualCodeUIHelper"):ChooseActorWorkSpace(newSelectId)
      else
        GetInst("VisualCodeUIHelper"):CreateWorkSpaceAndChoose()
      end
    end
  end
  table.insert(workSpaceIds, 1, 0)
  self.data.ids = workSpaceIds
  self.data.curWorkSpaceId = vcActor.curWorkspaceId
end

function VisualCodeEventListModel:GetWorkSpaceInfo(id)
  if not self.data.curActor then
    return 0
  end
  return self.data.curActor:GetWorkspaceById(id)
end

function VisualCodeEventListModel:GetTreeData()
  local dataList = {}
  for _, id in pairs(self.data.ids) do
    local workspaceInfo = self:GetWorkSpaceInfo(id)
    if workspaceInfo then
      workspaceInfo.isWorkspace = true
      table.insert(dataList, workspaceInfo)
      if not self.data.isShrink and self.data.curWorkSpaceId == workspaceInfo.id then
        for i = 1, #self.data.listData do
          local data = self.data.listData[i]
          if data.id ~= 0 then
            data.isWorkspace = false
            table.insert(dataList, data)
          end
        end
      end
    end
  end
  return dataList
end

function VisualCodeEventListModel:GetCurWorkSpaceId()
  return self.data.curWorkSpaceId
end

function VisualCodeEventListModel:SetWorkSpaceVisible(id, visible)
  if self.data.curActor then
    self.data.curActor:SetWorkspaceVisible(id, not visible)
  end
end

function VisualCodeEventListModel:GetCurWorkSpaceChildNum()
  local num = 0
  for i = 1, #self.data.listData do
    local data = self.data.listData[i]
    if data.id ~= 0 then
      num = num + 1
    end
  end
  return num
end

function VisualCodeEventListModel:SetShrink(bShrink)
  self.data.isShrink = bShrink
end

function VisualCodeEventListModel:GetShrink()
  return self.data.isShrink
end
