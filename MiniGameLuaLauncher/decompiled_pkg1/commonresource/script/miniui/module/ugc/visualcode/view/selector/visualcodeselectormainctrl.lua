local VisualCodeSelectorMainCtrl = ClassEx("VisualCodeSelectorMainCtrl")

function VisualCodeSelectorMainCtrl:Create(param)
  return ClassList.VisualCodeSelectorMainCtrl.new(param)
end

function VisualCodeSelectorMainCtrl:Init(param)
  self.incomingParam = param.incomingParam
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self._selectData = {}
  self.posAnchor = param.posAnchor
  self.paramSelectorField = {
    [1] = "UseInput",
    [2] = "UseLibrary",
    [3] = "UseEnum",
    [4] = "UseBlock",
    [5] = "UseObject",
    [6] = "UseVariable"
  }
end

function VisualCodeSelectorMainCtrl:Start()
  self:InitView()
  self.view:loadLeftInputNode()
  self.view:OnHide()
  self.leftNodeList = self.view.leftNodeList
  self.paramFCIDSelectedList = {}
  self.curShowType = self.model.ShowType.INVALID
end

function VisualCodeSelectorMainCtrl:OnRefresh(param)
  if not param or not param.paramid then
    return
  end
  local curSelectedId = self:ChangeLeftNode(param)
  self.view:OnShow()
  self:RegisterEvent()
  self.curClickedBlock = param.block
  curSelectedId = self:UpdateParamOPkeyList(param.paramid, curSelectedId)
  self.curShowType = self.model.ShowType.PARAM
  self:AdjustUI(false)
  if curSelectedId and 0 < curSelectedId and curSelectedId <= #self._selectData then
    self.view.widgets.selectlist:setSelectedIndex(curSelectedId - 1)
    self:SwitchView(self._selectData[curSelectedId], true)
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST)
  end
end

function VisualCodeSelectorMainCtrl:OnRefreshForBlockAddMode(param)
  if GetInst("VisualCodeInterface"):IsDebugMode() then
    return
  end
  if param and param.virtualBlock then
    self.curClickedBlock = {
      uiNode = param.virtualBlock
    }
  else
    self.curClickedBlock = nil
  end
  if self.isCBSelectorAddModeClickBlock then
    return
  end
  self:ChangeLeftNodeForAddMode(param)
  self.view:OnShow()
  self:RegisterEvent()
  self.curShowType = self.model.ShowType.ADDMODE
  self:AdjustUI(false)
  if #self._selectData >= 1 then
    self.view.widgets.selectlist:setSelectedIndex(0)
    self:SwitchView(self._selectData[1], true)
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST)
  end
end

function VisualCodeSelectorMainCtrl:OnRefreshForVarEdit(param)
  self.view:OnShow()
  self.curShowType = self.model.ShowType.VAREIDT
  self:AdjustUI(true, param.pos)
  param.varEdit = true
  self:SetCurrentLeftNode(VisualCodeDef.selectorEnum.MatSelect, param, nil, true)
end

function VisualCodeSelectorMainCtrl:OnReset()
  self.view:OnHide()
  local curNode = self:GetCurrentLeftNode()
  if curNode and curNode.script then
    curNode.script:OnHide()
  end
  self.curShowType = self.model.ShowType.INVALID
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.AFTER_CLOSE_SELECTOR)
end

function VisualCodeSelectorMainCtrl:OnRemove()
  self.view:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
  self.paramFCIDSelectedList = {}
  self:UnRegisterEvent()
end

function VisualCodeSelectorMainCtrl:InitView()
  self.view:InitView(self)
  FuiRegCallBack(self.view.widgets.selectlist, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnTabRenderer then
      self:OnTabRenderer(comp, idx, obj)
    end
  end)
  self.evKeySelectListClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.selectlist, UIEventType_ClickItem, function(obj, context)
    if self.OnTabClick then
      self:OnTabClick(obj, context)
    end
  end)
  self.view.root:setTouchable(true)
  FuiRegEventAutoRecycle(self.view.root, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    if GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
      context:stopPropagation()
    end
    GetInst("VisualCodeUIHelper"):SetTouchSwallow(true)
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLOSE_ITEMMENU)
  end))
  FuiRegEventAutoRecycle(self.view.root, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    if GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
      context:stopPropagation()
    end
  end))
end

function VisualCodeSelectorMainCtrl:RegisterEvent()
end

function VisualCodeSelectorMainCtrl:UnRegisterEvent()
  if self.evKeySelectListClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.selectlist, self.evKeySelectListClickItem)
  end
  UnFuiRegisterEvent(self.view.root, UIEventType_TouchBegin)
  UnFuiRegisterEvent(self.view.root, UIEventType_TouchEnd)
end

function VisualCodeSelectorMainCtrl:EventTab()
  local switch = {
    [VisualCodeDef.msg.CLICK_EMPTY] = function(eventName, param)
      self:OnReset()
    end,
    [VisualCodeDef.msg.CLICK_BLOCK] = function(eventName, param)
      if not self.isCBSelectorAddModeClickBlock then
        self:OnReset()
      end
    end,
    [VisualCodeDef.msg.NEW_BLOCK] = function(eventName, param)
      self:OnReset()
    end,
    [VisualCodeDef.msg.CLOSE_SELECTOR] = function(eventName, param)
      self:OnReset()
    end,
    [VisualCodeDef.msg.CLICK_BLOCK_PARAMS2] = function(eventName, param)
      self:OnRefresh(param, false)
    end,
    [VisualCodeDef.msg.CLICK_TRIGGER_BLOCK_PARAMS2] = function(eventName, param)
      self:OnRefreshForBlockAddMode(param)
    end,
    [VisualCodeDef.msg.VAREDIT_SHOW_SELECTOR2] = function(eventName, param)
      self:OnRefreshForVarEdit(param)
    end,
    [VisualCodeDef.msg.VAREDIT_CLICK_RESOURCE] = function(eventName, param)
    end,
    [VisualCodeDef.msg.CREATE_CUSTOM_VAR] = function(eventName, param)
      self.view:OnCustomVarChange(true, param)
    end,
    [VisualCodeDef.msg.SAVE_CUSTOM_VAR] = function(eventName, param)
      self.view:OnCustomVarChange(false, param)
    end,
    [VisualCodeDef.msg.DELETE_CUSTOM_VAR] = function(eventName, param)
      self.view:OnCustomVarChange(false, param)
    end,
    [VisualCodeDef.msg.EDIT_BROADCAST_CLICK] = function(eventName, param)
      self.view:OnBroadcastEditClick(param)
    end,
    [VisualCodeDef.msg.EDIT_BROADCAST] = function(eventName, param)
      self.view:OnBroadcastEdit(param)
    end,
    [VisualCodeDef.msg.CREATE_BROADCAST] = function(eventName, param)
      self.view:OnBroadcastCreate(param)
    end,
    [VisualCodeDef.msg.ITEM_MENU_BTN_RENAME_BROADCAST] = function(eventName, param)
      self.view:OnBroadcastRename(param)
    end,
    [VisualCodeDef.msg.ITEM_MENU_BTN_DELETE_BROADCAST] = function(eventName, param)
      self.view:OnBroadcastDelete(param)
    end,
    [VisualCodeDef.msg.CLOSE_CUSTOM_VIEW] = function(eventName, param)
      self:OnRefreshForCustomViewReturn()
    end,
    [VisualCodeDef.msg.AFTER_SELECTOR_UPLOAD_CUSTOMPIC] = function(eventName, param)
      self:AfterUploadCustomPic()
    end,
    [VisualCodeDef.msg.UPDATE_CURRENT_MODIFY_PAGE_PLUGIN] = function(eventName, param)
      self:RefreshCurrentCustomPlugin()
    end,
    [VisualCodeDef.msg.OPEN_MOUSE_WHEEL_EVENT] = function(eventName, enable)
      self:OpenMouseWheelEvent(enable)
    end
  }
  return switch
end

function VisualCodeSelectorMainCtrl:GetCurrentLeftNode()
  return self.view:GetCurrentLeftNode()
end

function VisualCodeSelectorMainCtrl:GetCurrentLeftNodeID()
  return self.view:GetCurrentLeftNodeID()
end

function VisualCodeSelectorMainCtrl:SetCurrentLeftNode(nodeID, paramData, curClickedBlock, forceUpdate)
  self.view:SetCurrentLeftNode(nodeID, paramData, curClickedBlock, forceUpdate)
end

local selectcfg = {
  UseLibrary = {
    geticon = function(type)
      if type == 17 then
        type = 8
      end
      if type == 24 then
        type = 18
      end
      if type == 28 or type == 29 or type == 30 then
        type = 27
      end
      if type == 31 or type == 32 or type == 33 then
        type = 31
      end
      if type == 34 then
        type = 12
      end
      return {
        "ui://ugc_visualcode/icon_mat_" .. type .. "1",
        "ui://ugc_visualcode/icon_mat_" .. type .. "2"
      }
    end,
    getCtrl = function(type)
      if type == VisualCodeDef.selectorResource.color or type == VisualCodeDef.selectorResource.qqmisuc or type == VisualCodeDef.selectorResource.shop or type == VisualCodeDef.selectorResource.shopPage or type == VisualCodeDef.selectorResource.element or type == VisualCodeDef.selectorResource.uistatus then
        return VisualCodeDef.selectorEnum.GoToInput
      elseif type == VisualCodeDef.selectorResource.trigger or type == VisualCodeDef.selectorResource.triggergroup then
        return VisualCodeDef.selectorEnum.Triggers
      elseif type == VisualCodeDef.selectorResource.broadcast or type == VisualCodeDef.selectorResource.basesetrank or type == VisualCodeDef.selectorResource.codeAnswer then
        return VisualCodeDef.selectorEnum.Broadcast
      end
      return VisualCodeDef.selectorEnum.MatSelect
    end,
    valueType = VisualCodeDef.ParamType.MaterialLib,
    GetTypeName = function(type)
      local names = {
        [VisualCodeDef.selectorResource.block] = GetS(300173),
        [VisualCodeDef.selectorResource.item] = GetS(4478),
        [VisualCodeDef.selectorResource.Projectile] = GetS(300174),
        [VisualCodeDef.selectorResource.creature] = GetS(1107),
        [VisualCodeDef.selectorResource.buff] = GetS(9550),
        [VisualCodeDef.selectorResource.motion] = GetS(300175),
        [VisualCodeDef.selectorResource.effect] = GetS(300176),
        [VisualCodeDef.selectorResource.music] = GetS(595),
        [VisualCodeDef.selectorResource.equip] = GetS(33013),
        [VisualCodeDef.selectorResource.color] = GetS(111911),
        [VisualCodeDef.selectorResource.model] = GetS(1104),
        [VisualCodeDef.selectorResource.customui] = GetS(300156),
        [VisualCodeDef.selectorResource.element] = GetS(100967),
        [VisualCodeDef.selectorResource.priture] = GetS(101023),
        [VisualCodeDef.selectorResource.uistatus] = GetS(100940),
        [VisualCodeDef.selectorResource.qqmisuc] = GetS(37035),
        [VisualCodeDef.selectorResource.shop] = GetS(300172),
        [VisualCodeDef.selectorResource.trigger] = GetS(300167),
        [VisualCodeDef.selectorResource.triggergroup] = GetS(13010),
        [VisualCodeDef.selectorResource.broadcast] = GetS(300197),
        [VisualCodeDef.selectorResource.codeObject] = GetS(300348),
        [VisualCodeDef.selectorResource.codeAnswer] = GetS(300347),
        [VisualCodeDef.selectorResource.shopPage] = GetS(300172),
        [VisualCodeDef.selectorResource.blueprint] = GetS(16103),
        [VisualCodeDef.selectorResource.basesetrank] = GetS(301088),
        [VisualCodeDef.selectorResource.uishoweffect] = GetS(305006),
        [VisualCodeDef.selectorResource.uihideeffect] = GetS(305007),
        [VisualCodeDef.selectorResource.uianimeffect] = GetS(305008),
        [VisualCodeDef.selectorResource.uitexteffect] = GetS(305009),
        [VisualCodeDef.selectorResource.skyboxtemplate] = GetS(301285),
        [VisualCodeDef.selectorResource.skyboxfiltertemplate] = GetS(301286),
        [VisualCodeDef.selectorResource.skyboxfilterlut] = GetS(301237),
        [VisualCodeDef.selectorResource.devskin] = GetS(1104)
      }
      return names[type]
    end,
    GetParentBlockID = function(param, type)
      if type == VisualCodeDef.selectorResource.element then
        return param.blockCfgID
      end
    end,
    CheckProject = function(parmid, projectID)
      if not projectID then
        return false
      end
      if parmid == 1075 and projectID == 40014 then
        return true
      end
      return false
    end
  },
  UseObject = {
    geticon = function(type)
      if type == 1 then
        return {
          "ui://ugc_visualcode/icon_var_21",
          "ui://ugc_visualcode/icon_obj_22"
        }
      elseif type == 2 then
        return {
          "ui://ugc_visualcode/icon_var_31",
          "ui://ugc_visualcode/icon_obj_32"
        }
      elseif type == 3 then
        return {
          "ui://ugc_visualcode/icon_var_301",
          "ui://ugc_visualcode/icon_var_302"
        }
      elseif type == 5 then
        return {
          "ui://ugc_visualcode/icon_var_241",
          "ui://ugc_visualcode/icon_var_242"
        }
      else
        return {
          "ui://ugc_visualcode/icon_obj_41",
          "ui://ugc_visualcode/icon_obj_42"
        }
      end
    end,
    getCtrl = function()
      return VisualCodeDef.selectorEnum.GoToInput
    end,
    valueType = VisualCodeDef.ParamType.Object,
    GetTypeName = function(type)
      local names = {
        GetS(14522),
        GetS(14523),
        GetS(14524),
        GetS(14539),
        GetS(300362)
      }
      return names[type]
    end
  },
  UseEnum = {
    geticon = function(type)
      if type == VisualCodeDef.selectorResource.lineanim then
        return {
          "ui://ugc_visualcode/icon_curve",
          "ui://ugc_visualcode/icon_curve"
        }
      end
      return {
        "ui://ugc_visualcode/icon_enum_11",
        "ui://ugc_visualcode/icon_enum_12"
      }
    end,
    getCtrl = function(type)
      if type == VisualCodeDef.selectorResource.lineanim then
        return VisualCodeDef.selectorEnum.MatSelect
      end
      return VisualCodeDef.selectorEnum.Enum
    end,
    valueType = VisualCodeDef.ParamType.Option,
    GetTypeName = function(type)
      if type == VisualCodeDef.selectorResource.lineanim then
        return GetS(305067)
      end
      return GetS(13023)
    end
  },
  UseInput = {
    geticon = function(type)
      if type == VisualCodeDef.InputSelectorSubType.String then
        return {
          "ui://ugc_visualcode/icon_input_21",
          "ui://ugc_visualcode/icon_input_22"
        }
      elseif type == VisualCodeDef.InputSelectorSubType.Script then
        return {
          "ui://ugc_visualcode/icon_input_51",
          "ui://ugc_visualcode/icon_input_52"
        }
      end
      return {
        "ui://ugc_visualcode/icon_input_11",
        "ui://ugc_visualcode/icon_input_12"
      }
    end,
    getCtrl = function(type)
      if type == VisualCodeDef.InputSelectorSubType.Number or type == VisualCodeDef.InputSelectorSubType.Angle or type == VisualCodeDef.InputSelectorSubType.Float then
        return VisualCodeDef.selectorEnum.Number
      elseif type == VisualCodeDef.InputSelectorSubType.Script then
        return VisualCodeDef.selectorEnum.GoToInput
      else
        return VisualCodeDef.selectorEnum.String
      end
    end,
    valueType = VisualCodeDef.ParamType.Input,
    GetTypeName = function(type)
      local names = {
        [1] = GetS(300170),
        [2] = GetS(300171),
        [5] = GetS(13205)
      }
      return names[type] or GetS(300171)
    end
  },
  UseBlock = {
    geticon = function(fcID)
      if not fcID then
        return {
          "ui://ugc_visualcode/icon_func_11",
          "ui://ugc_visualcode/icon_func_12"
        }
      else
        return {
          "ui://ugc_visualcode/type" .. fcID,
          "ui://ugc_visualcode/type" .. fcID .. "2"
        }
      end
    end,
    getCtrl = function(type)
      return type == 1 and VisualCodeDef.selectorEnum.CodeParam or VisualCodeDef.selectorEnum.MatSelect
    end,
    valueType = VisualCodeDef.ParamType.CodeBlock,
    GetTypeName = function()
      return GetS(13021)
    end,
    CheckProject = function(parmid, projectID)
      if not projectID then
        return false
      end
      if parmid == 1075 and projectID ~= 40014 then
        return true
      end
      return false
    end
  },
  UseVariable = {
    geticon = function()
      return {
        "ui://ugc_visualcode/icon_varlib_11",
        "ui://ugc_visualcode/icon_varlib_12"
      }
    end,
    valueType = VisualCodeDef.ParamType.Variable,
    GetTypeName = function()
      return GetS(13025)
    end,
    getCtrl = function(type)
      return VisualCodeDef.selectorEnum.VarLib
    end,
    CheckType = function(itype)
      return itype
    end,
    GetParentBlockID = function(param, type)
      return param.blockCfgID
    end
  }
}

function VisualCodeSelectorMainCtrl:ChangeLeftNode(param)
  if not param or not param.paramid then
    return nil
  end
  local paramId = param.paramid
  local valueType = param.valuetype
  local value = param.value
  local leftOrRight = param.leftorright
  local scriptTitle = param.scripttitle
  local blockCfgID = param.blockCfgID
  local specialIDList = param.specialIDList
  local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", paramId)
  if not paramCsvDef then
    return nil
  end
  self._selectData = {}
  local curSelectId
  local csvdef = paramCsvDef
  for i = 1, #self.paramSelectorField do
    local key = self.paramSelectorField[i]
    if csvdef[key] then
      local sps = utils.split(csvdef[key], "|")
      local curid = tonumber(sps[1])
      if curid ~= 0 and self:IsUseSelector(sps, leftOrRight) then
        local curData = {
          itype = curid,
          valueType = selectcfg[key].valueType,
          paramId = paramId,
          defname = selectcfg[key].GetTypeName and selectcfg[key].GetTypeName(curid) or 0,
          iconpath = selectcfg[key].geticon and selectcfg[key].geticon(curid) or {"", ""},
          opkey = selectcfg[key].getCtrl and selectcfg[key].getCtrl(curid) or 0,
          defaultValue = selectcfg[key].valueType == valueType and value or nil,
          paramName = csvdef.Name,
          leftOrRight = leftOrRight,
          scriptTitle = scriptTitle,
          checktype = selectcfg[key].CheckType and selectcfg[key].CheckType(csvdef.CheckType) or nil,
          parentblock = selectcfg[key].GetParentBlockID and selectcfg[key].GetParentBlockID(param, curid) or nil,
          anyValFilterList = specialIDList,
          blockCfgID = blockCfgID
        }
        if not selectcfg[key].CheckProject or not selectcfg[key].CheckProject(paramId, param.projectID) then
          if param.projectID then
            curData.projectID = param.projectID
          end
          table.insert(self._selectData, curData)
        end
        if valueType and valueType == selectcfg[key].valueType then
          curSelectId = #self._selectData
        end
      end
    end
  end
  if #self._selectData > 0 then
    self.view.widgets.selectlist:setVirtual()
  end
  self.view.widgets.selectlist:setNumItems(#self._selectData)
  return curSelectId
end

function VisualCodeSelectorMainCtrl:ChangeLeftNodeForAddMode(param)
  self._selectData = {}
  local interface = GetInst("VisualCodeInterface")
  local blockDataManager = GetInst("VisualCodeDataManager")
  local fcInfo = {}
  if param.isTrigger and param.triggerGroup then
    if param.triggerGroup <= VisualCodeDef.triggerGroup.action then
      fcInfo = blockDataManager:GetToolBoxListByType(1, param.triggerGroup)
    end
  else
    fcInfo = blockDataManager:GetToolBoxListByType(2, 1)
  end
  for fcID = 1, table.maxn(fcInfo) do
    if fcInfo[fcID] then
      local fcCurData = {
        itype = 1,
        valueType = VisualCodeDef.ParamType.CodeBlock,
        opkey = VisualCodeDef.selectorEnum.CodeAdd,
        blockFCID = fcID,
        defname = interface:GetLayer1TypeName(fcID),
        iconpath = selectcfg.UseBlock.geticon and selectcfg.UseBlock.geticon(fcID) or {"", ""},
        addModeBlockEnum = param.triggerGroup,
        isTrigger = param.isTrigger
      }
      table.insert(self._selectData, fcCurData)
    end
  end
  if #self._selectData > 0 then
    self.view.widgets.selectlist:setVirtual()
  end
  self.view.widgets.selectlist:setNumItems(#self._selectData)
end

function VisualCodeSelectorMainCtrl:OnTabRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    if self._selectData[idx] then
      item:setCustomData(self._selectData[idx])
      local tabiconup = item:getChild("iconup")
      local tabicondown = item:getChild("icondown")
      if tabiconup then
        tabiconup:setURL(self._selectData[idx].iconpath[2])
      end
      if tabicondown then
        tabicondown:setURL(self._selectData[idx].iconpath[1])
      end
      local title = item:getChild("title")
      if title then
        title:setText(self._selectData[idx].defname)
      end
    end
  end
end

function VisualCodeSelectorMainCtrl:OnTabClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local def = item:getCustomData()
  if def then
    if self.curShowType == self.model.ShowType.PARAM and def.paramId then
      self.paramFCIDSelectedList[def.paramId] = def.opkey
    end
    self:SwitchView(def, false)
  end
end

function VisualCodeSelectorMainCtrl:SwitchView(param, forceUpdate)
  local data = {
    itype = param.itype,
    defaultValue = param.defaultValue,
    valueType = param.valueType,
    paramId = param.paramId,
    name = param.paramName,
    leftOrRight = param.leftOrRight,
    blockFCID = param.blockFCID,
    addModeBlockEnum = param.addModeBlockEnum,
    isTrigger = param.isTrigger,
    scriptTitle = param.scriptTitle,
    checktype = param.checktype,
    parentblock = param.parentblock,
    anyValFilterList = param.anyValFilterList,
    projectID = param.projectID,
    blockCfgID = param.blockCfgID,
    blockId = self.curClickedBlock.id
  }
  self:SetCurrentLeftNode(param.opkey, data, self.curClickedBlock, forceUpdate)
end

function VisualCodeSelectorMainCtrl:IsUseSelector(dataList, leftOrRight)
  if not dataList or #dataList < 3 then
    return
  end
  local ret = true
  local lrFlag = tonumber(dataList[2])
  local sfFlag = tonumber(dataList[3])
  if leftOrRight == 0 and lrFlag == 0 then
    ret = false
  end
  if self:IsSceneFilterLocal() and sfFlag == 0 then
    ret = false
  end
  return ret
end

function VisualCodeSelectorMainCtrl:IsSceneFilterLocal()
  local vcHelp = GetInst("VisualCodeUIHelper")
  local actorType = vcHelp.actorType
  if actorType ~= VisualCodeDef.ActorType.Global and actorType ~= VisualCodeDef.ActorType.UI then
    return true
  end
  return false
end

function VisualCodeSelectorMainCtrl:AdjustUI(isVarEdit, pos)
  if not isVarEdit then
    if self.posAnchor then
      self.view.root:setPosition(self.posAnchor:getX(), self.posAnchor:getY())
    end
    self.view.widgets.selectlist:setVisible(true)
    self.view.widgets.rightBG:setVisible(true)
  else
    local rightW = self.view.widgets.rightBG:getWidth()
    self.view.root:setPosition(pos.x - 16 + rightW, pos.y)
    self.view.widgets.selectlist:setVisible(false)
    self.view.widgets.rightBG:setVisible(false)
  end
end

function VisualCodeSelectorMainCtrl:UpdateParamOPkeyList(paramid, curSelectedId)
  curSelectedId = curSelectedId or 1
  if not self._selectData[curSelectedId] then
    return curSelectedId
  end
  local ret = curSelectedId
  if self.paramFCIDSelectedList[paramid] then
    ret = self:GetOPKeyIndex(self.paramFCIDSelectedList[paramid])
  else
    self.paramFCIDSelectedList[paramid] = self._selectData[curSelectedId].opkey
  end
  return ret
end

function VisualCodeSelectorMainCtrl:GetOPKeyIndex(opkey)
  local ret = 1
  for index = 1, #self._selectData do
    local curOpkey = self._selectData[index].opkey
    if curOpkey and curOpkey == opkey then
      ret = index
      break
    end
  end
  return ret
end

function VisualCodeSelectorMainCtrl:OnRefreshForCustomViewReturn()
  if not (self.isVarLibEdit and self.curVarLibParam) or not self.curVarLibIdx then
    return
  end
  local curSelectedId = self.curVarLibIdx
  self.view.root:setVisible(true)
  self.curShowType = self.model.ShowType.PARAM
  self:AdjustUI(false)
  self:SwitchView(self.curVarLibParam, true)
  self:ClearVarForCsutomView()
end

function VisualCodeSelectorMainCtrl:OnShowCustomView()
  local curOpKey = self:GetCurrentLeftNodeID()
  if self.view.root:isVisible() and self.curShowType == self.model.ShowType.PARAM and curOpKey == VisualCodeDef.selectorEnum.VarLib then
    self.isVarLibEdit = true
    local curIdx = self:GetOPKeyIndex(curOpKey)
    self.curVarLibParam = self._selectData[curIdx]
    self.curVarLibIdx = curIdx
  else
    self.isVarLibEdit = false
    self.curVarLibParam = nil
    self.curVarLibIdx = nil
  end
  self.view:OnHide()
end

function VisualCodeSelectorMainCtrl:ClearVarForCsutomView()
  self.isVarLibEdit = false
  self.curVarLibParam = nil
  self.curVarLibIdx = nil
end

function VisualCodeSelectorMainCtrl:AfterUploadCustomPic()
  local curOpKey = self:GetCurrentLeftNodeID()
  if self.view.root:isVisible() and self.curShowType == self.model.ShowType.PARAM and curOpKey == VisualCodeDef.selectorEnum.MatSelect then
    self.view:AfterUploadCustomPic()
  end
end

function VisualCodeSelectorMainCtrl:RefreshCurrentCustomPlugin()
  local curOpKey = self:GetCurrentLeftNodeID()
  if self.view.root:isVisible() and self.curShowType == self.model.ShowType.PARAM and curOpKey == VisualCodeDef.selectorEnum.MatSelect then
    self.view:OnRefreshCurrentCustomPlugin()
  end
end

function VisualCodeSelectorMainCtrl:OpenMouseWheelEvent(enable)
  if self.view then
    self.view:OpenMouseWheelEvent(enable)
  end
end

function VisualCodeSelectorMainCtrl:OnCBSelectorClickBlockStart()
  if self.curShowType == self.model.ShowType.ADDMODE then
    self.isCBSelectorAddModeClickBlock = true
    self.curClickedBlock = nil
  end
end

function VisualCodeSelectorMainCtrl:OnCBSelectorClickBlockEnd()
  self.isCBSelectorAddModeClickBlock = false
  if not self.curClickedBlock then
    self:OnReset()
  end
end

function VisualCodeSelectorMainCtrl:IsAddMode()
  return self.curShowType == self.model.ShowType.ADDMODE
end

function VisualCodeSelectorMainCtrl:MoveLayer(panel, isAddMode)
  if self.view and self.curClickedBlock and self.curClickedBlock.uiNode then
    self.view:MoveLayer(self.curClickedBlock.uiNode, panel, isAddMode)
  end
end
