local CreatureGroupAction = ClassEx("CreatureGroupAction", ClassList.TestCaseBase)

function CreatureGroupAction:createGroup()
  local ret, cgroupId = GameVM.CreatureGroup:createGroup(self.objs)
  if ret == ErrorCode.OK and cgroupId then
    self:Log("createGroupState: true")
  else
    self:Log("createGroupState: false")
    self:SetIsSuccessEx(false)
  end
  GameVM.CreatureGroup:destroyGroup(cgroupId)
  threadpool:wait(1)
  local ret1 = GameVM.Trigger.CreatureGroupIns:addCreatureToGroup(self.objs[1], cgroupId)
  if ret1 == false then
    self:Log("destroyGroupState: true")
  else
    self:Log("destroyGroupState: false")
    self:SetIsSuccessEx(false)
  end
  local ret3, cgroupId2 = GameVM.CreatureGroup:createGroupForTemp(self.objs)
  local ret2 = GameVM.Trigger.CreatureGroupIns:addCreatureToGroup(self.objs[1], cgroupId2)
  if ret2 == true then
    self:Log("createGroupForTempState: true")
  else
    self:Log("createGroupForTempState: false\229\143\175\232\131\189\230\152\175\229\188\130\230\173\165\229\175\188\232\135\180")
    self:SetIsSuccessEx(false)
  end
end

function CreatureGroupAction:addCreatureToGroup()
  local flag = GameVM.Trigger.CreatureGroupIns:addCreatureToGroup(self.objs[1], self.cgroupid)
  if flag then
    if GameVM.Trigger.CreatureGroupIns:IsCreatureInGroup(self.objs[1], self.cgroupid) then
      self:Log("addCreatureToGroupState: true")
    else
      self:Log("addCreatureToGroupState: false")
      self:SetIsSuccessEx(false)
    end
  end
  local flag2 = GameVM.Trigger.CreatureGroupIns:removeCreatureFromGroup(self.objs[1], self.cgroupid)
  if flag2 then
    if GameVM.Trigger.CreatureGroupIns:IsCreatureInGroup(self.objs[1], self.cgroupid) then
      self:Log("removeCreatureFromGroupState: false")
      self:SetIsSuccessEx(false)
    else
      self:Log("removeCreatureFromGroupState: true")
    end
  end
end

function CreatureGroupAction:clearCreatureGroup()
  local flag = GameVM.Trigger.CreatureGroupIns:addCreatureToGroup(self.objs[1], self.cgroupid)
  if flag then
    local flag2 = GameVM.Trigger.CreatureGroupIns:clearCreatureGroup(self.cgroupid)
    if flag2 then
      local num = GameVM.Trigger.CreatureGroupIns:getCreatureNum(self.cgroupid)
      if num == 0 then
        self:Log("clearCreatureGroupState: true")
      else
        self:Log("clearCreatureGroupState: false")
        self:SetIsSuccessEx(false)
      end
    end
  end
end

function CreatureGroupAction:execTriggerWithGroup()
end

function CreatureGroupAction:getCreatureNum()
  local num = GameVM.Trigger.CreatureGroupIns:getCreatureNum()
  if num == 0 then
    self:Log("getCreatureNumState: true")
  else
    self:Log("getCreatureNumState: false")
    self:SetIsSuccessEx(false)
  end
end

function CreatureGroupAction:getCreatureIdx()
  local flag = GameVM.Trigger.CreatureGroupIns:addCreatureToGroup(self.objs[1], self.pgroupid)
  if flag then
    local index = GameVM.Trigger.CreatureGroupIns:getCreatureIdx(self.cgroupid, self.objs[1])
    if index == nil then
      self:Log("getCreatureIdxState: false")
      self:SetIsSuccessEx(false)
    else
      self:Log("getCreatureIdxState: true")
    end
  end
end

function CreatureGroupAction:setCreatureByIdx()
  local flag = GameVM.Trigger.CreatureGroupIns:setCreatureByIdx(self.cgroupid, 1, self.objs[1])
  self:Log("setCreatureByIdxState:", tostring(flag))
  self:SetIsSuccessEx(flag)
end

function CreatureGroupAction:getCreatureByIdx()
  local index = GameVM.Trigger.CreatureGroupIns:getCreatureIdx(self.cgroupid, self.objs[1])
  if index then
    local cobjs = GameVM.Trigger.CreatureGroupIns:getCreatureByIdx(self.cgroupid, index)
    if cobjs == self.objs[1] then
      self:Log("getCreatureByIdxState: true")
    else
      self:Log("getCreatureByIdxState: false")
      self:SetIsSuccessEx(false)
    end
  end
end

function CreatureGroupAction:IsCreatureInGroup()
  local flag = GameVM.Trigger.CreatureGroupIns:IsCreatureInGroup(self.objs[1], self.cgroupid)
  self:Log("IsCreatureInGroupState: ", tostring(flag))
  self:SetIsSuccessEx(flag)
end

function CreatureGroupAction:getAllCreatures()
  local cobjs = GameVM.Trigger.CreatureGroupIns:getAllCreatures(self.cgroupid)
  if cobjs[1] == self.objs[1] then
    self:Log("getAllCreaturesState: true")
  else
    self:Log("getAllCreaturesState: false")
    self:SetIsSuccessEx(false)
  end
end

function CreatureGroupAction:randomCreature()
  local cobjs = GameVM.Trigger.CreatureGroupIns:randomCreature(self.cgroupid)
  if cobjs == self.objs[1] then
    self:Log("randomCreatureState: true")
  else
    self:Log("randomCreatureState: false")
    self:SetIsSuccessEx(false)
  end
end

function CreatureGroupAction:OnStart()
  self.cgroupid = GameVM.Trigger.CreatureGroupIns:createTempGroup()
  local playerid = GameVM.Trigger.Player:getHost()
  local pos = GameVM.Trigger.Player:getPosition(playerid)
  self.ret, self.objs = GameVM.World:spawnCreature(pos.x, pos.y, pos.z, 3400, 1, false)
  if self.cgroupid then
    self:Log("createTempGroupState: true")
    self:addCreatureToGroup()
    self:clearCreatureGroup()
    self:getCreatureNum()
    self:getCreatureIdx()
    self:setCreatureByIdx()
    self:getCreatureByIdx()
    self:IsCreatureInGroup()
    self:getAllCreatures()
    self:randomCreature()
    self:createGroup()
    GameVM.World:despawnCreature(self.objs[1])
  else
    self:Log("createTempGroupState: false")
    self:SetIsSuccessEx(false)
  end
end
