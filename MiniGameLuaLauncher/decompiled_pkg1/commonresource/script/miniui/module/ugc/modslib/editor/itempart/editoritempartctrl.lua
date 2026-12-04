local EditorItemPartCtrl = ClassEx("EditorItemPartCtrl", ClassList.UIBaseCtrl)

function EditorItemPartCtrl:Create(param)
  return ClassList.EditorItemPartCtrl.new(param)
end

function EditorItemPartCtrl:Init(param)
  self.define.maxPartCount = 3
  self.define.partSlot = 4
  self.define.ActionItemCount = 15
  self.define.PartTabBtnCfg = {
    {
      txtName = GetS(33023)
    },
    {
      txtName = GetS(33024)
    },
    {
      txtName = GetS(33025)
    }
  }
  self.define.AnchorCfg = {
    {
      txtName = GetS(33032),
      anchorid = 110
    },
    {
      txtName = GetS(33031),
      anchorid = 111
    },
    {
      txtName = GetS(33037),
      anchorid = 102
    },
    {
      txtName = GetS(33036),
      anchorid = 103
    },
    {
      txtName = GetS(33035),
      anchorid = 112
    },
    {
      txtName = GetS(33034),
      anchorid = 113
    },
    {
      txtName = GetS(33029),
      anchorid = 105
    },
    {
      txtName = GetS(33030),
      anchorid = 1105,
      y = -25,
      z = -15
    },
    {
      txtName = GetS(33028),
      anchorid = 106
    },
    {
      txtName = GetS(33033),
      anchorid = 108
    }
  }
  self.define.actionCfg = {
    {
      txtName = GetS(12515),
      actionID = 100100
    },
    {
      txtName = GetS(12516),
      actionID = 100101
    },
    {
      txtName = GetS(12517),
      actionID = 100102
    },
    {
      txtName = GetS(12518),
      actionID = 100103
    },
    {
      txtName = GetS(12519),
      actionID = 100104
    },
    {
      txtName = GetS(12520),
      actionID = 100105
    },
    {
      txtName = GetS(12521),
      actionID = 100106
    },
    {
      txtName = GetS(12522),
      actionID = 100107
    }
  }
  self.define.FuncBtnCount = 3
  self.define.FuncBtnCfg = {
    {
      icon = "ui://common/common_icon0/ico_bind_move_white",
      r = 237,
      g = 27,
      b = 36
    },
    {
      icon = "ui://common/common_icon0/ico_bind_rotate_white",
      r = 1,
      g = 154,
      b = 15
    },
    {
      icon = "ui://common/common_icon0/ico_bind_resize_white",
      r = 72,
      g = 128,
      b = 213
    }
  }
  self.define.SliderCfg = {
    {
      {
        minvalue = -100,
        maxvalue = 100,
        defaultvalue = 0,
        step = 1,
        txtName = "X"
      },
      {
        minvalue = -100,
        maxvalue = 100,
        defaultvalue = 0,
        step = 1,
        txtName = "Y"
      },
      {
        minvalue = -100,
        maxvalue = 100,
        defaultvalue = 0,
        step = 1,
        txtName = "Z"
      }
    },
    {
      {
        minvalue = -180,
        maxvalue = 180,
        defaultvalue = 0,
        step = 1,
        txtName = "Y"
      },
      {
        minvalue = -180,
        maxvalue = 180,
        defaultvalue = 0,
        step = 1,
        txtName = "P"
      },
      {
        minvalue = -180,
        maxvalue = 180,
        defaultvalue = 0,
        step = 1,
        txtName = "R"
      }
    },
    {
      {
        minvalue = 0.1,
        maxvalue = 2,
        defaultvalue = 1,
        step = 0.1,
        txtName = "X"
      },
      {
        minvalue = 0.1,
        maxvalue = 2,
        defaultvalue = 1,
        step = 0.1,
        txtName = "Y"
      },
      {
        minvalue = 0.1,
        maxvalue = 2,
        defaultvalue = 1,
        step = 0.1,
        txtName = "Z"
      }
    }
  }
  self.define.FuncType = {
    POS = 1,
    ROTATE = 2,
    SCALE = 3
  }
  self.data = {}
  self:ResetModelViewData()
end

function EditorItemPartCtrl:Start()
end

function EditorItemPartCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  local originalPartList = incomingParam.originalPartList
  self.model:StashOriginalPartList(originalPartList)
  self.view:Refresh()
  self:ChangeFrameByIndex(1, true)
  self:UpdateInteractAxis()
end

function EditorItemPartCtrl:Reset()
  self.view:Reset()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.OnClose then
    local curPartData = self.model:GetCurEditData()
    incomingParam.OnClose(curPartData)
  end
end

function EditorItemPartCtrl:ResetModelViewData()
  self.define.modelViewData = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraX = 0,
    cameraY = 0,
    cameraZ = 0,
    rotateDir = "",
    radius = 500,
    cameraYOffset = 100,
    modelScale = 1,
    viewAngle = 0,
    touchStartX = -1,
    touchStartY = -1
  }
end

function EditorItemPartCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("EditorItemPartAutoGen")
  if GetInst("SingleEditorFrameManager"):GetCtrl() then
    GetInst("SingleEditorFrameManager"):GetCtrl():UpdateSighPoint(nil, true)
  end
end

function EditorItemPartCtrl:PartTabBtnClicked(index)
  local curIndex = self.model:GetByKey("curPartTabIndex")
  if index == curIndex then
    return
  end
  self:ChangeFrameByIndex(index)
  self:UpdateInteractAxis()
end

function EditorItemPartCtrl:ChangeFrameByIndex(index, isInit)
  local curFuncBtnIndex = self.model:GetByKey("curFuncBtnIndex")
  self.model:SetByKey("curPartTabIndex", index)
  self:UpdateCurPartFrame()
  self:ChangeFuncBtn(curFuncBtnIndex)
  if isInit then
    self:UpdateCurPart()
  end
end

function EditorItemPartCtrl:UpdateCurPartFrame()
  local curPartTabIndex = self.model:GetByKey("curPartTabIndex")
  local curPartData = self.model:GetCurPartData()
  self.view:UpdatePartFrame(curPartTabIndex, curPartData)
end

function EditorItemPartCtrl:ResetBtnClicked()
  threadpool:work(function()
    local strType = MessageBoxEx(1, GetS(33042), "")
    if strType and strType == "ok" and not tolua.isnull(self.view.root) and self.ResetModelData then
      self:ResetModelData()
    end
  end)
end

function EditorItemPartCtrl:ResetModelData()
  local curPartTabIndex = self.model:GetByKey("curPartTabIndex")
  local curFuncBtnIndex = self.model:GetByKey("curFuncBtnIndex")
  self.model:RecoverData(curPartTabIndex)
  self:UpdateCurPartFrame()
  self:UpdateCurPart()
  self:ChangeFuncBtn(curFuncBtnIndex)
  self:UpdateInteractAxis()
end

function EditorItemPartCtrl:ResetModelViewParam()
  if not self.view.widgets.modelView then
    return
  end
  local modelView = self.view.widgets.modelView:getOrInitModelView()
  if not modelView then
    return
  end
  if modelView.setActorPosition then
    modelView:setActorPosition(0, 0, 0)
  end
  if modelView.setCameraAngle then
    modelView:setCameraAngle(0, 0, 0)
  end
  if modelView.setCameraPosition then
    modelView:setCameraPosition(0, self.define.modelViewData.cameraYOffset, -self.define.modelViewData.radius)
  end
end

function EditorItemPartCtrl:ModelViewTouchBegin(context)
  if not self.view.widgets.modelView or not context then
    return
  end
  local modelView = self.view.widgets.modelView:getOrInitModelView()
  if not modelView then
    return
  end
  if not self.define.modelViewData then
    return
  end
  self.define.modelViewData.yawAngle = modelView:getCameraYaw()
  self.define.modelViewData.pitchAngle = modelView:getCameraPitch()
  local pos = modelView:getCameraPosition()
  self.define.modelViewData.cameraX = pos.x
  self.define.modelViewData.cameraY = pos.y
  self.define.modelViewData.cameraZ = pos.z
  self.define.modelViewData.rotateDir = ""
  local startPos = context:getInput():getPosition()
  self.define.modelViewData.touchStartX = startPos.x
  self.define.modelViewData.touchStartY = startPos.y
  self.angle = modelView:getRotateAngle()
  context:captureTouch()
end

function EditorItemPartCtrl:ModelViewTouchMove(context)
  if not self.view.widgets.modelView or not context then
    return
  end
  local modelView = self.view.widgets.modelView:getOrInitModelView()
  if not modelView then
    return
  end
  local movePos = context:getInput():getPosition()
  local deltaY = movePos.y - self.define.modelViewData.touchStartY
  local deltaX = movePos.x - self.define.modelViewData.touchStartX
  if self.define.modelViewData.rotateDir == "" then
    if math.abs(deltaY) > math.abs(deltaX) then
      self.define.modelViewData.rotateDir = "vertical"
    elseif math.abs(deltaY) < math.abs(deltaX) then
      self.define.modelViewData.rotateDir = "horizontal"
    end
  end
  if self.define.modelViewData.rotateDir == "vertical" then
  elseif self.define.modelViewData.rotateDir == "horizontal" then
    local angle = self.angle - deltaX
    if 360 < angle then
      angle = angle - 360
    end
    if angle < -360 then
      angle = angle + 360
    end
    modelView:setRotateAngle(angle)
  end
end

function EditorItemPartCtrl:UpdateIconByRelevantID(relevantID)
  self.model:SetModel(relevantID)
  self.view:UpdateModelSelectBtn(relevantID)
  self:UpdateCurPart()
  self:UpdateInteractAxis()
end

function EditorItemPartCtrl:UpdateSelectIcon(type, val, extendData)
  local physicsActorDef = PhysicsActorCsv:get(CurrentEditDef.ID)
  if physicsActorDef and not extendData then
    local t = modeditor.config[CurEditorClass][CurTabIndex + 1].Attr
    for i = 1, #t do
      if t[i].Type == "PhysxShape" then
        if t[i].ENName == "ShapeID" then
          t[i].CurVal = val.ShapeID
        end
        if t[i].ENName == "ShapeVal1" then
          t[i].CurVal = val.ShapeVal1
        end
        if t[i].ENName == "ShapeVal2" then
          t[i].CurVal = val.ShapeVal2
        end
        if t[i].ENName == "ShapeVal3" then
          t[i].CurVal = val.ShapeVal3
        end
      end
    end
  end
  if not extendData or extendData ~= "custommodel" and extendData ~= "fullycustommodel" and extendData ~= "importcustommodel" then
    val = val.RelevantID
  end
  NewSetModelRelevantID(val, extendData)
  self:UpdateIconByRelevantID(val)
  local icon = self.view.widgets.icon
  if extendData then
    if extendData == "custommodel" then
      MiniuiSetModelIcon(icon, val, WEAPON_MODEL)
    elseif extendData == "fullycustommodel" then
      MiniuiSetModelIcon(icon, val, FULLY_ITEM_MODEL)
    elseif extendData == "importcustommodel" then
      MiniuiSetModelIcon(icon, val, IMPORT_ITEM_MODEL)
    end
  else
    MiniuiSetItemIcon(val, icon)
  end
  if extendData and (extendData == "custommodel" or extendData == "fullycustommodel" or extendData == "importcustommodel") then
    ModelRelevantName = val
    if extendData == "custommodel" then
      ModelRelevantID = 0
    elseif extendData == "fullycustommodel" then
      ModelRelevantID = -1
    elseif extendData == "importcustommodel" then
      ModelRelevantID = -2
    end
  else
    ModelRelevantID = tonumber(val)
    ModelRelevantName = ""
  end
  if SingleEditorFrame_Switch_New then
    GetInst("ModsLibEditorItemPartMgr"):InitShowModelBtnState(isEditCustomEquip)
  end
end

function EditorItemPartCtrl:ModelSelectBtnClicked()
  local function callback(type, val, extendData)
    if not tolua.isnull(self.view.root) and self.UpdateSelectIcon then
      self:UpdateSelectIcon(type, val, extendData)
    end
  end
  
  SetChooseOriginalFrame("itemmodel", callback)
end

function EditorItemPartCtrl:ModelDelBtnClicked()
  threadpool:work(function()
    local strType = MessageBoxEx(1, GetS(33058), "")
    if strType and strType == "ok" then
      local curFuncBtnIndex = self.model:GetByKey("curFuncBtnIndex")
      self.model:DeleteCurPart()
      self.view:UpdateModelSelectBtn(0)
      self:ChangeFuncBtn(curFuncBtnIndex)
      self:UpdateCurPart()
      self:UpdateInteractAxis()
    end
  end)
end

function EditorItemPartCtrl:AnchorOptionBtnClicked()
  local function callbackOnClose(strType, index, str)
    if strType == "ok" then
      local AnchorCfg = self.define.AnchorCfg[index]
      
      local anchorid = AnchorCfg.anchorid
      local txtName = AnchorCfg.txtName
      self.model:SetAnchor(anchorid)
      self.view:UpdateAnchorBtn(txtName)
      self.view:bindCoord2Anchor(anchorid)
      self:UpdateCurPart()
      self:UpdateInteractAxis()
    end
  end
  
  local param = {}
  param.OnClose = callbackOnClose
  param.optionList = self.define.AnchorCfg
  param.txtTitle = GetS(33027)
  param.txtDesc = GetS(33038)
  param.descControllerIdx = 0
  GetInst("MiniUIManager"):OpenUI("OptionFrame", "miniui/miniworld/ugc_option", "OptionFrameAutoGen", param)
end

function EditorItemPartCtrl:UpdateCurPart()
  self.view:takeoffCustomEquip()
  local partDataList = self.model:GetCurEditData()
  for i = 1, #partDataList do
    self.view:putonCustomEquipPart(partDataList[i], i - 1)
  end
end

function EditorItemPartCtrl:UpdateInteractAxis()
  local curPartData = self.model:GetCurPartData()
  if GetInst("ModsLibEditorItemPartMgr"):IsPartDataValid(curPartData) then
    local curFuncBtnIndex = self.model:GetByKey("curFuncBtnIndex")
    local coordInfo = self:PartCoord2InteractAxis(curPartData)
    self.view:setCoordTypeByIndex(curFuncBtnIndex)
    self.view:UpdateCoordInteract(coordInfo)
  else
    self.view:setCoordTypeByIndex(0)
  end
end

function EditorItemPartCtrl:PartCoord2InteractAxis(curPartData)
  local anchorid = curPartData.nAnchorID
  local coordInfo = {
    x = 0,
    y = 0,
    z = 0,
    yaw = 0,
    pitch = 0,
    roll = 0,
    scaleX = 1,
    scaleY = 1,
    scaleZ = 1
  }
  for i = 1, #self.define.AnchorCfg do
    local node = self.define.AnchorCfg[i]
    if anchorid == node.anchorid then
      coordInfo.x = curPartData.x + (node.x or 0)
      coordInfo.y = curPartData.y + (node.y or 0)
      coordInfo.z = curPartData.z + (node.z or 0)
      coordInfo.yaw = curPartData.yaw + (node.yaw or 0)
      coordInfo.pitch = curPartData.pitch + (node.pitch or 0)
      coordInfo.roll = curPartData.roll + (node.roll or 0)
      coordInfo.scaleX = curPartData.scaleX
      coordInfo.scaleY = curPartData.scaleY
      coordInfo.scaleZ = curPartData.scaleZ
      break
    end
  end
  return coordInfo
end

function EditorItemPartCtrl:InteractAxis2PartCoord(anchorid, FuncType, coord)
  local coordInfo = {
    x = 0,
    y = 0,
    z = 0,
    yaw = 0,
    pitch = 0,
    roll = 0,
    scaleX = 1,
    scaleY = 1,
    scaleZ = 1
  }
  for i = 1, #self.define.AnchorCfg do
    local node = self.define.AnchorCfg[i]
    if anchorid == node.anchorid then
      if FuncType == self.define.FuncType.POS then
        coordInfo.x = coord.x - (node.x or 0)
        coordInfo.y = coord.y - (node.y or 0)
        coordInfo.z = coord.z - (node.z or 0)
        break
      end
      if FuncType == self.define.FuncType.ROTATE then
        coordInfo.yaw = coord.yaw - (node.yaw or 0)
        coordInfo.pitch = coord.pitch - (node.pitch or 0)
        coordInfo.roll = coord.roll - (node.roll or 0)
      end
      break
    end
  end
  return coordInfo
end

function EditorItemPartCtrl:FuncBtnClicked(index)
  local curFuncBtnIndex = self.model:GetByKey("curFuncBtnIndex")
  if index == curFuncBtnIndex then
    return
  end
  self:ChangeFuncBtn(index)
end

function EditorItemPartCtrl:ChangeFuncBtn(index)
  self.model:SetByKey("curFuncBtnIndex", index)
  self.view:UpdateFuncBtnState(index)
  self.view:SetSliderAttribute(index)
  for i = 1, 3 do
    local curValue = self.model:GetSliderValueByIndex(i)
    self.view:SetSliderCurValue(i, curValue)
  end
end

function EditorItemPartCtrl:OnSliderChanged(index, nType)
  local curFuncBtnIndex = self.model:GetByKey("curFuncBtnIndex")
  local node = self.define.SliderCfg[curFuncBtnIndex][index]
  local step = node.step
  local curValue = self.model:GetSliderValueByIndex(index)
  local slider = self.view.widgets["slider" .. index]
  local newValue = slider:getValue()
  if nType and nType == 1 then
    newValue = curValue - step
  elseif nType and nType == 2 then
    newValue = curValue + step
  end
  if math.abs(newValue - curValue) - step >= -1.0E-6 then
    local nStep = math.floor(math.abs(newValue - curValue) / step + 0.5)
    if nStep <= 0 then
      return
    end
    if curValue > newValue then
      nStep = -1 * nStep
    end
    newValue = curValue + nStep * step
    if node.minvalue - newValue > 1.0E-6 or 1.0E-6 < newValue - node.maxvalue then
      return
    end
    self.model:SetSliderValueByIndex(index, newValue)
    self.view:SetSliderCurValue(index, newValue)
    self:UpdateCurPart()
    self:UpdateInteractAxis()
  end
end

function EditorItemPartCtrl:SliderLeftRightBtnClicked(index, nType)
  self:OnSliderChanged(index, nType)
end

function EditorItemPartCtrl:SliderValueChanged(index)
  self:OnSliderChanged(index)
end

function EditorItemPartCtrl:ActionEntryClicked()
  local curIndex = self.view.mainController:getSelectedIndex()
  local index = curIndex == 0 and 1 or 0
  self.view.mainController:setSelectedIndex(index)
end

function EditorItemPartCtrl:ActionItemClicked(context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.tabList:getChildIndex(item)
  index = index + 1
  self.view:PlayAction(self.define.actionCfg[index].actionID)
end

function EditorItemPartCtrl:UpdatePkgSignPoint()
  local curEditData = self.model:GetCurEditData()
  for index, value in ipairs(curEditData) do
    local curPartData = value
    local itemId = curPartData.RelevantID or 0
    local custommodel
    if curPartData.MeshType then
      if curPartData.MeshType == CUSTOM_GEN_MESH then
        custommodel = curPartData.Model
      elseif curPartData.MeshType == FULLY_CUSTOM_GEN_MESH then
        custommodel = curPartData.Model
      elseif curPartData.MeshType == IMPORT_MODEL_GEN_MESH then
        custommodel = curPartData.Model
      end
    end
    local signCheck = false
    if itemId and 0 < itemId then
      signCheck = GetInst("ModsLibPkgRedPoint"):CheckModelRedPoint(nil, itemId, nil)
    else
      signCheck = GetInst("ModsLibPkgRedPoint"):IsModelBought(nil, custommodel)
    end
    if signCheck then
      return true
    end
  end
  return false
end

function EditorItemPartCtrl:SelectModeOnCallback(itemID, custommodel, modelType, resClass)
  local def
  local RelevantID = 0
  if itemID and 0 < itemID then
    def = ModEditorMgr:getModModelDef(itemID)
    if def then
      RelevantID = def.RelevantID
    end
  end
  self.model:SetModel(RelevantID, modelType, custommodel, resClass)
  self.view:UpdateModelSelectBtn(RelevantID, modelType, custommodel)
  self:UpdateCurPart()
  self:UpdateInteractAxis()
end
