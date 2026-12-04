local NewPlayerCenterWardrobeCtrl = Class("NewPlayerCenterWardrobeCtrl", ClassList.UIBaseCtrl)

function NewPlayerCenterWardrobeCtrl:Create(param)
  return ClassList.NewPlayerCenterWardrobeCtrl.new(param)
end

function NewPlayerCenterWardrobeCtrl:Init(param)
  self.define.actorView = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      0,
      -100
    },
    actorScale1 = 1.5,
    actorPosition1 = {
      0,
      0,
      -250
    },
    actorScale2 = 1,
    actorScale3 = 1.7,
    actorScale4 = 1.2,
    actorId = 97,
    actorAnimType = 3,
    actorBodyType = 3,
    actorDefaultSkin = {
      {partId = 2, partType = 1},
      {partId = 3, partType = 4},
      {partId = 4, partType = 6}
    },
    actorRotateAngle = -25,
    actorAnimId = 100100,
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360
  }
  self.define.dress = {
    partTypes = {
      {
        index = 1,
        partType = 10,
        nameID = 3126,
        icon = "icon_custom_dressup.png"
      },
      {
        index = 2,
        partType = 1,
        nameID = 9235,
        icon = "icon_custom_head.png"
      },
      {
        index = 3,
        partType = 2,
        nameID = 9236,
        icon = "icon_custom_Expression.png"
      },
      {
        index = 4,
        partType = 3,
        nameID = 9237,
        icon = "icon_custom_mask.png"
      },
      {
        index = 5,
        partType = 4,
        nameID = 9238,
        icon = "icon_custom_cloth.png"
      },
      {
        index = 6,
        partType = 5,
        nameID = 9278,
        icon = "icon_custom_hands.png"
      },
      {
        index = 7,
        partType = 6,
        nameID = 9239,
        icon = "icon_custom_pants.png"
      },
      {
        index = 8,
        partType = 7,
        nameID = 9240,
        icon = "icon_custom_shoes.png"
      },
      {
        index = 9,
        partType = 8,
        nameID = 9241,
        icon = "icon_custom_back.png"
      },
      {
        index = 10,
        partType = 9,
        nameID = 9279,
        icon = "icon_custom_foot.png"
      }
    },
    partAnims = {
      100401,
      nil,
      nil,
      100402,
      100403,
      100404,
      nil,
      100405,
      nil
    },
    offsetX = -15,
    offsetY = 12,
    tabHeight = 68
  }
  self.define.skinPartType = {
    head = 1,
    face = 2,
    mask = 3,
    coat = 4,
    glove = 5,
    pants = 6,
    shoes = 7,
    back = 8,
    footprint = 9,
    skin = 10
  }
  self.define.partListView = {
    width = 470,
    height = 576,
    cellCountOfRow = 3,
    startOffsetX = 22,
    offsetX = 16,
    offsetY = 16,
    cellWidth = 132,
    cellHeight = 132
  }
  self.define.skinListView = {
    width = 470,
    height = 576,
    cellCountOfRow = 3,
    cellWidth = 136,
    cellHeight = 178,
    startOffsetX = 15,
    offsetX = 16,
    offsetY = 16
  }
  self.define.part = {
    iconPath = "ui/roleicons/avatar_icon1000_%s.png",
    defaultIconPath = "ui/roleicons/sdjm_bd07_no.png",
    sortBase1 = 1000000,
    sortBase2 = 10000,
    sortBase3 = 100,
    sortBase4 = 1
  }
  self.define.LastSelectIndex = 0
  self.define.CurSelectIndex = 0
  self.define.showAvatar = false
  self.define.curSkinDef = nil
  self.define.useSkinSuccess = 615
  self.define.useSkinFailed = 3865
  self.define.saveFail = 3941
  self.define.seatFull = 9183
  self.define.defaultName = 9255
  self.define.saveSuccess = 3940
  self.define.exhibition = {
    offsetX = 12,
    itemWidth = 12,
    showIndex = 1
  }
end

function NewPlayerCenterWardrobeCtrl:Start()
end

function NewPlayerCenterWardrobeCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  if param and param.paras then
    self.define.exhibition.showIndex = param.paras.index or 1
  end
  self.model:OrganizeSkinPartData()
  self.model:InitTryOnSkinParts()
  self.view:InitShowActor()
  self:OrganizexhibitionData()
  local data = self.model:GetAllSkinPartDefs()
  self.view:initPartTypeTab(data)
  self:ChangePartType(self.define.dress.partTypes[1].partType)
  local exhibitionData = self.model:GetExhibition()
  self.view:ShowExhibition(exhibitionData)
  self.view:ShowCurActor(exhibitionData)
  print("merci info ", exhibitionData)
end

function NewPlayerCenterWardrobeCtrl:OrganizexhibitionData()
  local info = AccountManager:query_personal_show_list()
  local exhibitionData = {}
  exhibitionData[1] = {}
  if type(info) == "table" then
    local index = 1
    for k, value in ipairs(info) do
      index = index + 1
      exhibitionData[index] = value
    end
  end
  self.model:SetExhibition(exhibitionData)
end

function NewPlayerCenterWardrobeCtrl:Reset()
  self:ClearCache()
end

function NewPlayerCenterWardrobeCtrl:ClearCache()
  self.define.curSkinDef = nil
  self.define.LastSelectIndex = 0
  self.define.CurSelectIndex = 0
  self.define.exhibition.showIndex = 1
  self.define.showAvatar = false
  self.model:SetCurPartType(self.define.dress.partTypes[1].partType)
  self.model:SetCurPartIndex(0)
  self.model:ClearTryOnSkinParts()
  self.view:ClearAllActor()
end

function NewPlayerCenterWardrobeCtrl:ChangePartType(partType)
  self.define.LastSelectIndex = 0
  self.define.CurSelectIndex = 0
  self.define.curSkinDef = nil
  self.model:SetCurPartType(partType)
  local index = self:PartTypeToTypeIndex(partType)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  self.view:UpdatePartTypeTab(index, skinPartTypeDefs)
  if curPartType == self.define.skinPartType.skin or curPartType == self.define.skinPartType.avatar then
    self.define.showAvatar = false
    self.view:ShowListView(true)
    self.view:UpdateSkinListView()
  else
    self.view:ShowListView(false)
    self.view:UpdatePartListView()
  end
end

function NewPlayerCenterWardrobeCtrl:PartTypeBtnClicked()
  local index = this:GetClientID()
  local partType = self:PartTypeIndexToType(index)
  local curPartType = self.model:GetCurPartType()
  if partType ~= curPartType then
    self:ChangePartType(partType)
  end
end

function NewPlayerCenterWardrobeCtrl:PartTypeIndexToType(index)
  local partTypesDef = self.define.dress.partTypes
  return partTypesDef[index].partType
end

function NewPlayerCenterWardrobeCtrl:PartTypeToTypeIndex(partType)
  local partTypesDef = self.define.dress.partTypes
  for i = 1, #partTypesDef do
    local aPartTypeDef = partTypesDef[i]
    if aPartTypeDef.partType == partType then
      return aPartTypeDef.index
    end
  end
end

function NewPlayerCenterWardrobeCtrl:RotateBtnMouseDown()
  self.actorViewAngle = self.view:GetActorView():getRotateAngle()
end

function NewPlayerCenterWardrobeCtrl:RotateBtnMouseMove()
  local posX = self.view:GetActorView():getActorPosX()
  local posY = self.view:GetActorView():getActorPosY()
  local def = self.define.actorView
  if arg1 > posX - def.actorComparePos1 and arg1 < posX + def.actorComparePos1 and arg2 > posY - def.actorComparePos2 and arg2 < posY + def.actorComparePos3 then
    local angle = arg1 - arg3
    if angle > def.actorCompareAngle then
      angle = angle - def.actorCompareAngle
    end
    if angle < -def.actorCompareAngle then
      angle = angle + def.actorCompareAngle
    end
    angle = angle + self.actorViewAngle
    self.view:GetActorView():setRotateAngle(angle)
  end
end

function NewPlayerCenterWardrobeCtrl:GetPartDefByIndex(index)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local partDef
  if skinPartTypeDefs then
    partDef = skinPartTypeDefs[index]
  end
  return partDef
end

function NewPlayerCenterWardrobeCtrl:PartSortTypeBtnClicked()
  local sortType = this:GetClientID()
  local curSortType = self.model:GetCurPartSortType()
  if sortType ~= curSortType then
    self.view:UpdatePartListView()
  end
end

function NewPlayerCenterWardrobeCtrl:UpdatePartCell(index)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  return self.view:UpdatePartCell(index, skinPartTypeDefs)
end

function NewPlayerCenterWardrobeCtrl:GetPartCellCount()
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  return #skinPartTypeDefs
end

function NewPlayerCenterWardrobeCtrl:GetPartCellSize(index)
  local def = self.define.partListView
  local cellIndex = math.mod(index, def.cellCountOfRow)
  local startX = def.startOffsetX + (def.cellWidth + def.offsetX) * cellIndex
  return startX, def.offsetY, def.cellWidth, def.cellHeight
end

function NewPlayerCenterWardrobeCtrl:PartBtnClicked()
  local index = this:GetClientUserData(0)
  if index == self.define.CurSelectIndex then
    return
  end
  self.define.LastSelectIndex = self.define.CurSelectIndex
  self.define.CurSelectIndex = index
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  self.model:SetTryOnSkinPart(curPartType, skinPartTypeDefs[index])
  local exhibitionData = self.model:GetExhibition()
  self.view:UpdateCellPartStatus(this, skinPartTypeDefs[index], curPartType, exhibitionData)
end

function NewPlayerCenterWardrobeCtrl:UpdateSkinCell(index)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  return self.view:UpdateSkinCell(index, skinPartTypeDefs)
end

function NewPlayerCenterWardrobeCtrl:GetSkinCellCount()
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  return #skinPartTypeDefs
end

function NewPlayerCenterWardrobeCtrl:GetSkinCellSize(index)
  local def = self.define.skinListView
  local cellIndex = math.mod(index, def.cellCountOfRow)
  local startX = def.startOffsetX + (def.cellWidth + def.offsetX) * cellIndex
  return startX, def.offsetY, def.cellWidth, def.cellHeight
end

function NewPlayerCenterWardrobeCtrl:SkinBtnClicked()
  local index = this:GetClientUserData(0)
  if index == self.define.CurSelectIndex then
    return
  end
  self.define.LastSelectIndex = self.define.CurSelectIndex
  self.define.CurSelectIndex = index
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  self.define.curSkinDef = skinPartTypeDefs[index]
  local exhibitionData = self.model:GetExhibition()
  self.view:UpdateCellSkinStatus(this, skinPartTypeDefs[index], curPartType, exhibitionData)
end

function NewPlayerCenterWardrobeCtrl:SaveBtnClicked()
  local curPartType = self.model:GetCurPartType()
  if curPartType == self.define.skinPartType.skin or curPartType == self.define.skinPartType.avatar then
    self:SaveSkin()
  else
    self:SaveCustom()
  end
end

function NewPlayerCenterWardrobeCtrl:SaveSkin()
  local skinDef = self.define.curSkinDef
  
  local function use(skinDef, skinId)
    if ClientCurGame and ClientCurGame:isInGame() then
      local model = AccountManager:getRoleModel()
      local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), skinId)
      local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
      if player then
        CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob())
      end
      UpdataActionShow()
    end
    ShowGameTipsWithoutFilter(GetS(self.define.useSkinSuccess, skinDef.Name))
    self.view:HideSaveBtn()
    local seatIndex = self.define.exhibition.showIndex - 1
    local showcode = AccountManager:personal_show_set(seatIndex, 1, skinId)
    print("merci showcode ", showcode)
    if showcode == ErrorCode.OK then
      self:OrganizexhibitionData()
    end
    GetInst("ShopDataManager"):InitPlayerUsingSeatInfo()
    if GetInst("ShopDataManager"):GetPreSkinOrgSkin(skinDef.ID) then
      if skinId == 0 then
        GetInst("ShopService"):UseChangeSkinHeadFrame(1)
      elseif skinDef.HeadFrames then
        GetInst("ShopService"):UseChangeSkinHeadFrame(skinDef.HeadFrames)
      end
    else
      self:ResetHeadIcon()
    end
    if t_ExhibitionModelView and t_ExhibitionModelView.Refresh then
      t_ExhibitionModelView:Refresh()
    end
  end
  
  if AccountManager:useRoleSkinModel(skinDef.ID) then
    use(skinDef, skinDef.ID)
  else
    ShowGameTips(GetS(self.define.useSkinFailed))
  end
end

function NewPlayerCenterWardrobeCtrl:SaveCustom()
  local useNum, openNum, maxNum = GetInst("ShopDataManager"):GetSkinSeatNum(1)
  if openNum <= useNum then
    ShowGameTips(GetS(self.define.seatFull))
  else
    local seatId = GetInst("ShopDataManager"):FindEmptySeatId(1)
    local code, seatInfo = AccountManager:avatar_seat_info(seatId)
    if code == ErrorCode.OK then
      seatInfo.scale = 1
      seatInfo.name = GetS(self.define.defaultName)
      seatInfo.seatid = seatId
      local tryOnSkinParts = self.model:GetTryOnSkinParts()
      for k, v in pairs(tryOnSkinParts) do
        if v.Part > 0 and 0 < v.ModelID then
          local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(v.ModelID)
          if partDef then
            seatInfo.skin[v.Part] = {
              cfg = partDef,
              skin = partDef.serverData
            }
          end
        end
      end
      local saveCode = AccountManager:avatar_seat_save(seatId, seatInfo)
      if saveCode == ErrorCode.OK then
        ShowGameTips(GetS(self.define.saveSuccess))
        local code = AccountManager:avatar_seat_use(seatId)
        if code == ErrorCode.OK then
          local seatIndex = self.define.exhibition.showIndex - 1
          local showcode = AccountManager:personal_show_set(seatIndex, 2, seatId)
          if showcode == ErrorCode.OK then
            self:OrganizexhibitionData()
          end
          self.model:ClearTryOnSkinParts()
          self.view:HideSaveBtn()
          GetInst("ShopDataManager"):SaveSkinSeatInfo(seatId, seatInfo)
          self:ResetAvatarHeadIcon(seatInfo)
          if ClientCurGame and ClientCurGame:isInGame() then
            local model = AccountManager:getRoleModel()
            local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), 0)
            local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
            if player then
              CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob(), seatId + "")
            end
          end
        end
      else
        ShowGameTips(GetS(self.define.saveFail))
      end
    end
  end
end

function NewPlayerCenterWardrobeCtrl:ResetHeadIcon()
  local headPath = getkv("head_pic_cache")
  if headPath and 0 < #headPath and gFunc_isStdioFileExist(headPath) then
    SetMiniLobbyRoleInfoIcon(headPath)
    HeadCtrl:UseNewHead(1, headPath)
    PEC_GetPlayerProfileByUin(AccountManager:getUin())
  else
    local index = GetHeadIconIndex()
    SetMiniLobbyRoleInfoIcon("ui/roleicons/" .. index .. ".png")
    ns_playercenter.headIndexFile = "ui/roleicons/" .. index .. ".png"
    t_exhibition.playerinfo.headIndexFile = "ui/roleicons/" .. index .. ".png"
    HeadCtrl:UseNewHead(1, "ui/roleicons/" .. index .. ".png")
    PEC_GetPlayerProfileByUin(AccountManager:getUin())
  end
end

function NewPlayerCenterWardrobeCtrl:ResetAvatarHeadIcon(seatInfo)
  HeadCtrl:UseNewHead(2, seatInfo)
  PEC_GetPlayerProfileByUin(AccountManager:getUin())
end

function NewPlayerCenterWardrobeCtrl:LeftBtnClick()
  if self.define.exhibition.showIndex <= 1 then
    return
  end
  self.define.exhibition.showIndex = self.define.exhibition.showIndex - 1
  self:UpdateActorAndSaveBtnStatus()
end

function NewPlayerCenterWardrobeCtrl:RightBtnClick()
  local allcount = self.model:GetExhibitionCount()
  if allcount <= self.define.exhibition.showIndex then
    return
  end
  self.define.exhibition.showIndex = self.define.exhibition.showIndex + 1
  self:UpdateActorAndSaveBtnStatus()
end

function NewPlayerCenterWardrobeCtrl:UpdateActorAndSaveBtnStatus()
  local exhibitionData = self.model:GetExhibition()
  self.view:ShowExhibition(exhibitionData)
  local curPartType = self.model:GetCurPartType()
  self.define.curSkinDef = nil
  self.define.LastSelectIndex = 0
  self.define.CurSelectIndex = 0
  if curPartType == self.define.skinPartType.skin or curPartType == self.define.skinPartType.avatar then
    self.define.showAvatar = false
    self.view:UpdateSkinListView()
  else
    self.view:UpdatePartListView()
  end
  self.view:ShowCurActor(exhibitionData)
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  if self.define.CurSelectIndex ~= 0 then
    self.view:ShowSaveBtn(skinPartTypeDefs[self.define.CurSelectIndex], curPartType, exhibitionData, self.define.exhibition.showIndex)
  end
end
