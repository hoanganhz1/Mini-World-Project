local instance
local AIDataAdapter = Class("AIDataAdapter")

function AIDataAdapter:GetInst()
  if instance == nil then
    instance = ClassList.AIDataAdapter.instance()
  end
  return instance
end

function AIDataAdapter:Init()
  self.define = {}
  self.define.toolSortDef = {
    {
      name = GetS(13012),
      category = "Event",
      color = cc.c3b(11, 165, 232),
      strokeColor = cc.c3b(9, 132, 186),
      blocklist = {},
      uiWidth = 370
    },
    {
      name = "\232\163\133\233\165\176\229\153\168",
      category = "Decorator",
      color = cc.c3b(163, 92, 255),
      strokeColor = cc.c3b(85, 135, 62),
      blocklist = {},
      uiWidth = 330
    },
    {
      name = GetS(20411),
      category = "Combine",
      color = cc.c3b(255, 174, 16),
      strokeColor = cc.c3b(42, 93, 168),
      blocklist = {},
      uiWidth = 350
    },
    {
      name = GetS(13013),
      category = "Condition",
      color = cc.c3b(144, 191, 79),
      strokeColor = cc.c3b(7, 153, 150),
      blocklist = {},
      uiWidth = 330
    },
    {
      name = GetS(13014),
      category = "Action",
      color = cc.c3b(60, 131, 237),
      strokeColor = cc.c3b(175, 130, 50),
      blocklist = {},
      uiWidth = 330
    },
    {
      name = GetS(300151),
      category = "Value",
      color = cc.c3b(9, 191, 187),
      strokeColor = cc.c3b(20, 154, 106),
      blocklist = {},
      uiWidth = 300
    },
    {
      name = GetS(15452),
      category = "Variable",
      color = cc.c3b(236, 129, 7),
      strokeColor = cc.c3b(194, 98, 85),
      blocklist = {},
      uiWidth = 300
    },
    [9] = {
      name = GetS(15452),
      category = "Variable",
      color = cc.c3b(236, 129, 7),
      strokeColor = cc.c3b(194, 98, 85),
      blocklist = {},
      uiWidth = 300
    }
  }
  self:InitBlockData()
end

function AIDataAdapter:DealMsg(msg, baseMsg)
  local cfgMgr = GetInst("AIBlockCfgMgr")
  local argsInfo = VCParseMsgToken(msg.msg)
  local params = {}
  if argsInfo then
    for i = 1, #argsInfo do
      local param = {}
      if type(argsInfo[i]) == "number" and msg.args then
        local info = msg.args[argsInfo[i]]
        if info then
          param.uuid = info.uuid
          param.InputType = info.InputType
          param.valuetype = info.valuetype
          param.name = info.name or info.Name
          param.eventArgName = info.eventArgName
          param.output = info.output
          param.checktype = info.checktype
          param.referId = info.referId
          param.CheckId = info.CheckId
          param.paramid = info.CheckId or info.paramid
          param.value = info.Value or info.value
          param.LeftOrRight = info.LeftOrRight
          param.leftorright = param.LeftOrRight
          param.valuetype = info.ParamType
          param.BlockType = info.BlockType
          if baseMsg and baseMsg.args then
            local baseInfo = baseMsg.args[argsInfo[i]]
            if baseInfo then
              param.check = baseInfo.check
              param.checktype = baseInfo.checktype
              param.input = baseInfo.input
            end
          end
          if param.valuetype == AIDefine.ParamType.Enum then
            param.enumid = param.value
          end
          if info.innerOutputer then
            param.innerOutputer = self:ConvertNodeCfgToUI(info.innerOutputer)
          end
          if info.InputType == AIDefine.InputType.Vec3 and info.messages then
            param.params = self:ChangeNormalMsg(info.messages)
          end
        end
      else
        param.InputType = AIDefine.InputType.Label
        param.value = argsInfo[i]
      end
      table.insert(params, param)
    end
  end
  return params
end

function AIDataAdapter:GetSpliceWholeBlockValue(nodeCfg, paramTab)
  if type(nodeCfg) ~= "table" or type(nodeCfg.params) ~= "table" or type(paramTab) ~= "table" then
    return ""
  end
  local blockValue, startIndex = self:GetMultiLineBlockValue(nodeCfg.params, paramTab, 0)
  return blockValue
end

function AIDataAdapter:GetMultiLineBlockValue(multiNodeCfg, paramTab, startIndex)
  local multiBlockValue = ""
  local useParamNum = 0
  if type(multiNodeCfg) ~= "table" or type(paramTab) ~= "table" or type(startIndex) ~= "number" then
    return multiBlockValue, useParamNum
  end
  for index, singleCfgParam in ipairs(multiNodeCfg) do
    local singleBlockValue, singleIndexNum = self:GetSpliceSingleBlockValue(singleCfgParam, paramTab, startIndex)
    if type(singleBlockValue) == "string" then
      multiBlockValue = multiBlockValue .. singleBlockValue
    end
    if type(singleIndexNum) == "number" then
      useParamNum = useParamNum + singleIndexNum
    end
  end
  return multiBlockValue, useParamNum
end

function AIDataAdapter:GetSpliceSingleBlockValue(singleNodeCfg, paramTab, startIndex)
  local singleBlockValue = ""
  local useParamNum = 0
  if type(singleNodeCfg) ~= "table" or type(paramTab) ~= "table" or type(startIndex) ~= "number" then
    return singleBlockValue, useParamNum
  end
  for index, nodeCfg in ipairs(singleNodeCfg) do
    if nodeCfg.InputType == AIDefine.InputType.Label then
      singleBlockValue = singleBlockValue .. nodeCfg.value
    else
      useParamNum = useParamNum + 1
      local paramIndex = startIndex + useParamNum
      if paramIndex <= #paramTab then
        local param = paramTab[paramIndex]
        local blockBoardValue = self:GetBlockBoardValueByType(param, nodeCfg)
        if blockBoardValue ~= nil then
          if type(blockBoardValue) == "string" then
            if string.len(blockBoardValue) == 0 then
              blockBoardValue = GetS(9400152)
            end
            blockBoardValue = string.format("\"%s\"", blockBoardValue)
            singleBlockValue = singleBlockValue .. blockBoardValue
          else
            singleBlockValue = singleBlockValue .. tostring(blockBoardValue)
          end
        end
      end
    end
  end
  return singleBlockValue, useParamNum
end

function AIDataAdapter:GetBlockBoardValueByType(param, cfgParam)
  if type(param) ~= "table" then
    return ""
  end
  if type(param.valtype) ~= "string" then
    return ""
  end
  if param.valtype == "actor" then
    if type(param.val) ~= "table" or type(param.val.name) ~= "string" then
      return ""
    end
    return param.val.name
  elseif param.valtype == "val" then
    if type(param.val) ~= "string" and type(param.val) ~= "boolean" and type(param.val) ~= "number" then
      return ""
    end
    local curVal = param.val
    if type(curVal) == "number" then
      curVal = string.format("%.2f", curVal)
    end
    return curVal
  elseif param.valtype == "array" then
    return ""
  elseif param.valtype == "area" then
    if not cfgParam or type(cfgParam.paramid) ~= "number" or type(cfgParam.value) ~= "number" then
      return ""
    end
    if cfgParam.paramid ~= 1001 then
      return ""
    end
    if not TriggerObjLibMgr or type(TriggerObjLibMgr.getAreaDataByUUID) ~= "function" then
      return ""
    end
    local areaData = TriggerObjLibMgr:getAreaDataByUUID(cfgParam.value)
    if areaData and type(areaData.name) == "string" then
      return areaData.name
    end
    return self:GetNodestr(cfgParam)
  elseif param.valtype == "pos" then
    if type(param.val) ~= "table" or type(param.val.x) ~= "number" or type(param.val.y) ~= "number" or type(param.val.z) ~= "number" then
      return ""
    end
    return "x=" .. param.val.x .. ",y=" .. param.val.y .. ",z=" .. param.val.z
  elseif param.valtype == "item" then
    if type(param.val) ~= "table" or type(param.val.num) ~= "number" or type(param.val.name) ~= "string" then
      return ""
    end
    return param.val.name
  elseif param.valtype == "player" then
    if type(param.val) ~= "table" or type(param.val.name) ~= "string" then
      return ""
    end
    return param.val.name
  elseif param.valtype == "actortype" then
    if type(param.val) ~= "table" or type(param.val.name) ~= "string" then
      return ""
    end
    return param.val.name
  elseif param.valtype == "blocktype" then
    if type(param.val) ~= "table" or type(param.val.name) ~= "string" then
      return ""
    end
    return param.val.name
  elseif param.valtype == "itemtype" then
    if type(param.val) ~= "table" or type(param.val.name) ~= "string" then
      return ""
    end
    return param.val.name
  elseif param.valtype == "effecttype" then
    if type(param.val) ~= "table" or type(param.val.name) ~= "string" then
      return ""
    end
    return param.val.name
  elseif param.valtype == "timer" then
    if type(param.val) ~= "table" or type(param.val.timerid) ~= "number" then
      return ""
    end
    if not BTService or type(BTService.GetSSObj) ~= "function" then
      return ""
    end
    local MiniTimer = BTService:GetSSObj("MiniTimer")
    if not MiniTimer or type(MiniTimer.getTimerTime) ~= "function" then
      return ""
    end
    local ret, timertime = MiniTimer:getTimerTime(param.val.timerid)
    if ret == ErrorCode.OK then
      return timertime
    end
    return ""
  elseif param.valtype == "enum" then
    if not cfgParam or type(cfgParam.enumid) ~= "number" then
      return ""
    end
    local csvConfig = GetInst("CsvConfig")
    if not csvConfig or type(csvConfig.GetOneLineById) ~= "function" then
      return ""
    end
    local enumcfg = csvConfig:GetOneLineById("CodeBlockEnum", cfgParam.enumid)
    if enumcfg and type(enumcfg.Name) == "string" then
      return enumcfg.Name
    end
    return ""
  elseif param.valtype == "msg" then
    if type(cfgParam.uuid) ~= "string" then
      return ""
    end
    local luaNode = GetInst("AIEditorFactory"):GetLuaNode(cfgParam.uuid)
    if not luaNode or tolua.type(luaNode.text) ~= "miniui.GBasicTextField" then
      return
    end
    return luaNode.text:getText()
  elseif param.valtype == "getName" then
    local str = self:GetNodestr(cfgParam)
    return str
  elseif param.valtype == "def" then
    local data = GetInst("VisualCodeDataManager"):GetParamInfo(cfgParam.paramid, cfgParam.valuetype, cfgParam.value)
    data = data or {}
    if data.desc then
      return data.desc
    else
      return ""
    end
  end
  return ""
end

function AIDataAdapter:GetNodestr(param)
  local str = ""
  if param.innerOutputer and param.innerOutputer.params and type(param.innerOutputer.params) == "table" then
    local tparam = param.innerOutputer.params
    for index, value in ipairs(tparam) do
      for key, val in ipairs(value) do
        if val.uuid then
          str = str .. self:GetNodestr(val)
        elseif val.value then
          str = str .. tostring(val.value)
        end
      end
    end
  elseif param.valuetype and param.value then
    if param.enumid then
      local csvConfig = GetInst("CsvConfig")
      if csvConfig and type(csvConfig.GetOneLineById) == "function" then
        local enumcfg = csvConfig:GetOneLineById("CodeBlockEnum", param.enumid)
        if enumcfg and type(enumcfg.Name) == "string" then
          str = str .. enumcfg.Name
        end
      end
    else
      str = str .. tostring(param.value)
    end
  end
  return str
end

function AIDataAdapter:ChangeNormalMsg(messages, baseMessages)
  local params = {}
  if messages and not messages[1] then
    messages = {messages}
  end
  if baseMessages and not baseMessages[1] then
    baseMessages = {baseMessages}
  end
  if not messages then
    return params
  end
  for i = 1, #messages do
    local tb = self:DealMsg(messages[i], baseMessages and baseMessages[i])
    if tb then
      table.insert(params, tb)
    end
  end
  return params
end

function AIDataAdapter:ConvertNodeCfgToUI(cfg)
  local retParams = {}
  local blockDef = GetInst("AIBlockCfgMgr"):GetBlocDataByID(cfg.ID) or {}
  retParams.Type = cfg.Type
  retParams.uuid = cfg.uuid or "0"
  retParams.TaskId = cfg.TaskId
  retParams.x = cfg.Position and cfg.Position.x
  retParams.y = cfg.Position and cfg.Position.y
  retParams.BlockType = cfg.BlockType
  retParams.RunSort = cfg.RunSort
  retParams.ID = cfg.ID
  retParams.params = self:ChangeNormalMsg(cfg.messages, blockDef.messages)
  retParams.com = cfg.com
  retParams.type = cfg.type
  retParams.InputType = cfg.InputType
  retParams.CheckId = cfg.CheckId
  retParams.LeftOrRight = cfg.LeftOrRight
  retParams.leftorright = retParams.LeftOrRight
  retParams.Desc = cfg.Desc
  retParams.comments = cfg.comments
  retParams.value = cfg.value or cfg.Value
  if retParams.BlockType then
    if retParams.ID then
      retParams.output = GetInst("AIBlockCfgMgr"):GetOutputByCheckID(retParams.ID)
    elseif cfg.referId then
      local tmp = utils.split(cfg.referId, "_")
      if tmp[1] == "msg" then
        local msginfo = GetInst("VCCustomMsgMgr"):GetMsgById(tmp[2])
        if msginfo and msginfo.argList then
          for i = 1, #msginfo.argList do
            local arginfo = msginfo.argList[i]
            if arginfo and arginfo.id == tmp[3] then
              if arginfo.checktype == "Number" then
                retParams.output = 6
                break
              end
              if arginfo.checktype == "String" then
                retParams.output = 11
              end
              break
            end
          end
        end
      end
    end
    retParams.Name = cfg.Name and cfg.Name ~= "" and cfg.Name or blockDef.defName
    retParams.SimpleDisplay = blockDef.SimpleDisplay
    retParams.Icon = blockDef.Icon
    if (#retParams.params == 0 or #retParams.params[1] == 0) and blockDef then
      if retParams.BlockType == AIDefine.AIBlockType.Variable or retParams.BlockType == AIDefine.AIBlockType.MapVar then
        blockDef.messages = {
          msg = retParams.Name
        }
      end
      local messages = blockDef.messages
      retParams.params = self:ChangeNormalMsg(messages)
    end
    retParams.TranParam = blockDef.TranParam
  end
  if not retParams.Name then
    local cfg = GetInst("AIBlockCfgMgr"):GetBlocDataByID(cfg.ID)
    if cfg then
      retParams.Name = cfg.Name
    end
  end
  retParams.Children = {}
  if cfg.children then
    for _, oneChild in ipairs(cfg.children) do
      local tmpCfg = self:ConvertNodeCfgToUI(oneChild)
      table.insert(retParams.Children, tmpCfg)
    end
  end
  retParams.Decorators = {}
  if cfg.Decorators then
    for _, one in ipairs(cfg.Decorators) do
      local tmpCfg = self:ConvertNodeCfgToUI(one)
      table.insert(retParams.Decorators, tmpCfg)
    end
  end
  return retParams
end

function AIDataAdapter:ConverProjectToUI(project)
  local ret = {}
  local rootNode = project:GetRootNode()
  if not rootNode then
    MiniLog("Not find the rootNode from project")
    return ret
  end
  local uiCfg = self:ConvertNodeCfgToUI(rootNode)
  table.insert(ret, uiCfg)
  local topNodes = project:GetTopNodes()
  if topNodes then
    for uuid, node in pairs(topNodes) do
      local tmpUICfg = self:ConvertNodeCfgToUI(node)
      table.insert(ret, tmpUICfg)
    end
  end
  return ret
end

function AIDataAdapter:GetToolBoxList()
  self.blockToolList = UgcDeepCopy(self.define.toolSortDef)
  local csvConfig = GetInst("CsvConfig")
  local lineSize = csvConfig:GetLineNum("AIAbilityConfig")
  local row
  for i = 1, lineSize do
    row = csvConfig:GetOneLineValues("AIAbilityConfig", i)
    local blockDef = GetInst("AIBlockCfgMgr"):CsvToBlockDef(row)
    if blockDef and row and row.Type and self.blockToolList[row.Type] then
      local typeList = self.blockToolList[row.Type].blocklist
      local sortList = typeList[row.Sort]
      if not sortList then
        typeList[row.Sort] = {}
        sortList = typeList[row.Sort]
      end
      table.insert(sortList, blockDef)
    end
  end
  csvConfig:ClearOneCsvTab("AIAbilityConfig")
end

function AIDataAdapter:InitBlockData()
  self:GetToolBoxList()
end

function AIDataAdapter:GetBlockCfg()
  return self.blockToolList
end

function AIDataAdapter:GetBlockDef(blockDefId, blockType)
  if not blockDefId then
    return
  end
  if not blockType then
    for _, typeDef in pairs(self.blockToolList) do
      for _, sortList in pairs(typeDef.blocklist) do
        for _, cfg in ipairs(sortList) do
          if cfg.ID == blockDefId then
            return cfg
          end
        end
      end
    end
    return
  end
  local eventList = self.blockToolList[blockType].blocklist
  for _, sortList in pairs(eventList) do
    for _, cfg in ipairs(sortList) do
      if cfg.ID == blockDefId then
        return cfg
      end
    end
  end
end

function AIDataAdapter:GetCheckTypeName(checkType)
  local csvConfig = GetInst("CsvConfig")
  local lineSize = csvConfig:GetLineNum("CodeBlockParam")
  local row
  for i = 1, lineSize do
    row = csvConfig:GetOneLineValues("CodeBlockParam", i)
    if row and row.CheckType == checkType then
      return row
    end
  end
end

function AIDataAdapter:GetToolColor(type)
  local cfg = self.define.toolSortDef[type]
  if cfg then
    return cfg.color, cfg.strokeColor
  end
end

function AIDataAdapter:OffsetCfgPosition(cfg, offset)
  local func
  
  function func(tmpCfg)
    for _, childCfg in ipairs(tmpCfg.children or {}) do
      func(childCfg)
    end
    tmpCfg.Position.x = tmpCfg.Position.x + offset.x
    tmpCfg.Position.y = tmpCfg.Position.y + offset.y
  end
  
  func(cfg)
end

function AIDataAdapter:ClearCfgUUID(cfg)
  if cfg.children then
    for i = 1, #cfg.children do
      self:ClearCfgUUID(cfg.children[i])
    end
  end
  if cfg.Decorators then
    for i = 1, #cfg.Decorators do
      self:ClearCfgUUID(cfg.Decorators[i])
    end
  end
  if cfg.messages and cfg.messages.args then
    for i = 1, #cfg.messages.args do
      self:ClearCfgUUID(cfg.messages.args[i])
    end
  end
  if cfg.innerOutputer then
    self:ClearCfgUUID(cfg.innerOutputer)
  end
  cfg.uuid = nil
end

function AIDataAdapter:PrepareCopyInfo(copyInfo)
  local uuidReplace = {}
  for _, tmpCfg in ipairs(copyInfo.blockData) do
    local olduuid = tmpCfg.uuid
    self:ClearCfgUUID(tmpCfg)
    local newuuid = GetInst("AIUUIDManager"):GenNodeUUID()
    tmpCfg.uuid = newuuid
    uuidReplace[olduuid] = newuuid
  end
  for _, tmpCfg in ipairs(copyInfo.linkInfos) do
    tmpCfg.beginUUID = uuidReplace[tmpCfg.beginUUID]
    tmpCfg.targetUUID = uuidReplace[tmpCfg.targetUUID]
  end
end
