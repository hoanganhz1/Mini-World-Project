local instance
local VisualCodeUIHelper = Class("VisualCodeUIHelper")

function VisualCodeUIHelper:GetInst()
  if instance == nil then
    instance = ClassList.VisualCodeUIHelper.instance()
  end
  return instance
end

function VisualCodeUIHelper:Init()
  self._currentScale = 1
  self._isDraingNode = false
  self._touchOneBlock = -1
  self._selectedScriptNode = nil
  self._blockShowDesc = false
  self._copyInfo = {}
  self._copyComments = nil
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._touchModel = VisualCodeDef.TouchModel.None
  self._touchSwallow = false
  self.arrangeRootPos = nil
  self._windowRect = {}
end

function VisualCodeUIHelper:OnEnter(param)
  print("VisualCodeUIHelper:OnEnter:", param)
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  local owid
  if CurWorld and CurWorld:getOWID() then
    owid = CurWorld:getOWID()
  end
  param = param or {}
  if param.actorClass then
    param.actorType = self:ClassTypeToActorType(param.actorClass)
  end
  param.actorType = param.actorType or VisualCodeDef.ActorType.Global
  self.actorType = param.actorType
  self:SpecialParam(param)
  self.actorClass = param.actorClass
  self.actorDefId = param.actorDefId
  self.actorDefType = param.actorDefType
  self.packageUUID = param.packageUUID or ModMgr:getMapDefaultModUUID()
  self.isInTempleteMap = false
  if self.actorType == VisualCodeDef.ActorType.UI then
    self.packageUUID = param.uiid
    self.actorDefId = self.actorDefId or param.uiid
  end
  self._sstype = self:InitSsType(param)
  local vcActorId = ScriptSupportSetting:typeToName(self._sstype)
  if self._sstype.modpacketid and self._sstype.modpacketid ~= "" then
    vcActorId = "p_" .. vcActorId
  end
  local wdesc = AccountManager:getCurWorldDesc()
  if wdesc and wdesc.TempType == 1 and wdesc.gwid > 0 and 0 < wdesc.pwid then
    self.isInTempleteMap = true
  end
  GetInst("VCCustomMsgMgr"):SwitchCustomMsgLib(self._sstype.modpacketid or "")
  local vcActorMgr = GetInst("VCActorMgr")
  local uin = AccountManager:getUin() ~= 0 and AccountManager:getUin()
  local actorPath = self:GetActorPath(param)
  local actor = vcActorMgr:GetActorById(actorPath, vcActorId)
  if not actor then
    actor = vcActorMgr:CreateActor(actorPath, vcActorId)
    vcActorMgr:Save()
    if param.isNewActorCB then
      pcall(param.isNewActorCB)
    end
    GetInst("VisualCodeInfoManager"):AddActor(vcActorId)
  end
  if not actor then
    return
  end
  vcActorMgr:SelectActor(actorPath, actor.id, self._sstype)
  actor:Load()
  self._vcActor = actor
  self._vcActorId = vcActorId
  self._actorName = param.actorName or GetS(300217)
  self._uiid = param.uiid
  GetInst("VisualCodeInfoManager"):ResetCurrentActorEventAndBlockCount()
  local count = actor:GetWorkspaceCount()
  if count == 0 then
    local workSpace = actor:CreateWorkspace()
    if workSpace then
      local name = self:GetNewWorkSpaceName()
      if name then
        actor:SetWorkspaceName(workSpace.id, name)
        GetInst("CodeActorMgr"):ModifyWorkSpaceName(workSpace.id, name)
      end
      local ok = actor:SelectWorkspace(workSpace.id)
      GetInst("VCWorkSpaceMgr"):SaveMainWorkspace()
      actor:Save()
      if not ok then
        print("SelectWorkspace not ok!")
      end
      print("VisualCodeUIHelper CreateWorkspace: " .. workSpace.id)
    else
      print("CreateWorkspace not ok!")
    end
  else
    local maxDate = 0
    local chooseId = param.chooseWorkSapceId or actor:GetChooseWorksapceId()
    if nil == chooseId or nil == actor:GetWorkspaceById(chooseId) then
      for i = 1, count do
        local tmpWorkSpace = actor:GetWorkspaceByIndex(i)
        if maxDate == 0 or maxDate < tmpWorkSpace.modifyTime then
          maxDate = tmpWorkSpace.modifyTime
          chooseId = tmpWorkSpace.id
        end
      end
    end
    if chooseId ~= nil then
      local ok = actor:SelectWorkspace(chooseId)
      if not ok then
        print("from WorkspaceList SelectWorkspace not ok !")
      end
      print("VisualCodeUIHelper choose WorkSpace: " .. chooseId)
    end
  end
  if param.notReport then
    print("VisualCodeUIHelper OnEnter ok !")
    return
  end
  print("enterActor workSapceCount", actor:GetId(), count)
  local standby2 = 1
  if self.actorType == VisualCodeDef.ActorType.UI then
    standby2 = 2
  elseif self.packageUUID == ModMgr:getMapDefaultModUUID() then
    standby2 = 3
  elseif self.packageUUID then
    standby2 = 4
  end
  local eventTb = {
    from_scene = getLastRptsID(),
    standby2 = standby2
  }
  self.enterEventTab = eventTb
  self.enterTime = os.time()
  GetInst("UGCCommon"):UGCStandReportEvent("5010", "MINI_CODE_MAININTERFACE", "-", "mode_enter", eventTb)
end

function VisualCodeUIHelper:CreateBlockToWorkSpaceByCfg(cfg)
  local cmdMG = GetInst("VisualCodeCmdManager")
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local blockId = VCGenUUIDString()
  local setName = cfg.UISetName
  cfg.UISetName = nil
  if not setName and cfg.extraParam then
    setName = cfg.extraParam[VisualCodeDef.ExtraParamKey.Name]
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local block
  if cfg.blockType == VSBlockType.TriggerBlock then
    block = MainWorkspace:CreateTriggerBlock(cfg, optId, setName)
  else
    block = MainWorkspace:CreateTopBlock(cfg, optId, setName)
  end
end

function VisualCodeUIHelper:ClearUp()
  self._currentScale = 1
  self._isDraingNode = false
  self._touchOneBlock = -1
  self._selectedScriptNode = nil
  self._msgHandler:unregByEventTab(self._EventList)
  self._vcActorId = nil
  self._vcActor = nil
  self._actorName = ""
  self._copyComments = nil
  self._isClickParam = false
  self._isHasMove = false
  self._blockShowDesc = false
  self._touchModel = VisualCodeDef.TouchModel.None
  self._touchSwallow = false
  self.packageUUID = ""
end

function VisualCodeUIHelper:ClearCopy()
  self._copyInfo = {}
end

function VisualCodeUIHelper:ClearClickData()
  self._isClickParam = false
  self._isHasMove = false
  self._touchOneBlock = -1
  self._isDraingNode = false
  self._touchSwallow = false
end

function VisualCodeUIHelper:SpecialParam(param)
  if param.actorType == VisualCodeDef.ActorType.Craft and (not param.actorName or param.actorName == "") then
    local uuid = param.packageUUID
    if uuid == "" then
      uuid = ModMgr:getMapDefaultModUUID()
    end
    local gamemod = ModMgr:getMapModByUUID(uuid)
    if gamemod then
      local def = gamemod:GetCraftingDefById(param.actorDefId)
      if def then
        local itemDef = ModEditorMgr:getBlockItemDefById(def.ResultID) or ModEditorMgr:getItemDefById(def.ResultID) or ItemDefCsv:get(def.ResultID)
        if itemDef then
          param.actorName = itemDef.Name
          return
        end
      end
    end
    param.actorName = ""
  end
end

function VisualCodeUIHelper:InitSsType(param)
  return GetInst("VCActorMgr"):InitSsType(param)
end

function VisualCodeUIHelper:GetActorPath(param)
  return GetInst("VCActorMgr"):GetActorPath(param)
end

function VisualCodeUIHelper:GetSStype()
  return self._sstype
end

function VisualCodeUIHelper:GetVCActorId()
  return self._vcActorId
end

function VisualCodeUIHelper:GetVCActor()
  return self._vcActor
end

function VisualCodeUIHelper:SetVCActor(actor)
  self._vcActor = actor
end

function VisualCodeUIHelper:GetActorName()
  return self._actorName
end

function VisualCodeUIHelper:GetCurUUID()
  return self.packageUUID
end

function VisualCodeUIHelper:changeScale(newScale)
  if math.abs(self._currentScale - newScale) < 1.0E-5 then
    return
  end
  self._currentScale = newScale
end

function VisualCodeUIHelper:GetScale()
  return self._currentScale
end

function VisualCodeUIHelper:SetDraingStatus(flg)
  self._isDraingNode = flg
end

function VisualCodeUIHelper:isDragingNode()
  return self._isDraingNode
end

function VisualCodeUIHelper:TouchingBlockID(id)
  self._touchOneBlock = id
end

function VisualCodeUIHelper:GetTouchingBlockID()
  return self._touchOneBlock ~= "" and self._touchOneBlock or ""
end

function VisualCodeUIHelper:SetIsClickParam(flag)
  self._isClickParam = flag
end

function VisualCodeUIHelper:GetIsClickParam()
  return self._isClickParam
end

function VisualCodeUIHelper:SetIsHasMove(flag)
  self._isHasMove = flag
end

function VisualCodeUIHelper:GetIsHasMove()
  return self._isHasMove
end

function VisualCodeUIHelper:SetTouchModel(touchModel)
  self._touchModel = touchModel
end

function VisualCodeUIHelper:GetTouchModel()
  return self._touchModel
end

function VisualCodeUIHelper:SetTouchSwallow(flg)
  self._touchSwallow = flg
end

function VisualCodeUIHelper:GetTouchSwallow()
  return self._touchSwallow
end

function VisualCodeUIHelper:EventTab()
  local switch = {
    [VisualCodeDef.msg.CLICK_EMPTY] = function(eventName, param)
      self:SetSelectedNode(nil)
    end,
    [VisualCodeDef.msg.CLICK_BLOCK] = function(eventName, param)
      self:SetSelectedNode(param and param.block)
    end,
    [VisualCodeDef.msg.CLICK_BLOCK_PARAMS] = function(eventName, param)
      self:SetSelectedNode(param and param.block)
    end,
    [VisualCodeDef.msg.SET_BLOCK_PARAMS] = function(eventName, param)
      if param and param.blockCfg and param.valuetype and param.valuetype == VisualCodeDef.ParamType.CodeBlock then
        GetMusicManager():PlaySound2D("sounds/misc/code_place.ogg", 1)
      end
      if param.value then
        local value = param.paramid == 1037 and ScriptSupportFunc:Buff2Csvid(param.value) or param.value
        value = GetInst("VisualCodeDataManager"):TransfomCurrent2Origin(param.paramid, value, true)
        if param.paramid == 1037 and DefMgr and DefMgr.isCustomStatus and DefMgr:isCustomStatus(value) then
          value = value * 1000 + 1
        end
        param.value = value
      end
      self:SetSelectedValue(param)
    end,
    [VisualCodeDef.msg.MENU_BTN_COPY_All] = function(eventName, param)
      self:CopyBlockAll()
    end,
    [VisualCodeDef.msg.MENU_BTN_COPY_BLOCK] = function(eventName, param)
      self:CopyBlock(param and param.blockId)
      self:SetCopyComments(nil)
    end,
    [VisualCodeDef.msg.CLICK_BLOCK] = function(eventName, param)
      self:SetSelectedNode(param and param.block)
    end,
    [VisualCodeDef.msg.CLEAR_SELECT_BLOCK] = function(eventName, block)
      if block then
        if block == self._selectedScriptNode then
          self._selectedScriptNode = nil
        end
      else
        self._selectedScriptNode = nil
      end
    end,
    [VisualCodeDef.msg.COPY_FROM_CURRENT_SELECT_BLOCK] = function(eventName)
      local luaBlock = self:GetCtrlBlockBySelectNode()
      if luaBlock then
        self:CopyBlock(luaBlock:GetId())
        self:SetCopyComments(nil)
      end
    end
  }
  return switch
end

function VisualCodeUIHelper:ClearSelectedNode()
  self._selectedScriptNode = nil
end

function VisualCodeUIHelper:SetSelectedNode(node)
  if self._selectedScriptNode and self._selectedScriptNode ~= node and self._selectedScriptNode:IsValid() then
    self._selectedScriptNode:SetIsSelected(false)
  end
  self._selectedScriptNode = node
  if node then
    node:SetIsSelected(true)
  end
end

function VisualCodeUIHelper:SetSelectedValue(data)
  if self._selectedScriptNode and self._selectedScriptNode:IsValid() and self._selectedScriptNode.SetSelectedParams then
    self._selectedScriptNode:SetSelectedParams(data)
  end
end

function VisualCodeUIHelper:GetSelectedNode()
  if self._selectedScriptNode and self._selectedScriptNode:IsValid() then
    return self._selectedScriptNode
  end
  return nil
end

function VisualCodeUIHelper:GetCtrlBlockBySelectNode()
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

function VisualCodeUIHelper:GetAllBlocks()
  local ret = {}
  local creater = GetInst("VisualCodeCreater")
  local mainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local topBlockDB = mainWorkspace:GetTopBlockDB()
  for id, _ in pairs(topBlockDB) do
    local luaBlock = creater:GetLuaNode(id)
    if luaBlock then
      table.insert(ret, luaBlock)
    else
      print("Error: not find the TopBlock:" .. id)
    end
  end
  return ret
end

function VisualCodeUIHelper:walkBlock(topBlock)
  local nCount = 1
  local tBlocks = {topBlock}
  while 0 < #tBlocks do
    local block = tBlocks[1]
    table.remove(tBlocks, 1)
    if block.messages then
      for _, message in ipairs(block.messages) do
        local args = message.args
        if args then
          for _, arg in ipairs(args) do
            if arg.nextBlock then
              nCount = nCount + 1
              table.insert(tBlocks, arg.nextBlock)
            end
          end
        end
      end
    end
    if block.type and block.type == "trigger_block" and block.children then
      local event = block.children.event
      if event then
        for _, blockGroup in pairs(event) do
          local blockInblockGroup = blockGroup.block
          if blockInblockGroup then
            nCount = nCount + 1
            table.insert(tBlocks, blockInblockGroup)
          end
        end
      end
      local condition = block.children.condition
      if condition then
        for _, blockGroup in pairs(condition) do
          local blockInblockGroup = blockGroup.block
          if blockInblockGroup then
            nCount = nCount + 1
            table.insert(tBlocks, blockInblockGroup)
          end
        end
      end
      local action = block.children.action
      if action then
        for _, blockGroup in pairs(action) do
          local blockInblockGroup = blockGroup.block
          if blockInblockGroup then
            nCount = nCount + 1
            table.insert(tBlocks, blockInblockGroup)
          end
        end
      end
    end
    if block.nextBlock then
      nCount = nCount + 1
      table.insert(tBlocks, block.nextBlock)
    end
  end
  return nCount
end

function VisualCodeUIHelper:WorkSapceEventAndBlockCount()
  local mainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local curActor = self:GetVCActor()
  if not mainWorkspace or not curActor then
    return
  end
  local count = 0
  local blockCount = 0
  local topBlockDB = mainWorkspace:GetTopBlockDB()
  if topBlockDB then
    for _, blockData in pairs(topBlockDB) do
      local blockType = blockData.blockType
      if blockType == VSBlockType.Event or blockType == VSBlockType.TriggerBlock or blockType == VSBlockType.Function then
        count = count + 1
      end
      blockCount = blockCount + self:walkBlock(blockData)
    end
  end
  GetInst("VisualCodeInfoManager"):SetActorEventAndBlockCount(curActor:GetId(), mainWorkspace:GetId(), count, blockCount)
end

function VisualCodeUIHelper:ChooseNextWorkSapceId(WorkSpaceId)
  if not self._vcActor then
    return
  end
  if not WorkSpaceId then
    return self._vcActor.curWorkspaceId
  else
    local vcActor = self._vcActor
    local workSpaceList = {}
    local num = vcActor:GetWorkspaceCount()
    for i = 1, num do
      local tmpWorkSpace = vcActor:GetWorkspaceByIndex(i)
      if not vcActor:IsInDeletedWorkspaceIds(tmpWorkSpace.id) then
        table.insert(workSpaceList, tmpWorkSpace)
      end
    end
    table.sort(workSpaceList, function(a, b)
      return a.modifyTime < b.modifyTime
    end)
    local findFlag = false
    local chooseTargetId
    for index, value in ipairs(workSpaceList) do
      if value.id == WorkSpaceId then
        findFlag = true
      elseif value.uin ~= AccountManager:getUin() and not value.visible then
      else
        chooseTargetId = value.id
      end
      if findFlag and chooseTargetId then
        return chooseTargetId
      end
    end
    local newId = self:CreateWorkSpaceAndChoose()
    return newId
  end
end

function VisualCodeUIHelper:CopyBlockAll()
end

function VisualCodeUIHelper:CopyBlock(blockId)
  if not blockId then
    return
  end
  self._copyInfo = nil
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local blockData = MainWorkspace:GetBlockById(blockId)
  if blockData then
    local cfg = blockData:ToTable()
    if not cfg.x or not cfg.y then
      local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(blockId)
      if luaNode then
        local pos = luaNode:GetPosition()
        local posTab = {
          luaNode:GetUiNode():localToGlobal({
            x = pos.x + 50,
            y = pos.y + 50
          })
        }
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.TO_STAGELAYER_POS, {tab = posTab})
        cfg.x = posTab[1].x
        cfg.y = posTab[1].y
      end
    end
    local data = {}
    data.blockData = {cfg}
    self._copyInfo = data
  end
end

function VisualCodeUIHelper:GetCopyInfo()
  return self._copyInfo
end

function VisualCodeUIHelper:SetCopyInfo(info)
  self._copyInfo = info
end

function VisualCodeUIHelper:SetCopyComments(info)
  self._copyComments = info
end

function VisualCodeUIHelper:GetCopyComments()
  return self._copyComments
end

function VisualCodeUIHelper:RefreshBlockName(blockId, name)
  if not blockId then
    return
  end
  local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(blockId)
  if luaNode then
    if name then
      luaNode:SetBlockName(name)
    end
    luaNode:RefreshBlockName()
  end
end

function VisualCodeUIHelper:GetNewBlockName(blockType, defId)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if blockType == VSBlockType.TriggerBlock then
    return GetS(13001) .. (MainWorkspace:GetTriggerBlockIndex() or 100)
  elseif blockType == VSBlockType.Function then
    local count = 1
    while true do
      local newName = GetS(300178) .. (self._vcActor:GetCustomFuncIndex() or 100)
      if GetInst("VCFunctionMgr"):CanUseFuntionName(newName) then
        return newName
      end
      if 50 < count then
        return newName
      end
      count = count + 1
    end
  elseif blockType == VSBlockType.Event then
    if defId then
      local def = GetInst("VisualCodeDataManager"):GetBlockDef(defId, blockType)
      if def and def.messages and def.messages[1] and def.messages[1].msg then
        local oldMsg = def.messages[1].msg
        
        local function func(msg)
          local length = msg and string.len(msg) or 0
          if length <= 0 then
            return nil
          end
          local token = {}
          local begin = 1
          while true do
            local b, e, s = string.find(msg, "(%%%d+)", begin)
            if s then
              if begin < b then
                table.insert(token, string.sub(msg, begin, b - 1))
              end
              table.insert(token, "X")
              begin = e + 1
            else
              if length >= begin then
                table.insert(token, string.sub(msg, begin, -1))
              end
              break
            end
          end
          return table.concat(token)
        end
        
        local newMsg = func(oldMsg)
        return newMsg .. (MainWorkspace:GetEventBlockIndex() or 100)
      end
    end
    return GetS(13012) .. (MainWorkspace:GetEventBlockIndex() or 100)
  end
  return nil
end

function VisualCodeUIHelper:GetNewWorkSpaceName()
  local index = self._vcActor:GetWorkspaceIndex()
  return GetS(13010) .. (index or "100")
end

function VisualCodeUIHelper:ClassTypeToActorType(classType)
  local cfg = {
    block = VisualCodeDef.ActorType.Block,
    actor = VisualCodeDef.ActorType.Actor,
    item = VisualCodeDef.ActorType.Item,
    craft = VisualCodeDef.ActorType.Craft,
    furnace = VisualCodeDef.ActorType.Furnace,
    plot = VisualCodeDef.ActorType.Plot,
    status = VisualCodeDef.ActorType.Status
  }
  return cfg[classType]
end

function VisualCodeUIHelper:ConstructVCActroIdAndPath(actorClass, actorType, orginId, packageUUID)
  local plugintype = actorClass
  if actorType == VisualCodeDef.ActorType.Global then
    plugintype = "game"
  elseif actorType == VisualCodeDef.ActorType.UI then
    plugintype = "coustomui"
    packageUUID = nil
  end
  if packageUUID == ModMgr:getMapDefaultModUUID() then
    packageUUID = nil
  end
  local flag = true
  local sstype = ScriptSupportCtrl:makeSSType(plugintype, orginId, 2, packageUUID, flag)
  local vcActorId = ScriptSupportSetting:typeToName(sstype)
  local param = {packageUUID = packageUUID, actorType = actorType}
  local path = self:GetActorPath(param)
  return vcActorId, path
end

function VisualCodeUIHelper:GetEnterParam()
  local strType
  if self.actorType == VisualCodeDef.ActorType.Plot then
    local tBase = modeditor.config.plot[1]
    strType = tBase.Attr[2].CurVal.id
  end
  local craftId
  if self.actorType == VisualCodeDef.ActorType.Craft then
    local tBase = modeditor.config.craft[1]
    local t = tBase.Attr[1]
    craftId = t.CurVal.id
  end
  local furnaceId
  if self.actorType == VisualCodeDef.ActorType.Furnace then
    local tBase = modeditor.config.furnace[1]
    local t = tBase.Attr[1]
    furnaceId = t.CurVal.id
  end
  local optObj = GetInst("VisualCodeInterface"):GetOperateObjParam()
  local actorId = optObj and optObj.id or 0
  return {
    actorType = self.actorType or VisualCodeDef.ActorType.Global,
    actorId = actorId,
    actorDefType = self.actorDefType,
    plotStrType = strType,
    craftFurnaceId = craftId or furnaceId,
    uiid = self._uiid
  }
end

function VisualCodeUIHelper:RefreshItemIconByCodeObjectType(gloaderComponent, itemData)
  local id = itemData.actorId
  if itemData.actorType == VisualCodeDef.ActorType.Global then
    gloaderComponent:setIcon("ui://ugc_visualcode/globalIcon")
  elseif itemData.actorType == VisualCodeDef.ActorType.UI then
    gloaderComponent:setIcon("ui://ugc_visualcode/uiIcon")
  elseif itemData.actorType == VisualCodeDef.ActorType.Block then
    GetInst("UGCCommon"):RefItemIcon(gloaderComponent, VisualCodeDef.selectorResource.block, id)
  elseif itemData.actorType == VisualCodeDef.ActorType.Item then
    GetInst("UGCCommon"):RefItemIcon(gloaderComponent, VisualCodeDef.selectorResource.item, id)
  elseif itemData.actorType == VisualCodeDef.ActorType.Actor then
    GetInst("UGCCommon"):RefItemIcon(gloaderComponent, VisualCodeDef.selectorResource.creature, id)
  elseif itemData.actorType == VisualCodeDef.ActorType.Status then
    GetInst("UGCCommon"):RefItemIcon(gloaderComponent, VisualCodeDef.selectorResource.buff, id)
  elseif itemData.actorType == VisualCodeDef.ActorType.Craft or itemData.actorType == VisualCodeDef.ActorType.Furnace then
    MiniuiSetItemIcon(tonumber(itemData.craftFurnaceId), gloaderComponent, true)
  elseif itemData.actorType == VisualCodeDef.ActorType.Plot then
    local strType = itemData.plotStrType
    local index = string.find(strType, "_")
    local id = string.sub(strType, index + 1, -1)
    if id and tonumber(id) > 0 then
      if string.find(strType, "mob") then
        MiniuiSetActorIcon(gloaderComponent, id)
      else
        MiniuiSetItemIcon(tonumber(id), gloaderComponent, true)
      end
    end
  end
end

function VisualCodeUIHelper:RefreshItemIcon(gloaderComponent)
  if not gloaderComponent or tolua.type(gloaderComponent) ~= "miniui.GLoader" then
    return
  end
  if not self.actorType then
    return
  end
  gloaderComponent:setCustomData("")
  local uuid = self.packageUUID
  local actorType = self.actorType
  local actorDefType = self.actorDefType
  local actorClass = CurEditorClass or self.actorClass
  if actorType == VisualCodeDef.ActorType.Global then
    gloaderComponent:setIcon("ui://ugc_visualcode/icon_globalactor")
  end
  if not self.actorDefId then
    return
  end
  if actorType == VisualCodeDef.ActorType.UI then
    GetInst("UGCCommon"):RefItemIcon(gloaderComponent, VisualCodeDef.selectorResource.customui, self.actorDefId)
  elseif actorType == VisualCodeDef.ActorType.Block then
    GetInst("UGCCommon"):RefItemIcon(gloaderComponent, VisualCodeDef.selectorResource.block, self.actorDefId)
  elseif actorType == VisualCodeDef.ActorType.Item then
    GetInst("UGCCommon"):RefItemIcon(gloaderComponent, VisualCodeDef.selectorResource.item, self.actorDefId)
  elseif actorType == VisualCodeDef.ActorType.Status then
    GetInst("UGCCommon"):RefItemIcon(gloaderComponent, VisualCodeDef.selectorResource.buff, self.actorDefId)
  elseif actorType == VisualCodeDef.ActorType.Craft then
    local resid = 0
    local def = DefMgr:getCraftingDef(self.actorDefId)
    resid = def and def.ResultID or self.actorDefId
    GetInst("UGCCommon"):RefItemIcon(gloaderComponent, VisualCodeDef.selectorResource.item, resid)
  elseif actorType == VisualCodeDef.ActorType.Furnace then
    local resid = 0
    local def = DefMgr:getFurnaceDef(self.actorDefId)
    resid = def and def.MaterialID or self.actorDefId
    GetInst("UGCCommon"):RefItemIcon(gloaderComponent, VisualCodeDef.selectorResource.item, resid)
  elseif actorType == VisualCodeDef.ActorType.Plot then
    local defId = self.actorDefId
    local def = ModMgr:tryGetNpcPlotDef(defId)
    if def then
      local defIcon = def.Icon
      local pos = string.find(defIcon, "_")
      if pos == nil then
        MiniuiSetItemIcon(200, gloaderComponent)
      else
        local plotId = string.sub(defIcon, pos + 1, -1)
        if plotId then
          if string.find(defIcon, "mob") then
            GetInst("UGCCommon"):RefItemIcon(gloaderComponent, VisualCodeDef.selectorResource.creature, tonumber(plotId))
          else
            GetInst("UGCCommon"):RefItemIcon(gloaderComponent, VisualCodeDef.selectorResource.item, tonumber(plotId))
          end
        end
      end
    end
  elseif actorType == VisualCodeDef.ActorType.Actor then
    GetInst("UGCCommon"):RefItemIcon(gloaderComponent, VisualCodeDef.selectorResource.creature, self.actorDefId)
  end
end

function VisualCodeUIHelper:TriggerEventCfg()
  local cfg = {
    visual = true,
    Type = VisualCodeDef.ShowBlockType.EVENT,
    type = VCBlockName.Event,
    name = VCBlockName.Event,
    blockType = VSBlockType.Event,
    eventName = "EventClickBlock",
    preStatement = VSStatementType.Null,
    nextStatement = VSStatementType.Input,
    Icon = "trigger",
    messages = {
      {
        msg = GetS(13001)
      }
    }
  }
  return GetInst("VisualCodeDataManager"):ChangeBlockCfg(cfg)
end

function VisualCodeUIHelper:ReportAddCodeEvent(cfg)
  local repId = cfg.ID
  local type = cfg.Type or cfg.BlockType or cfg.blockType
  if not repId and type == VSBlockType.Variable then
    repId = cfg.value or cfg.tempVarId
  elseif not repId and type == VSBlockType.Function then
    repId = 102
  elseif not repId and type == VSBlockType.TriggerBlock then
    repId = 101
  end
  local eventTb = {standby1 = repId}
  GetInst("UGCCommon"):UGCStandReportEvent("5010", "MINI_CODE_MAININTERFACE", "AddCode", "click", eventTb)
end

function VisualCodeUIHelper:CreateWorkSpaceAndChoose()
  local actor = self:GetVCActor()
  if not actor then
    return
  end
  local workSpace = actor:CreateWorkspace()
  if workSpace then
    local ok = actor:SelectWorkspace(workSpace.id)
    local name = GetInst("VisualCodeUIHelper"):GetNewWorkSpaceName()
    if name then
      actor:SetWorkspaceName(workSpace.id, name)
    end
    GetInst("VCWorkSpaceMgr"):SaveMainWorkspace()
    actor:Save()
    if not ok then
      print("SelectWorkspace not ok!")
    end
    GetInst("UGCCommon"):UGCStandReportEvent("5011", "MINI_CODEGROUP_GROUPOPERATION", "AddGroup", "click", {standby1 = "create"})
    print("VisualCodeCanvasListModel CreateWorkSpaceAndChoose: " .. workSpace.id)
    return workSpace.id
  else
    print("CreateWorkspace not ok!")
  end
end

function VisualCodeUIHelper:ChooseActorWorkSpace(workSpaceId)
  local actor = self:GetVCActor()
  if not actor then
    return
  end
  GetInst("VisualCodeUIHelper"):WorkSapceEventAndBlockCount()
  if not actor:SelectWorkspace(workSpaceId) then
    print("ChooseActorWorkSpace not ok!" .. workSpaceId)
  else
    print("ChooseActorWorkSpace :" .. workSpaceId)
  end
end

function VisualCodeUIHelper:SetWindowRect(rect)
  self._windowRect = rect
end

function VisualCodeUIHelper:GetWindowRect(rect)
  return self._windowRect
end
