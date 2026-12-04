local CustomAvatarCtrl = Class("CustomAvatarCtrl", ClassList.UIBaseCtrl)

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function DebugCustomAvatarLog(...)
  MiniLog("CustomAvatar_debug", ...)
end

function CustomAvatarCtrl:Create(param)
  return ClassList.CustomAvatarCtrl.new(param)
end

function CustomAvatarCtrl:Init(param)
  self.actorDefaultSkin = {
    [1] = 2,
    [4] = 3,
    [6] = 4
  }
end

function CustomAvatarCtrl:Start()
  DebugCustomAvatarLog("CustomAvatarCtrl:Start")
  self.model = self.model
  self.view = self.view
  self.rootNode = self.view.root
  local param = self.model:GetIncomingParam()
  self.define = self.model.define
  self.settingConfigTabDataList = {}
  self.model:Start()
  self.view:Start()
  self.model:InitTryOnSkinParts()
  self.view:InitActor()
end

function CustomAvatarCtrl:Refresh()
  local param = self.model:GetIncomingParam()
end

function CustomAvatarCtrl:OnUpdate(dt)
  if self.view.componentList then
    for key, component in pairs(self.view.componentList) do
      if component.OnUpdate then
        component:OnUpdate(dt)
      end
    end
  end
  self:UpdateRemainTime()
end

function CustomAvatarCtrl:StopBaseUpdate()
  if self.baseUpdate then
    GetInst("MiniUIScheduler"):unreg(self.baseUpdate)
  end
end

function CustomAvatarCtrl:onRemove()
  print("CustomAvatarCtrl:onRemove")
  self.view:ClearActorSkin()
end

function CustomAvatarCtrl:getDefaultShieldModelIDs(defPart)
  local lastPartRecord = self.model:GetCurPartRecord(defPart)
  DebugCustomAvatarLog("CustomAvatarCtrl:getDefaultShieldModelIDs lastPartRecord:", table.tostring(lastPartRecord))
  local defShieldModelIDs = {}
  if lastPartRecord then
    local lastPartDef = GetInst("ShopDataManager"):GetSkinPartDefById(lastPartRecord.ModelID)
    DebugCustomAvatarLog("CustomAvatarCtrl:getDefaultShieldModelIDs lastPartDef:", table.tostring(lastPartDef))
    local shieldTypes = loadstring("return " .. lastPartDef.ShieldID)()
    if shieldTypes then
      for index, stype in ipairs(shieldTypes) do
        if defPart ~= stype and self.actorDefaultSkin[stype] then
          table.insert(defShieldModelIDs, self.actorDefaultSkin[stype])
        end
      end
    end
  end
  DebugCustomAvatarLog("CustomAvatarCtrl:getDefaultShieldModelIDs defShieldModelIDs", unpack(defShieldModelIDs))
  return defShieldModelIDs
end

function CustomAvatarCtrl:TryOnSkinPart(partDef, ingoreAnim)
  if not partDef then
    return
  end
  local useTexture = self.model:GetARTexture()
  local isClearEmpty = false
  if useTexture then
    isClearEmpty = true
  end
  local footPrintPoint = {
    x = -80,
    y = -40,
    z = 200
  }
  self:UseSkin(2, {
    id = partDef.ModelID,
    body = self.view:GetActor(),
    actorView = self.view:GetActorView(),
    isUse = true,
    isClearEmpty = isClearEmpty,
    pointBodyId = self.define.actorView.actorId,
    footPrintPoint = footPrintPoint
  })
  self.model:HistoryCurPart(partDef.Part, partDef.Uin, partDef.ModelID)
  self.model:RecordCurPart(partDef.Part, partDef.Uin, partDef.ModelID)
  if not ingoreAnim then
    local animId = self.model.define.dress.partAnims[partDef.Part]
    if animId then
      self.view:GetActor():stopAllAnim()
      self.view:GetActor():playAnimBySeqId(animId)
      self.view:GetActor():playAnimBySeqId(self.model.define.actorView.actorAnimId)
    end
  end
end

function CustomAvatarCtrl:TakeOffSkinPart(partDef, noNeedFillDefault)
  if not partDef then
    return
  end
  self.model:SetTryOnSkinPart(false, partDef.Part, partDef.ModelID)
  self.model:RemovePart(partDef.Part)
  self:UseSkin(2, {
    type = partDef.Part,
    body = self.view:GetActor(),
    isUse = false,
    isAllEmpty = noNeedFillDefault,
    pointBodyId = self.define.actorView.actorId
  })
end

function CustomAvatarCtrl:ClearPart()
  DebugCustomAvatarLog("CustomAvatarCtrl:ClearPart")
  self.model:SetTryOnSkinPart(false, nil, nil)
  self:UseSkin(2, {
    isAllEmpty = true,
    body = self.view:GetActor(),
    isUse = false,
    pointBodyId = self.define.actorView.actorId
  })
end

function CustomAvatarCtrl:SetDefaulAvatarPart()
  DebugCustomAvatarLog("CustomAvatarCtrl:SetDefaulAvatarPart")
  self:UseSkin(2, {
    isAll = true,
    body = self.view:GetActor(),
    isUse = false,
    pointBodyId = self.define.actorView.actorId
  })
  self.model:SetARTexture(nil)
end

function CustomAvatarCtrl:GetPartDefByIndex(index)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local partDef
  if skinPartTypeDefs then
    partDef = skinPartTypeDefs[index]
  end
  return partDef
end

function CustomAvatarCtrl:UseSkin(skinType, param)
  if skinType == self.define.skinType.skin or skinType == self.define.skinType.changeSkin then
  elseif skinType == self.define.skinType.customSkinPart then
    self:UseCustomSkinPart(param)
  elseif skinType == self.define.skinType.customSkin then
  end
end

function CustomAvatarCtrl:UseCustomSkinPart(param)
  if param.isUse then
    GetInst("AvatarBodyManager"):AddSkinPart(param)
  else
    GetInst("AvatarBodyManager"):DelSkinPart(param)
  end
end

function CustomAvatarCtrl:CheckSkinPartScale()
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local scaleRatio = 1
  for k, v in pairs(tryOnSkinParts) do
    if v.Resize and tonumber(v.Resize) > 0 and scaleRatio > tonumber(v.Resize) then
      scaleRatio = v.Resize
    end
  end
  self.view:GetActor():setScale(self.define.actorView.actorScale * scaleRatio * 0.8)
end

function CustomAvatarCtrl:ChangeAvatarScale(newScale)
  self.view:SetAvatarScale(newScale)
end

function CustomAvatarCtrl:SetAvatarSize(w, h)
  self.view:SetAvatarSize(w, h)
end

function CustomAvatarCtrl:PlayDefaultAnim()
  local animId = self.define.dress.partAnims[4]
  self.view:GetActor():stopAllAnim()
  self.view:GetActor():playAnimBySeqId(animId)
  self.view:GetActor():playAnimBySeqId(self.define.actorView.actorAnimId)
end

function CustomAvatarCtrl:SetARTexture(texture)
  local seatID = texture and texture.seatid
  if not seatID then
    return
  end
  local uin = AccountManager:getUin()
  local code, texPath
  local texInfo = GetInst("ShopService"):GetTextureInfo(uin, seatID)
  local checked = -1
  if texInfo then
    checked = GetInst("ShopService"):GetARTexCheckResult(texInfo, texture.Path)
  end
  local body = self.view:GetActor()
  if checked == -1 then
    code = 1
    texPath = texture and texture.Path
  else
    code, texPath = GetInst("ShopService"):VerifyARTexture(uin, texture.seatid or seatID, nil, function()
      print("CustomAvatarCtrl:SetARTexture VerifyARTexture back:", texture.Path)
      body:setARTexPaht(texture.Path)
      body:resetAcotorTexture(false)
      self.model:SetARTexture(texture.Path)
    end)
  end
  body:setARTexPaht(texture.Path)
  body:resetAcotorTexture(false)
  body:showSkin("part1", false)
  self.model:SetARTexture(texture.Path)
end

function CustomAvatarCtrl:RegisterUIEvents()
  DebugCustomAvatarLog("CustomAvatarCtrl:RegisterUIEvents")
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  local widgets = self.view.widgets
end
