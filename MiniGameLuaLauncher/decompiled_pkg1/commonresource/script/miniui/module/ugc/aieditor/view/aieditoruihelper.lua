local instance
local AIEditorUIHelper = Class("AIEditorUIHelper")

function AIEditorUIHelper:GetInst()
  if instance == nil then
    instance = ClassList.AIEditorUIHelper.instance()
  end
  return instance
end

function AIEditorUIHelper:Init()
end

function AIEditorUIHelper:InitData()
  self._isDraingNode = false
  self._touchOneBlock = -1
  self._touchModel = AIDefine.TouchModel.None
  self._touchSwallow = false
  self._isClickParam = false
  self._isHasMove = false
  self._openProjectUUID = nil
  self._copyInfo = {}
  self._copyComments = nil
  self._blockShowDesc = false
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self.m_curofficalpath = ""
end

function AIEditorUIHelper:ClearUp()
  self._touchOneBlock = -1
  self._openProjectUUID = nil
  if self._msgHandler and self._EventList then
    self._msgHandler:unregByEventTab(self._EventList)
    self._EventList = nil
  end
  self._copyInfo = {}
  self._copyComments = nil
end

function AIEditorUIHelper:QuitWorld()
  self:ClearUp()
  self.readMode = false
end

function AIEditorUIHelper:EnterTree(params)
  params = params or {}
  local lib = self:GetCurLib()
  local projectlib = GetInst("AIProjectManager"):PlugLib(lib)
  MiniLog("AIEditorUIHelper:EnterTree libdir,numProject:", lib, projectlib and #projectlib or 0)
  if not projectlib then
    GetInst("AIProjectManager"):CreateProject(lib)
    projectlib = GetInst("AIProjectManager"):GetLib(lib)
  end
  if projectlib and 0 < #projectlib then
    local project = projectlib[1]
    if params.uuid then
      for i = 1, #projectlib do
        local tmp = projectlib[i]
        if tmp:GetUUID() == params.uuid then
          project = tmp
          break
        end
      end
    end
    if GetInst("AIProjectManager"):OpenProject(lib, project:GetUUID()) then
      self._openProjectUUID = project:GetUUID()
      local eventTb = {
        standby2 = "CREATURE_PAGE"
      }
      self.enterEventTab = eventTb
      self.enterTime = os.time()
      GetInst("AIEditorInterface"):StandReportEventEditor("AITREE_MAININTERFACE", "-", "mode_enter", eventTb)
    end
  end
end

function AIEditorUIHelper:SaveEditor()
  MiniLog("AIDebug autoSave.")
  GetInst("AIProjectManager"):SaveCurProject()
end

function AIEditorUIHelper:GetCurLib()
  return GetInst("AIEditorInterface"):GetEnterLib()
end

function AIEditorUIHelper:IsChooseTheProject(project)
  return self._openProjectUUID and project and self._openProjectUUID == project:GetUUID()
end

function AIEditorUIHelper:ChooseProject(uuid)
  if not uuid or self._openProjectUUID == uuid then
    return
  end
  self:SaveEditor()
  if GetInst("AIProjectManager"):OpenProject(self:GetCurLib(), uuid) then
    self._openProjectUUID = uuid
    GetInst("AIEditorInterface"):ChangeLastOpenParams({uuid = uuid})
  end
end

function AIEditorUIHelper:CreateNewProject()
  local lib = self:GetCurLib()
  local project = GetInst("AIProjectManager"):CreateProject(lib)
  return project
end

function AIEditorUIHelper:CreateAndChooseProject()
  GetInst("AIProjectManager"):CloseProject()
  local project = GetInst("AIEditorUIHelper"):CreateNewProject()
  local lib = self:GetCurLib()
  if GetInst("AIProjectManager"):OpenProject(lib, project:GetUUID()) then
    self._openProjectUUID = project:GetUUID()
  end
  return project
end

function AIEditorUIHelper:AutoChooseOrCreateProject()
  local projectlib = GetInst("AIProjectManager"):GetLib(self:GetCurLib())
  if #projectlib == 0 then
    self:CreateAndChooseProject()
  else
    local project = projectlib[1]
    self:ChooseProject(project:GetUUID())
  end
end

function AIEditorUIHelper:GetAllAIProjectInPlugin()
  local tabs = {}
  local tmlibs = {}
  local projectlib = GetInst("AIProjectManager"):GetLib(self:GetCurLib())
  if projectlib then
    for i = 1, #projectlib do
      table.insert(tabs, projectlib[i])
      tmlibs[projectlib[i].uuid] = 1
    end
  end
  local projectlib2 = GetInst("AIProjectManager"):GetLib(self:GetOfficalAIPath())
  if projectlib2 then
    local officalpkg = {}
    if GetClientInfo():isPC() and GetClientInfo():getApiId() == 999 and get_game_env() == 1 then
      officalpkg = {}
    else
      local cfg = UGCGetInst("UGCRemoteConfig"):GetConfigByKey("UGCOfficialAIInfo")
      if cfg and cfg.info then
        for _, value in pairs(cfg.info) do
          if value.ID and value.ID ~= "" then
            officalpkg[value.ID] = value.Type
          end
        end
      end
    end
    for i = 1, #projectlib2 do
      if not tmlibs[projectlib2[i].uuid] and (not next(officalpkg) or officalpkg[projectlib2[i].uuid] and officalpkg[projectlib2[i].uuid] == 1) then
        table.insert(tabs, projectlib2[i])
      end
    end
  end
  return tabs
end

function AIEditorUIHelper:GetOfficalAIPath()
  if not self.m_curofficalpath or self.m_curofficalpath == "" then
    local cfg = UGCGetInst("UGCRemoteConfig"):GetConfigByKey("UGCOfficialAIInfo")
    if not cfg or not next(cfg) then
      cfg = {
        aiversion = 1,
        info = {}
      }
    end
    local curdirname = "CustomAI" .. tostring(cfg.aiversion or 1)
    self.m_curofficalpath = "data/customai_offical/" .. curdirname
  end
  return self.m_curofficalpath
end

function AIEditorUIHelper:CopyProjectOffical2Map(uuid, force)
  local pmgr = GetInst("AIProjectManager")
  if pmgr then
    return pmgr:CopyProjectOffical2Map(self:GetOfficalAIPath(), self:GetCurLib(), uuid, force)
  end
  return false
end

function AIEditorUIHelper:GetCurMapExecutableTree(uuid)
  if WorldMgr then
    local owid = WorldMgr:getFromWorldID()
    local codepath = "data/w" .. owid .. "/CustomAI/" .. uuid .. "/code"
    if gFunc_isStdioDirExist(codepath) then
      return codepath
    end
  end
  local offpath = self:GetOfficalAIPath()
  local codepath = offpath .. "/" .. uuid .. "/code"
  if gFunc_isStdioDirExist(codepath) then
    return codepath
  end
  return ""
end

function AIEditorUIHelper:SetDraingStatus(flg)
  self._isDraingNode = flg
end

function AIEditorUIHelper:isDragingNode()
  return self._isDraingNode
end

function AIEditorUIHelper:TouchingBlockID(uuid)
  self._touchOneBlock = uuid
end

function AIEditorUIHelper:GetTouchingBlockID()
  return self._touchOneBlock ~= "" and self._touchOneBlock or ""
end

function AIEditorUIHelper:SetIsClickParam(flag)
  self._isClickParam = flag
end

function AIEditorUIHelper:GetIsClickParam()
  return self._isClickParam
end

function AIEditorUIHelper:SetIsHasMove(flag)
  self._isHasMove = flag
end

function AIEditorUIHelper:GetIsHasMove()
  return self._isHasMove
end

function AIEditorUIHelper:SetTouchModel(touchModel)
  self._touchModel = touchModel
end

function AIEditorUIHelper:GetTouchModel()
  return self._touchModel
end

function AIEditorUIHelper:SetTouchSwallow(flg)
  self._touchSwallow = flg
end

function AIEditorUIHelper:GetTouchSwallow()
  return self._touchSwallow
end

function AIEditorUIHelper:IsReadMode()
  return self.readMode
end

function AIEditorUIHelper:SetReadMode(b)
  self.readMode = b
end

function AIEditorUIHelper:IsBatchMoveMode()
  return self._batchMoveMode
end

function AIEditorUIHelper:SetBatchMove(flg)
  self._batchMoveMode = flg
end

function AIEditorUIHelper:ClearClickData()
  self._isClickParam = false
  self._isHasMove = false
  self._touchOneBlock = -1
  self._isDraingNode = false
  self._touchSwallow = false
end

function AIEditorUIHelper:ClearSelectedNode()
  self._selectedScriptNode = nil
end

function AIEditorUIHelper:SetSelectedNode(node)
  if self._selectedScriptNode and tolua.isnull(self._selectedScriptNode:GetUiNode()) then
    self._selectedScriptNode = nil
  end
  if self._selectedScriptNode and self._selectedScriptNode ~= node then
    self._selectedScriptNode:SetIsSelected(false)
  end
  self._selectedScriptNode = node
  if node then
    node:SetIsSelected(true)
  end
end

function AIEditorUIHelper:SetSelectedValue(data)
  if self._selectedScriptNode and self._selectedScriptNode.SetSelectedParams then
    self._selectedScriptNode:SetSelectedParams(data)
  end
end

function AIEditorUIHelper:GetSelectedNode()
  if self._selectedScriptNode then
    return self._selectedScriptNode
  end
  return nil
end

function AIEditorUIHelper:GetCtrlBlockBySelectNode()
  local luaBlock = self._selectedScriptNode
  if luaBlock then
    if luaBlock.isBlock then
      return luaBlock
    elseif luaBlock.innerBlock then
      return luaBlock.innerBlock
    elseif luaBlock.owner then
      return luaBlock.owner
    end
  end
end

function AIEditorUIHelper:CopyBlock(uuid, includChild)
  if not uuid then
    return
  end
  self._copyInfo = nil
  local project = GetInst("AIProjectManager"):GetCurProject()
  local nodeInfo = project:FindNodeFast(uuid)
  if nodeInfo and not project:IsRootNode(uuid) then
    local cfg = nodeInfo:ToTable()
    if not (cfg.Position and cfg.Position.x) or not cfg.Position.y then
      local luaNode = GetInst("AIEditorFactory"):GetLuaNode(uuid)
      if luaNode then
        local pos = luaNode:GetPosition()
        local posTab = {
          luaNode:GetUiNode():localToGlobal({
            x = pos.x + 50,
            y = pos.y + 50
          })
        }
        self._msgHandler:dispatcher(AIDefine.msg.TO_STAGELAYER_POS, {tab = posTab})
        cfg.Position.x = posTab[1].x
        cfg.Position.y = posTab[1].y
      end
    end
    local data = {}
    data.blockData = {cfg}
    data.linkInfos = {}
    if includChild then
      local func
      
      function func(children, parentUUID)
        for _, tmpChild in ipairs(children or {}) do
          func(tmpChild.children, tmpChild.uuid)
          local linkInfo = {
            beginUUID = parentUUID,
            targetUUID = tmpChild.uuid
          }
          table.insert(data.linkInfos, linkInfo)
          table.insert(data.blockData, tmpChild)
          tmpChild.children = {}
        end
      end
      
      func(cfg.children, cfg.uuid)
    end
    cfg.children = {}
    local ret = {}
    self:FilterVarlib("BlockType", AIDefine.AIBlockType.Variable, data.blockData, ret)
    if next(ret) then
      local varinfos = {}
      for _, varid in pairs(ret) do
        local varinfo = project:GetVariableByUUid(varid)
        if varinfo then
          table.insert(varinfos, varinfo)
        end
      end
      data.varinfo = varinfos
    end
    self:RemoveBordCastArgNode(data.blockData)
    data.index = 1
    self._copyInfo = data
  end
end

function AIEditorUIHelper:GetCopyInfo()
  return self._copyInfo
end

function AIEditorUIHelper:SetCopyInfo(info)
  self._copyInfo = info
end

function AIEditorUIHelper:FilterVarlib(key, value, treenode, infos)
  if not (key and value) or not treenode then
    return
  end
  for k, v in pairs(treenode) do
    if v[key] == value and v.uuid and v.Value ~= 0 and v.Value ~= "" then
      infos[v.uuid] = v.Value
    end
    if v.messages and v.messages.args and 0 < #v.messages.args then
      self:FilterVarlib(key, value, v.messages.args, infos)
    end
    local data = v.innerOutputer
    if data then
      if data[key] == value and data.uuid and data.Value ~= 0 and data.Value ~= "" then
        infos[data.uuid] = data.Value
      end
      if data.messages and data.messages.args and 0 < #data.messages.args then
        self:FilterVarlib(key, value, data.messages.args, infos)
      end
    end
  end
end

function AIEditorUIHelper:RemoveBordCastArgNode(treenode)
  if not treenode then
    return
  end
  local ret = {}
  self:FilterVarlib("CheckId", 1090, treenode, ret)
  if next(ret) then
    local tret = {}
    for k, v in pairs(ret) do
      tret[v] = 1
    end
    ret = tret
  end
  local removeinner
  
  function removeinner(nodeinfo)
    for k, v in pairs(nodeinfo) do
      if v.messages and v.messages.args and #v.messages.args > 0 then
        removeinner(v.messages.args)
      end
      local data = v.innerOutputer
      if data and data.referId then
        local attr = utils.split(data.referId, "_")
        if attr[2] and not ret[attr[2]] then
          v.innerOutputer = nil
        end
      end
    end
  end
  
  removeinner(treenode)
end

function AIEditorUIHelper:SetCopyComments(info)
  self._copyComments = info
end

function AIEditorUIHelper:GetCopyComments()
  return self._copyComments
end

function AIEditorUIHelper:RenameProject(params)
  local uuid = params.uuid
  local AIProjectManager = GetInst("AIProjectManager")
  local param = {maxCharLen = 30}
  param.oldText = AIProjectManager:GetProjectByUUID(self:GetCurLib(), uuid).Name
  
  function param.callBack(text)
    text = ReplaceFilterString(text)
    local projectlib = AIProjectManager:GetLib(self:GetCurLib())
    for i = 1, #projectlib do
      local project = projectlib[i]
      if project.Name == text then
        ShowGameTips(GetS(3113))
        return false
      end
    end
    AIProjectManager:SetProjectName(self:GetCurLib(), uuid, text)
    self._msgHandler:dispatcher(AIDefine.msg.UPDATE_PROJECT_NAME, {uuid = uuid, name = text})
    return true
  end
  
  GetInst("UGCCommon"):InputTextView(param)
end

function AIEditorUIHelper:CopyProject(params)
  local uuid = params.uuid
  local name = params.inputParam.name
  local AIProjectManager = GetInst("AIProjectManager")
  local btTreeCopy = AIProjectManager:CopyProject(self:GetCurLib(), uuid, nil)
  if type(btTreeCopy) ~= "table" or type(btTreeCopy.uuid) ~= "string" then
    return
  end
  local copyName = string.format("%s-%s_", name, GetS(9400038))
  local newName
  for index = 1, 100 do
    newName = string.format("%s%d", copyName, index)
    if self:CheckProjectNameOk(newName) then
      break
    end
  end
  AIProjectManager:SetProjectName(self:GetCurLib(), btTreeCopy.uuid, newName)
  self._msgHandler:dispatcher(AIDefine.msg.OPEN_TREE_LIST)
end

function AIEditorUIHelper:DeleteProject(params)
  local uuid = params.uuid
  local AIProjectManager = GetInst("AIProjectManager")
  if AIProjectManager:DeleteProject(self:GetCurLib(), uuid) then
    if uuid == self._openProjectUUID then
      self:AutoChooseOrCreateProject()
      GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.CLOSE_TREE_LIST)
      GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.RESET_WORKSPACE)
    else
      GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.OPEN_TREE_LIST)
    end
  end
end

function AIEditorUIHelper:CheckProjectNameOk(name)
  if not name or name == "" then
    return true
  end
  local projects = GetInst("AIProjectManager"):GetLib(self:GetCurLib()) or {}
  for i = 1, #projects do
    local project = projects[i]
    if project.Name == name then
      return false
    end
  end
  return true
end

function AIEditorUIHelper:GetAllTopIds(includeChild)
  local ret = {}
  local project = GetInst("AIProjectManager"):GetCurProject()
  if not project then
    return ret
  end
  local rootNode = project:GetRootNode()
  local topNodes = project:GetTopNodes()
  local rootUUID = rootNode.uuid
  table.insert(ret, rootUUID)
  local func
  
  function func(chilren)
    for _, oneChild in ipairs(chilren or {}) do
      local tmpCfg = func(oneChild.children)
      table.insert(ret, oneChild.uuid)
    end
  end
  
  if includeChild then
    func(rootNode.children)
  end
  for uuid, node in pairs(topNodes) do
    table.insert(ret, uuid)
    if includeChild then
      func(node.children)
    end
  end
  return ret
end

function AIEditorUIHelper:SetNodeDesc(params)
  local uuid = params.uuid
  local desc = params.desc
  if not desc or not uuid then
    return
  end
  local luaNode = GetInst("AIEditorFactory"):GetLuaNode(uuid)
  local oldDesc = luaNode:GetDesc()
  local cmdMG = GetInst("AIEditorCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  local project = GetInst("AIProjectManager"):GetCurProject()
  local datas = {}
  cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdFunc.new({
    executeFunc = function()
      local aiNode = project:FindNodeFast(uuid)
      if aiNode then
        aiNode:SetDesc(desc)
      end
      luaNode:SetDesc(desc)
      luaNode:AutoRefreshRoot()
    end,
    revokeFunc = function()
      local aiNode = project:FindNodeFast(uuid)
      if aiNode then
        aiNode:SetDesc(oldDesc)
      end
      luaNode:SetDesc(oldDesc)
      luaNode:AutoRefreshRoot()
    end
  }))
  cmdList:Commit()
end

function AIEditorUIHelper:SetNodeParam(params)
  local uuid = params.uuid
  local enumId = params.enumid
  local paramIdx = params.paramIdx
  if not (uuid and paramIdx) or not enumId then
    return
  end
  local luaNode = GetInst("AIEditorFactory"):GetLuaNode(uuid)
  local cfg = luaNode:GetCfg()
  local cfg = cfg.params[1] and cfg.params[1][paramIdx + 1]
  local paramUUid = cfg.uuid
  local oldValue = {}
  oldValue.valuetype = cfg.valuetype
  oldValue.value = cfg.value
  oldValue.enumid = cfg.enumid
  local project = GetInst("AIProjectManager"):GetCurProject()
  return ClassList.AIEditorCmdFunc.new({
    executeFunc = function()
      local aiNode = project:FindNodeFast(paramUUid)
      if aiNode then
        aiNode:SetArgValue(enumId, AIDefine.ParamType.Enum)
        cfg.valuetype = AIDefine.ParamType.Enum
        cfg.value = enumId
        cfg.enumid = enumId
      end
    end,
    revokeFunc = function()
      local aiNode = project:FindNodeFast(paramUUid)
      if aiNode then
        aiNode:SetArgValue(oldValue.value, oldValue.valuetype)
        cfg.valuetype = oldValue.valuetype
        cfg.value = oldValue.value
        cfg.enumid = oldValue.enumid
      end
    end
  }):Commit(true)
end

function AIEditorUIHelper:EventTab()
  local switch = {
    [AIDefine.msg.CLICK_EMPTY] = function(eventName, param)
      self:SetSelectedNode(nil)
    end,
    [AIDefine.msg.CLICK_BLOCK] = function(eventName, param)
      self:SetSelectedNode(param and param.block)
    end,
    [AIDefine.msg.CLICK_BLOCK_PARAMS] = function(eventName, param)
      self:SetSelectedNode(param and param.block)
    end,
    [AIDefine.msg.SET_BLOCK_PARAMS] = function(eventName, param)
      if param.value then
        param.value = param.paramid == 1037 and ScriptSupportFunc:Buff2Csvid(param.value) or param.value
      end
      self:SetSelectedValue(param)
    end,
    [AIDefine.msg.RENAME_TREE_PROJECT] = function(eventName, param)
      self:RenameProject(param)
    end,
    [AIDefine.msg.PLACE_BLOCK_DATA] = function(eventName, param)
      local cmdMG = GetInst("AIEditorCmdManager")
      local cmdList = cmdMG:NewCmdBranch()
      local luaBlock = param.luaBlock
      local dragInfo = param.dragInfo
      if dragInfo.isDone then
        return
      end
      print("AIDefine.msg.PLACE_BLOCK_DATA " .. luaBlock:GetUUID())
      local targetLuaBlock
      if dragInfo.targetLuaBlock then
        targetLuaBlock = dragInfo.targetLuaBlock
        dragInfo.targetBlockId = targetLuaBlock:GetUUID()
        dragInfo.targetLuaBlock = nil
      end
      local ctrlLuaBlock
      if dragInfo.ctrlLuaBlock then
        ctrlLuaBlock = dragInfo.ctrlLuaBlock
        dragInfo.ctrlBlockId = ctrlLuaBlock:GetUUID()
        dragInfo.ctrlLuaBlock = nil
      end
      GetInst("AIEditorFunction"):PlaySound(dragInfo)
      local blockId = luaBlock:GetUUID()
      if dragInfo.isNew then
        if dragInfo.baseCfg.uuid == nil then
          local project = GetInst("AIProjectManager"):GetCurProject()
          local vcBlock = project:FindNodeFast(blockId)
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
          local block = GetInst("AIEditorFactory"):GetLuaNode(dragInfo.pickInfo.targetBlockId)
          if block and block.setDataCallback then
            local cmds = block.setDataCallback(luaBlock:GetCfg())
            if cmds then
              for _, cmd in ipairs(cmds) do
                cmdList:AddAndExecteSubCmd(cmd)
              end
            end
          end
        end
        if dragInfo.batchMoveInfo then
          cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdFunc.new({
            executeFunc = function()
            end,
            revokeFunc = function()
              for uuid, _ in pairs(dragInfo.batchMoveInfo) do
                local block = GetInst("AIEditorFactory"):GetLuaNode(uuid)
                if block then
                  block:GetDragInputOutPutRect()
                  block:PrepareTriggerRect()
                  block:SyncStageLayerRect()
                end
              end
              for uuid, _ in pairs(dragInfo.batchMoveInfo) do
                self._msgHandler:dispatcher(AIDefine.msg.UPDATE_BLOCK_LINK_LINE, uuid)
              end
            end
          }))
        end
      end
      local targetId = dragInfo.targetBlockId
      local stageLayerPos = dragInfo.stageLayerPos
      if dragInfo.mergeType == AIDefine.merge.Be_delete then
        local luaNode = GetInst("AIEditorFactory"):GetLuaNode(blockId)
        if luaNode.GetUnlinkCmd then
          cmdList:AddAndExecteSubCmd(luaNode:GetUnlinkCmd(nil, 1), 1)
        end
        local project = GetInst("AIProjectManager"):GetCurProject()
        local vcBlock = project:FindNodeFast(blockId)
        if vcBlock and vcBlock:GetCreateComments() then
          local pos = vcBlock:GetCommentsPosition()
          local size = vcBlock:GetCommentsSize()
          local luaBlock = GetInst("AIEditorFactory"):GetLuaNode(blockId)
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
          cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdDelComments.new(cmdData))
          cmdList:AddAndExecteSubCmd(cmdMG:BeDelete(blockId))
        else
          cmdList:AddAndExecteSubCmd(cmdMG:BeDelete(blockId))
        end
        if luaBlock and luaBlock:GetCfg().ID == 100003 and luaBlock.cfg.params[1] then
          local refinfo = {}
          for i = 1, #luaBlock.cfg.params[1] do
            if luaBlock.cfg.params[1][i].referId then
              table.insert(refinfo, luaBlock.cfg.params[1][i].referId)
            end
          end
          if next(refinfo) then
            GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.DELETE_BROADCAST_EVENTBLOCK, {paramID = 1090, refids = refinfo})
          end
        end
        if dragInfo.isNew then
          return
        end
        GetInst("AIEditorInterface"):StandReportEventEditor("AITREE_MAININTERFACE", "DelNode", "click", {standby1 = 1})
      elseif dragInfo.mergeType == AIDefine.merge.Be_param then
        cmdList:AddAndExecteSubCmd(cmdMG:BeParam(targetId, blockId))
        if targetLuaBlock and luaBlock and targetLuaBlock.setDataCallback then
          local cmds = targetLuaBlock.setDataCallback(luaBlock:GetCfg())
          if cmds then
            for _, cmd in ipairs(cmds) do
              cmdList:AddAndExecteSubCmd(cmd)
            end
          end
        end
      elseif dragInfo.mergeType == AIDefine.merge.Be_Decorator then
        local targetId2 = dragInfo.targetLuaBlock2 and dragInfo.targetLuaBlock2:GetUUID()
        cmdList:AddAndExecteSubCmd(cmdMG:BeDecoraor(targetId, blockId, dragInfo.index, targetId2))
      else
        if dragInfo and dragInfo.pickInfo and dragInfo.pickInfo.children then
          local dealChildren
          
          function dealChildren(children)
            if not children then
              return
            end
            for _, info in ipairs(children) do
              local params = {
                uuid = info.uuid,
                moveInfo = {
                  beginPos = info.stageLayerPos,
                  endPos = dragInfo.batchMoveInfo[info.uuid]
                }
              }
              cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdMoveNode.new(params))
              dealChildren(info.children)
            end
          end
          
          dealChildren(dragInfo.pickInfo.children)
        end
        cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(blockId, stageLayerPos.x, stageLayerPos.y))
        if dragInfo.batchMoveInfo then
          cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdFunc.new({
            executeFunc = function()
              for uuid, _ in pairs(dragInfo.batchMoveInfo or {}) do
                local block = GetInst("AIEditorFactory"):GetLuaNode(uuid)
                if block then
                  block:GetDragInputOutPutRect()
                  block:PrepareTriggerRect()
                  block:SyncStageLayerRect()
                end
              end
              for uuid, _ in pairs(dragInfo.batchMoveInfo or {}) do
                self._msgHandler:dispatcher(AIDefine.msg.UPDATE_BLOCK_LINK_LINE, uuid)
              end
            end,
            revokeFunc = function()
            end
          }))
        end
      end
      cmdList:Commit()
      if dragInfo and dragInfo.isNew then
        local block = GetInst("AIEditorFactory"):GetLuaNode(blockId)
        if block then
          local BlockType = block:GetBlockType()
          if BlockType == AIDefine.AIBlockType.Value or BlockType == AIDefine.AIBlockType.Variable then
            block:OnClick()
          end
        end
      end
      dragInfo.isDone = true
    end,
    [AIDefine.msg.COPY_TREE_PROJECT] = function(eventName, param)
      self:CopyProject(param)
    end,
    [AIDefine.msg.DELETE_TREE_PROJECT] = function(eventName, param)
      self:DeleteProject(param)
    end,
    [AIDefine.msg.INSPECTOR_DESCCHANGED] = function(eventName, param)
      self:SetNodeDesc(param)
    end,
    [AIDefine.msg.INSPECTOR_PARAMCHANGED] = function(eventName, param)
      self:SetNodeParam(param)
    end,
    [AIDefine.msg.MENU_BTN_COPY_NODE] = function(evetName, param)
      self:CopyBlock(param and param.uuid)
      self:SetCopyComments(nil)
    end,
    [AIDefine.msg.MENU_BTN_COPY_NODE_AND_CHILD] = function(evetName, param)
      self:CopyBlock(param and param.uuid, true)
    end,
    [AIDefine.msg.COPY_FROM_CURRENT_SELECT_BLOCK] = function(evetName, param)
      local luaBlock = self:GetCtrlBlockBySelectNode()
      self:CopyBlock(param and param.uuid or luaBlock and luaBlock:GetId())
      self:SetCopyComments(nil)
    end
  }
  return switch
end
