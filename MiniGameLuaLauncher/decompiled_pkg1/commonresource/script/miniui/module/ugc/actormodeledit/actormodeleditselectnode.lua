local ActorModelEditSelectNode = ClassEx("ActorModelEditSelectNode")

function ActorModelEditSelectNode:Create(param)
  return ClassList.ActorModelEditSelectNode.new(param)
end

function ActorModelEditSelectNode:Init(param)
  self.root = param.root
  self.parent = param.parent
  if self.parent then
    self.model = self.parent.model
  end
end

function ActorModelEditSelectNode:Start()
  self:LinkUI()
  self:RegisterEvents()
  self.InitmodelViewAngle = 0
end

function ActorModelEditSelectNode:OnShow()
  if not self.root:isVisible() then
    self.model.data.curCloseType = self.model.data.CloseTypeENUM.NORMAL_CLOSE
  end
  self:ShowUI()
  self:InitModeView()
  local needSelect = true
  local modelType = HUMAN_MODEL
  needSelect, modelType = CustomModelMgr:getCurEditActorTemplateInfo(needSelect, modelType)
  self.model.data.curEditModelTemplateType = modelType
  self:UpdateActorSelectEditFrame()
  if needSelect then
    self.widgets.titleText:setText(GetS(12505))
    self.widgets.createOrEditBtn:setTitle(GetS(12504))
    self.widgets.typeBg:setVisible(true)
    self.widgets.loadBtn:setVisible(true)
  else
    self.widgets.leftBtn:setVisible(false)
    self.widgets.rightBtn:setVisible(false)
    self.widgets.typeBg:setVisible(false)
    self.widgets.loadBtn:setVisible(false)
    self.widgets.typeText:setText("")
    self.widgets.titleText:setText(GetS(12500))
    self.widgets.createOrEditBtn:setTitle(GetS(12501))
  end
end

function ActorModelEditSelectNode:LinkUI()
  self.widgets = {}
  self.widgets.selectPanel = self.root:getChildByPath("main")
  self.widgets.closeBtn = self.widgets.selectPanel:getChildByPath("closeBtn")
  self.widgets.rotateView = self.widgets.selectPanel:getChildByPath("rotateView")
  self.widgets.modelViewPanel = self.widgets.selectPanel:getChildByPath("modelView")
  self.widgets.typeText = self.widgets.selectPanel:getChildByPath("typeText")
  self.widgets.typeBg = self.widgets.selectPanel:getChildByPath("typeBg")
  self.widgets.leftBtn = self.widgets.selectPanel:getChildByPath("leftBtn")
  self.widgets.rightBtn = self.widgets.selectPanel:getChildByPath("rightBtn")
  self.widgets.createOrEditBtn = self.widgets.selectPanel:getChildByPath("createOrEditBtn")
  self.widgets.loadBtn = self.widgets.selectPanel:getChildByPath("loadBtn")
  self.widgets.titleText = self.widgets.selectPanel:getChildByPath("titlle")
  self.modelView = self.widgets.modelViewPanel:getOrInitModelView()
end

function ActorModelEditSelectNode:Reset()
  local actorBody = CustomModelMgr:getActorBody()
  if actorBody then
    self.modelView:detachActorBody(actorBody)
  end
  if self.root:isVisible() and CurMainPlayer and self.model.data.curCloseType == self.model.data.CloseTypeENUM.NORMAL_CLOSE then
    CurMainPlayer:closeEditActorModel(-1)
  end
  self.root:setVisible(false)
end

function ActorModelEditSelectNode:onRemove()
  self:UnRegisterEvents()
end

function ActorModelEditSelectNode:GetEvents()
  local events = {}
  return events
end

function ActorModelEditSelectNode:RegisterEvents()
  self.evKeyCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnCloseBtnClicked then
      self:OnCloseBtnClicked()
    end
  end)
  self.evKeyRotateViewTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.rotateView, UIEventType_TouchBegin, function(obj, context)
    if self.OnRotateViewTouchBegin then
      self:OnRotateViewTouchBegin(context)
    end
  end)
  self.evKeyRotateViewTouchMove = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.rotateView, UIEventType_TouchMove, function(obj, context)
    if self.OnRotateViewTouchMove then
      self:OnRotateViewTouchMove(context)
    end
  end)
  self.evKeyLeftBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.leftBtn, UIEventType_Click, function(obj, context)
    if self.OnLeftBtnClicked then
      self:OnLeftBtnClicked()
    end
  end)
  self.evKeyRightBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.rightBtn, UIEventType_Click, function(obj, context)
    if self.OnRightBtnClicked then
      self:OnRightBtnClicked()
    end
  end)
  self.evKeyCreateOrEditBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.createOrEditBtn, UIEventType_Click, function(obj, context)
    if self.OnCreateOrEditBtnClicked then
      self:OnCreateOrEditBtnClicked()
    end
  end)
  self.evKeyLoadBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.loadBtn, UIEventType_Click, function(obj, context)
    if self.OnLoadBtnClicked then
      self:OnLoadBtnClicked()
    end
  end)
end

function ActorModelEditSelectNode:UnRegisterEvents()
  if self.evKeyCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKeyCloseBtnClicked)
    self.evKeyCloseBtnClicked = nil
  end
  if self.evKeyRotateViewTouchBegin then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.rotateView, self.evKeyRotateViewTouchBegin)
    self.evKeyRotateViewTouchBegin = nil
  end
  if self.evKeyRotateViewTouchMove then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.rotateView, self.evKeyRotateViewTouchMove)
    self.evKeyRotateViewTouchMove = nil
  end
  if self.evKeyLeftBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.leftBtn, self.evKeyLeftBtnClicked)
    self.evKeyLeftBtnClicked = nil
  end
  if self.evKeyRightBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.rightBtn, self.evKeyRightBtnClicked)
    self.evKeyRightBtnClicked = nil
  end
  if self.evKeyCreateOrEditBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.createOrEditBtn, self.evKeyCreateOrEditBtnClicked)
    self.evKeyCreateOrEditBtnClicked = nil
  end
  if self.evKeyLoadBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.loadBtn, self.evKeyLoadBtnClicked)
    self.evKeyLoadBtnClicked = nil
  end
end

function ActorModelEditSelectNode:ShowUI()
  self.root:setVisible(true)
end

function ActorModelEditSelectNode:OnCloseBtnClicked()
  self:Reset()
  if CurMainPlayer then
    CurMainPlayer:closeEditActorModel(0)
    self.model.data.curCloseType = self.model.data.CloseTypeENUM.EDIE_CLOSE
  end
  if self.parent then
    self.parent:OnCloseBtnClicked(true)
  end
end

function ActorModelEditSelectNode:OnLeftBtnClicked()
  self.model.data.curEditModelTemplateType = self.model.data.curEditModelTemplateType - 1
  self:UpdateActorSelectEditFrame()
end

function ActorModelEditSelectNode:OnRightBtnClicked()
  self.model.data.curEditModelTemplateType = self.model.data.curEditModelTemplateType + 1
  self:UpdateActorSelectEditFrame()
end

function ActorModelEditSelectNode:OnCreateOrEditBtnClicked()
  local actorBody = CustomModelMgr:getActorBody()
  if actorBody then
    self.modelView:detachActorBody()
  end
  self.model.data.curCloseType = self.model.data.CloseTypeENUM.NO_CLOSE
  self.root:setVisible(false)
  if self.parent then
    self.parent:ShowEditPanel()
  end
end

function ActorModelEditSelectNode:OnLoadBtnClicked()
  if self.parent then
    self.parent:ShowLoadModelPanel()
  end
end

function ActorModelEditSelectNode:OnRotateViewTouchBegin(context)
  local startPos = context:getInput():getPosition()
  self.initModelViewAngle = self.modelView:getRotateAngle()
  self.touchStartX = startPos.x
end

function ActorModelEditSelectNode:OnRotateViewTouchMove(context)
  local movePos = context:getInput():getPosition()
  local angle = self.touchStartX - movePos.x
  if 360 < angle then
    angle = angle - 360
  end
  if angle < -360 then
    angle = angle + 360
  end
  angle = angle + self.initModelViewAngle
  self.modelView:setRotateAngle(angle)
end

function ActorModelEditSelectNode:InitModeView()
  local actorBody = self.modelView:getActorBody()
  actorBody = tolua.cast(actorBody, "ActorBody")
  if actorBody then
    self.modelView:detachActorBody(actorBody)
  end
  local actorBody = CustomModelMgr:getOrCreateCurEditActorBody(DEFAUT_MODEL)
  if actorBody then
    self.modelView:attachActorBody(actorBody)
    self.modelView:setCameraAngle(0, 0, 0)
    self.modelView:setCameraPosition(0, 100, -500)
  end
end

function ActorModelEditSelectNode:UpdateActorSelectEditFrame()
  local actorBody = self.modelView:getActorBody()
  actorBody = tolua.cast(actorBody, "ActorBody")
  if actorBody then
    self.modelView:detachActorBody(actorBody)
  end
  actorBody = CustomModelMgr:getOrCreateCurEditActorBody(self.model.data.curEditModelTemplateType)
  if actorBody then
    self.modelView:attachActorBody(actorBody)
  end
  self.widgets.leftBtn:setVisible(true)
  self.widgets.rightBtn:setVisible(true)
  if self.model.data.curEditModelTemplateType == HUMAN_MODEL then
    self.widgets.leftBtn:setVisible(false)
    self.widgets.typeText:setText(GetS(12503))
  elseif self.model.data.curEditModelTemplateType == QUADRUPED_MODEL then
    self.widgets.typeText:setText(GetS(12531))
    self.modelView:setRotateAngle(45)
  elseif self.model.data.curEditModelTemplateType == SINGLE_BONE_MODEL then
    self.widgets.rightBtn:setVisible(false)
    self.widgets.typeText:setText(GetS(12532))
  end
end

function ActorModelEditSelectNode:OnLoadModelReturn()
  local actorBody = CustomModelMgr:getActorBody()
  if actorBody then
    self.modelView:detachActorBody(actorBody)
  end
  actorBody = CustomModelMgr:getOrCreateCurEditActorBody(DEFAUT_MODEL)
  if actorBody then
    self.modelView:attachActorBody(actorBody)
  end
  self:OnCreateOrEditBtnClicked()
end
