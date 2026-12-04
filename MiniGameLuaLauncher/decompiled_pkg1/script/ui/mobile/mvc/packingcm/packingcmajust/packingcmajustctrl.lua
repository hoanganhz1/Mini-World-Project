local PackingCMAjustCtrl = Class("PackingCMAjustCtrl", ClassList.UIBaseCtrl)

function PackingCMAjustCtrl:Create(param)
  print("PackingCMAjustCtrl:Create:")
  return ClassList.PackingCMAjustCtrl.new(param)
end

function PackingCMAjustCtrl:Init(param)
  print("PackingCMAjustCtrl:Init:")
  self.define.VIEW_RADIUS = 5000
  self.define.MAX_MODEL_SCALE = 1.3
  self.define.MIN_MODEL_SCALE = 0.1
  self.define.SCALE_DIFFERENCE = 0.1
  self.define.MoveDistance = 5
  self.define.operate = {
    PackingCMAjustOperateX = {left = -1, right = 1},
    PackingCMAjustOperateY = {left = -1, right = 1},
    PackingCMAjustOperateZ = {left = -1, right = 1}
  }
end

function PackingCMAjustCtrl:Start()
  self.view:InitModelView()
end

function PackingCMAjustCtrl:Reset()
  self.view:Reset()
  if GetInst("UIManager"):GetCtrl("PackingCM") then
    GetInst("UIManager"):GetCtrl("PackingCM"):CloseBtnClicked()
  end
end

function PackingCMAjustCtrl:Refresh()
  print("PackingCMAjustCtrl:Refresh():")
  local mode = self.model:GetIncomingParam().packingMode
  self.view:InitView(mode)
  self.model:Init()
  self.model:InitMaxOffset()
  CustomModelPacking:lineFrameModelShow(true)
end

function PackingCMAjustCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function PackingCMAjustCtrl:CreateBtnClicked()
  local data = self.model:GetPackingCMData()
  local param = {
    x = data.offsetX / self.define.MoveDistance,
    y = data.offsetY / self.define.MoveDistance,
    z = data.offsetZ / self.define.MoveDistance,
    rotateType = data.rotateType
  }
  GetInst("UIManager"):Open("PackingCMCreate", param)
end

function PackingCMAjustCtrl:PackingCMOperateFrameTemplate_LeftBtnClick()
  local btnName = this:GetName()
  self:PackingCMAjustOperate(btnName, "left")
end

function PackingCMAjustCtrl:PackingCMOperateFrameTemplate_RightBtnClick()
  local btnName = this:GetName()
  self:PackingCMAjustOperate(btnName, "right")
end

function PackingCMAjustCtrl:PackingCMAjustOperate(btnName, type)
  local data = self.model:GetPackingCMData()
  local offsetRange = self.model:GetOffsetRange()
  if string.find(btnName, "OperateX") then
    if type == "left" then
      if data.offsetX - self.define.MoveDistance < offsetRange.minX * self.define.MoveDistance then
        ShowGameTips(GetS(16009))
        return
      end
      data.offsetX = data.offsetX - self.define.MoveDistance
    elseif type == "right" then
      if data.offsetX + self.define.MoveDistance > offsetRange.maxX * self.define.MoveDistance then
        ShowGameTips(GetS(16009))
        return
      end
      data.offsetX = data.offsetX + self.define.MoveDistance
    end
  elseif string.find(btnName, "OperateY") then
    if type == "left" then
      if data.offsetY - self.define.MoveDistance < offsetRange.minY * self.define.MoveDistance then
        ShowGameTips(GetS(16009))
        return
      end
      data.offsetY = data.offsetY - self.define.MoveDistance
    elseif type == "right" then
      if data.offsetY + self.define.MoveDistance > offsetRange.maxY * self.define.MoveDistance then
        ShowGameTips(GetS(16009))
        return
      end
      data.offsetY = data.offsetY + self.define.MoveDistance
    end
  elseif string.find(btnName, "OperateZ") then
    if type == "left" then
      if data.offsetZ - self.define.MoveDistance < offsetRange.minZ * self.define.MoveDistance then
        ShowGameTips(GetS(16009))
        return
      end
      data.offsetZ = data.offsetZ - self.define.MoveDistance
    elseif type == "right" then
      if data.offsetZ + self.define.MoveDistance > offsetRange.maxZ * self.define.MoveDistance then
        ShowGameTips(GetS(16009))
        return
      end
      data.offsetZ = data.offsetZ + self.define.MoveDistance
    end
  elseif string.find(btnName, "OperateRotate") then
    if type == "left" then
      data.rotateType = data.rotateType + 90
      if data.rotateType > 270 then
        data.rotateType = 0
      end
    elseif type == "right" then
      data.rotateType = data.rotateType - 90
      if data.rotateType < 0 then
        data.rotateType = 270
      end
    end
  end
  CustomModelPacking:setEditData(data.offsetZ, data.offsetY, -data.offsetX, data.rotateType)
end

function PackingCMAjustCtrl:ZoomBtnClicked()
  local id = this:GetClientID()
  local scale = self.model:GetModelViewDataModelScale()
  if id == 1 then
    scale = scale + self.define.SCALE_DIFFERENCE
    if scale > self.define.MAX_MODEL_SCALE then
      scale = self.define.MAX_MODEL_SCALE
    end
  elseif id == 2 then
    scale = scale - self.define.SCALE_DIFFERENCE
    if scale < self.define.MIN_MODEL_SCALE then
      scale = self.define.MIN_MODEL_SCALE
    end
  end
  local per = string.format("%.1f", scale) + 0.3
  ShowGameTips(string.format("%d", per * 100) .. "%")
  local actorBody = CustomModelPacking:getEditActorBody()
  if actorBody then
    actorBody:setScale(scale)
    self.model:SetModelViewDataModelScale(scale)
  end
end

function PackingCMAjustCtrl:LineFrameCtrlBtnClicked()
  local show = not self.model:GetLineFrameShow()
  self.model:SetLineFrameShow(show)
  if show then
    self.view.lineFrameIcon:SetTexUV("ico_model_xianshi")
  else
    self.view.lineFrameIcon:SetTexUV("ico_model_yincang")
  end
  CustomModelPacking:lineFrameModelShow(show)
end

function PackingCMAjustCtrl:CubeViewClicked()
  ShowGameTips(GetS(16015))
end

function PackingCMAjustCtrl:RotateBtnClicked()
  local viewUI = self.view.modelview
  local modelViewData = self.model:GetModelViewData()
  modelViewData.yawAngle = viewUI:getCameraYaw()
  modelViewData.pitchAngle = viewUI:getCameraPitch()
  modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ = viewUI:getCameraPosition(modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ)
  modelViewData.rotateDir = ""
  self.model:SetModelViewData(modelViewData)
end

function PackingCMAjustCtrl:RotateViewMoved()
  if arg5 == 0 then
    local viewData = self.model:GetModelViewData()
    local viewUI = self.view.modelview
    local cubeViewUI = self.view.cubeview
    local isVertical = true
    if viewData.rotateDir == "" then
      if math.abs(arg4 - arg2) > math.abs(arg3 - arg1) then
        viewData.rotateDir = "vertical"
      elseif math.abs(arg4 - arg2) < math.abs(arg3 - arg1) then
        viewData.rotateDir = "horizontal"
      end
    end
    if viewData.rotateDir == "vertical" then
      local angleY = viewData.pitchAngle + (arg4 - arg2) / 4
      viewUI:setCameraAngle(viewData.yawAngle, angleY, 0)
      local r = self.define.VIEW_RADIUS
      local y = math.sin(math.rad(angleY)) * r
      local tmpR = math.cos(math.rad(angleY)) * r
      local z = math.cos(math.rad(viewData.yawAngle)) * tmpR
      local x = math.sin(math.rad(viewData.yawAngle)) * tmpR
      viewUI:setCameraPosition(-x, y + 1000, -z)
      cubeViewUI:setBackgroundRotation(-viewData.yawAngle, -angleY, 0)
    elseif viewData.rotateDir == "horizontal" then
      local angleX = viewData.yawAngle + (arg3 - arg1) / 4
      viewUI:setCameraAngle(angleX, viewData.pitchAngle, 0)
      local r = self.define.VIEW_RADIUS
      local tmpR = math.cos(math.rad(viewData.pitchAngle)) * r
      local z = math.cos(math.rad(angleX)) * tmpR
      local x = math.sin(math.rad(angleX)) * tmpR
      viewUI:setCameraPosition(-x, viewData.cameraY, -z)
      cubeViewUI:setBackgroundRotation(-angleX, -viewData.pitchAngle, 0)
    end
  end
end
