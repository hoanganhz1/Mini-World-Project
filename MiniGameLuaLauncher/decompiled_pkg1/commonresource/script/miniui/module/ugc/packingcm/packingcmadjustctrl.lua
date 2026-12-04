local PackingCMAdjustCtrl = Class("PackingCMAdjustCtrl", ClassList.UIBaseCtrl)

function PackingCMAdjustCtrl:Create(param)
  return ClassList.PackingCMAdjustCtrl.new(param)
end

function PackingCMAdjustCtrl:Init(param)
  self.define = {}
  self.define.VIEW_RADIUS = 500
  self.define.MAX_MODEL_SCALE = 1.3
  self.define.MIN_MODEL_SCALE = 0.1
  self.define.SCALE_DIFFERENCE = 0.1
  self.define.MoveDistance = 5
  self.createNode = param.createNode
  self.parent = param.parent
end

function PackingCMAdjustCtrl:Start()
  self.view:InitAll()
  self.widgets = self.view.widgets
  self:RegisterEvents()
end

function PackingCMAdjustCtrl:OnShow(param)
  self.view:SetVisible(true)
  self.packingMode = param.packingMode
  self.view:InitView(self.packingMode)
  self.model:Init()
  self.model:InitMaxOffset()
  CustomModelPacking:lineFrameModelShow(true)
  ClientCurGame:setOperateUI(true)
end

function PackingCMAdjustCtrl:Reset()
  self.view:Reset()
  ClientCurGame:setOperateUI(false)
end

function PackingCMAdjustCtrl:onRemove()
  self:UnRegisterEvents()
end

function PackingCMAdjustCtrl:GetEvents()
  local events = {}
  return events
end

function PackingCMAdjustCtrl:RegisterEvents()
  self.evKeyCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnCloseBtnClicked then
      self:OnCloseBtnClicked()
    end
  end)
  self.evKeyModelViewTouchBeginKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.modelViewPanel, UIEventType_TouchBegin, function(obj, context)
    self:OnModelViewTouchBegin(context)
  end)
  self.evKeyModelViewTouchMoveKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.modelViewPanel, UIEventType_TouchMove, function(obj, context)
    self:OnModelViewTouchMove(context)
  end)
  self.evKeyLineFrameIconClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lineFrameIcon, UIEventType_Click, function(obj, context)
    if self.LineFrameCtrlBtnClicked then
      self:LineFrameCtrlBtnClicked()
    end
  end)
  self.evKeyZoomOutClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.zoomOutBtn, UIEventType_Click, function(obj, context)
    if self.OnZoomOutClicked then
      self:OnZoomOutClicked()
    end
  end)
  self.evKeyZoomInClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.zoomInBtn, UIEventType_Click, function(obj, context)
    if self.OnZoomInClicked then
      self:OnZoomInClicked()
    end
  end)
  self.evKeyGenerateBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.generateBtn, UIEventType_Click, function(obj, context)
    if self.OnGenerateBtnClicked then
      self:OnGenerateBtnClicked()
    end
  end)
  self.evKeyOpXLeftBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opXLeftBtn, UIEventType_Click, function(obj, context)
    if self.OnOpXLeftBtnClicked then
      self:OnOpXLeftBtnClicked()
    end
  end)
  self.evKeyOpXRightBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opXRightBtn, UIEventType_Click, function(obj, context)
    if self.OnOpXRightBtnClicked then
      self:OnOpXRightBtnClicked()
    end
  end)
  self.evKeyOpYLeftBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opYLeftBtn, UIEventType_Click, function(obj, context)
    if self.OnOpYLeftBtnClicked then
      self:OnOpYLeftBtnClicked()
    end
  end)
  self.evKeyOpYRightBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opYRightBtn, UIEventType_Click, function(obj, context)
    if self.OnOpYRightBtnClicked then
      self:OnOpYRightBtnClicked()
    end
  end)
  self.evKeyOpZLeftBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opZLeftBtn, UIEventType_Click, function(obj, context)
    if self.OnOpZLeftBtnClicked then
      self:OnOpZLeftBtnClicked()
    end
  end)
  self.evKeyOpZRightBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opZRightBtn, UIEventType_Click, function(obj, context)
    if self.OnOpZRightBtnClicked then
      self:OnOpZRightBtnClicked()
    end
  end)
  self.evKeyOpRotateLeftBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opRotateLeftBtn, UIEventType_Click, function(obj, context)
    if self.OnOpRotateLeftBtnClicked then
      self:OnOpRotateLeftBtnClicked()
    end
  end)
  self.evKeyOpRotateRightBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opRotateRightBtn, UIEventType_Click, function(obj, context)
    if self.OnOpRotateRightBtnClicked then
      self:OnOpRotateRightBtnClicked()
    end
  end)
end

function PackingCMAdjustCtrl:UnRegisterEvents()
  if self.evKeyCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKeyCloseBtnClicked)
    self.evKeyCloseBtnClicked = nil
  end
  if self.evKeyModelViewTouchBeginKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.modelViewPanel, self.evKeyModelViewTouchBeginKey)
    self.evKeyModelViewTouchBeginKey = nil
  end
  if self.evKeyModelViewTouchMoveKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.modelViewPanel, self.evKeyModelViewTouchMoveKey)
    self.evKeyModelViewTouchMoveKey = nil
  end
  if self.evKeyLineFrameIconClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.lineFrameIcon, self.evKeyLineFrameIconClicked)
    self.evKeyLineFrameIconClicked = nil
  end
  if self.evKeyZoomOutClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.zoomOutBtn, self.evKeyZoomOutClicked)
    self.evKeyZoomOutClicked = nil
  end
  if self.evKeyZoomInClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.zoomInBtn, self.evKeyZoomInClicked)
    self.evKeyZoomInClicked = nil
  end
  if self.evKeyGenerateBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.generateBtn, self.evKeyGenerateBtnClicked)
    self.evKeyGenerateBtnClicked = nil
  end
  if self.evKeyOpXLeftBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opXLeftBtn, self.evKeyOpXLeftBtnClicked)
    self.evKeyOpXLeftBtnClicked = nil
  end
  if self.evKeyOpXRightBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opXRightBtn, self.evKeyOpXRightBtnClicked)
    self.evKeyOpXRightBtnClicked = nil
  end
  if self.evKeyOpYLeftBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opYLeftBtn, self.evKeyOpYLeftBtnClicked)
    self.evKeyOpYLeftBtnClicked = nil
  end
  if self.evKeyOpYRightBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opYRightBtn, self.evKeyOpYRightBtnClicked)
    self.evKeyOpYRightBtnClicked = nil
  end
  if self.evKeyOpZLeftBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opZLeftBtn, self.evKeyOpZLeftBtnClicked)
    self.evKeyOpZLeftBtnClicked = nil
  end
  if self.evKeyOpZRightBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opZRightBtn, self.evKeyOpZRightBtnClicked)
    self.evKeyOpZRightBtnClicked = nil
  end
  if self.evKeyOpRotateLeftBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opRotateLeftBtn, self.evKeyOpRotateLeftBtnClicked)
    self.evKeyOpRotateLeftBtnClicked = nil
  end
  if self.evKeyOpRotateRightBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opRotateRightBtn, self.evKeyOpRotateRightBtnClicked)
    self.evKeyOpRotateRightBtnClicked = nil
  end
end

function PackingCMAdjustCtrl:OnCloseBtnClicked()
  self.view:SetVisible(false)
  self:Reset()
  self.parent:OnCloseBtnClicked(true)
end

function PackingCMAdjustCtrl:OnCloseSelf()
  self.view:SetVisible(false)
  self:Reset()
end

function PackingCMAdjustCtrl:OnGenerateBtnClicked()
  local data = self.model:GetPackingCMData()
  local param = {
    x = data.offsetX / self.define.MoveDistance,
    y = data.offsetY / self.define.MoveDistance,
    z = data.offsetZ / self.define.MoveDistance,
    rotateType = data.rotateType,
    packingMode = self.packingMode
  }
  if self.createNode then
    self.createNode:OnShow(param)
  end
end

function PackingCMAdjustCtrl:OnModelViewClicked()
end

function PackingCMAdjustCtrl:OnOpXLeftBtnClicked()
  self:PackingCMAjustOperate("OperateX", "left")
end

function PackingCMAdjustCtrl:OnOpXRightBtnClicked()
  self:PackingCMAjustOperate("OperateX", "right")
end

function PackingCMAdjustCtrl:OnOpYLeftBtnClicked()
  self:PackingCMAjustOperate("OperateY", "left")
end

function PackingCMAdjustCtrl:OnOpYRightBtnClicked()
  self:PackingCMAjustOperate("OperateY", "right")
end

function PackingCMAdjustCtrl:OnOpZLeftBtnClicked()
  self:PackingCMAjustOperate("OperateZ", "left")
end

function PackingCMAdjustCtrl:OnOpZRightBtnClicked()
  self:PackingCMAjustOperate("OperateZ", "right")
end

function PackingCMAdjustCtrl:OnOpRotateLeftBtnClicked()
  self:PackingCMAjustOperate("OperateRotate", "left")
end

function PackingCMAdjustCtrl:OnOpRotateRightBtnClicked()
  self:PackingCMAjustOperate("OperateRotate", "right")
end

function PackingCMAdjustCtrl:PackingCMAjustOperate(btnName, type)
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

function PackingCMAdjustCtrl:OnZoomOutClicked()
  self:ZoomBtnClicked("out")
end

function PackingCMAdjustCtrl:OnZoomInClicked()
  self:ZoomBtnClicked("in")
end

function PackingCMAdjustCtrl:ZoomBtnClicked(type)
  local scale = self.model:GetModelViewDataModelScale()
  if type == "in" then
    scale = scale + self.define.SCALE_DIFFERENCE
    if scale > self.define.MAX_MODEL_SCALE then
      scale = self.define.MAX_MODEL_SCALE
    end
  elseif type == "out" then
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

function PackingCMAdjustCtrl:LineFrameCtrlBtnClicked()
  local show = not self.model:GetLineFrameShow()
  self.model:SetLineFrameShow(show)
  self.view:setlineFrameIconState(show)
  CustomModelPacking:lineFrameModelShow(show)
end

function PackingCMAdjustCtrl:CubeViewClicked()
  ShowGameTips(GetS(16015))
end

function PackingCMAdjustCtrl:OnModelViewTouchBegin(context)
  if not self.view.modelview then
    return
  end
  local viewUI = self.view.modelview
  local modelViewData = self.model:GetModelViewData()
  modelViewData.yawAngle = viewUI:getCameraYaw()
  modelViewData.pitchAngle = viewUI:getCameraPitch()
  modelViewData.cameraPos = viewUI:getCameraPosition()
  modelViewData.rotateDir = ""
  local startPos = context:getInput():getPosition()
  modelViewData.touchStartX = startPos.x
  modelViewData.touchStartY = startPos.y
  self.model:SetModelViewData(modelViewData)
  context:captureTouch()
end

function PackingCMAdjustCtrl:OnModelViewTouchMove(context)
  local viewData = self.model:GetModelViewData()
  local modelView = self.view.modelview
  local cubeView = self.view.cubeview
  local isVertical = true
  if not modelView or not cubeView then
    return
  end
  local movePos = context:getInput():getPosition()
  local deltaY = movePos.y - viewData.touchStartY
  local deltaX = movePos.x - viewData.touchStartX
  if viewData.rotateDir == "" then
    if math.abs(deltaY) > math.abs(deltaX) then
      viewData.rotateDir = "vertical"
    elseif math.abs(deltaY) < math.abs(deltaX) then
      viewData.rotateDir = "horizontal"
    end
  end
  if viewData.rotateDir == "vertical" then
    local angleY = viewData.pitchAngle + deltaY
    modelView:setCameraAngle(viewData.yawAngle, angleY, 0)
    local y = math.sin(math.rad(angleY)) * self.define.VIEW_RADIUS
    local curYawValue = modelView:getCameraYaw()
    local tmpR = math.cos(math.rad(angleY)) * self.define.VIEW_RADIUS
    local z = math.cos(math.rad(curYawValue)) * tmpR
    local x = math.sin(math.rad(curYawValue)) * tmpR
    modelView:setCameraPosition(-x, y + 100, -z)
    cubeView:setBackrroundRotate(-viewData.yawAngle, -angleY, 0)
  elseif viewData.rotateDir == "horizontal" then
    local angleX = viewData.yawAngle + deltaX / 4
    modelView:setCameraAngle(angleX, viewData.pitchAngle, 0)
    local tmpR = math.cos(math.rad(viewData.pitchAngle)) * self.define.VIEW_RADIUS
    local z = math.cos(math.rad(angleX)) * tmpR
    local x = math.sin(math.rad(angleX)) * tmpR
    modelView:setCameraPosition(-x, viewData.cameraPos.y, -z)
    cubeView:setBackrroundRotate(-angleX, -viewData.pitchAngle, 0)
  end
end
