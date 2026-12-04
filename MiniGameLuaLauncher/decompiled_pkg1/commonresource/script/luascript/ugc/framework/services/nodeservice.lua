local NodeService = {}

function NodeService.CreateGameObject(objectType, meshType, id)
  if objectType then
    if objectType == ObjType.Actor then
      if type(id) ~= "number" then
        id = 0
      end
      local meshTypeArg
      if meshType then
        meshTypeArg = meshType
      else
        meshTypeArg = -1
      end
      local actor = SGFramework:CreateActor("itemmods/11015/body.omod", id, meshTypeArg)
      if actor then
        return UGCGetInst("GameObjectMgr"):GetGameObject(actor:getObjId())
      end
    elseif objectType == ObjType.Mob then
      local mob = SGFramework:CreateCreature(3400)
      return UGCGetInst("GameObjectMgr"):GetGameObject(mob:getObjId())
    elseif objectType == ObjType.Empty then
      if type(id) ~= "number" then
        id = 0
      end
      local actor = SGFramework:CreateActor("itemmods/11015/body.omod", id, 1)
      if actor then
        local gameobject = UGCGetInst("GameObjectMgr"):GetGameObject(actor:getObjId())
        actor:RemoveActorBody()
        return gameobject
      end
    end
  end
end

function NodeService.CreateGameObjectDefault(objectType, meshType)
  if objectType then
    local gameObj = NodeService.CreateGameObject(objectType, meshType)
    if gameObj then
      if objectType ~= ObjType.Empty then
        gameObj:AddComponent("Model")
        gameObj:AddComponent("Physics")
      end
      gameObj:AddComponent("Transform")
    end
    return gameObj
  end
end

function NodeService.FindGameObject(id)
  local objcet = UGCGetInst("GameObjectMgr"):GetGameObject(id)
  return objcet
end

function NodeService.CreateObject(objectType, meshType)
  local objcet = NodeService.CreateGameObjectDefault(objectType, meshType)
  if objcet then
    return objcet:GetVirGameObject()
  end
end

function NodeService.FindObject(id)
  local objcet = NodeService.FindGameObject(id)
  if objcet then
    return objcet:GetVirGameObject()
  end
end

return NodeService
