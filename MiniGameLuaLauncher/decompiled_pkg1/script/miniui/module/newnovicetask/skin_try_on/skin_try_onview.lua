local skin_try_onView = Class("skin_try_onView", ClassList.UIBaseView)

function skin_try_onView:Create(param)
  return ClassList.skin_try_onView.new(param)
end

function skin_try_onView:Init(param)
  self.super:Init(param)
  local root = param.root
  if root then
    root:makeFullScreen()
    root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    root:SetFrameLevel(3)
  end
  self.actorViewdefine = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -500,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      0,
      30
    },
    actorScale = 1,
    actorId = 4854,
    actorAnimType = 3,
    actorBodyType = 3,
    actorDefaultSkin = {
      {partId = 2, partType = 1},
      {partId = 3, partType = 4},
      {partId = 4, partType = 6}
    },
    actorRotateAngle = -25,
    actorAnimId = 100100
  }
end

function skin_try_onView:InitModelView(mv, actorID)
  local actorViewDef = self.actorViewdefine
  local actor = UIActorBodyManager:getAvatarBody(actorID, false)
  actor:setBodyType(actorViewDef.actorBodyType)
  actor:setScale(actorViewDef.actorScale)
  actor:addAnimModel(actorViewDef.actorAnimType)
  actor:playAnimBySeqId(actorViewDef.actorAnimId)
  actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[1].partId, actorViewDef.actorDefaultSkin[1].partType)
  actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[2].partId, actorViewDef.actorDefaultSkin[2].partType)
  actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[3].partId, actorViewDef.actorDefaultSkin[3].partType)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    mv:attachActorBody(actor, 0, false)
  else
    actor:attachUIModelView(mv, 0, false)
  end
  mv:setCameraWidthFov(actorViewDef.cameraWidthFov)
  mv:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  mv:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
  mv:setRotateAngle(actorViewDef.actorRotateAngle)
end

function skin_try_onView:Start()
  if get_game_lang() == gb_enumLang.LANGUAGE_THA then
    self.widgets.txtTip:setFontSize(30)
    self.widgets.txtBtn:setFontSize(30)
  end
end

function skin_try_onView:SetModelSkin(param_, mv)
  local param = {
    body = mv:getActorBody(0),
    actorView = mv
  }
  for k, v in pairs(param_) do
    param[k] = v
  end
  if param.isUse then
    GetInst("AvatarBodyManager"):AddSkinPart(param)
  else
    GetInst("AvatarBodyManager"):DelSkinPart(param)
  end
end
