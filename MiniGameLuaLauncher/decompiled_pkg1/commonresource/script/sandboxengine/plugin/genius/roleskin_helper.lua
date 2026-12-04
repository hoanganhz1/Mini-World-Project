local RoleSkin_Helper = IModuleBase("RoleSkin_Helper")

function RoleSkin_Helper:OnInit()
  self.mapRoleSkin = {}
  self.skinBuffList = {}
end

function RoleSkin_Helper:OrganizeRoleSkinData()
  if ns_role_skill_config then
    for _, v in pairs(ns_role_skill_config.RoleSkin or {}) do
      self.mapRoleSkin[v.ID] = v.Skinid
    end
  end
end

function RoleSkin_Helper:GetPlayerActorBody()
  local player = GetPlayer2Model()
  if not lobbyIsAvtModel and not lobbyIsSkinModel then
    local modelID = AccountManager:getRoleModel()
    local skinID = self.mapRoleSkin[modelID] or 0
    player = UIActorBodyManager:getPlayerBody(modelID, skinID, 0, true, false, "")
  end
  return player
end

function RoleSkin_Helper:Chg2SkinModel(skinId)
  if not CurMainPlayer or not ClientCurGame then
    return
  end
  local model = AccountManager:getRoleModel()
  if skinId == 0 then
    skinId = self:GetOriginRoleSkin(model)
  end
  local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), skinId)
  local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
  self:ChgRoleModel(index, player:getBody():getMutateMob())
end

function RoleSkin_Helper:Chg2AvtModel(seatIdx)
  if not CurMainPlayer then
    return
  end
  local model = AccountManager:getRoleModel()
  local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), 0)
  local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
  self:ChgRoleModel(index, player:getBody():getMutateMob(), seatIdx)
end

function RoleSkin_Helper:ChgRoleModel(index, monsterId, seatIdx)
  if not CurMainPlayer then
    return
  end
  CurMainPlayer:changePlayerModel(index, monsterId, tostring(seatIdx or ""))
end

function RoleSkin_Helper:GetOriginRoleSkin(model)
  return self.mapRoleSkin[model] or 0
end

function RoleSkin_Helper:GetPlayerHeadID(model, skinId)
  local headIndex = model or AccountManager:getRoleModel()
  local skinModel = skinId or AccountManager:getRoleSkinModel()
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      headIndex = skinDef.Head
    end
  end
  return headIndex
end

function RoleSkin_Helper:GetUseAvtarBodyModel(uin, seatID)
  seatID = tonumber(seatID)
  local skin_id = 0
  if not (seatID and GetUinSeatInfo) or uin ~= AccountManager:getUin() then
    return skin_id
  end
  local seatInfo = GetUinSeatInfo(uin, seatID) or {}
  local seatInfoDef = seatInfo.def or seatInfo
  skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfoDef)
  return skin_id
end

function RoleSkin_Helper:GetAvatrPartInfoById(partId)
  local skin_id = 0
  local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
  if not next(partDef or {}) or not AvatarDefCsv then
    return skin_id
  end
  local partType = partDef.Part
  local def = AvatarDefCsv:get(partId)
  if def and def.useSkinId and def.useSkinId ~= 0 then
    skin_id = def.useSkinId
  end
  return skin_id
end

function RoleSkin_Helper:SetRoleSkinGeniusBuff()
  if not CurMainPlayer then
    return
  end
  local skinId = GetMyInMapCurSkinId()
  local skinNum = RoleSkinCsv:getNum()
  for i = 1, skinNum do
    local skinDef = RoleSkinCsv:getByIndex(i - 1)
    if skinDef and skinDef.Geniusbuff then
      self.skinBuffList[skinDef.ID] = skinDef.Geniusbuff / 1000
    end
  end
  local attr = CurMainPlayer:getLivingAttrib()
  for skin_id, buff_id in pairs(self.skinBuffList or {}) do
    if skin_id ~= skinId and attr and buff_id and attr:hasBuff(buff_id) then
      attr:removeBuff(buff_id)
      self.skinBuffList[skin_id] = nil
    end
  end
  if skinId == 324 then
    return
  end
  local skinDef = RoleSkinCsv:get(skinId)
  if skinDef and skinDef.Geniusbuff and CurWorld and not attr:hasBuff(skinDef.Geniusbuff / 1000, 1) then
    attr:addBuff(skinDef.Geniusbuff / 1000, 1)
    if not self.skinBuffList then
      self.skinBuffList = {}
    end
    self.skinBuffList[skinId] = skinDef.Geniusbuff / 1000
  end
end

function RoleSkin_Helper:GetAvatrPartLocationById(partId)
  local location = 0
  local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
  if not next(partDef or {}) then
    return location
  end
  location = partDef.Location
  return location
end

function RoleSkin_Helper:GetActionDataByActionId(actionId)
  local actionData = GetInst("StoreActionMgr") and GetInst("StoreActionMgr"):GetActionDataByActID(actionId) or {}
  local soundStr = actionData.SoundName and actionData.SoundName ~= "" and "act." .. actionData.SoundName or ""
  return actionData.EffectName or "", soundStr, actionData.AvtId or 0
end

function RoleSkin_Helper:GetActionDataBySkinId(uin, skinid)
  if uin ~= AccountManager:getUin() and 0 < uin then
    local skinActionList = GetInst("StoreActionMgr"):GetSkinUseActionList()
    if ClientCurGame and ClientCurGame:isInGame() and skinActionList[skinid] then
      GetInst("StoreActionService"):QueryStoreAction(uin, function(ret)
        if ret and ret.ret == 0 and ret.data then
          for k, v in pairs(ret.data.use) do
            if skinActionList[skinid].basicActionId == v.type then
              local useActionId = v.type ~= v.action_id and v.action_id or skinActionList[skinid].useActionId
              local player = CurWorld:getActorMgr():findPlayerByUin(uin)
              if player and player:getBody() then
                player:getBody():addCustomAnimMap(useActionId, v.type)
                player:getBody():loadCusAnim()
              end
              break
            end
          end
        end
      end)
    end
    return 0, ""
  else
    local useId, baseId = GetInst("StoreActionMgr"):GetSkinUseActionBySkinId(skinid)
    return useId, baseId
  end
end

RoleSkin_Helper:OnInit()
_G.RoleSkin_Helper = RoleSkin_Helper
