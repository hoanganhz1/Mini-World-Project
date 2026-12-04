local AvatarBodyManager = Class("AvatarBodyManager")
local addPartRetryTime = {}
local instance

function AvatarBodyManager:GetInst()
  if instance == nil then
    instance = ClassList.AvatarBodyManager.instance()
  end
  return instance
end

function AvatarBodyManager:Init()
  self.data = {}
  self.define = {}
  self.define.skinPartTypeNum = 9
  self.define.skinPartType = {
    none = 0,
    head = 1,
    face = 2,
    mask = 3,
    coat = 4,
    glove = 5,
    pants = 6,
    shoes = 7,
    back = 8,
    footprint = 9
  }
  self.define.baseSkinParts = {
    {partId = 2, partType = 1},
    {partId = 3, partType = 4},
    {partId = 4, partType = 6}
  }
  self.define.actorDefaultSkin = {
    [1] = 2,
    [4] = 3,
    [6] = 4
  }
  self.define.actorDefaultTexPath = "entity/player/player12/body.png"
  self.data.bodySkinPartIds = {}
end

function AvatarBodyManager:GetBodySkinPartIds(body)
  if not self:IsActorbodyValid(body) then
    return
  end
  local bodyId = body:getAvtBodyID()
  return self.data.bodySkinPartIds[bodyId]
end

function AvatarBodyManager:AddBodySkinPartId(body, partType, partId)
  if not self:IsActorbodyValid(body) then
    return
  end
  local bodyId = body:getAvtBodyID()
  if not self.data.bodySkinPartIds[bodyId] then
    self.data.bodySkinPartIds[bodyId] = {}
  end
  self.data.bodySkinPartIds[bodyId][partType] = partId
end

function AvatarBodyManager:DelBodySkinPartId(body, partType)
  local bodyId = body:getAvtBodyID()
  if self.data.bodySkinPartIds[bodyId] then
    self.data.bodySkinPartIds[bodyId][partType] = nil
  end
end

function AvatarBodyManager:IsActorbodyValid(body)
  if body and not tolua.isnull(body) then
    return true
  end
  return false
end

function AvatarBodyManager:AddSkinPart(param)
  local function add(id, body)
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(id)
    
    if partDef then
      local partType = partDef.Part
      local partId = partDef.ModelID
      local shieldTypes = loadstring("return " .. partDef.ShieldID)()
      if shieldTypes and 0 < #shieldTypes then
        for j = 1, #shieldTypes do
          local aShieldType = shieldTypes[j]
          if aShieldType == self.define.skinPartType.face then
            body:exchangePartFace(0, aShieldType, false)
          elseif aShieldType == self.define.skinPartType.footprint then
            local footPrint = UIActorBodyManager:getPointBody(param.pointBodyId or 1, false)
            if footPrint then
              footPrint:stopEffectParticle(true)
            end
          else
            body:hideAvatarPartModel(aShieldType)
            if self.define.actorDefaultSkin[aShieldType] then
            end
          end
          self:DelBodySkinPartId(body, aShieldType)
        end
      end
      if partType == self.define.skinPartType.face then
        if self:IsActorbodyValid(body) then
          local isSuccess = body:exchangePartFace(partId, partType, true)
          if isSuccess then
            self:AddBodySkinPartId(body, partType, partId)
          end
        end
      elseif partType == self.define.skinPartType.footprint then
        local function createFoodPoint(param)
          local pointID = param.pointBodyId or 1
          
          local footPrint = UIActorBodyManager:getPointBody(pointID, false)
          footPrint:stopEffectParticle(true)
          if param.actorView then
            local x, y, z = -70, 20, -320
            if param.footPrintPoint then
              x = param.footPrintPoint.x or -70
              y = param.footPrintPoint.y or 20
              z = param.footPrintPoint.z or -320
            end
            print("AvatarBodyManager:AddSkinPart", partId, pointID)
            footPrint:playEffectParticle(3, partId)
            param.actorView:attachActorBodyToScene(footPrint, x, y, z)
          end
          self:AddBodySkinPartId(body, partType, partId)
        end
        
        if param.deleyAddFoonPoint then
          local delayApply = GetInst("MiniUIScheduler"):regGloabel(function(dt)
            createFoodPoint(param)
          end, 0, 0, 0.01, false)
        else
          createFoodPoint(param)
        end
      elseif self:IsActorbodyValid(body) then
        local isSuccess = body:addAvatarPartModel(partId, partType)
        if isSuccess then
          self:AddBodySkinPartId(body, partType, partId)
        else
          threadpool:work(function()
            local _partId = partId
            local _body = body
            
            local function downloadCallback(data)
              print("AvatarBodyManager-Download \228\184\139\232\189\189\229\174\140\230\136\144 partId=", data.partID)
              if not addPartRetryTime[data.partID] then
                addPartRetryTime[data.partID] = 1
                add(data.partID, _body)
              else
                addPartRetryTime[data.partID] = nil
              end
            end
            
            print("AvatarBodyManager-Download \232\175\183\230\177\130\228\184\139\232\189\189partId=", _partId)
            local code = GetInst("ShopService"):CheckSkinPartRes(_partId, nil, nil, nil, downloadCallback)
            if code == 0 then
              print("AvatarBodyManager-Download \230\151\160\233\156\128\228\184\139\232\189\189")
            elseif code == 2 then
              print("AvatarBodyManager-Download \229\149\134\229\159\142\233\133\141\231\189\174\230\156\170\228\184\139\232\189\189")
            elseif code == 1 then
            else
              print("AvatarBodyManager-Download \228\184\139\232\189\189\229\164\177\232\180\165code=", code)
            end
          end)
        end
      end
      if not param.isClearEmpty then
        self:FillDefaultSkinPart(body)
      end
    end
  end
  
  local function clear(ids, body)
    for i = 1, #ids do
      local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(ids[i])
      if partDef and partDef.Part then
        if partDef.Part == self.define.skinPartType.face then
          if self:IsActorbodyValid(body) then
            body:exchangePartFace(0, partDef.Part, false)
          end
        elseif partDef.Part == self.define.skinPartType.footprint then
        elseif self:IsActorbodyValid(body) then
          body:hideAvatarPartModel(partDef.Part)
        end
        self:DelBodySkinPartId(body, partDef.Part)
        local bodySkinPartIds = self:GetBodySkinPartIds(body)
        if bodySkinPartIds then
          for k, v in pairs(bodySkinPartIds) do
            local aPartDef = GetInst("ShopDataManager"):GetSkinPartDefById(v)
            if aPartDef then
              local shieldTypes = loadstring("return " .. aPartDef.ShieldID)()
              if shieldTypes and 0 < #shieldTypes then
                for c = 1, #shieldTypes do
                  local aShieldType = shieldTypes[c]
                  if aShieldType == partDef.Part then
                    if aShieldType == self.define.skinPartType.face and aPartDef.Part == self.define.skinPartType.face then
                      body:exchangePartFace(0, aPartDef.Part, false)
                    elseif aShieldType == self.define.skinPartType.footprint and aPartDef.Part == self.define.skinPartType.footprint then
                      local footPrint = UIActorBodyManager:getPointBody(param.pointBodyId or 1, false)
                      if footPrint then
                        footPrint:stopEffectParticle(true)
                      end
                    elseif self:IsActorbodyValid(body) then
                      body:hideAvatarPartModel(aPartDef.Part)
                    end
                    self:DelBodySkinPartId(body, aPartDef.Part)
                  end
                end
              end
            end
          end
        end
      end
    end
    if not param.isClearEmpty then
      self:FillDefaultSkinPart(body)
    end
  end
  
  if param and param.id and self:IsActorbodyValid(param.body) then
    if type(param.id) == "number" then
      clear({
        param.id
      }, param.body)
      addPartRetryTime[param.id] = nil
      add(param.id, param.body)
    elseif type(param.id) == "table" then
      clear(param.id, param.body)
      if param.isAsyn then
        self.handleId = param.handleId or self.handleId
        local addPartIndex = 0
        if #param.id == 0 then
          self:SetSkinStyle(param.style)
          self:SetSkinPartColor(param.color)
        end
        while addPartIndex < #param.id and (not param.handleId or self.handleId == param.handleId) do
          addPartIndex = addPartIndex + 1
          addPartRetryTime[param.id[addPartIndex]] = nil
          add(param.id[addPartIndex], param.body)
          if addPartIndex == #param.id then
            if self.handleId == param.handleId then
              self.handleId = nil
            end
            self:SetSkinStyle(param.style)
            self:SetSkinPartColor(param.color)
          end
        end
      else
        local addPartIndex = 0
        while addPartIndex < #param.id do
          addPartIndex = addPartIndex + 1
          addPartRetryTime[param.id[addPartIndex]] = nil
          add(param.id[addPartIndex], param.body)
        end
        self:SetSkinStyle(param.style)
        self:SetSkinPartColor(param.color)
      end
    end
  end
end

function AvatarBodyManager:DelSkinPart(param)
  local function canDel(delType)
    if not param.type then
      if param.isAll then
        return true
      elseif param.isAllEmpty then
        return true
      else
        return false
      end
    elseif delType == param.type then
      return true
    else
      return false
    end
  end
  
  if param and self:IsActorbodyValid(param.body) then
    for i = 1, self.define.skinPartTypeNum do
      if canDel(i) then
        if i == self.define.skinPartType.face and not param.isARTexture then
          param.body:exchangePartFace(0, i, false)
        elseif i == self.define.skinPartType.footprint then
          local footPrint = UIActorBodyManager:getPointBody(param.pointBodyId or 1, false)
          footPrint:stopEffectParticle(true)
        else
          param.body:hideAvatarPartModel(i)
        end
      end
    end
    if param.isAll then
      self:AddDefaultSkinPart(param.body)
    elseif param.isAllEmpty then
    elseif param.type and param.type == self.define.skinPartType.coat then
      self:FillDefaultSkinPartWithoutCheck(param.body)
    else
      self:FillDefaultSkinPart(param.body)
    end
  end
end

function AvatarBodyManager:AddDefaultSkinPart(body, partType)
  if body and body.isMonsterSkin and body:isMonsterSkin() then
    return
  end
  if body and body.getBodyType and body:getBodyType() ~= 3 and body:getBodyType() ~= 4 and body:getBodyType() ~= 0 then
    return
  end
  local baseSkinPartsDef = self.define.baseSkinParts
  if partType then
    for i = 1, #baseSkinPartsDef do
      local aType = baseSkinPartsDef[i].partType
      local aId = baseSkinPartsDef[i].partId
      if aType == partType then
        body:addAvatarPartModel(aId, aType)
      end
    end
  else
    body:addAvatarPartModel(baseSkinPartsDef[1].partId, baseSkinPartsDef[1].partType)
    body:addAvatarPartModel(baseSkinPartsDef[2].partId, baseSkinPartsDef[2].partType)
    body:addAvatarPartModel(baseSkinPartsDef[3].partId, baseSkinPartsDef[3].partType)
  end
end

function AvatarBodyManager:FillDefaultSkinPartWithoutCheck(body)
  local lackPartTypes = {}
  for i = 1, self.define.skinPartTypeNum do
    if not body:IsShowAvatar(i) then
      lackPartTypes[i] = true
    else
      lackPartTypes[i] = false
    end
  end
  local baseSkinPartsDef = self.define.baseSkinParts
  for i = 1, #baseSkinPartsDef do
    local aType = baseSkinPartsDef[i].partType
    local aId = baseSkinPartsDef[i].partId
    if lackPartTypes[aType] then
      body:addAvatarPartModel(aId, aType)
    end
  end
end

function AvatarBodyManager:FillDefaultSkinPart(body)
  if not self:IsActorbodyValid(body) then
    return
  end
  
  local function isSheild(partType)
    local bodySkinPartIds = self:GetBodySkinPartIds(body)
    if bodySkinPartIds then
      for k, v in pairs(bodySkinPartIds) do
        local aPartDef = GetInst("ShopDataManager"):GetSkinPartDefById(v)
        if aPartDef then
          local shieldTypes = loadstring("return " .. aPartDef.ShieldID)()
          if shieldTypes and 0 < #shieldTypes then
            for c = 1, #shieldTypes do
              local aShieldType = shieldTypes[c]
              if aShieldType == partType then
                return true
              end
            end
          end
        end
      end
    end
    return false
  end
  
  local lackPartTypes = {}
  for i = 1, self.define.skinPartTypeNum do
    if not body:IsShowAvatar(i) and not isSheild(i) then
      lackPartTypes[i] = true
    else
      lackPartTypes[i] = false
    end
  end
  local baseSkinPartsDef = self.define.baseSkinParts
  for i = 1, #baseSkinPartsDef do
    local aType = baseSkinPartsDef[i].partType
    local aId = baseSkinPartsDef[i].partId
    if lackPartTypes[aType] then
      body:addAvatarPartModel(aId, aType)
    end
  end
end

function AvatarBodyManager:SetSkinStyle(param)
  if param and self:IsActorbodyValid(param.body) and param.styleInfo then
    if param.styleInfo.Path then
      param.body:setARTexPaht(param.styleInfo.Path)
      param.body:resetAcotorTexture()
    end
    local style = param.styleInfo.Style
    if style then
      if style.Solid and style.Solid == 1 then
        param.body:resetAcotorTexture(true)
      else
        param.body:resetAcotorTexture(false)
      end
    end
    if param.asynInterval then
    else
    end
    local style = param.styleInfo.Style
    if style then
      local reTinting = 0
      if style.Tinting == 0 then
        reTinting = 1
      else
        reTinting = 0
      end
      if reTinting == 1 then
        if style.Hue and style.Saturability and style.Brightness then
          param.body:alterAvatarPartColor((style.Hue + 1) / 2, (style.Saturability + 1) / 2, (style.Brightness + 1) / 2, 0, 0, 1)
        end
      elseif style.Hue and style.Saturability and style.Brightness and style.Acutance then
        param.body:alterBodyStyle(style.Hue, style.Saturability, style.Brightness, style.Acutance, style.Solid == 1 or false)
      end
    end
  end
end

function AvatarBodyManager:SetSkinPartColor(param)
  local function setColor(colorInfo)
    for k, v in pairs(colorInfo.color) do
      if #v == 4 then
        local partIds = self:GetBodySkinPartIds(param.body)
        
        if partIds then
          local isIn = false
          for k, value in pairs(partIds) do
            if value == colorInfo.partId then
              isIn = true
              break
            end
          end
          if isIn then
            param.body:alterAvatarPartColor(v[2], v[3], v[4], colorInfo.partType, colorInfo.partId, v[1])
          end
        end
      end
    end
  end
  
  if param and param.body and param.colorInfo then
    if param.isAsyn then
      local setIndex = 0
      while setIndex < #param.colorInfo do
        setIndex = setIndex + 1
        local aColorInfo = param.colorInfo[setIndex]
        setColor(aColorInfo)
      end
    else
      for i = 1, #param.colorInfo do
        local aColorInfo = param.colorInfo[i]
        setColor(aColorInfo)
      end
    end
  end
end

function AvatarBodyManager:SetARTexPaht(param)
  if param and self:IsActorbodyValid(param.body) and param.code and param.path and param.uin then
    if param.code == 1 or param.uin == AccountManager:getUin() and param.code ~= 2 and param.code ~= -1 then
      param.body:setARTexPaht(param.path)
      if string.find(param.path, "entity/player/player12") then
        param.body:setBodyType(3)
        self:AddDefaultSkinPart(param.body)
      else
        param.body:setBodyType(4)
        self:DelSkinPart({
          body = param.body,
          isAllEmpty = true
        })
      end
      param.body:showSkin("part1", false)
    else
      param.body:setBodyType(3)
      self:AddDefaultSkinPart(param.body)
    end
  else
    print("\229\143\130\230\149\176\232\142\183\229\143\150\229\164\177\232\180\165")
  end
end

function AvatarBodyManager:GetCurAvtarBodyModel(skinDef)
  local skin_id = 0
  skinDef = skinDef or {}
  for k, v in pairs(skinDef.skin or {}) do
    local partId = next(v.cfg or {}) and v.cfg.ModelID or v.ModelID
    if partId and AvatarDefCsv and AvatarDefCsv.get then
      local def = AvatarDefCsv:get(partId)
      if def and def.useSkinId and def.useSkinId ~= 0 then
        skin_id = def.useSkinId
        break
      end
    end
  end
  return skin_id
end
