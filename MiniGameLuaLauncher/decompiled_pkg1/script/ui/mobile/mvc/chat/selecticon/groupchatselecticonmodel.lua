local GroupChatSelectIconModel = Class("GroupChatSelectIconModel", ClassList.UIBaseModel)

function GroupChatSelectIconModel:Create(param)
  return ClassList.GroupChatSelectIconModel.new(param)
end

function GroupChatSelectIconModel:Init()
  self.data.curTabType = self.define.tabType.none
  self.data.curIconIndex = 0
  self.data.typeData = {}
end

function GroupChatSelectIconModel:InitTypeData()
  self.data.typeData = {}
  self:InitRoleData()
  self:InitSkinData()
  self:InitMonsterData()
end

function GroupChatSelectIconModel:InitRoleData()
  self.data.typeData[self.define.tabType.role] = {}
  for i = 1, #self.define.roleIds do
    local level = AccountManager:getAccountData():getGenuisLv(self.define.roleIds[i])
    if 0 <= level then
      roleDef = {}
      roleDef.ID = self.define.roleIds[i]
      local def = DefMgr:getRoleDef(roleDef.ID, 0)
      roleDef.Name = def.Name
      table.insert(self.data.typeData[self.define.tabType.role], roleDef)
    end
  end
end

function GroupChatSelectIconModel:InitSkinData()
  self.data.typeData[self.define.tabType.skin] = {}
  local skinNum = RoleSkinCsv:getNum()
  for i = 1, skinNum do
    local skinDef = RoleSkinCsv:getByIndex(i - 1)
    if skinDef then
      local isShow = AccountManager:skin_can_show(skinDef.ID)
      if isShow then
        local skinId = skinDef.ID
        local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
        if skinTime ~= 0 then
          table.insert(self.data.typeData[self.define.tabType.skin], skinDef)
        end
      end
    end
  end
end

function GroupChatSelectIconModel:InitMonsterData()
  self.data.typeData[self.define.tabType.monster] = {}
  for i = 1, #self.define.monsterIds do
    local monsterDef = MonsterCsv:get(self.define.monsterIds[i])
    if monsterDef then
      table.insert(self.data.typeData[self.define.tabType.monster], monsterDef)
    end
  end
end

function GroupChatSelectIconModel:GetTypeData(type)
  return self.data.typeData[type]
end

function GroupChatSelectIconModel:SetCurTabType(curTabType)
  self.data.curTabType = curTabType
end

function GroupChatSelectIconModel:GetCurTabType()
  return self.data.curTabType
end

function GroupChatSelectIconModel:SetCurIconIndex(curIconIndex)
  self.data.curIconIndex = curIconIndex
end

function GroupChatSelectIconModel:GetCurIconIndex()
  return self.data.curIconIndex
end
