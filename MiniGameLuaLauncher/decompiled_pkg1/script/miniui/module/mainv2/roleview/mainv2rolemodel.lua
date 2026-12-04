local MainV2RoleModel = Class("MainV2RoleModel")

local function _LogRoleView(...)
  LogRoleView("model-", ...)
end

local E_ModelType = {
  Avatar = 3,
  SKin = 2,
  Role = 1,
  None = 0
}
local E_ActionId = {
  Idle = 100100,
  SayHello = 100140,
  Enter = 100108,
  Trans = 100401
}

function MainV2RoleModel:init(_param)
  self:initRoleData()
end

function MainV2RoleModel:initRoleData()
  _LogRoleView("[initRoleData]")
  if not self.data then
    self.data = {}
  end
  self.data.playerAnimationDict = {}
  self.data.playerAnimationDict[E_RoleModelType.Avatar] = {
    E_ActionId.SayHello
  }
  self.data.playerAnimationDict[E_RoleModelType.Skin] = {
    E_ActionId.Enter
  }
  self.data.playerAnimationDict[E_RoleModelType.Role] = {
    E_ActionId.Enter
  }
  self.data.nextPlayAniIdx = -1
  self.data.curPlayAniId = -1
  self.data.readyPlayAnimationIds = {}
end

function MainV2RoleModel:setReadyAnimationIds(modelType, extraType)
  self.data.readyPlayAnimationIds = deep_copy_table(self.data.playerAnimationDict[modelType])
  if modelType == E_RoleModelType.Skin and (extraType == 74 or extraType == 75 or extraType == 76) then
    local skinDef = RoleSkinCsv:get(extraType)
    if skinDef and skinDef.ChangeContact and skinDef.ChangeContact[0] then
      table.insert(self.data.readyPlayAnimationIds, E_ActionId.Trans)
    end
  end
  table.insert(self.data.readyPlayAnimationIds, E_ActionId.Idle)
  _LogRoleView("readyPlayAnimationIds=", self.data.readyPlayAnimationIds)
  self.data.nextPlayAniIdx = 0
end

function MainV2RoleModel:getNextAnimationId()
  self.data.nextPlayAniIdx = self.data.nextPlayAniIdx + 1
  if self.data.nextPlayAniIdx > #self.data.readyPlayAnimationIds then
    return -1
  end
  local animationId = self.data.readyPlayAnimationIds[self.data.nextPlayAniIdx]
  self:setCurAnimationId(animationId)
  return animationId
end

function MainV2RoleModel:setCurAnimationId(id)
  self.data.curPlayAniId = id
end

function MainV2RoleModel:getCurAnimationId()
  return self.data.curPlayAniId
end
