local CustomAvatarView = Class("CustomAvatarView", ClassList.UIBaseView)

function CustomAvatarView:Create(param)
  return ClassList.CustomAvatarView.new(param)
end

function CustomAvatarView:Init(param)
  DebugCustomAvatarLog("CustomAvatarView:Init")
  self.componentList = {}
end

function CustomAvatarView:Start()
  DebugCustomAvatarLog("CustomAvatarView:Start")
  self:init()
end

function CustomAvatarView:AddComponent(name, component)
  self.componentList[name] = component
end

function CustomAvatarView:init(baseDefine)
  DebugCustomAvatarLog("CustomAvatarView:init")
  self.curRotateAngle = 0
  self.start_pos = {x = 0, y = 0}
  self.define = {}
  self.define.actorView = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      25,
      -320
    },
    actorScale = 1,
    actorPosition2 = {
      0,
      -10,
      -320
    },
    actorScale2 = 1,
    actorId = 4001,
    actorAnimType = 3,
    actorBodyType = 3,
    actorDefaultSkin = {
      {partId = 2, partType = 1},
      {partId = 3, partType = 4},
      {partId = 4, partType = 6}
    },
    actorRotateAngle = -25,
    actorAnimId = 100100,
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360
  }
end

function CustomAvatarView:InitActor()
  local actorView = self:GetActorView()
  if not actorView then
    return
  end
  local actorViewDef = self.define.actorView
  DebugCustomAvatarLog("UIActorBodyManager:getAvatarBody", actorViewDef.actorId)
  self.actor = UIActorBodyManager:getAvatarBody(actorViewDef.actorId, false)
  self.actor = tolua.cast(self.actor, "ActorBody")
  self.actor:setBodyType(actorViewDef.actorBodyType)
  self.actor:setScale(actorViewDef.actorScale)
  self.actor:addAnimModel(actorViewDef.actorAnimType)
  self.actor:playAnimBySeqId(actorViewDef.actorAnimId)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[1].partId, actorViewDef.actorDefaultSkin[1].partType)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[2].partId, actorViewDef.actorDefaultSkin[2].partType)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[3].partId, actorViewDef.actorDefaultSkin[3].partType)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    actorView:attachActorBody(self.actor, 0, false)
  else
    self.actor:attachUIModelView(actorView, 0, false)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.loader3d, UIEventType_TouchBegin, function(obj, context)
    self.curRotateAngle = actorView:getRotateAngle()
    self.start_pos = context:getInput():getPosition()
    context:captureTouch()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.loader3d, UIEventType_TouchMove, function(obj, context)
    local cur_pos = context:getInput():getPosition()
    local deltaX = cur_pos.x - self.start_pos.x
    if 360 < deltaX then
      deltaX = deltaX - 360
    end
    if deltaX < -360 then
      deltaX = deltaX + 360
    end
    local angle = self.curRotateAngle - deltaX
    actorView:setRotateAngle(angle)
  end)
end

function CustomAvatarView:PlayDressUpEffect(partList)
  local suitStr = ""
  if type(partList) == "table" then
    for _, value in ipairs(partList) do
      suitStr = suitStr .. tostring(value)
      suitStr = suitStr .. ","
    end
  end
  local faMaleStrTable = {
    "11,13,14",
    "20,22,23,24",
    "99,101,102,104",
    "41,43,44,45"
  }
  local isMale = true
  for _, value in ipairs(faMaleStrTable) do
    if string.find(suitStr, value) then
      isMale = false
      break
    end
  end
  local actorView = self:GetActorView()
  if actorView then
    if isMale then
      actorView:playEffect("createrole_male", 0)
    else
      actorView:playEffect("createrole_female", 0)
    end
  end
end

function CustomAvatarView:GetActor()
  return self.actor
end

function CustomAvatarView:ClearAllActor()
  self.actor = nil
end

function CustomAvatarView:GetActorView()
  if self.loader3d and not tolua.isnull(self.loader3d) then
    return self.loader3d:getOrInitModelView()
  end
end

function CustomAvatarView:ClearActorSkin()
  local actorView = self:GetActorView()
  self.actor = tolua.cast(self.actor, "ActorBody")
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    actorView:detachActorBody(self.actor, 0)
  else
    self.actor:detachUIModelView(actorView, 0)
  end
  UIActorBodyManager:releaseSkinBodyWithoutCache(self.actor)
  self.actor = nil
end

function CustomAvatarView:SetAvatarScale(newScale)
  self.actor:setScale(newScale)
end

function CustomAvatarView:SetAvatarSize(w, h)
  self.root:setWidth(w)
  self.root:setHeight(h)
end

function CustomAvatarView:GetHandleNodes()
  DebugCustomAvatarLog("CustomAvatarView:GetHandleNodes")
  self.root:center(false)
  self.widgets = {}
  self.loader3d = self.root:getChild("loader3d_js")
end
