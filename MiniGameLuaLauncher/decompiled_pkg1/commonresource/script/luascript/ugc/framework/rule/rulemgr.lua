local RuleMgr = UGCClass("RuleMgr")
local instance

function RuleMgr:GetInst()
  if not instance then
    instance = UGCClassList.RuleMgr.instance()
  end
  return instance
end

function RuleMgr:Init()
end

function RuleMgr:OnInit()
  self.componentsMgr = UGCGetInst("ComponentsMgr")
  self.ruleCfg = self.componentsMgr:GetComponentCfg()
  self.cmpMountCfg = {}
  if self.ruleCfg then
    local displayNameCache = {}
    for key, value in pairs(self.ruleCfg) do
      if value.Filter then
        for objType, _ in pairs(value.Filter) do
          local list = self.cmpMountCfg[objType]
          if not list then
            list = {}
            self.cmpMountCfg[objType] = list
          end
          if displayNameCache[key] then
            table.insert(list, {
              name = key,
              displayName = displayNameCache[key],
              isDev = false
            })
          else
            local info = self.componentsMgr:GetComponentInfo(key)
            if info then
              displayNameCache[key] = info.displayName
              table.insert(list, {
                name = key,
                displayName = info.displayName,
                isDev = false
              })
            end
          end
        end
      end
    end
  end
end

function RuleMgr:OnDestroy()
  instance = nil
end

function RuleMgr:IsComponentCanMount(objType, cmpName)
  local cfg = self.ruleCfg[cmpName]
  if cfg and cfg.Filter then
    if cfg.Filter[objType] then
      return true
    else
      return false
    end
  end
  return true
end

function RuleMgr:IsComponentCanMountToGameObj(obj, cmpName)
  if obj and cmpName then
    if obj:GetComponent(cmpName) then
      return false
    end
    return self:IsComponentCanMount(obj:GetObjType(), cmpName)
  end
  return false
end

function RuleMgr:GetCanAddComponentList(objId)
  if objId == nil then
    return
  end
  local gameObject = UGCGetInst("GameObjectMgr"):GetGameObject(objId)
  if not gameObject then
    return
  end
  local objType = gameObject:GetObjType()
  local list = {}
  if self.cmpMountCfg then
    local officialList = self.cmpMountCfg[objType]
    local tmp
    if officialList then
      for i = 1, #officialList do
        tmp = officialList[i]
        table.insert(list, {
          name = tmp.name,
          displayName = tmp.displayName,
          isDev = tmp.isDev
        })
      end
    end
  end
  return list
end

function RuleMgr:IsActorCanMount(objType, targetObjType)
  return true
end

function RuleMgr:IsCanRemoveComponent(objId, componentName)
  local gameObject = UGCGetInst("GameObjectMgr"):GetGameObject(objId)
  if not gameObject then
    return false
  end
  local objType = gameObject:GetObjType()
  return self:IsCanRemoveComponentByType(objType, componentName)
end

function RuleMgr:IsCanRemoveComponentByType(objectType, componentName)
  if componentName == "Transform" then
    return false
  end
  return true
end
