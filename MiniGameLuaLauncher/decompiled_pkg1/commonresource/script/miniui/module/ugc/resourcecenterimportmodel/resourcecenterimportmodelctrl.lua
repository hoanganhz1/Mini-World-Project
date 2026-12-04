local ResourceCenterImportModelCtrl = Class("ResourceCenterImportModelCtrl", ClassList.UIBaseCtrl)
local selectType = {
  Block = 1,
  Item = 2,
  Mob = 3
}

function ResourceCenterImportModelCtrl:Create(param)
  return ClassList.ResourceCenterImportModelCtrl.new(param)
end

function ResourceCenterImportModelCtrl:Init(param)
  self.selectType = selectType.Block
  self.define.VIEW_RADIUS = 500
end

function ResourceCenterImportModelCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ResourceCenterImportModelCtrl:Refresh()
  local modelSprite = self.view:GetFUIModelSprite()
  if not modelSprite then
    return
  end
  self:SetTabType(selectType.Block)
  self.view.widgets.resourceCenterImportModelNameEdit:setText("")
  self.view.widgets.resourceCenterImportModelDescEdit:setText("")
  local param = self.model:GetIncomingParam()
  local modelActorBody
  if param and param.resfile then
    modelActorBody = UIActorBodyManager:getCustomModelBody(param.resfile)
  elseif param and param.fromUGCLib then
    modelActorBody = UIActorBodyManager:getUgcTempModelBody(param.resId, param.assetType)
    self.view:SetUGCFrameLevel()
  end
  if modelActorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelSprite:attachActorBody(modelActorBody, 0, false)
    else
    end
    modelActorBody:playAnimBySeqId(0)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.resourceCenterImportModelView, UIEventType_TouchBegin, function(obj, context)
      self:modelViewTouchBegin(obj, context)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.resourceCenterImportModelView, UIEventType_TouchMove, function(obj, context)
      self:modelViewTouchMove(obj, context)
    end)
  end
  self.view:HideModelType(param and param.fromUGCLib)
end

function ResourceCenterImportModelCtrl:Reset()
  local modelSprite = self.view:GetFUIModelSprite()
  if not modelSprite then
    return
  end
  local param = self.model:GetIncomingParam()
  if param and param.resfile then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelSprite:detachActorBody(nil, 0)
    else
    end
  elseif param and param.fromUGCLib and MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    modelSprite:detachActorBody(nil, 0)
  end
end

function ResourceCenterImportModelCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function ResourceCenterImportModelCtrl:ResourceCenterImportModelCloseBtnClick()
  local param = self.model:GetIncomingParam()
  if param and param.resfile then
    local path = "data/custommodel/import/" .. param.resfile .. ".zip"
    if param.resfile and gFunc_isFileExist(path) then
      gFunc_deleteStdioFile(path)
    end
  elseif param and param.fromUGCLib and gFunc_isFileExist(param.tempPath) then
    gFunc_deleteStdioFile(param.tempPath)
  end
  GetInst("MiniUIManager"):CloseUI("ResourceCenterImportModelAutoGen", true)
end

function ResourceCenterImportModelCtrl:ResourceCenterImportModelConfirmBtnClick()
  local param = self.model:GetIncomingParam()
  if param and param.resfile then
    local name = self.view.widgets.resourceCenterImportModelNameEdit:getText()
    local desc = self.view.widgets.resourceCenterImportModelDescEdit:getText()
    local itype = self:GetModelType()
    local filename = param.resfile
    local skey = ImportCustomModelMgr:importResModelZip(name, desc, itype, filename)
    if type(skey) == "string" and skey ~= "" then
      ResourceCenter:addOneResToClass(skey, true, 0, RES_MODEL_CLASS, CUSTOM_MODEL_TYPE)
      local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
      if ctrl then
        ctrl:RefreshResources()
      end
    end
  elseif param and param.fromUGCLib then
    local name = self.view.widgets.resourceCenterImportModelNameEdit:getText()
    local desc = self.view.widgets.resourceCenterImportModelDescEdit:getText()
    UGCGetInst("UGCMapResourceImport"):ImportModel(name, desc, param)
  end
  GetInst("MiniUIManager"):CloseUI("ResourceCenterImportModelAutoGen", true)
end

function ResourceCenterImportModelCtrl:ResourceCenterImportModelTypeBtn1Click()
  ResourceCenterImportModelCtrl:SetTabType(selectType.Block)
end

function ResourceCenterImportModelCtrl:ResourceCenterImportModelTypeBtn2Click()
  ResourceCenterImportModelCtrl:SetTabType(selectType.Item)
end

function ResourceCenterImportModelCtrl:ResourceCenterImportModelTypeBtn3Click()
  ResourceCenterImportModelCtrl:SetTabType(selectType.Mob)
end

function ResourceCenterImportModelCtrl:SetTabType(t)
  self.view.TabBtns[self.selectType]:getController("c1"):setSelectedIndex(0)
  self.selectType = t
  self.view.TabBtns[self.selectType]:getController("c1"):setSelectedIndex(1)
end

function ResourceCenterImportModelCtrl:GetModelType()
  if self.selectType == selectType.Block then
    return IMPORT_BLOCK_MODEL
  end
  if self.selectType == selectType.Item then
    return IMPORT_ITEM_MODEL
  end
  return IMPORT_ACTOR_MODEL
end

function ResourceCenterImportModelCtrl:modelViewTouchBegin(obj, context)
  local viewUI = self.view:GetFUIModelSprite()
  if not viewUI then
    return
  end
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

function ResourceCenterImportModelCtrl:modelViewTouchMove(obj, context)
  local modelView = self.view:GetFUIModelSprite()
  if not modelView then
    return
  end
  local viewData = self.model:GetModelViewData()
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
  elseif viewData.rotateDir == "horizontal" then
    local angleX = viewData.yawAngle + deltaX / 4
    modelView:setCameraAngle(angleX, viewData.pitchAngle, 0)
    local tmpR = math.cos(math.rad(viewData.pitchAngle)) * self.define.VIEW_RADIUS
    local z = math.cos(math.rad(angleX)) * tmpR
    local x = math.sin(math.rad(angleX)) * tmpR
    modelView:setCameraPosition(-x, viewData.cameraPos.y, -z)
  end
end

local OpenRCImportModelViewMgr = Class("OpenRCImportModelViewMgr")
local instance

function OpenRCImportModelViewMgr:GetInst()
  if instance == nil then
    instance = ClassList.OpenRCImportModelViewMgr.instance()
  end
  return instance
end

function OpenRCImportModelViewMgr:OpenUI(param)
  param = param or {}
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/commonTexture",
    "miniui/miniworld/commonButton"
  })
  GetInst("MiniUIManager"):OpenUI("ResourceCenterImportModel", "miniui/miniworld/ugc_resourceCenterImportModel", "ResourceCenterImportModelAutoGen", param)
end
