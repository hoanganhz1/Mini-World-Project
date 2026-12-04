local MainV2RoleView = Class("MainV2RoleView")

local function _LogRoleView(...)
  LogRoleView("view-", ...)
end

local role_attribute = {
  cameraWidthFov = 30,
  cameraLookAt = {
    0,
    220,
    -1200,
    0,
    128,
    0
  },
  viewPosition = {
    x = -90,
    y = 75,
    z = -250
  },
  actorScale = 0.65,
  actorDefaultSkin = {
    {partId = 2, partType = 1},
    {partId = 3, partType = 4},
    {partId = 4, partType = 6}
  },
  actorRotateAngle = 362,
  nodeName = "playerRole",
  clickArea = "btn_selecrole",
  anchor = {x = 0, y = 0},
  maxHeight = -1,
  enableRotaion = 1,
  enableShadow = 1,
  shadowCfg = {
    lightDirX = 0.4,
    lightDirY = 0.6,
    lightDirZ = -0.5,
    floorHeight = -145
  }
}

function MainV2RoleView:init(_param)
  _LogRoleView("[init]")
  threadpool:work(function()
    self:initRole(_param)
  end)
end

function MainV2RoleView:isAllowUIClick()
  local current = os.time()
  if self.clickTime and current <= self.clickTime + 0.1 then
    return false
  end
  self.clickTime = current
  return true
end

function MainV2RoleView:initRole(param)
  self.enableTouch = false
  self.clickTime = nil
  self.isPlaying = false
  self.role_attribute = copy_table(role_attribute)
  self.curRotateAngle = self.role_attribute.actorRotateAngle
  self.beginRoleAngle = 0
  self.beginTouchPos = {x = 0, y = 0}
  if param then
    _LogRoleView("param=", param)
    for k, v in pairs(param) do
      self.role_attribute[k] = v
    end
  end
  self.skinDef = nil
  _LogRoleView("role_attribute=", self.role_attribute)
  self:initRoleView()
  self:regigerEvent()
end

function MainV2RoleView:enableTouchEvent(enable)
  self.enableTouch = enable
end

function MainV2RoleView:initRoleView()
  self.loader3d = self.rootNode:getChildByPath(self.role_attribute.nodeName)
  self.roleView = self.loader3d:getOrInitModelView()
  if self.roleView.setModelAnchor then
    self.roleView:setModelAnchor(self.role_attribute.anchor.x, self.role_attribute.anchor.y)
  end
  self.roleView:setVisible(false)
  local lookAtAttr = self.role_attribute.cameraLookAt
  self.roleView:setCameraWidthFov(self.role_attribute.cameraWidthFov)
  self.roleView:setCameraLookAt(lookAtAttr[1], lookAtAttr[2], lookAtAttr[3], lookAtAttr[4], lookAtAttr[5], lookAtAttr[6])
  self.roleView:setActorPosition(self.role_attribute.viewPosition.x, self.role_attribute.viewPosition.y, self.role_attribute.viewPosition.z)
end

function MainV2RoleView:regigerEvent()
  if self.role_attribute.clickArea then
    self.btn_clickArea = self.rootNode:getChildByPath(self.role_attribute.clickArea)
  end
  self.isRotating = false
  self.isBegin = false
  if self.role_attribute.enableRotaion == 1 and self.btn_clickArea then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_clickArea, UIEventType_TouchBegin, function(obj, context)
      if not self.enableTouch then
        self.isBegin = true
        return
      end
      self.beginRoleAngle = self.roleView:getRotateAngle()
      self.beginTouchPos = context:getInput():getPosition()
      context:captureTouch()
      self.isBegin = true
      _LogRoleView("avatar\231\130\185\229\135\187\228\186\139\228\187\182-touchbegin \230\140\137\228\184\139\228\186\139\228\187\182")
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_clickArea, UIEventType_TouchMove, function(obj, context)
      if not self.enableTouch then
        return
      end
      local curTouchPos = context:getInput():getPosition()
      local deltaX = curTouchPos.x - self.beginTouchPos.x
      if math.abs(deltaX) <= 2 then
        return
      end
      if 360 < deltaX then
        deltaX = deltaX - 360
      end
      if deltaX < -360 then
        deltaX = deltaX + 360
      end
      local angle = self.beginRoleAngle - deltaX
      self.curRotateAngle = angle
      self.roleView:setRotateAngle(angle)
      self.isRotating = true
      self.isBegin = false
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_clickArea, UIEventType_TouchEnd, function(obj, context)
      if not self:isAllowUIClick() then
        _LogRoleView("avatar\231\130\185\229\135\187\228\186\139\228\187\182-touchend \231\166\129\230\173\162\233\135\141\229\164\141\231\130\185\229\135\187")
        return
      end
      if self.isRotating then
        self.isRotating = false
        _LogRoleView("avatar\231\130\185\229\135\187\228\186\139\228\187\182-touchend \230\173\163\229\156\168\230\151\139\232\189\172")
        return
      end
      if not self.isBegin then
        _LogRoleView("avatar\231\130\185\229\135\187\228\186\139\228\187\182-touchend \230\178\161touchbegin")
        return
      end
      self.isBegin = false
      local ui = GetMainV2LobbyCtrl()
      if ui then
        _LogRoleView("avatar\231\130\185\229\135\187\228\186\139\228\187\182-touchend \230\137\147\229\188\128\232\163\133\230\137\174")
        ui:doOpenUI(G_V2LobbyConstants.EUIType.DressUp)
      end
      self.touchTime = 0
    end)
  end
end

function MainV2RoleView:getRoleView()
  return self.roleView
end

function MainV2RoleView:_updateModel(player, modelType, extraType)
  _LogRoleView("\230\155\180\230\150\176\232\167\146\232\137\178\230\168\161\229\158\139 modelType=", modelType, ",extraType=", extraType)
  self.roleView = self.loader3d:getOrInitModelView()
  self.roleView:detachActorBody()
  self.loader3d:setVisible(false)
  self.roleView:attachActorBody(player, 0, false)
  self.roleView:setRotateAngle(self.curRotateAngle)
  player:setScale(self.role_attribute.actorScale)
  if t_exhibition.mood_icon and t_exhibition.mood_icon ~= "" then
    local id, effect = ZoneGetModeViewAnimId(t_exhibition.mood_icon)
    player:stopAnimBySeqId(id)
    if effect and "" ~= effect then
      local exhibitionCenterRoleView = getglobal(t_exhibition:getModelViewUiName())
      if exhibitionCenterRoleView:IsShown() then
        exhibitionCenterRoleView:stopEffect(effect, 0)
      end
    end
  end
  player:setAnimSwitchIsCall(true)
  self.skinDef = nil
  if modelType == E_RoleModelType.Skin then
    _LogRoleView("\231\137\185\230\174\138\231\154\174\232\130\164 extraType=", extraType)
    self.skinDef = RoleSkinCsv:get(extraType)
    if self.skinDef and self.skinDef.ShowTimeEffect then
      local isPlayEffect = GetInst("UIManager"):IsPkgLoaded("Particles")
      if _G.IsSmallPkg then
        _LogRoleView("\229\176\143\229\140\133\228\189\147\232\181\132\230\186\144\229\138\160\232\189\189\230\152\175\229\144\166\229\174\140\230\136\144=", isPlayEffect)
      end
      if isPlayEffect then
        self.roleView:playEffect(self.skinDef.ShowTimeEffect, 0)
      end
    end
  end
  if self.role_attribute.enableShadow == 1 then
    local shadowCfg = self.role_attribute.shadowCfg
    self.roleView:enableActorBodyPlannarShadow(player, true)
    local floorHeight = shadowCfg.floorHeight
    self.roleView:setActorBodyPlannarShadowParams(player, shadowCfg.lightDirX, shadowCfg.lightDirY, shadowCfg.lightDirZ, floorHeight)
  end
end

function MainV2RoleView:_playAnimation(player, animationId)
  _LogRoleView("\230\146\173\230\148\190\229\138\168\231\148\187 animationId=", animationId)
  player:playAnimBySeqId(animationId)
end

function MainV2RoleView:_stopAllAnimnation()
  local roleview = self.roleView
  if not roleview then
    return
  end
  local actorBody = self.roleView:getActorBody(0)
  if not actorBody then
    return
  end
  if self.skinDef and self.skinDef.ShowTimeEffect ~= nil then
    self.roleView:stopEffect(self.skinDef.ShowTimeEffect, 0)
  end
  local E_ActionId = {
    Idle = 100100,
    SayHello = 100140,
    Enter = 100108,
    Trans = 100401
  }
  _LogRoleView("\229\129\156\230\173\162\229\138\168\231\148\187\230\137\128\230\156\137\229\138\168\231\148\187", E_ActionId)
  for k, animationId in pairs(E_ActionId) do
    actorBody:stopAnimBySeqId(animationId)
  end
end

function MainV2RoleView:updateDisplay(displayData)
  if not displayData then
    _LogRoleView("displayData is nil")
    return
  end
  local _player = displayData.playerModel
  if _player == nil then
    _LogRoleView("playerModel is nil")
    return
  end
  local modelType = displayData.modelType
  local extraType = displayData.extraType
  if displayData.isPlayAnimation then
    self:_stopAllAnimnation()
  end
  if displayData.isUpdateModel then
    self:_updateModel(_player, modelType, extraType)
  end
  if displayData.isPlayAnimation then
    local _animationId = displayData.animationId
    if 0 < _animationId then
      local roleView = self:getRoleView()
      if roleView then
        roleView:setVisible(true)
      end
      self.loader3d:setVisible(true)
      self:_playAnimation(_player, _animationId)
    end
  end
end

function MainV2RoleView:onEnter()
  local roleView = self:getRoleView()
  if roleView then
    roleView:setVisible(false)
  end
  self.loader3d:setVisible(false)
  print("\229\189\147\229\137\141\232\167\146\229\186\166=", self.curRotateAngle)
end

function MainV2RoleView:onExit()
  local roleView = self:getRoleView()
  if roleView then
    roleView:setVisible(false)
  end
  self.loader3d:setVisible(false)
  self:_stopAllAnimnation()
end
