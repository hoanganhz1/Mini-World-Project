local MainV2RoleCtrl = Class("MainV2RoleCtrl")
F12_RELOAD("MainV2RoleCtrl")

local function _LogRoleView(...)
  LogRoleView("ctrl-", ...)
end

local MAX_REQ_SKIN_CONFIG = 3

function MainV2RoleCtrl:init(_param)
  _LogRoleView("[init]_param=", _param)
  if not self.rootNode then
    return
  end
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MainV2RoleModel:new()
  self.view = ClassList.MainV2RoleView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.model:init(_param)
  self.view:init(_param)
  self.reqSkinConfigCnt = 0
  self.playerModel = nil
  self.modelType = nil
  self.modelIdx = nil
end

function MainV2RoleCtrl:getModel()
  return self.model
end

function MainV2RoleCtrl:onAnimationEnd(context)
  NewEventBridgeOldEvent(GameEventType.ActorBodyAnimEnd, context)
  arg1 = GameEventType.ActorBodyAnimEnd
  self:onGameEvent(context)
end

function MainV2RoleCtrl:registerGameEvent(isReg)
  if isReg then
    self.actorBodyAnimEndKey = SubscribeGameEvent(nil, GameEventType.ActorBodyAnimEnd, cc.handler(self, self.onAnimationEnd))
    _LogRoleView("\230\183\187\229\138\160\231\155\145\229\144\172 key=", self.actorBodyAnimEndKey)
  else
    _LogRoleView("\231\167\187\233\153\164\231\155\145\229\144\172 key=", self.actorBodyAnimEndKey)
    UnsubscribeGameEvent(nil, GameEventType.ActorBodyAnimEnd, self.actorBodyAnimEndKey)
  end
end

function MainV2RoleCtrl:onRemove()
  self:onExit()
end

local E_ActionId = {
  Idle = 100100,
  SayHello = 100140,
  Enter = 100108,
  Trans = 100401
}

function MainV2RoleCtrl:onGameEvent(context)
  if GetInst("UIEvtHook"):EventHook(self.arg1, GameEventQue:getCurEvent()) then
    return
  end
  local eventName = GameEventType.ActorBodyAnimEnd
  if eventName ~= "GE_ACTORBODY_ANIM_END" then
    return
  end
  local eventData = GameEventQue:getCurEvent()
  local seqid = eventData.body.animSeqID.seqid
  if seqid == E_ActionId.Idle then
    return
  end
  if not self.playerModel then
    return
  end
  if self.model:getCurAnimationId() ~= seqid then
    _LogRoleView("\229\138\168\231\148\187-\229\155\158\232\176\131 \230\146\173\230\148\190\231\154\132\229\146\140\229\155\158\232\176\131\231\154\132\228\184\141\228\184\128\232\135\180")
    return
  end
  _LogRoleView("\229\138\168\231\148\187-\229\155\158\232\176\131 animationId=", seqid)
  local nextAnimationId = self.model:getNextAnimationId()
  if nextAnimationId == E_ActionId.Idle then
    self.view:enableTouchEvent(true)
  end
  if nextAnimationId < 0 then
    _LogRoleView("\229\138\168\231\148\187-\229\133\168\233\131\168\230\146\173\230\148\190\229\174\140\230\136\144")
    return
  end
  local displayData = {
    playerModel = self.playerModel,
    modelType = self.modelType,
    modelId = self.modelIdx,
    isPlayAnimation = true,
    animationId = deep_copy_table(nextAnimationId)
  }
  _LogRoleView("\229\138\168\231\148\187-\230\146\173\230\148\190\228\184\139\228\184\128\228\184\170 animationId=", nextAnimationId)
  self:updateDisplay(displayData)
end

function MainV2RoleCtrl:updateDisplay(displayData)
  local player = displayData.playerModel
  local modelType = displayData.modelType
  local extraType = displayData.extraType
  if not player or not modelType then
    self.playerMode = nil
    return
  end
  self.playerModel = player
  self.modelType = modelType
  if displayData.isUpdateModel then
    self.model:setReadyAnimationIds(modelType, extraType)
    displayData.animationId = self.model:getNextAnimationId()
    _LogRoleView("\229\138\168\231\148\187-\230\146\173\230\148\190\231\172\172\228\184\128\228\184\170 animationId=", displayData.animationId)
  end
  self.view:updateDisplay(displayData)
end

function MainV2RoleCtrl:onGetPlayerFailed(errorRet)
  if self.model:getTryAddPartCnt() == 0 then
    _LogRoleView("\230\156\128\229\164\167\229\176\157\232\175\149\230\172\161\230\149\176")
    return
  end
  self.model:addTryAddPartCnt(-1)
end

function MainV2RoleCtrl:bindRoot(owner, rootNode)
  self.rootNode = rootNode or owner:getView().rootNode
  local playerRole = self.rootNode:getChildByPath("playerRole")
  self.owner = owner
end

function MainV2RoleCtrl:onEnter()
  _LogRoleView("-onEnter")
  self:registerGameEvent(false)
  self:registerGameEvent(true)
  local roleView = self.view:getRoleView()
  if roleView then
    roleView:setVisible(true)
  end
  self.view:onEnter()
end

function MainV2RoleCtrl:onExit()
  _LogRoleView("-onExit \230\184\133\233\153\164\230\149\176\230\141\174\229\146\140roleView\230\152\190\231\164\186")
  self:registerGameEvent(false)
  self.view:onExit()
  self.playerModel = nil
  self.modelType = nil
  self.modelIdx = nil
end

function MainV2RoleCtrl:IsShow()
  local roleView = self.view:getRoleView()
  if roleView and not tolua.isnull(roleView) and roleView:isVisible() then
    return true
  end
  if not tolua.isnull(self.view.loader3d) and self.view.loader3d:isVisible() then
    return true
  end
  return false
end
