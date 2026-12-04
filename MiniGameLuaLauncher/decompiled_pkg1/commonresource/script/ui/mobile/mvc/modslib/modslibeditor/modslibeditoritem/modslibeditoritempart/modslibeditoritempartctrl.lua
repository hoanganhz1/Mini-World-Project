local ModsLibEditorItemPartCtrl = Class("ModsLibEditorItemPartCtrl", ClassList.UIBaseCtrl)

function ModsLibEditorItemPartCtrl:Create(param)
  return ClassList.ModsLibEditorItemPartCtrl.new(param)
end

function ModsLibEditorItemPartCtrl:Init(param)
  self.define.maxPartCount = 3
  self.define.partSlot = 4
  self.define.ActionItemCount = 15
  self.define.PartTabBtnCfg = {
    infoList = {
      preUIName = "ModsLibEditorItemPartToolTopPart",
      normalColor = {
        186,
        210,
        210
      },
      checkedColor = {
        76,
        76,
        76
      },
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
      icon = "ico_bind_move_white",
      iconW = 30,
      iconH = 31,
      r = 237,
      g = 27,
      b = 36
    },
    {
      icon = "ico_bind_rotate_white",
      iconW = 35,
      iconH = 31,
      r = 1,
      g = 154,
      b = 15
    },
    {
      icon = "ico_bind_resize_white",
      iconW = 30,
      iconH = 31,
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
  self.define.CoordHandleType = {
    NONE = 1,
    SLIDER_MOVE = 2,
    COORD_MOVE = 3
  }
  self.data = {}
  self.data.curModelViewAngle = 0
  self.data.modeviewObj = getglobal("ModsLibEditorItemPartModelView")
  self.data.curFuncState = self.define.CoordHandleType.NONE
end

function ModsLibEditorItemPartCtrl:Start()
end

function ModsLibEditorItemPartCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  local originalPartList = incomingParam.originalPartList
  self.model:StashOriginalPartList(originalPartList)
  self.view:Refresh()
  self:ChangeFrameByIndex(1, true)
  self:UpdateInteractAxis()
end

function ModsLibEditorItemPartCtrl:Reset()
  self.view:Reset()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.OnClose then
    local curPartData = self.model:GetCurEditData()
    incomingParam.OnClose(curPartData)
  end
end

function ModsLibEditorItemPartCtrl:CloseBtnOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  if GetInst("SingleEditorFrameManager"):GetCtrl() then
    GetInst("SingleEditorFrameManager"):GetCtrl():UpdateSighPoint(nil, true)
  end
end

function ModsLibEditorItemPartCtrl:PartTabBtnOnClick()
  local index = this:GetClientID()
  local curIndex = self.model:GetByKey("curPartTabIndex")
  if index == curIndex then
    return
  end
  self:ChangeFrameByIndex(index)
  self:UpdateInteractAxis()
end

function ModsLibEditorItemPartCtrl:ChangeFrameByIndex(index, isInit)
  local curFuncBtnIndex = self.model:GetByKey("curFuncBtnIndex")
  self.model:SetByKey("curPartTabIndex", index)
  self:UpdateCurPartFrame()
  self:ChangeFuncBtn(curFuncBtnIndex)
  if isInit then
    self:UpdateCurPart()
  end
end

function ModsLibEditorItemPartCtrl:UpdateCurPartFrame()
  local curPartTabIndex = self.model:GetByKey("curPartTabIndex")
  local curPartData = self.model:GetCurPartData()
  self.view:UpdatePartFrame(curPartTabIndex, curPartData)
end

function ModsLibEditorItemPartCtrl:ResetBtnOnClick()
  local strType = MessageBoxEx(1, GetS(33042), "")
  if strType and strType == "ok" then
    local curPartTabIndex = self.model:GetByKey("curPartTabIndex")
    local curFuncBtnIndex = self.model:GetByKey("curFuncBtnIndex")
    self.model:RecoverData(curPartTabIndex)
    self:UpdateCurPartFrame()
    self:UpdateCurPart()
    self:ChangeFuncBtn(curFuncBtnIndex)
    self:UpdateInteractAxis()
  end
end

function ModsLibEditorItemPartCtrl:ModelRotateBtn_OnMouseDown()
  self.data.curModelViewAngle = self.data.modeviewObj:getRotateAngle()
  local modelView = self.view.widget.modelView
  local curFuncBtnIndex = self.model:GetByKey("curFuncBtnIndex")
end

function ModsLibEditorItemPartCtrl:ModelRotateBtn_OnMouseMove()
  local angle = arg1 - arg3
  if 360 < angle then
    angle = angle - 360
  end
  if angle < -360 then
    angle = angle + 360
  end
  if arg5 == 0 then
    angle = angle + self.data.curModelViewAngle
    self.data.modeviewObj:setRotateAngle(angle)
  else
    local modelView = self.view.widget.modelView
    local curFuncBtnIndex = self.model:GetByKey("curFuncBtnIndex")
    local curPartData = self.model:GetCurPartData()
    local anchorid = curPartData.nAnchorID
    self.data.curFuncState = self.define.CoordHandleType.COORD_MOVE
    if curFuncBtnIndex == self.define.FuncType.POS then
      local x, y, z = 0, 0, 0
      x, y, z = modelView:getPosition(x, y, z)
      local coord = {
        x = x,
        y = y,
        z = z
      }
      coord = self:InteractAxis2PartCoord(anchorid, self.define.FuncType.POS, coord)
      self.data.curFuncState = self.define.CoordHandleType.COORD_MOVE
      self.view:SetSliderCurValue(1, coord.x)
      self.data.curFuncState = self.define.CoordHandleType.COORD_MOVE
      self.view:SetSliderCurValue(2, coord.y)
      self.data.curFuncState = self.define.CoordHandleType.COORD_MOVE
      self.view:SetSliderCurValue(3, coord.z)
    elseif curFuncBtnIndex == self.define.FuncType.ROTATE then
      local pitch, yaw, roll = 0, 0, 0
      pitch, yaw, roll = modelView:getRotationEuler(pitch, yaw, roll)
      local coord = {
        yaw = yaw,
        pitch = pitch,
        roll = roll
      }
      coord = self:InteractAxis2PartCoord(anchorid, self.define.FuncType.ROTATE, coord)
      self.data.curFuncState = self.define.CoordHandleType.COORD_MOVE
      self.view:SetSliderCurValue(1, coord.yaw)
      self.data.curFuncState = self.define.CoordHandleType.COORD_MOVE
      self.view:SetSliderCurValue(2, coord.pitch)
      self.data.curFuncState = self.define.CoordHandleType.COORD_MOVE
      self.view:SetSliderCurValue(3, coord.roll)
    elseif curFuncBtnIndex == self.define.FuncType.SCALE then
      local scaleX, scaleY, scaleZ = 1, 1, 1
      scaleX, scaleY, scaleZ = modelView:getScale(scaleX, scaleY, scaleZ)
      self.data.curFuncState = self.define.CoordHandleType.COORD_MOVE
      self.view:SetSliderCurValue(1, scaleX)
      self.data.curFuncState = self.define.CoordHandleType.COORD_MOVE
      self.view:SetSliderCurValue(2, scaleY)
      self.data.curFuncState = self.define.CoordHandleType.COORD_MOVE
      self.view:SetSliderCurValue(3, scaleZ)
    end
  end
end

function ModsLibEditorItemPartCtrl:ModelSelectBtnOnClick()
  SetChooseOriginalFrame("itemmodel")
end

function ModsLibEditorItemPartCtrl:ModelDelBtnOnClick()
  local strType = MessageBoxEx(1, GetS(33058), "")
  if strType and strType == "ok" then
    local curFuncBtnIndex = self.model:GetByKey("curFuncBtnIndex")
    self.model:DeleteCurPart()
    self.view:UpdateModelSelectBtn(0)
    self:ChangeFuncBtn(curFuncBtnIndex)
    self:UpdateCurPart()
    self:UpdateInteractAxis()
  end
end

function ModsLibEditorItemPartCtrl:SelectModeOnCallback(itemID, custommodel, modelType, resClass)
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

function ModsLibEditorItemPartCtrl:AnchorSelectBtnOnClick()
  local function callbackOnClose(strType, index, str)
    print("AnchorSelectBtnOnClick:callbackOnClose:index = ", index)
    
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
  GetInst("MiniUIManager"):OpenUI("OptionFrame", "miniui/miniworld/ugc_option", "OptionFrameAutoGen", param)
end

function ModsLibEditorItemPartCtrl:UpdateCurPart()
  self.view:takeoffCustomEquip()
  local partDataList = self.model:GetCurEditData()
  for i = 1, #partDataList do
    self.view:putonCustomEquipPart(partDataList[i], i - 1)
  end
end

function ModsLibEditorItemPartCtrl:UpdateInteractAxis()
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

function ModsLibEditorItemPartCtrl:PartCoord2InteractAxis(curPartData)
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

function ModsLibEditorItemPartCtrl:InteractAxis2PartCoord(anchorid, FuncType, coord)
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

function ModsLibEditorItemPartCtrl:FuncBtnOnClick()
  local index = this:GetClientID()
  local curFuncBtnIndex = self.model:GetByKey("curFuncBtnIndex")
  if index == curFuncBtnIndex then
    return
  end
  self:ChangeFuncBtn(index)
end

function ModsLibEditorItemPartCtrl:ChangeFuncBtn(index)
  self.model:SetByKey("curFuncBtnIndex", index)
  self.view:UpdateFuncBtnState(index)
  self.view:SetSliderAttribute(index)
  local curPartData = self.model:GetCurPartData()
  for i = 1, 3 do
    local curValue = self.model:GetSliderValueByIndex(i)
    self.view:SetSliderCurValue(i, curValue)
    self.view:UpdateSliderState(i, curValue)
  end
end

function ModsLibEditorItemPartCtrl:SliderLeftRightBtnOnClick(nType)
  local barIndex = this:GetParentFrame():GetClientID()
  local curFuncBtnIndex = self.model:GetByKey("curFuncBtnIndex")
  local node = self.define.SliderCfg[curFuncBtnIndex][barIndex]
  local step = node.step
  local curValue = self.model:GetSliderValueByIndex(barIndex)
  local newValue = 0
  if nType and nType == 1 then
    newValue = curValue - step
  else
    newValue = curValue + step
  end
  if newValue < node.minvalue or newValue > node.maxvalue then
    return
  end
  self.view:SetSliderCurValue(barIndex, newValue)
end

function ModsLibEditorItemPartCtrl:SliderOnBtnDown()
  self.data.curFuncState = self.define.CoordHandleType.SLIDER_MOVE
end

function ModsLibEditorItemPartCtrl:SliderOnValueChanged()
  local barIndex = this:GetParentFrame():GetClientID()
  local curFuncBtnIndex = self.model:GetByKey("curFuncBtnIndex")
  local curValue = this:GetValue()
  self.model:SetSliderValueByIndex(barIndex, curValue)
  curValue = self.model:GetSliderValueByIndex(barIndex)
  self.view:UpdateSliderState(barIndex, curValue)
  self:UpdateCurPart()
  if self.data.curFuncState ~= self.define.CoordHandleType.COORD_MOVE then
    self.data.curFuncState = self.define.CoordHandleType.NONE
    self:UpdateInteractAxis()
  end
end

function ModsLibEditorItemPartCtrl:ActionEntryOnClick()
  local actionFrame = getglobal("ModsLibEditorItemPartAction")
  if actionFrame:IsShown() then
    self.view:CloseActionFrame()
  else
    self.view:OpenActionFrame()
  end
end

function ModsLibEditorItemPartCtrl:ActionItemOnClick()
  local index = this:GetClientID()
  self.view:UpdateActionBtnState(index)
  self.view:PlayAction(self.define.actionCfg[index].actionID)
end

function ModsLibEditorItemPartCtrl:UpdatePkgSignPoint()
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
