if not SandboxClass then
  assert(false)
  return
end
local ChangeModelManager = SandboxClass:Class("ChangeModelManager")

function ChangeModelManager:constructor()
  local param = ChangeModelMgr:create()
  self._mgr = ChangeModelManager
  setmetatable(self, {
    __index = function(t, k)
      if t._mgr[k] then
        return t._mgr[k]
      end
      local cmgr = param
      local f = cmgr and cmgr[k]
      if type(f) == "function" then
        return function(self, ...)
          return f(cmgr, ...)
        end
      end
    end,
    __newindex = function(t, k, v)
      t._mgr[k] = v
    end
  })
end

local m_playerShopAvator = {}

function ChangeModelManager:onDestructor()
  _G.ChangeModelManager = nil
  m_playerShopAvator = {}
end

local function ShopInterface_TakeoffShielf(body, partid)
  local define = GetInst("AvatarBodyManager").define
  local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partid)
  if partDef then
    local partType = partDef.Part
    local partId = partDef.ModelID
    local shieldTypes = loadstring("return " .. partDef.ShieldID)()
    if shieldTypes and 0 < #shieldTypes then
      for j = 1, #shieldTypes do
        local aShieldType = shieldTypes[j]
        if aShieldType == define.skinPartType.face then
          body:exchangePartFace(0, aShieldType, false)
        else
          body:hideAvatarPartModel(aShieldType)
        end
      end
    end
  end
end

local function AddAvatarPart(objid, modelID, seatSkinDef)
  if not CurWorld or not CurWorld:getActorMgr() then
    return
  end
  local actor = CurWorld:getActorMgr():findActorByWID(objid)
  if not actor then
    return
  end
  local modelID = modelID
  local partID
  if GetInst("ShopDataManager"):GetSkinPartDefById(modelID) then
    partID = GetInst("ShopDataManager"):GetSkinPartDefById(modelID).Part
  end
  if partID then
    local body = actor:getBody()
    if partID == 2 then
      if body ~= nil then
        body:setBodyType(3)
        body:exchangePartFace(modelID, partID, true)
      end
      if actor:getUIViewBody() ~= nil then
        actor:getUIViewBody():setBodyType(3)
        actor:getUIViewBody():exchangePartFace(modelID, partID, true)
      end
    else
      local skinDef = seatSkinDef.skin[partID]
      if body ~= nil then
        body:setBodyType(3)
        ShopInterface_TakeoffShielf(body, modelID)
        body:addAvatarPartModel(modelID, partID)
        if skinDef and skinDef.skin and skinDef.skin.Data and skinDef.skin.Data.DyeInfo and next(skinDef.skin.Data.DyeInfo) then
          local dyeInfo = skinDef.skin.Data.DyeInfo
          for k, v in pairs(dyeInfo) do
            if #v == 4 then
              body:alterAvatarPartColor(v[2], v[3], v[4], partID, modelID, v[1])
            end
          end
        end
        if skinDef and skinDef.cfg.ShieldID and #skinDef.cfg.ShieldID > 0 then
          local shieldID = loadstring("return " .. skinDef.cfg.ShieldID)()
          for i = 1, #shieldID do
            if shieldID[i] and type(shieldID[i]) == "number" and 0 < shieldID[i] and shieldID[i] <= 10 then
              body:hideAvatarPartModel(shieldID[i])
            end
          end
        end
      end
      local body2 = actor:getUIViewBody()
      if body2 ~= nil then
        body2:setBodyType(3)
        ShopInterface_TakeoffShielf(body2, modelID)
        actor:getUIViewBody():addAvatarPartModel(modelID, partID)
        if skinDef and skinDef.skin and skinDef.skin.Data and skinDef.skin.Data.DyeInfo and next(skinDef.skin.Data.DyeInfo) then
          local dyeInfo = skinDef.skin.Data.DyeInfo
          for k, v in pairs(dyeInfo) do
            if #v == 4 then
              actor:getUIViewBody():alterAvatarPartColor(v[2], v[3], v[4], partID, modelID, v[1])
            end
          end
        end
        if skinDef and skinDef.cfg.ShieldID and #skinDef.cfg.ShieldID > 0 then
          local shieldID = loadstring("return " .. skinDef.cfg.ShieldID)()
          for i = 1, #shieldID do
            if shieldID[i] and type(shieldID[i]) == "number" and 0 < shieldID[i] and shieldID[i] <= 10 then
              actor:getUIViewBody():hideAvatarPartModel(shieldID[i])
            end
          end
        end
      end
    end
  end
end

local function ResetBody(actor)
  local body = actor:getBody()
  if body ~= nil then
    GetInst("AvatarBodyManager"):DelSkinPart({body = body, isAllEmpty = true})
    GetInst("AvatarBodyManager"):AddDefaultSkinPart(body)
    body:showSkin("part1", true)
  end
  body = actor:getUIViewBody()
  if body ~= nil then
    GetInst("AvatarBodyManager"):DelSkinPart({body = body, isAllEmpty = true})
    GetInst("AvatarBodyManager"):AddDefaultSkinPart(body)
    body:showSkin("part1", true)
  end
end

local function ChangePlayerShopAvator(objid, uin, t_seatID)
  uin = tonumber(uin)
  if uin == nil or uin <= 0 then
    return
  end
  threadpool:work(function()
    local seatSkinDef = m_playerShopAvator[uin]
    if not seatSkinDef then
      if uin == AccountManager:getUin() then
        seatSkinDef = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
        m_playerShopAvator[uin] = seatSkinDef
      else
        t_seatID = t_seatID or 1
        local code, info = AddGetAvatarOtherSeatInfoQueue(uin, t_seatID)
        if code == 0 then
          seatSkinDef = info
          m_playerShopAvator[uin] = info
        end
      end
    end
    if seatSkinDef then
      if not CurWorld or not CurWorld:getActorMgr() then
        return
      end
      local actor = CurWorld:getActorMgr():findActorByWID(objid)
      if not actor then
        return
      end
      ResetBody(actor)
      if seatSkinDef.skin and next(seatSkinDef.skin) then
        for k, v in pairs(seatSkinDef.skin) do
          if v.cfg.ModelID <= 5 or v.skin and v.skin.ExpireTime and not PartIsExpire(v.skin.ExpireTime) then
            local info = {}
            info.ModelID = v.cfg.ModelID
            if GetInst("ShopService"):CheckSkinPartRes(info.ModelID, nil, nil, true) == 0 then
              AddAvatarPart(objid, info.ModelID, seatSkinDef)
            else
              threadpool:work(function()
                local function dcallback()
                  AddAvatarPart(objid, info.ModelID, seatSkinDef)
                end
                
                local partDefs = {}
                table.insert(partDefs, v.cfg)
                
                local function downback()
                  GetInst("ShopService"):OnceDownloadSkinPartRes(true, partDefs, dcallback)
                end
                
                GetInst("ShopService"):GetServerPartResInfo(downback, partDefs)
              end)
            end
          end
        end
      elseif seatSkinDef.texture and next(seatSkinDef.texture) then
        local body = actor:getBody()
        if body ~= nil and not string.find(seatSkinDef.texture.Path, "entity/player/player12") then
          body:setARTexPaht(seatSkinDef.texture.Path)
          body:resetAcotorTexture(false)
          body:showSkin("part1", false)
          body:hideAvatarPartModel(1)
          body:hideAvatarPartModel(4)
          body:hideAvatarPartModel(6)
        end
        if seatSkinDef.scale and seatSkinDef.scale > 0.8 and seatSkinDef.scale < 1.3 and actor:getBody() ~= nil then
          local scale = actor:getBody():getBodyScale()
          if scale == 1 then
            actor:getBody():setScale(seatSkinDef.scale)
          end
        end
      end
    end
  end)
end

local function ChangePlayerSkin_AbroadEvn(objid, uin)
  uin = tonumber(uin)
  
  local function callBack(ret)
    if ret and ret.ret then
      if ret.ret == 1 then
        return
      elseif ret.ret == 404 then
      end
      local profile = ret.profile
      if profile and profile.RoleInfo then
        if profile.RoleInfo.HasAvatar and profile.RoleInfo.HasAvatar > 0 then
          local ret = _G.ChangeModelManager:InitAvatorBaseModel(objid)
          if ret then
            ChangePlayerShopAvator(objid, uin, profile.RoleInfo.HasAvatar)
          end
        elseif profile.RoleInfo.SkinID then
          local id
          if profile.RoleInfo.SkinID ~= 0 then
            id = "skin_" .. profile.RoleInfo.SkinID
          elseif profile.RoleInfo.Model ~= 0 then
            local mode2role = {
              [1] = 1,
              [7] = 4,
              [2] = 7,
              [8] = 10,
              [6] = 13,
              [4] = 16,
              [9] = 19,
              [10] = 22,
              [5] = 25,
              [3] = 28
            }
            id = profile.RoleInfo.Model
            if mode2role[id] then
              id = "role_" .. id
            else
              id = "skin_" .. id
            end
          end
          _G.ChangeModelManager:changeCustomModel(objid, id)
        end
      end
    end
  end
  
  t_exhibition:GetPlayerProfileByUin(uin, callBack)
end

function ChangePlayerSkin_DomesticEnv(objid, uin)
  uin = tonumber(uin)
  
  local function callBack(ret)
    if ret and ret.ret then
      if ret.ret == 1 then
        return
      elseif ret.ret == 404 then
      end
      local profile = ret.profile
      if profile and profile.RoleInfo then
        if profile.RoleInfo.HasAvatar and profile.RoleInfo.HasAvatar > 0 then
          local seatInfoDef
          if uin == AccountManager:getUin() then
            local seatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
            seatInfoDef = next(seatInfo or {}) and seatInfo.def or seatInfo
          else
            local code, seatInfo = AccountManager:avatar_other_seat_info(uin, profile.RoleInfo.HasAvatar)
            if seatInfo then
              seatInfoDef = seatInfo.def or seatInfo
            end
          end
          if CurWorld and seatInfoDef then
            local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfoDef)
            if 0 < skin_id then
              _G.ChangeModelManager:changeCustomModel(objid, "skin_" .. skin_id)
            else
              local ret = _G.ChangeModelManager:InitAvatorBaseModel(objid)
              if ret then
                ChangePlayerShopAvator(objid, uin, profile.RoleInfo.HasAvatar)
              end
            end
          end
        elseif profile.RoleInfo.SkinID then
          local id
          if profile.RoleInfo.SkinID ~= 0 then
            id = profile.RoleInfo.SkinID
          elseif profile.RoleInfo.Model ~= 0 then
            id = profile.RoleInfo.Model
          end
          id = id or 1
          _G.ChangeModelManager:changeCustomModel(objid, "skin_" .. id)
        end
      end
    end
  end
  
  t_exhibition:GetPlayerProfileByUin(uin, callBack)
end

function ChangePlayerSkin(objid, uin)
  if isAbroadEvn() then
    ChangePlayerSkin_AbroadEvn(objid, uin)
  else
    ChangePlayerSkin_DomesticEnv(objid, uin)
  end
end
