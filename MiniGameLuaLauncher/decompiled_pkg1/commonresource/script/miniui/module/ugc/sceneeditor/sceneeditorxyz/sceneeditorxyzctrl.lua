local SceneEditorXyzCtrl = Class("SceneEditorXyzCtrl")

function SceneEditorXyzCtrl:Create(param)
  return ClassList.SceneEditorXyzCtrl.new(param)
end

function SceneEditorXyzCtrl:Init(param)
end

function SceneEditorXyzCtrl:Start()
  if not self.view:InitView() then
    return
  end
  self:InitEventListener()
  self:ChangeOpType()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
  self._callFuncTab2 = self:TreeEventTab()
  GetInst("UgcMsgHandler"):GetSceneTree():regByEventTab(self._callFuncTab2)
end

function SceneEditorXyzCtrl:Refresh(inParams)
  if inParams.objId then
    self.view:Visiable(true)
  else
    self.view:Visiable(false)
  end
end

function SceneEditorXyzCtrl:OnRemove()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
  GetInst("UgcMsgHandler"):GetSceneTree():unregByEventTab(self._callFuncTab2)
end

function SceneEditorXyzCtrl:Reset()
end

function SceneEditorXyzCtrl:ChangeOpType(opType)
  opType = opType or SceneEditorUIDef.xyzOpType.pos
  self.model:SetXyzOpType(opType)
  self.view:RefreshOpType(opType, self.model:GetXyzOpMode())
  self.view:RefreshAdsorbModes(self.model:GetAdsorbMode())
  self:ChangeToAxle(self.model:GetAxleType())
  local children = self.view.widgets.modeListRoot:getChildren()
  for index = 1, #children do
    local tmpChild = children[index]
    tmpChild:addEventListener(UIEventType_Click, function()
      self:ClickMode(tmpChild:getCustomData())
    end, 101)
  end
end

function SceneEditorXyzCtrl:InitEventListener()
  self.view.widgets.popBtn:addEventListener(UIEventType_Click, function()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.show_top_tip_mask)
    self.view:PopAdsorb(self.model:GetAdsorbMode())
  end)
  self.view.widgets.modeChangeBtn:addEventListener(UIEventType_Click, function()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.show_top_tip_mask)
    self.view:PopMode(self.model:GetXyzOpType(), self.model:GetXyzOpMode())
  end)
  self:SetButtonKeepPressing(self.view.widgets.addBtn, 1)
  self:SetButtonKeepPressing(self.view.widgets.reduceBtn, -1)
  self.view.widgets.axleBtn:addEventListener(UIEventType_Click, function()
    local axleFlg = self.model:ChangeAxleType()
    self:ChangeToAxle(axleFlg)
  end)
  local cfg = {
    self.view.widgets.adsorbBtn1,
    self.view.widgets.adsorbBtn2,
    self.view.widgets.adsorbBtn3
  }
  for key, value in ipairs(cfg) do
    value:addEventListener(UIEventType_Click, function()
      self:ClickAdsorbMode(key)
    end)
  end
end

function SceneEditorXyzCtrl:SetButtonKeepPressing(btn, negative)
  GetInst("ParamUIHelper"):SetButtonKeepPressing(btn, function(times, eventType)
    local stride = self.model:GetStride()
    local key = self.model:GetAxleKey()
    local objId = self.model:GetCurObjId()
    local isMultSel = objId == 0
    local propertyId = self.model:GetCurPropertyId()
    local funcName = self.model:GetSetFunctionName()
    if eventType == UIEventType_TouchBegin then
      MiniLog("SceneEditorXyzCtrl:SetButtonKeepPressing", negative)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
      self.oldData = self:GetCmdData()
    end
    if eventType == UIEventType_TouchBegin or eventType == UIEventType_TouchMove then
      local updateVal = times * stride * negative
      repeat
        break -- pseudo-goto
      until true
      if isMultSel or self.model:GetXyzOpType() == SceneEditorUIDef.xyzOpType.pos then
        if ClientGameMgr:getCurGame().SetCoordOffset then
          ClientGameMgr:getCurGame():SetCoordOffset(self.model:GetAxleIndex(), updateVal)
        else
          MiniLog("UIEventType_TouchMove not SetCoordOffset function")
        end
        self:RefreshValue()
      elseif self.property then
        self.property[key] = self.property[key] + updateVal
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change, {
          objId = objId,
          componentId = "Transform",
          propertyId = propertyId,
          funcName = funcName,
          property = self.property
        })
      end
    elseif eventType == UIEventType_TouchEnd then
      local newData = self:GetCmdData()
      local cmdList = ClassList.SceneEditorCmdList.new()
      local funcCmd1 = ClassList.SceneEditorCmdFunc.new({
        executeFunc = function()
        end,
        revokeFunc = function()
          if ClientGameMgr:getCurGame().SetCoordOffset then
            ClientGameMgr:getCurGame():SetCoordOffset(self.model:GetAxleIndex(), 0)
          else
            MiniLog("UIEventType_TouchEnd not SetCoordOffset function")
          end
        end
      })
      cmdList:AddSubCmd(funcCmd1)
      local Cmd = ClassList.SceneTreeCmdTransform.new({
        oldData = self.oldData,
        newData = newData
      })
      cmdList:AddSubCmd(Cmd)
      local funcCmd = ClassList.SceneEditorCmdFunc.new({
        executeFunc = function()
          if ClientGameMgr:getCurGame().SetCoordOffset then
            ClientGameMgr:getCurGame():SetCoordOffset(self.model:GetAxleIndex(), 0)
          end
        end,
        revokeFunc = function()
        end
      })
      cmdList:AddSubCmd(funcCmd)
      GetInst("SceneEditorCmdManager"):AddCmd(cmdList)
    end
  end)
end

function SceneEditorXyzCtrl:GetCmdData()
  local retData = {}
  local filterNodes = GetInst("SceneTreeInterface"):GetSelectFirstLevelNodes()
  if filterNodes and 0 < #filterNodes then
    for _, sceneNode in ipairs(filterNodes) do
      local component = sceneNode:GetComponentByName("Transform")
      if component then
        local data = {
          objId = tostring(sceneNode:GetInstanceId())
        }
        local property = component:GetProperty("position")
        data.propertyPos = table.clone(property:GetValue())
        property = component:GetProperty("rotation")
        data.propertyRot = table.clone(property:GetValue())
        property = component:GetProperty("scale")
        data.propertyScale = table.clone(property:GetValue())
        table.insert(retData, data)
      end
    end
  end
  return retData
end

function SceneEditorXyzCtrl:ClickMode(mode)
  self.model:SetXyzOpMode(mode)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_top_tip_mask)
  self.view:RefreshMode(self.model:GetXyzOpType(), self.model:GetXyzOpMode())
  self.view:CloseMode()
  if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
    if self.model:GetXyzOpType() == SceneEditorUIDef.xyzOpType.pos then
      if ClientGameMgr:getCurGame().SetCoordOffset then
        ClientGameMgr:getCurGame():SetCoordOffset(self.model:GetAxleIndex(), 0)
      end
      ClientGameMgr:getCurGame():SetCoordHandleType(mode)
    elseif self.model:GetXyzOpType() == SceneEditorUIDef.xyzOpType.rotate then
      ClientGameMgr:getCurGame():SetRotateHandleType(mode)
    else
      ClientGameMgr:getCurGame():SetScaleHandleType(mode)
    end
  end
end

function SceneEditorXyzCtrl:ClickAdsorbMode(mode)
  self.model:SetAdsorbMode(mode)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_top_tip_mask)
  self.view:RefreshAdsorb(self.model:GetAdsorbMode())
  self.view:CloseAdsorbMode()
  if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
    ClientGameMgr:getCurGame():SetAdsorptionType(mode)
  end
end

function SceneEditorXyzCtrl:ChangeToAxle(axleFlg)
  self.model:SetAxleType(axleFlg)
  self.view:RefreshAxle(self.model:GetAxleType())
  self:RefreshValue()
end

function SceneEditorXyzCtrl:RefreshValue(val)
  if not val then
    if self.model:GetCurObjId() == 0 then
      val = self:GetValueFromSceneCoord()
    else
      val = self:GetValueFromSceneProject()
    end
  end
  self.curVal = val
  val = val or 0
  local result = tostring(val)
  if result == "-0" then
    val = "0"
  end
  local opType = self.model:GetXyzOpType()
  if opType == SceneEditorUIDef.xyzOpType.pos then
    val = math.modf(val)
    val = string.format("%.0f", tonumber(val))
  elseif opType == SceneEditorUIDef.xyzOpType.rotate then
    val = string.format("%.0f", tonumber(val))
  elseif opType == SceneEditorUIDef.xyzOpType.scale then
    val = string.format("%.2f", tonumber(val))
  end
  self.view:RefreshValue(val)
end

function SceneEditorXyzCtrl:GetValueFromSceneProject()
  local objId = self.model:GetCurObjId()
  if not objId then
    return nil
  end
  local propertyId = self.model:GetCurPropertyId()
  local property = GetInst("SceneTreeInterface"):GetSceneNodeValueWithObjId(objId, "Transform", propertyId)
  if not property then
    return
  end
  local axleKey = self.model:GetAxleKey()
  local value = property[axleKey]
  self.property = property
  if not value then
    return nil
  end
  return value
end

function SceneEditorXyzCtrl:GetValueFromSceneCoord()
  if self.model:GetXyzOpType() ~= SceneEditorUIDef.xyzOpType.pos then
    return 1
  end
  local vec = ClientGameMgr:getCurGame():GetCoordTransfrom()
  print("GetValueFromSceneCoord", vec.x, vec.y, vec.z)
  self.property = vec
  local axleKey = self.model:GetAxleKey()
  return self.property[axleKey]
end

function SceneEditorXyzCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.common.click_top_tip_mask] = function()
      self.view:CloseMode()
      self.view:CloseAdsorbMode()
    end,
    [SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change] = function(eventName, param)
      if self.model:GetCurObjId() == 0 then
        self:RefreshValue()
        return
      end
      local propertyId = self.model:GetCurPropertyId()
      if param.objId ~= self.model:GetCurObjId() or param.propertyId ~= propertyId then
        return
      end
      if not param.property then
        return
      end
      local axleKey = self.model:GetAxleKey()
      local value = param.property[axleKey]
      self:RefreshValue(value)
    end,
    [SceneEditorUIDef.common.Refresh_Operate_Type] = function()
      self:RefreshOperateType()
    end,
    [SceneEditorUIDef.common.Refresh_Operate_Axle_Type] = function(eventName, param)
      local coordType = param.coordType
      if coordType < 0 or 8 < coordType then
        return
      end
      coordType = (coordType + 1) % 3
      coordType = coordType == 0 and 3 or coordType
      local cfg = {
        "X",
        "Y",
        "Z"
      }
      self:ChangeToAxle(cfg[coordType])
    end,
    [SceneTreeDefine.common.params_transform_change] = function(eventName, param)
      local objId = param.objId
      if objId ~= self.model:GetCurObjId() then
        return
      end
      self:RefreshValue()
    end,
    [SceneEditorUIDef.common.sidebar_obj_changed_pos] = function()
      self.view:CloseMode()
    end
  }
  return switch
end

function SceneEditorXyzCtrl:TreeEventTab()
  local switch = {
    [SceneTreeDefine.common.select_changed] = function(eventName, param)
      local objId = param.objId
      local choiceType = param.choiceType
      if choiceType == "multiNode" then
        self.model:SetCurObjId(0)
        self:RefreshValue()
        return
      end
      if not objId then
        return
      end
      self.model:SetCurObjId(objId)
      self:RefreshValue()
    end
  }
  return switch
end

function SceneEditorXyzCtrl:RefreshOperateType()
  if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
    local coordType = ClientGameMgr:getCurGame():GetEditorCoordType()
    self:ChangeOpType(coordType)
  end
end
