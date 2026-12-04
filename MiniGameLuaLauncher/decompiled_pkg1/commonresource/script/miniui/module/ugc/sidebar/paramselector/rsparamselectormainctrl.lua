local RSParamSelectorMainCtrl = ClassEx("RSParamSelectorMainCtrl")

function RSParamSelectorMainCtrl:Create(param)
  return ClassList.RSParamSelectorMainCtrl.new(param)
end

function RSParamSelectorMainCtrl:Init(param)
  self.incomingParam = param.incomingParam
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self._selectData = {}
end

function RSParamSelectorMainCtrl:Start()
  self:InitView()
  self.view:loadLeftInputNode()
  self.view:OnHide()
  self.leftNodeList = self.view.leftNodeList
  self.paramFCIDSelectedList = {}
end

function RSParamSelectorMainCtrl:OnRefresh(param)
  if not param or not param.paramid then
    return
  end
  local curSelectedId = self:ChangeLeftNode(param)
  self.view:OnShow()
  self:RegisterEvent()
  curSelectedId = self:UpdateParamOPkeyList(param.paramid, curSelectedId)
  if curSelectedId and 0 < curSelectedId and curSelectedId <= #self._selectData then
    self.view.widgets.selectlist:setSelectedIndex(curSelectedId - 1)
    self:SwitchView(self._selectData[curSelectedId], true)
  end
end

function RSParamSelectorMainCtrl:OnReset()
  self.view:OnHide()
  local curNode = self:GetCurrentLeftNode()
  if curNode and curNode.script then
    curNode.script:OnHide()
  end
end

function RSParamSelectorMainCtrl:OnRemove()
  self.view:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
  self.paramFCIDSelectedList = {}
  self:UnRegisterEvent()
end

function RSParamSelectorMainCtrl:InitView()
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
end

function RSParamSelectorMainCtrl:RegisterEvent()
end

function RSParamSelectorMainCtrl:UnRegisterEvent()
  if self.evKeySelectListClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.selectlist, self.evKeySelectListClickItem)
  end
end

function RSParamSelectorMainCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.common.show_param_selector] = function(eventName, param)
      self:OnRefresh(param)
    end,
    [SceneEditorUIDef.common.hide_param_selector] = function(eventName, param)
      self:OnReset(param)
    end
  }
  return switch
end

function RSParamSelectorMainCtrl:GetCurrentLeftNode()
  return self.view:GetCurrentLeftNode()
end

function RSParamSelectorMainCtrl:GetCurrentLeftNodeID()
  return self.view:GetCurrentLeftNodeID()
end

function RSParamSelectorMainCtrl:SetCurrentLeftNode(nodeID, paramData, forceUpdate)
  self.view:SetCurrentLeftNode(nodeID, paramData, forceUpdate)
end

local paramSelectorCfg = {
  [SceneTreeDefine.DataType.Model.sptype] = {
    itype = SceneEditorUIDef.selectorResource.model,
    selectorType = "UseLibrary"
  },
  [SceneTreeDefine.DataType.Material.sptype] = {
    itype = SceneEditorUIDef.selectorResource.material,
    selectorType = "UseLibrary"
  }
}
local selectcfg = {
  UseLibrary = {
    geticon = function(type)
      return {
        "ui://ugc_resourcesidebar/icon_func_" .. type .. "1",
        "ui://ugc_resourcesidebar/icon_func_" .. type .. "2"
      }
    end,
    getCtrl = function(type)
      return SceneEditorUIDef.selectorEnum.MatSelect
    end,
    GetTypeName = function(type)
      return GetS(1104)
    end
  },
  useGoTo = {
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
      else
        return {
          "ui://ugc_visualcode/icon_obj_41",
          "ui://ugc_visualcode/icon_obj_42"
        }
      end
    end,
    getCtrl = function()
      return SceneEditorUIDef.selectorEnum.GoToInput
    end,
    GetTypeName = function(type)
      return GetS(14522)
    end
  }
}

function RSParamSelectorMainCtrl:ChangeLeftNode(param)
  if not param or not param.paramid then
    return nil
  end
  local paramId = param.paramid
  local type = param.type
  self._selectData = {}
  local curSelectId
  local paramCfg = paramSelectorCfg[param.type]
  local key = paramCfg.selectorType
  local curData = {
    itype = paramCfg.itype,
    paramId = paramId,
    paramType = param.type,
    defname = selectcfg[key].GetTypeName and selectcfg[key].GetTypeName(type) or 0,
    iconpath = selectcfg[key].geticon and selectcfg[key].geticon(type) or {"", ""},
    opkey = selectcfg[key].getCtrl and selectcfg[key].getCtrl(type) or 0,
    defaultValue = param.value
  }
  table.insert(self._selectData, curData)
  if #self._selectData > 0 then
    self.view.widgets.selectlist:setVirtual()
  end
  self.view.widgets.selectlist:setNumItems(#self._selectData)
  return curSelectId
end

function RSParamSelectorMainCtrl:OnTabRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    if self._selectData[idx] then
      item:setCustomData(idx)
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

function RSParamSelectorMainCtrl:OnTabClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local defIdx = item:getCustomData()
  if defIdx and self._selectData[defIdx] then
    local def = self._selectData[defIdx]
    if def and def.paramId then
      self.paramFCIDSelectedList[def.paramId] = def.opkey
    end
    self:SwitchView(def, false)
  end
end

function RSParamSelectorMainCtrl:SwitchView(param, forceUpdate)
  local data = {
    itype = param.itype,
    defaultValue = param.defaultValue,
    valueType = param.valueType,
    paramId = param.paramId
  }
  self:SetCurrentLeftNode(param.opkey, data, forceUpdate)
end

function RSParamSelectorMainCtrl:UpdateParamOPkeyList(paramid, curSelectedId)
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

function RSParamSelectorMainCtrl:GetOPKeyIndex(opkey)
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
