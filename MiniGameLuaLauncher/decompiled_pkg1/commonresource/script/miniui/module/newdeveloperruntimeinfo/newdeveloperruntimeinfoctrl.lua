local NewDeveloperRuntimeInfoCtrl = Class("NewDeveloperRuntimeInfoCtrl", ClassList.UIBaseCtrl)

function NewDeveloperRuntimeInfoCtrl:Create(param)
  return ClassList.NewDeveloperRuntimeInfoCtrl.new(param)
end

function NewDeveloperRuntimeInfoCtrl:Init(param)
  self.debugCheckbox = 1
  self.isUgc = false
  if AccountManager and AccountManager:getCurWorldDesc() and AccountManager:getCurWorldDesc().editorSceneSwitch == 1 then
    self.isUgc = true
  end
  self.data = {}
  self.data.triggers = {}
  self.data.blocks = {}
  scriptprintDataMgr:SetScriptCtrl(self)
  self.define = {}
  self.define.triggerLogTitleHeight = 51
  self.define.triggerLogTitleWidth = 537
  self.define.objectNameHeight = 40
  self.define.triggerNameHight = 57
  self.define.margin = 10
  self.define.runtimeItemFactor = 1000
  self.InfoItemIndexMap2UUID = {}
  self.define.textColor = {
    red = "[color=#e91515]",
    green = "[color=#01c210]",
    blue = "[color=#017cc2]",
    black = "[color=#373630]",
    orange = "[color=#e96415]"
  }
  self.define.textColorEnd = "[/color]"
  self.define.successIcon = "[img]ui://DeveloperRuntimeInfo/icon_yes_w[/img] "
  self.define.errorIcon = "[img]ui://DeveloperRuntimeInfo/icon_no_w[/img]   "
  self.define.tabString = "               "
  self.define.maxStringLength = 150
end

function NewDeveloperRuntimeInfoCtrl:Start()
  self.view:initView()
end

function NewDeveloperRuntimeInfoCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  local owid = param and param.owid or 0
  local blockedit = param and param.blockedit or false
  self.view.components.switch:setVisible(blockedit)
  local bopen = ScriptSupportDebug:getDebugOnOff()
  if bopen then
    self.view.components.switch:setState(1)
  else
    self.view.components.switch:setState(0)
  end
  self.view:showCenterContent(0)
  self.view:showRightFilterList(0)
  self.model:CheckIsNeededClearState(owid)
  self.model:OrganizeDataList()
  self.model:OrganizeInfoDataList()
  self.model:InitGroupFoldState()
  self.model:GetBlockList()
  self.model:OrganizeBlockDataList()
  self.model:InitBlockGroupFoldState()
  self:UpdateVarList()
  self.model:OrganizeTagList()
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    if blockedit or UGCModeMgr:IsRunning() then
      self:LabelBtnClick(1)
    else
      self:LabelBtnClick(2)
    end
  else
    self:LabelBtnClick(1)
  end
  self.schedulerKey = GetInst("MiniUIScheduler"):reg(function()
    self:update()
  end, 1, nil, 1, false)
end

function NewDeveloperRuntimeInfoCtrl:Reset()
  self.data = {}
  scriptprintDataMgr:SetScriptCtrl(nil)
  GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
end

function NewDeveloperRuntimeInfoCtrl:FGUIHandleEvent(eventName)
end

function NewDeveloperRuntimeInfoCtrl:LabelBtnClick(index)
  self.model:SetLabelState(index)
  if index == 1 then
    self.view.components.triggerBtn:setState(1)
    self.view.components.scriptBtn:setState(0)
    self.view.components.checkbox:setText(15453)
    self.view.widgets.mainCenterTip:setText(GetS(15464))
    self:UpdateGroupList()
  elseif index == 2 then
    self.view.components.triggerBtn:setState(0)
    self.view.components.scriptBtn:setState(1)
    self.view.components.checkbox:setText(15462)
    self.view.widgets.mainCenterTip:setText(GetS(15466))
    self:UpdateScriptLogFrame(true)
  end
end

function NewDeveloperRuntimeInfoCtrl:MainTitleCloseClick(obj, context)
  GetInst("NewDeveloperRuntimeInfoInterface"):CloseView()
end

function NewDeveloperRuntimeInfoCtrl:TriggerClick(obj, context)
  self:LabelBtnClick(1)
end

function NewDeveloperRuntimeInfoCtrl:ScriptClick(obj, context)
  self:LabelBtnClick(2)
end

function NewDeveloperRuntimeInfoCtrl:MainTitleDebugBtnClick(obj, context)
  local debugSwitch = ScriptSupportDebug:getDebugOnOff()
  ScriptSupportDebug:setDebugOnOff(not debugSwitch)
end

function NewDeveloperRuntimeInfoCtrl:MainTitleClearBtnClick(obj, context)
  local curLabel = self.model:GetLabelState()
  if 2 == curLabel then
    scriptprintDataMgr:ClearLog()
    self:UpdateScriptLogFrame(true)
  elseif 1 == curLabel then
    ScriptSupportDebug:clearLog()
    if self.isUgc then
      self.model:OrganizeBlockDataList()
      self.data.foldList = nil
      self.data.tickList = nil
      self.data.filterTickState = nil
      self.data.curSelectedIndex = nil
      self.data.infoFoldList = nil
      self.data.allGroupData = nil
      self.data.allInfoData = nil
      self.data.groupdata = nil
      self:updateBlocksLogInfos()
    else
      self.model:OrganizeInfoDataList()
      self.data.foldList = nil
      self.data.tickList = nil
      self.data.filterTickState = nil
      self.data.curSelectedIndex = nil
      self.data.infoFoldList = nil
      self.data.allGroupData = nil
      self.data.allInfoData = nil
      self:updateTriggersLogInfos()
    end
  end
end

function NewDeveloperRuntimeInfoCtrl:MainRightTitleCheckBoxClick(obj, context)
  local curLabel = self.model:GetLabelState()
  if 2 == curLabel then
    local state = self.model:GetScriptFilterState()
    self.model:SetScriptFilterState(not state)
    self:UpdateScriptLogFrame(true)
  elseif 1 == curLabel then
    if self.isUgc then
      self.model:SwitckBlockTickState()
    else
      self.model:SwitckTickState()
    end
    self:UpdateGroupList()
  end
end

function NewDeveloperRuntimeInfoCtrl:update()
  self:UpdateVarList()
end

function NewDeveloperRuntimeInfoCtrl:UpdateVarList()
  self.data.allVarData = self.model:GetVarData()
  self.view:RefreshVars(self.data.allVarData)
end

function NewDeveloperRuntimeInfoCtrl:UpdateScriptLogFrame(withTags)
  local curLabel = self.model:GetLabelState()
  if curLabel ~= 2 then
    return
  end
  self.data.script = {}
  self.data.script.datastring, self.data.script.line = self.model:GetLogString()
  self.data.script.tagList = self.model:GetTagList()
  self.data.script.tagTickList = self.model:GetTagTickList()
  self.data.script.tickstate = self.model:GetScriptFilterState()
  if withTags then
    self.view:UpdateScriptLogTags(self.data.script.tagList)
  end
  self.view:UpdateScriptLogFrame(self.data.script.datastring, self.data.script.line, self.data.script.tagList, self.data.script.tagTickList, self.data.script.tickstate)
end

function NewDeveloperRuntimeInfoCtrl:UpdateTriggersLogs()
  self.data.foldList, self.data.tickList = self.model:GetGroupFoldState()
  self.data.filterTickState = self.model:GetTickState()
  self.data.curSelectedIndex = self.model:GetCurSelectedIndex()
  self.data.infoFoldList = self.model:GetInfoFoldState()
  self.data.allGroupData = self.model:GetGroupData()
  self.data.allInfoData = self.model:GetInfoData()
  self.data.triggers = {}
  self:updateTriggersGroups()
  self:updateTriggersLogInfos()
end

function NewDeveloperRuntimeInfoCtrl:UpdateBlocksLogs()
  self.data.foldList, self.data.tickList = self.model:GetBlockGroupFoldState()
  self.data.filterTickState = self.model:GetBlockTickState()
  self.data.curSelectedIndex = self.model:GetCurBlockSelectedIndex()
  self.data.infoFoldList = self.model:GetBlockInfoFoldState()
  self.data.allGroupData = self.model:GetBlockInfo()
  self.data.allInfoData = self.model:GetBlockDataInfo()
  self.data.groupdata = self.model:GetBlockTriggerInfo()
  self.data.blocks = {}
  self:updateBlocksGroups()
  self:updateBlocksLogInfos()
end

function NewDeveloperRuntimeInfoCtrl:updateBlocksGroups()
  self.data.blocks.groupsInfos = {}
  self:CreateBlocksGroupsInfos(self.data.allGroupData, self.data.foldList, self.data.tickList, self.data.curSelectedIndex, self.data.filterTickState)
  self.view:UpdateBlockInfoList(self.data.blocks.groupsInfos)
end

function NewDeveloperRuntimeInfoCtrl:updateBlocksLogInfos()
  self.data.blocks.logsInfos = {}
  self:CreateBlocksLogsInfos(self.data.allGroupData, self.data.groupdata, self.data.allInfoData, self.data.infoFoldList, self.data.tickList, self.data.selectIndex)
  self.view:UpdateBlockRundataList(self.data.blocks.logsInfos)
end

function NewDeveloperRuntimeInfoCtrl:updateTriggersGroups()
  self.data.triggers.groupsInfos = {}
  self:CreateTriggerGroupsInfos(self.data.allGroupData, self.data.foldList, self.data.tickList, self.data.curSelectedIndex, self.data.filterTickState)
  self.view:UpdateBlockInfoList(self.data.triggers.groupsInfos)
end

function NewDeveloperRuntimeInfoCtrl:updateTriggersLogInfos()
  self.data.triggers.logsInfos = {}
  self:CreateTriggersLogsInfos(self.data.allGroupData, self.data.allInfoData, self.data.infoFoldList, self.data.tickList, self.data.selectIndex)
  self.view:UpdateBlockRundataList(self.data.triggers.logsInfos)
end

function NewDeveloperRuntimeInfoCtrl:MainLeftVarListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local label = item:getChild("varText")
  local varString = self.data.allVarData[index]
  label:setText(GenerateUBBStr(self.view:formatVarString(varString)))
  item:setViewHeight(label:getHeight())
end

function NewDeveloperRuntimeInfoCtrl:MainRightScriptTagsListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local state = self.data.script.tagTickList[index]
  local tagName = self.data.script.tagList[index]
  local tagCom = class.NDRCheckbox.new({
    checkbox = item,
    selected = state,
    nameStr = tagName,
    ownner = self,
    idx = index,
    onClick = function(self, ownner, obj, context)
      ownner.model:SetTagTickState(index, self:getState())
      ownner:UpdateScriptLogFrame()
    end
  })
end

function NewDeveloperRuntimeInfoCtrl:UpdateGroupList()
  self.view:showCenterContent(0)
  self.view:showRightFilterList(0)
  if self.isUgc then
    self:UpdateBlocksLogs()
  else
    self:UpdateTriggersLogs()
  end
end

function NewDeveloperRuntimeInfoCtrl:CreateBlocksGroupsInfos(allGroupData, foldList, tickList, curSelectedIndex, filterTickState)
  if not allGroupData then
    return
  end
  for index, value in ipairs(allGroupData) do
    if value.sstype then
      local mod = {
        type = 1,
        state = false,
        folderState = false
      }
      mod.name = self:GetGroupTypeText(value.sstype)
      if value.sstype.require and value.sstype.require.actorid then
        mod.id = value.sstype.require.actorid
      end
      local modidx = index
      table.insert(self.data.blocks.groupsInfos, mod)
      local foldStates = foldList[index]
      local tickStates = tickList[index]
      for idx, group in ipairs(value) do
        if group.groupname and group.id then
          local groupItem = {
            type = 2,
            name = group.groupname,
            id = group.id
          }
          if foldStates and idx <= #foldStates then
            groupItem.folderState = foldStates[idx]
          end
          local childState
          if tickStates and idx <= #tickStates then
            groupItem.state = tickStates[idx].tickState
            childState = tickStates[idx].childTickList
          end
          local groupidx = idx
          groupItem.value = {modIdx = modidx, groupIdx = groupidx}
          table.insert(self.data.blocks.groupsInfos, groupItem)
          if not groupItem.folderState then
            for key, trigger in pairs(group) do
              if trigger.triggerid and trigger.title then
                local triggerItem = {
                  type = 3,
                  name = trigger.title,
                  id = trigger.triggerid,
                  folderState = false
                }
                if childState and key <= #childState then
                  triggerItem.state = childState[key]
                end
                local triggeridx = key
                triggerItem.value = {
                  modIdx = modidx,
                  groupIdx = groupidx,
                  childIdx = triggeridx
                }
                table.insert(self.data.blocks.groupsInfos, triggerItem)
              end
            end
          end
        end
      end
    end
  end
end

function NewDeveloperRuntimeInfoCtrl:CreateTriggerGroupsInfos(allGroupData, foldList, tickList, curSelectedIndex, filterTickState)
  if not allGroupData then
    return
  end
  for index, value in ipairs(allGroupData) do
    if value.sstype then
      local mod = {
        type = 1,
        state = false,
        folderState = false
      }
      mod.name = self:GetGroupTypeText(value.sstype)
      if value.sstype.require and value.sstype.require.actorid then
        mod.id = value.sstype.require.actorid
      end
      local modidx = index
      table.insert(self.data.triggers.groupsInfos, mod)
      local foldStates = foldList[index]
      local tickStates = tickList[index]
      for idx, group in ipairs(value) do
        if group.groupname then
          local groupItem = {
            type = 2,
            name = group.groupname
          }
          if foldStates and idx <= #foldStates then
            groupItem.folderState = foldStates[idx]
          end
          local childState
          if tickStates and idx <= #tickStates then
            groupItem.state = tickStates[idx].tickState
            childState = tickStates[idx].childTickList
          end
          local groupidx = idx
          groupItem.value = {modIdx = modidx, groupIdx = groupidx}
          table.insert(self.data.triggers.groupsInfos, groupItem)
          if not groupItem.folderState then
            for key, trigger in pairs(group) do
              if trigger.triggerid and trigger.title then
                local triggerItem = {
                  type = 3,
                  name = trigger.title,
                  id = trigger.triggerid,
                  folderState = false
                }
                if childState and key <= #childState then
                  triggerItem.state = childState[key]
                end
                local triggeridx = key
                triggerItem.value = {
                  modIdx = modidx,
                  groupIdx = groupidx,
                  childIdx = triggeridx
                }
                table.insert(self.data.triggers.groupsInfos, triggerItem)
              end
            end
          end
        end
      end
    end
  end
end

function NewDeveloperRuntimeInfoCtrl:MainRightTriggerListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local data
  local isUgc = false
  if self.isUgc then
    isUgc = true
    data = self.data.blocks.groupsInfos[index]
  else
    data = self.data.triggers.groupsInfos[index]
  end
  if item and item.numChildren then
    local num = item:numChildren()
    if 0 < num then
      local child = item:getChildAt(num - 1)
      if child:getCustomData() then
        item:removeChildAt(num - 1)
      end
    end
  end
  if data.type == 1 then
    local node = UIPackage:createObject("DeveloperRuntimeInfo", "ObjectTitle")
    local ObjectName = node:getChild("m1_name")
    node:setCustomData(true)
    ObjectName:setText(data.name)
    item:addChild(node)
    item:setViewHeight(self.define.objectNameHeight)
  elseif data.type == 2 then
    local node = UIPackage:createObject("DeveloperRuntimeInfo", "TriggerGroupItem")
    node:setCustomData(true)
    local groupCheckbox = class.NDRCheckbox.new({
      checkbox = node,
      selected = not not data.state,
      nameStr = data.name,
      ownner = self,
      onClick = function(self, ownner, obj, context)
        if ownner.isUgc then
          ownner.model:SwitchBlockGroupTickState(data.value.modIdx, data.value.groupIdx)
          ownner:updateBlocksGroups()
          ownner:updateBlocksLogInfos()
        else
          ownner.model:SwitchGroupTickState(data.value.modIdx, data.value.groupIdx)
          ownner:updateTriggersGroups()
          ownner:updateTriggersLogInfos()
        end
      end
    })
    local foldBtn = node:getChild("n4")
    local foldClick = node:getChild("n5")
    if not data.folderState then
      foldBtn:setRotation(90)
    else
      foldBtn:setRotation(0)
    end
    local ctrl = self
    GetInst("MiniUIEventDispatcher"):addEventListener(foldClick, UIEventType_Click, function(obj, context)
      if self.isUgc then
        ctrl.model:SwitchBlockGroupFoldState(data.value.modIdx, data.value.groupIdx)
        ctrl:updateBlocksGroups()
      else
        ctrl.model:SwitchGroupFoldState(data.value.modIdx, data.value.groupIdx)
        ctrl:updateTriggersGroups()
      end
    end)
    item:addChild(node)
    item:setViewHeight(self.define.triggerNameHight)
  elseif data.type == 3 then
    local node = UIPackage:createObject("DeveloperRuntimeInfo", "TriggerItem")
    node:setCustomData(true)
    local triggerCheckbox = class.NDRCheckbox.new({
      checkbox = node,
      selected = not not data.state,
      nameStr = data.name,
      ownner = self,
      onClick = function(self, ownner, obj, context)
        if ownner.isUgc then
          ownner.model:SwitchBlockGroupTickState(data.value.modIdx, data.value.groupIdx, data.value.childIdx)
          ownner:updateBlocksLogInfos()
        else
          ownner.model:SwitchGroupTickState(data.value.modIdx, data.value.groupIdx, data.value.childIdx)
          ownner:updateTriggersLogInfos()
        end
      end
    })
    item:addChild(node)
    item:setViewHeight(self.define.triggerNameHight)
  end
end

function NewDeveloperRuntimeInfoCtrl:CreateBlocksLogsInfos(allGroupData, groupdata, allInfoData, infoFoldList, tickList, selectIndex)
  if not allInfoData then
    return
  end
  local triggerItemIndex = 0
  for index, value in ipairs(allInfoData) do
    local modpacketid = value.event and value.event.otherparams.modpacketid or ""
    local tickState = false
    local finded = false
    local triggernameTxt = ""
    local triggerid = ""
    if value then
      for i = 1, #tickList do
        for j = 1, #tickList[i] do
          for z = 1, #tickList[i][j].childTickList do
            triggernameTxt = allGroupData and allGroupData[i] and allGroupData[i][j] and allGroupData[i][j][z] and allGroupData[i][j][z].title or ""
            triggerid = allGroupData and allGroupData[i] and allGroupData[i][j] and allGroupData[i][j][z] and allGroupData[i][j][z].triggerid or 0
            if triggerid == value.triggerid then
              finded = true
              tickState = tickList[i][j].childTickList[z]
              break
            end
          end
          if finded then
            break
          end
        end
        if finded then
          break
        end
      end
      if tickState then
        local logInfoItem = {id = triggerid}
        triggerItemIndex = triggerItemIndex + 1
        local UUID = triggerid .. index * self.define.runtimeItemFactor
        local isFolded = infoFoldList[UUID]
        logInfoItem.folded = not not isFolded
        logInfoItem.id = UUID
        self.InfoItemIndexMap2UUID[triggerItemIndex] = UUID
        local timestamp = 57600 + value.exetime or 0
        local exetime = os.date("%H:%M:%S", timestamp)
        logInfoItem.title = triggernameTxt .. "(" .. exetime .. ")"
        if not isFolded then
          local loginfo = ""
          logInfoItem.logInfo = nil
          local childItemIndex = 1
          local prefixNameTxt = {
            15454,
            15455,
            15456
          }
          for n = 1, #value.items do
            local formatInfoNode = value.items[n]
            childItemIndex = childItemIndex + 1
            local data
            local itemid = formatInfoNode.paramid
            local ix = 0
            local nameTxt = ""
            local key = {
              "event",
              "condition",
              "action"
            }
            local setting = {}
            if itemid then
              if type(itemid) == "number" then
                local defcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockConfig", itemid)
                if defcfg then
                  local idxx = defcfg.Type
                  if 3 < idxx then
                    idxx = 3
                  end
                  nameTxt = GetS(prefixNameTxt[idxx])
                  for idx = 1, 10 do
                    local paramType = defcfg["ParamType" .. idx]
                    if not paramType or paramType == "" then
                      break
                    end
                    setting[idx] = SplitStrWithType(paramType, "|", true)[1]
                  end
                  setting.desc = defcfg.Desc
                else
                  nameTxt = GetS(prefixNameTxt[1])
                end
              elseif formatInfoNode.func then
                ix = 1
                nameTxt = GetS(300178)
                if groupdata[value.vcgid][itemid] then
                  setting = groupdata[value.vcgid][itemid].event[1]
                end
              else
                ix = 3
                nameTxt = GetS(prefixNameTxt[ix])
                setting = groupdata[value.vcgid][itemid].event[1]
              end
            end
            data = {
              factor = itemid,
              param = setting,
              rundata = formatInfoNode.rundata
            }
            nameTxt = nameTxt .. self:GetBlockItemOptionNameByID(data, modpacketid)
            local bFlag = formatInfoNode.result == nil and true or formatInfoNode.result
            if bFlag then
              loginfo = loginfo .. self.define.successIcon .. nameTxt .. ";\n"
            else
              loginfo = loginfo .. self.define.errorIcon .. nameTxt .. ";\n"
            end
            local otherparams = formatInfoNode.otherparams
            if otherparams then
              local paramobjIndex = 0
              local itemDef = ScriptSupportFunc:getTriggerItemDef(itemid)
              if itemDef and itemDef.Type == 1 then
                local strParams = itemDef.TriggerEventParams
                local paramFactors = StringSplit(strParams, "|")
                local paramsize = type(paramFactors) == "table" and #paramFactors or 0
                for idx = 1, paramsize do
                  local paramId = tonumber(paramFactors[idx])
                  local paramTxt
                  local enumDef = ScriptSupportFunc:getTriggerEnumDef(paramId)
                  if enumDef then
                    paramTxt = enumDef.EnumName
                  end
                  local factorenumField
                  local factorenumTxt = _G.TriggerFactorToEnum[paramId]
                  if factorenumTxt then
                    local begi, endi = string.find(factorenumTxt, "CurEventParam.")
                    if endi then
                      factorenumField = string.sub(factorenumTxt, endi + 1)
                    end
                  end
                  local factorenumVal = factorenumField and otherparams[factorenumField]
                  factorenumVal = self:FormatEventRunTimeParam(factorenumVal)
                  if paramTxt and factorenumVal and factorenumVal ~= "nil" then
                    paramTxt = paramTxt .. ":" .. factorenumVal
                  end
                  loginfo = loginfo .. self.define.tabString .. paramTxt .. ";\n"
                end
              end
            end
          end
          if 0 < #loginfo then
            logInfoItem.logInfo = loginfo
          end
        end
        table.insert(self.data.blocks.logsInfos, logInfoItem)
      end
    end
  end
end

function NewDeveloperRuntimeInfoCtrl:CreateTriggersLogsInfos(allGroupData, allInfoData, infoFoldList, tickList, selectIndex)
  if not allInfoData then
    return
  end
  local triggerItemIndex = 0
  for index, value in ipairs(allInfoData) do
    local modpacketid = value.event and value.event.otherparams.modpacketid or ""
    local tickState = false
    local finded = false
    if value then
      for i = 1, #tickList do
        for j = 1, #tickList[i] do
          for z = 1, #tickList[i][j].childTickList do
            triggernameTxt = allGroupData and allGroupData[i] and allGroupData[i][j] and allGroupData[i][j][z] and allGroupData[i][j][z].title or ""
            triggerid = allGroupData and allGroupData[i] and allGroupData[i][j] and allGroupData[i][j][z] and allGroupData[i][j][z].triggerid or 0
            if triggerid == value.triggerid then
              finded = true
              tickState = tickList[i][j].childTickList[z]
              break
            end
          end
          if finded then
            break
          end
        end
        if finded then
          break
        end
      end
      if tickState then
        local logInfoItem = {id = triggerid}
        triggerItemIndex = triggerItemIndex + 1
        local UUID = triggerid .. index * self.define.runtimeItemFactor
        local isFolded = infoFoldList[UUID]
        logInfoItem.folded = not not isFolded
        logInfoItem.id = UUID
        self.InfoItemIndexMap2UUID[triggerItemIndex] = UUID
        local timestamp = 57600 + value.exetime or 0
        local exetime = os.date("%H:%M:%S", timestamp)
        logInfoItem.title = triggernameTxt .. "(" .. exetime .. ")"
        if not isFolded then
          local loginfo = ""
          logInfoItem.logInfo = nil
          local childItemIndex = 1
          local prefixNameTxt = {
            15454,
            15455,
            15456
          }
          local formatInfoNode = {}
          table.insert(formatInfoNode, {
            value.event
          })
          table.insert(formatInfoNode, value.condition)
          table.insert(formatInfoNode, value.action)
          for m = 1, 3 do
            for n = 1, #formatInfoNode[m] do
              local itemid = formatInfoNode[m][n].itemid
              childItemIndex = childItemIndex + 1
              local data = {
                factor = itemid,
                param = formatInfoNode[m][n].settings,
                rundata = formatInfoNode[m][n].rundata
              }
              local nameTxt = GetS(prefixNameTxt[m])
              nameTxt = nameTxt .. self:GetItemOptionNameByID(data, modpacketid)
              local bFlag = formatInfoNode[m][n].result == nil and true or formatInfoNode[m][n].result
              if bFlag then
                loginfo = loginfo .. self.define.successIcon .. nameTxt .. ";\n"
              else
                loginfo = loginfo .. self.define.errorIcon .. nameTxt .. ";\n"
              end
              local otherparams = formatInfoNode[m][n].otherparams
              if otherparams then
                local paramobjIndex = 0
                local itemDef = ScriptSupportFunc:getTriggerItemDef(itemid)
                if itemDef and itemDef.Type == 1 then
                  local strParams = itemDef.TriggerEventParams
                  local paramFactors = StringSplit(strParams, "|")
                  local paramsize = type(paramFactors) == "table" and #paramFactors or 0
                  for idx = 1, paramsize do
                    local paramId = tonumber(paramFactors[idx])
                    local paramTxt
                    local enumDef = ScriptSupportFunc:getTriggerEnumDef(paramId)
                    if enumDef then
                      paramTxt = enumDef.EnumName
                    end
                    local factorenumField
                    local factorenumTxt = _G.TriggerFactorToEnum[paramId]
                    if factorenumTxt then
                      local begi, endi = string.find(factorenumTxt, "CurEventParam.")
                      if endi then
                        factorenumField = string.sub(factorenumTxt, endi + 1)
                      end
                    end
                    local factorenumVal = factorenumField and otherparams[factorenumField]
                    factorenumVal = self:FormatEventRunTimeParam(factorenumVal)
                    if paramTxt and factorenumVal and factorenumVal ~= "nil" then
                      paramTxt = paramTxt .. ":" .. factorenumVal
                    end
                    loginfo = loginfo .. paramTxt .. ";\n"
                  end
                end
              end
            end
          end
          logInfoItem.logInfo = loginfo
        end
        table.insert(self.data.triggers.logsInfos, logInfoItem)
      end
    end
  end
end

function NewDeveloperRuntimeInfoCtrl:MainCenterTiggerLogItemRenderer(comp, idx, obj)
  local index = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local data
  if self.isUgc then
    data = self.data.blocks.logsInfos[index]
  else
    data = self.data.triggers.logsInfos[index]
  end
  if item and item.numChildren then
    local num = item:numChildren()
    if 1 < num then
      local child = item:getChildAt(num - 1)
      if child:getCustomData() then
        item:removeChildAt(num - 1)
      end
    end
  end
  local node = UIPackage:createObject("DeveloperRuntimeInfo", "BlocksLogItem")
  local TriggerName = node:getChild("logTriggerName")
  node:setCustomData(true)
  TriggerName:setText(data.title)
  local LogDir = node:getChild("logDir")
  local LogText = node:getChild("logText")
  local hight = self.define.triggerLogTitleHeight
  if data.folded then
    LogDir:setRotation(0)
  else
    LogDir:setRotation(90)
    if data.logInfo then
      LogText:setText(data.logInfo)
      hight = hight + LogText:getHeight() + self.define.margin * 2
    end
  end
  node:setViewHeight(hight)
  local Click = node:getChild("click")
  local ctrl = self
  GetInst("MiniUIEventDispatcher"):addEventListener(Click, UIEventType_Click, function(obj, context)
    if self.isUgc then
      ctrl.model:SwitchBlockInfoFoldState(data.id)
      ctrl.data.blocks.logsInfos[index].folded = not data.folded
      ctrl:updateBlocksLogInfos()
    else
      ctrl.model:SwitchInfoFoldState(data.id)
      ctrl.data.triggers.logsInfos[index].folded = not data.folded
      ctrl:updateTriggersLogInfos()
    end
  end)
  item:addChild(node)
  item:setViewHeight(hight)
end

function NewDeveloperRuntimeInfoCtrl:GetGroupTypeText(sstype)
  local text = ""
  if sstype then
    if sstype.name == "game" then
      text = GetS(13051)
    elseif sstype.name == "actor" then
      local id = 0
      local idname = ""
      if sstype.require then
        idname, id = next(sstype.require)
      end
      if id and 0 < id then
        local def = MonsterCsv:get(id)
        if def then
          text = text .. def.Name
        end
      end
    elseif sstype.name == "block" then
      local id = 0
      local idname = ""
      if sstype.require then
        idname, id = next(sstype.require)
      end
      if id and 0 < id then
        local def = ItemDefCsv:get(id)
        if def then
          text = text .. def.Name
        end
      end
    elseif ScriptSupportCtrl:checkLocalMainType(sstype.name) == true then
      local idname = ""
      local id = 0
      if sstype.require then
        idname, id = next(sstype.require)
      end
      local def
      if sstype.name == "blocklocal" then
        def = BlockDefCsv:get(id) or ItemDefCsv:get(id)
        if def then
          local name = self:GetModObjMultiLangName(def)
          if name and name ~= "" then
            def.Name = name
          end
        end
      elseif sstype.name == "actorlocal" then
        def = MonsterCsv:get(id)
      elseif sstype.name == "itemlocal" then
        def = ItemDefCsv:get(id)
      elseif sstype.name == "plotlocal" then
        def = DefMgr:getNpcPlotDef(id)
      elseif sstype.name == "craftlocal" then
        def = DefMgr:getCraftingDef(id)
        if def then
          def = ItemDefCsv:get(def.ResultID)
        end
      elseif sstype.name == "furnacelocal" then
        def = DefMgr:getFurnaceDef(id)
      elseif sstype.name == "statuslocal" then
        def = DefMgr:getStatusDef(id)
      end
      if def and def.Name then
        text = text .. def.Name
      end
    elseif sstype.name == "coustomui" then
      local uiid = sstype.require.coustomuiid
      if uiid then
        local info = ScriptSupportFunc:GetCsvConfig(uiid, "coustomUI")
        if info then
          text = info.Name
        end
      end
    end
  end
  return text
end

function NewDeveloperRuntimeInfoCtrl:GetModObjMultiLangName(object)
  if object.MultiLangName ~= "" then
    local obj = JSON:decode(object.MultiLangName)
    if obj and obj.originalID then
      return obj.textList[tostring(obj.originalID)]
    end
  end
  return ""
end

function NewDeveloperRuntimeInfoCtrl:GetBlockItemOptionNameByID(data, modpacketid)
  local id = data.factor
  local desc = ""
  if data.param.desc then
    desc = data.param.desc
  end
  if next(data.rundata) then
    local ix = 1
    while true do
      local paramid = data.param[ix] or data.param[tostring(ix)]
      local i = ix
      ix = ix + 1
      if paramid then
        if data.rundata[i] then
          local strname, _ = GetInst("VisualCodeDataManager"):GetResourceByType(paramid, data.rundata[i])
          if _ and strname then
            local str = self.define.textColor.blue .. tostring(strname) .. "(" .. tostring(data.rundata[i]) .. ")" .. self.define.textColorEnd
            desc = string.gsub(desc, "%%" .. i, str, 1)
          else
            local tmcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", paramid)
            if not tmcfg then
              return ""
            end
            local str = tmcfg.UseEnum
            str = utils.split(str, "|")
            if str[1] and str[1] ~= "" and str[1] ~= "0" then
              local itype = tonumber(str[1])
              local num = data.rundata[i]
              if type(num) == "boolean" then
                if num then
                  num = 1
                else
                  num = 2
                end
              elseif itype == 1 or itype == 70 then
                num = num + 1
              elseif itype == 71 then
                local tm = {
                  2,
                  1,
                  3
                }
                num = tm[num]
              elseif itype == 15 then
                local movetype = {
                  [0] = 1,
                  [1] = 2,
                  [2] = 4,
                  [4] = 5,
                  [8] = 6,
                  [16] = 7,
                  [35] = 11
                }
                num = num and (movetype[num] or movetype[1])
              end
              if type(num) == "number" then
                local enumid = itype * 10000 + num
                local enumcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockEnum", enumid)
                if enumcfg then
                  local str = self.define.textColor.blue .. enumcfg.Name .. self.define.textColorEnd .. "(" .. tostring(data.rundata[i]) .. ")"
                  desc = string.gsub(desc, "%%" .. i, str, 1)
                else
                  local str = self.define.textColor.blue .. tostring(data.rundata[i]) .. self.define.textColorEnd
                  desc = string.gsub(desc, "%%" .. i, str, 1)
                end
              else
                desc = string.gsub(desc, "%%" .. i, data.rundata[i], 1)
              end
            elseif paramid == 1018 or paramid == 1039 then
              local str = self.define.textColor.blue .. tmcfg.Name .. self.define.textColorEnd .. "(" .. tostring(data.rundata[i]) .. ")"
              desc = string.gsub(desc, "%%" .. i, str, 1)
            elseif paramid == 1002 then
              local str = self.define.textColor.blue .. tmcfg.Name .. self.define.textColorEnd .. "(" .. table2json(data.rundata[i]) .. ")"
              desc = string.gsub(desc, "%%" .. i, str, 1)
            else
              local str = self.define.textColor.blue
              local value = ""
              if type(data.rundata[i]) == "table" then
                value = table2json(data.rundata[i])
              else
                value = tostring(data.rundata[i])
              end
              if Utf8StringLen(value) > self.define.maxStringLength then
                value = Utf8StringSub(value, self.define.maxStringLength) .. "..."
              end
              str = str .. "(" .. value .. ")" .. self.define.textColorEnd
              desc = string.gsub(desc, "%%" .. i, str, 1)
            end
          end
        elseif data.rundata[i] == false then
          desc = string.gsub(desc, "%%" .. i, "(false)", 1)
        else
          desc = string.gsub(desc, "%%" .. i, "(nil)", 1)
        end
      else
        break
      end
    end
  else
    local paramid = data.param[1]
    local tmcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", paramid)
    if tmcfg and paramid == 1018 then
      local str = self.define.textColor.blue .. tmcfg.Name .. self.define.textColorEnd
      desc = string.gsub(desc, "%%1", str, 1)
    end
  end
  return desc
end

function NewDeveloperRuntimeInfoCtrl:FormatEventRunTimeParam(param)
  local uiTxt = ""
  if "table" == type(param) then
    for k, v in pairs(param) do
      if k and v then
        if param.x then
          uiTxt = uiTxt .. k .. " = " .. string.format("%.2f", v) .. ","
        else
          uiTxt = uiTxt .. k .. " = " .. tostring(v) .. ", "
        end
      end
    end
  else
    uiTxt = tostring(param)
  end
  return "{" .. uiTxt .. "}"
end

function NewDeveloperRuntimeInfoCtrl:GetItemOptionNameByID(data, modpacketid)
  local name = ""
  local id = data.factor
  local config = ScriptSupportFunc:getTriggerItemDef(id)
  if not config then
    return name
  end
  local desc = config.Desc
  local stringTable = StringSplit(desc, "|")
  for i = 1, #stringTable do
    local aString = stringTable[i]
    local flag = string.sub(aString, 1, 1)
    if flag == "@" then
      local paramIndex = string.sub(aString, 2, #aString)
      local dataParam = data.param[tonumber(paramIndex)]
      local configParam = config["Param" .. paramIndex]
      local configParamStringTable = StringSplit(configParam, ",")
      local configParamSetIndex = configParamStringTable[1]
      local triggerParamDef = DefMgr:getTriggerParamDef(tonumber(configParamSetIndex))
      local bIsValueParam = false
      if dataParam ~= nil then
        if type(dataParam) == "table" then
          local id = dataParam.factor
          if id then
            if id == DeveloperEnumTypeID then
              local configName = "TriggerEnum"
              local config = ScriptSupportFunc:GetCsvConfig(dataParam.param, configName)
              local desc = config and config.EnumName or ""
              local textColor = self.define.textColor.blue
              name = name .. textColor .. desc .. self.define.textColorEnd
            elseif id == DeveloperLibraryTypeID then
              local childType = dataParam.param.factor
              local childId = dataParam.param.param
              if childType == 12 then
                local desc = ScriptSupportFunc:GetModelName(childId)
                local textColor = self.define.textColor.blue
                name = name .. textColor .. desc .. self.define.textColorEnd
              else
                local libcur = self.data.libraryType[childType]
                local configName = libcur and libcur.configName
                print("configName = ", configName, ", childId = ", childId)
                if modpacketid ~= "" and (configName == "buffdef" or configName == "itemdef" or configName == "monster") then
                  local typename = configName == "buffdef" and "status" or configName == "itemdef" and "item" or "actor"
                  if childType == 1 then
                    typename = "block"
                  end
                  local PluginAllocate = SSMgrResource:GetPluginAllocate()
                  if PluginAllocate then
                    childId = configName == "buffdef" and ScriptSupportFunc:Buff2Csvid(childId) or childId
                    childId = PluginAllocate:TransfomOrigin2Current(modpacketid, typename, childId, true)
                  end
                end
                local config = configName and ScriptSupportFunc:GetCsvConfig(childId, configName)
                local desc = config and config.Name or ""
                local textColor = self.define.textColor.blue
                name = name .. textColor .. desc .. self.define.textColorEnd
              end
            elseif id == DeveloperVariableTypeID then
              local childId = dataParam.param
              local desc = ""
              local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
              local info = SSLibVar and SSLibVar:GetLibvar(childId)
              if info then
                desc = info.name
              end
              local textColor = self.define.textColor.blue
              name = name .. textColor .. desc .. self.define.textColorEnd
            elseif id == DeveloperObjTypeID then
              local childId = dataParam.param
              if TriggerObjLibMgr then
                local data = TriggerObjLibMgr:getAreaDataByUUID(childId)
                if not data then
                  data = TriggerObjLibMgr:getPositionByUUID(childId)
                  data = data or LivingToolMgr:getLivingTool(childId)
                end
                local desc = data and data.name or childId
                local textColor = self.define.textColor.blue
                name = name .. textColor .. desc .. self.define.textColorEnd
              end
            elseif id == DeveloperTriggerTypeID then
              local childType = dataParam.param.factor
              local childIds = dataParam.param.param
              local desc = ""
              local triggerInfo
              if tonumber(childType) == 1 then
                triggerInfo = ScriptSupportCtrl:getInfoByTriggerid(childIds[1])
                if triggerInfo then
                  desc = triggerInfo.title
                end
              else
                triggerInfo = ScriptSupportCtrl:getGroupByTriggerid(childIds[1])
                if triggerInfo then
                  desc = triggerInfo.groupname
                end
              end
              local textColor = self.define.textColor.blue
              name = name .. textColor .. desc .. self.define.textColorEnd
            elseif id == DeveloperScriptTypeID then
              bIsValueParam = true
              local param = dataParam.param
              local scriptData = {}
              scriptData.content = param and param[1]
              scriptData.title = param and param[2] or ""
              local desc = scriptData.title
              local textColor = self.define.textColor.blue
              name = name .. textColor .. desc .. self.define.textColorEnd
            elseif id == DeveloperDevGoodsFactorID then
              bIsValueParam = true
              local param = dataParam.param
              local scriptData = {}
              scriptData.content = param and param[1]
              scriptData.title = param and param[2] or ""
              local desc = scriptData.title
              local textColor = self.define.textColor.blue
              name = name .. textColor .. desc .. self.define.textColorEnd
            else
              local configName = "TriggerFunction"
              local config = ScriptSupportFunc:GetCsvConfig(id, configName)
              local desc = config and config.Name or ""
              local textColor = self.define.textColor.green
              name = name .. textColor .. desc .. self.define.textColorEnd
            end
          else
            local desc = triggerParamDef.DefaultValue
            if desc == "" then
              desc = triggerParamDef.Desc
            end
            local textColor = self.define.textColor.red
            name = name .. textColor .. desc .. self.define.textColorEnd
          end
        else
          bIsValueParam = true
          local desc = dataParam
          local textColor = self.define.textColor.blue
          name = name .. textColor .. desc .. self.define.textColorEnd
        end
      else
        local desc = triggerParamDef.DefaultValue
        if desc == "" then
          desc = triggerParamDef.Desc
        end
        local textColor = self.define.textColor.red
        name = name .. textColor .. desc .. self.define.textColorEnd
      end
      local rundata = data.rundata
      local dataIndex = tonumber(paramIndex)
      if not bIsValueParam and rundata then
        if rundata[dataIndex] ~= nil then
          if "table" == type(rundata[dataIndex]) then
            print(rundata[dataIndex])
          else
            name = name .. "(" .. tostring(rundata[dataIndex]) .. ")"
          end
        else
          local textColor = self.define.textColor.red
          name = name .. textColor .. "(nil)" .. self.define.textColorEnd
        end
      end
    elseif 0 < #aString then
      local desc = aString
      local textColor = self.define.textColor.black
      name = name .. textColor .. desc .. self.define.textColorEnd
    end
  end
  return name
end

function NewDeveloperRuntimeInfoCtrl:MainCenterScriptLogItemRenderer(comp, idx, obj)
  local index = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  if index > #self.data.script.datastring then
    return
  end
  local data = self.data.script.datastring[index]
  local LogText = item:getChild("m1_logText")
  if Utf8StringLen(data) > 2 * self.define.maxStringLength then
    data = Utf8StringSub(data, 2 * self.define.maxStringLength) .. "..."
  end
  LogText:setText(data)
  item:setViewHeight(LogText:getHeight())
end
