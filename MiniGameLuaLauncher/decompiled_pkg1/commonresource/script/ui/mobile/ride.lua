local Ride_Equips_Max_Num = 40
local Ride_Skill_Max_Num = 4
local curShowRideOrPetIndex = 1

function IsRideEquip(index)
  local type = ClientBackpack:getGridToolType(index)
  if type == 19 or type == 20 then
    return true
  end
  return false
end

function RideSkillBtnTemplate_OnClidk()
  local id = this:GetClientID()
  if id == 1 then
    local time = math.ceil(OpenedContainerMob:getHorseCanAgeTick() / 20)
    if 0 < time then
      local h = math.floor(time / 3600)
      local remian = time - h * 3600
      local m = math.floor(remian / 60)
      local s = remian - 60 * m
      local text = ""
      if 0 < h then
        text = h .. GetS(558)
      end
      if 0 < m then
        text = text .. m .. GetS(437)
      end
      if 0 < s then
        text = text .. s .. GetS(559)
      end
      ShowGameTipsWithoutFilter(GetS(560) .. ":" .. text, 3)
    else
      CurMainPlayer:accountHorseEgg()
    end
  else
    getglobal("RideFrameSkillTips"):SetPoint("bottomleft", this:GetName(), "topleft", 0, -5)
    UpdateRideFrameSkillTips(id)
  end
end

function RideSkillBtnTemplate_OnMouseUp()
end

function RideSkillBtnTemplate_OnMouseDownUpdate()
end

function RideFrameCloseBtn_OnClick()
  getglobal("RideFrame"):Hide()
end

function RideFrame_CurEquip1_OnClick()
  local grid_index = this:GetClientID()
  local itemId = ClientBackpack:getGridItem(grid_index)
  if itemId == 0 then
    return
  end
  if GetClientInfo():isPC() then
    RideFrameEquipPlace(grid_index)
  else
    SetMTipsInfo(grid_index, this:GetName(), false)
    SetRideFrameBoxTexture(this:GetName())
  end
end

function RideFrame_CurEquip2_OnClick()
  local grid_index = this:GetClientID()
  local itemId = ClientBackpack:getGridItem(grid_index)
  if itemId == 0 then
    return
  end
  if GetClientInfo():isPC() then
    RideFrameEquipPlace(grid_index)
  else
    SetMTipsInfo(grid_index, this:GetName(), false)
    SetRideFrameBoxTexture(this:GetName())
  end
end

function RideFrame_OnLoad()
  RideFrame_AddGameEvent()
  for i = 1, Ride_Equips_Max_Num do
    local item = getglobal("EquipRideBoxItem" .. i)
    item:SetPoint("left", "EquipRideBoxPlane", "left", (i - 1) * 85, 0)
  end
end

function RideFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    RideFrame_OnEvent()
  end)
end

function RideFrame_OnEvent()
  if arg1 == "GE_BACKPACK_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local grid_index = ge.body.backpack.grid_index
    if grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 2000 then
      RideFrameUpdateOneGrid(grid_index)
    elseif grid_index >= HORSE_EQUIP_INDEX and grid_index < HORSE_EQUIP_INDEX + 1000 then
      UpdateRideCurEuqipOneGrid(grid_index)
    end
  end
end

function RideFrame_OnShow()
  HideAllFrame("RideFrame", true)
  InitRideEquips()
  InitRideInfo()
  if not getglobal("RideFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
end

function RideFrame_OnHide()
  ShowMainFrame()
  local mItemTipsFrame = getglobal("MItemTipsFrame")
  if mItemTipsFrame:IsShown() then
    mItemTipsFrame:Hide()
  end
  if not getglobal("RideFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  if OpenedContainerMob ~= nil then
    OpenedContainerMob:detachUIModelView()
  end
  CurMainPlayer:closeContainer()
  getglobal("RideFrameSkillTips"):Hide()
  if not getglobal("RideFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function InitRideInfo()
  if OpenedContainerMob ~= nil then
    local name = OpenedContainerMob:getDef().Name
    getglobal("RideFrameInfoName"):SetText(name)
    local hp = math.ceil(OpenedContainerMob:getMobAttrib():getHP())
    local maxhp = OpenedContainerMob:getMobAttrib():getMaxHP()
    getglobal("RideFrameInfoHpFont"):SetText(hp .. "/" .. maxhp)
    local speed = OpenedContainerMob:getRiddenLandSpeed()
    getglobal("RideFrameInfoSpeed"):SetText(speed)
    local jumpHeight = OpenedContainerMob:getMaxJumpHeight()
    getglobal("RideFrameInfoJump"):SetText(jumpHeight)
    local modelView = getglobal("RideFrameInfoView")
    OpenedContainerMob:attachUIModelView(modelView)
    local actorBody = OpenedContainerMob:getUIViewBody()
    if actorBody ~= nil then
      local houseUIScale = OpenedContainerMob:getHorseDef().UIScale
      actorBody:setRealScale(houseUIScale)
    end
    if OpenedContainerMob:getHorseDef().ID == 4666 then
      modelView:setActorPosition(0, -30, 0)
    end
    modelView:setRotateAngle(30)
    local t_SkillList = {
      0,
      0,
      0,
      0
    }
    t_SkillList[1], t_SkillList[2], t_SkillList[3], t_SkillList[4] = OpenedContainerMob:getHorseSkillList(t_SkillList[1], t_SkillList[2], t_SkillList[3], t_SkillList[4])
    local skillIdx = 0
    for i = 1, #t_SkillList do
      if 0 < t_SkillList[i] then
        skillIdx = skillIdx + 1
        local skill = getglobal("RideFrameSkill" .. skillIdx)
        if skillIdx == 1 then
          if #t_SkillList == 4 then
            skill:SetPoint("left", "RideFrameSkill", "left", -20, 0)
          else
            skill:SetPoint("left", "RideFrameSkill", "left", 0, 0)
          end
        elseif #t_SkillList == 4 then
          skill:SetPoint("left", "RideFrameSkill" .. skillIdx - 1, "right", 20, 0)
        else
          skill:SetPoint("left", "RideFrameSkill" .. skillIdx - 1, "right", 0, 0)
        end
        local normal = getglobal(skill:GetName() .. "Normal")
        local pushedBG = getglobal(skill:GetName() .. "PushedBG")
        skill:Show()
        skill:SetClientID(t_SkillList[i])
        local horseAbilityDef = DefMgr:getHorseAbilityDef(t_SkillList[i])
        if horseAbilityDef ~= nil then
          normal:SetTexture("ui/rideskillicons/" .. horseAbilityDef.Icon .. ".png")
          pushedBG:SetTexture("ui/rideskillicons/" .. horseAbilityDef.Icon .. ".png")
        end
      end
    end
    for i = 1, Ride_Skill_Max_Num do
      local skill = getglobal("RideFrameSkill" .. i)
      if i > skillIdx then
        skill:Hide()
      end
    end
  end
end

function InitRideEquips()
  getglobal("EquipRideBox"):resetOffsetPos()
  local t_RideEquipsGridIndex = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = i + BACKPACK_START_INDEX - 1
    if IsRideEquip(grid_index) then
      table.insert(t_RideEquipsGridIndex, grid_index)
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = i + ClientBackpack:getShortcutStartIndex() - 1
    if IsRideEquip(grid_index) then
      table.insert(t_RideEquipsGridIndex, grid_index)
    end
  end
  for i = 1, Ride_Equips_Max_Num do
    local btn = getglobal("EquipRideBoxItem" .. i)
    local icon = getglobal("EquipRideBoxItem" .. i .. "Icon")
    local num = getglobal("EquipRideBoxItem" .. i .. "Count")
    local durbkg = getglobal("EquipRideBoxItem" .. i .. "DurBkg")
    local durbar = getglobal("EquipRideBoxItem" .. i .. "Duration")
    if i <= #t_RideEquipsGridIndex then
      local grid_index = t_RideEquipsGridIndex[i]
      btn:SetClientID(grid_index + 1)
      UpdateGridContent(icon, num, durbkg, durbar, grid_index)
    else
      icon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
      num:SetText("")
      btn:SetClientID(0)
      durbar:Hide()
      durbkg:Hide()
    end
  end
  local plane = getglobal("EquipRideBoxPlane")
  local showRideEquipItemNum = 6
  if #t_RideEquipsGridIndex <= 6 then
    plane:SetSize(503, 81)
  else
    showRideEquipItemNum = #t_RideEquipsGridIndex
    plane:SetSize((showRideEquipItemNum - 6) * 85 + 503, 81)
  end
  for i = 1, Ride_Equips_Max_Num do
    local btn = getglobal("EquipRideBoxItem" .. i)
    if showRideEquipItemNum >= i then
      btn:Show()
    else
      btn:Hide()
    end
  end
  for i = 1, 2 do
    if i == 2 then
      if OpenedContainerMob and OpenedContainerMob:armorSlotOpen() then
        getglobal("RideFrameCurEquip" .. i):Show()
      else
        getglobal("RideFrameCurEquip" .. i):Hide()
      end
    end
    local grid_index = HORSE_EQUIP_INDEX + i - 1
    local iconbtn = getglobal("RideFrameCurEquip" .. i .. "Icon")
    local numtext = getglobal("RideFrameCurEquip" .. i .. "Count")
    local durbkg = getglobal("RideFrameCurEquip" .. i .. "DurBkg")
    local durbar = getglobal("RideFrameCurEquip" .. i .. "Duration")
    UpdateGridContent(iconbtn, numtext, durbar, durbkg, grid_index)
  end
end

function RideFrameUpdateOneGrid(grid_index)
  for i = 1, Ride_Equips_Max_Num do
    local btn = getglobal("EquipRideBoxItem" .. i)
    if btn:GetClientID() == grid_index + 1 then
      local icon = getglobal("EquipRideBoxItem" .. i .. "Icon")
      local num = getglobal("EquipRideBoxItem" .. i .. "Count")
      local durbkg = getglobal("EquipRideBoxItem" .. i .. "DurBkg")
      local durbar = getglobal("EquipRideBoxItem" .. i .. "Duration")
      if IsRideEquip(grid_index) then
        UpdateGridContent(icon, num, durbkg, durbar, grid_index)
      else
        icon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
        num:SetText("")
        btn:SetClientID(0)
        durbar:Hide()
        durbkg:Hide()
      end
      return
    end
  end
  for i = 1, Ride_Equips_Max_Num do
    local btn = getglobal("EquipRideBoxItem" .. i)
    if 1 > btn:GetClientID() then
      local icon = getglobal("EquipRideBoxItem" .. i .. "Icon")
      local num = getglobal("EquipRideBoxItem" .. i .. "Count")
      local durbkg = getglobal("EquipRideBoxItem" .. i .. "DurBkg")
      local durbar = getglobal("EquipRideBoxItem" .. i .. "Duration")
      btn:SetClientID(grid_index + 1)
      UpdateGridContent(icon, num, durbkg, durbar, grid_index)
      return
    end
  end
end

function UpdateRideCurEuqipOneGrid(grid_index)
  local n = grid_index + 1 - HORSE_EQUIP_INDEX
  local iconbtn = getglobal("RideFrameCurEquip" .. n .. "Icon")
  local numtext = getglobal("RideFrameCurEquip" .. n .. "Count")
  local durbkg = getglobal("RideFrameCurEquip" .. n .. "DurBkg")
  local durbar = getglobal("RideFrameCurEquip" .. n .. "Duration")
  if iconbtn then
    UpdateGridContent(iconbtn, numtext, durbkg, durbar, grid_index)
  end
end

function SetRideFrameBoxTexture(btnName)
  for i = 1, Ride_Equips_Max_Num do
    local boxTexture = getglobal("EquipRideBoxItem" .. i .. "BoxTexture")
    boxTexture:Hide()
  end
  for i = 1, 2 do
    local boxTexture = getglobal("RideFrameCurEquip" .. i .. "BoxTexture")
    boxTexture:Hide()
  end
  if btnName ~= nil then
    local boxTexture = getglobal(btnName .. "BoxTexture")
    boxTexture:Show()
  end
end

function EquipRideBoxItemPlace(grid_index)
  local type = ClientBackpack:getGridToolType(grid_index)
  local rideEquipIndex = 0
  if type == 19 or type == 20 then
    rideEquipIndex = HORSE_EQUIP_INDEX + type - 19
  end
  if 0 < rideEquipIndex then
    CurMainPlayer:swapItem(grid_index, rideEquipIndex)
    SetRideFrameBoxTexture(nil)
  end
end

function RideFrameEquipPlace(grid_index)
  local togrid_index = GetPackFrameFristNullGridIndex()
  if togrid_index ~= -1 then
    CurMainPlayer:swapItem(grid_index, togrid_index)
    SetRideFrameBoxTexture(nil)
  end
end

function UpdateRideFrameSkillTips(skillId)
  local horseAbilityDef = DefMgr:getHorseAbilityDef(skillId)
  if horseAbilityDef ~= nil then
    getglobal("RideFrameSkillTipsName"):SetText(horseAbilityDef.Name)
    getglobal("RideFrameSkillTipsDesc"):SetText(horseAbilityDef.Desc, 255, 255, 255)
    local lines = getglobal("RideFrameSkillTipsDesc"):GetTextLines()
    getglobal("RideFrameSkillTipsDesc"):resizeRichHeight(lines * 32)
    getglobal("RideFrameSkillTips"):SetSize(440, 65 + lines * 31)
    getglobal("RideFrameSkillTips"):Show()
  end
end

function RideFrameRideSkillTips_OnClick()
  getglobal("RideFrameSkillTips"):Hide()
end

function RideFrameInfoRotateView_OnMouseDown()
  InitModelViewAngle = getglobal("RideFrameInfoView"):getRotateAngle()
end

function RideFrameInfoRotateView_OnMouseMove()
  local angle = (arg1 - arg3) * 1
  if 360 < angle then
    angle = angle - 360
  end
  if angle < -360 then
    angle = angle + 360
  end
  angle = angle + InitModelViewAngle
  getglobal("RideFrameInfoView"):setRotateAngle(angle)
end

local Acc_Ride_Max = 128

function AccRideCallFrameCloseBtn_OnClick()
  getglobal("AccRideCallFrame"):Hide()
  Homeland_StandReportSingleEvent("CALL", "Close", "click", {})
end

function AccRideCallFrame_OnLoad()
  for i = 1, Acc_Ride_Max do
    local accRideCall = getglobal("AccRideCall" .. i)
    if i == 1 then
      accRideCall:SetPoint("left", "AccRideCallBoxPlane", "left", 30, 0)
    else
      accRideCall:SetPoint("left", "AccRideCallBoxPlane", "left", (i - 1) * 154 + 30, 0)
    end
  end
  this:setUpdateTime(1)
end

function AccRideCallFrame_OnUpdate()
  for i = 1, Acc_Ride_Max do
    local rideCall = getglobal("AccRideCall" .. i)
    local head = getglobal(rideCall:GetName() .. "Head")
    if rideCall:IsShown() and head:IsGray() and CurMainPlayer:getAccountHorseLiveAge(rideCall:GetClientID()) >= 0 then
      head:SetGray(false)
    end
  end
end

local t_CanSummonPetInfo = {}

function AccRideCallFrame_OnShow()
  Homeland_StandReportSingleEvent("CALL", "-", "view", {})
  Homeland_StandReportSingleEvent("CALL", "Close", "view", {})
  InitCanSummonPetInfo()
  ClientCurGame:setOperateUI(true)
  HideAllFrame("AccRideCallFrame", false)
  UpdateAccRideCall()
  if IsEnableHomeLand and IsEnableHomeLand() then
    local petNum = table.getn(t_CanSummonPetInfo)
    local rideNum = AccountManager:getAccountData():getHorseNum()
    if AccountManager:getAccountData().getHorseRealNum then
      rideNum = AccountManager:getAccountData():getHorseRealNum()
    end
    local allhorse, isnew = GetAllHorse()
    local horsenum = 0
    if isnew then
      for k, v in pairs(allhorse) do
        horsenum = horsenum + 1
      end
    else
      horsenum = AccountManager:getAccountData():getHorseRealNum()
    end
    rideNum = horsenum
    if rideNum == 0 or petNum == 0 then
      getglobal("AccRideCallFrameChenDi"):SetPoint("top", "AccRideCallFrameBkg", "bottom", 0, -240)
      if rideNum == 0 then
        AccRideFrame_ShowRideOrPet(2)
      end
      if petNum == 0 then
        AccRideFrame_ShowRideOrPet(1)
      end
    else
      getglobal("AccRideCallFrameChenDi"):SetPoint("top", "AccRideCallFrameBkg", "bottom", 0, -240)
      Homeland_StandReportSingleEvent("CALL", "MountPage", "view", {})
      Homeland_StandReportSingleEvent("CALL", "PetPage", "view", {})
    end
  else
    AccRideFrame_ShowRideOrPet(1)
    getglobal("AccRideCallFrameChenDi"):SetPoint("top", "AccRideCallFrameBkg", "bottom", 0, -240)
  end
  AccRideFrame_RideBtnOnClick()
end

function AccRideCallFrame_OnHide()
  ClientCurGame:setOperateUI(false)
  ShowHomeMainUI()
  GetInst("UGCCommon"):AfterHideAllUI()
end

function isShapeShiftHorse(horseId)
  local horseDef = DefMgr:getHorseDef(horseId)
  if horseDef and horseDef.HorseType == 1 then
    return true
  end
  return false
end

function UpdateAccRideCall()
  getglobal("AccRideCallBox"):resetOffsetPos()
  local num = AccountManager:getAccountData():getHorseNum()
  if AccountManager:getAccountData().getHorseRealNum then
    num = AccountManager:getAccountData():getHorseRealNum()
  end
  local horsetab, isnew = GetAllHorse()
  local rRideHorseTagList = GetAllHorseQua()
  local selectLevels = getkv("player_mounts_select") or {}
  local index = 1
  if not isnew then
    for i = 1, 50 do
      if i <= num then
        local accHorse = AccountManager:getAccountData():getHorse(i - 1)
        if not isShapeShiftHorse(accHorse.horseId) and accHorse.horseId > 0 and index <= Acc_Ride_Max then
          local rideCall = getglobal("AccRideCall" .. index)
          rideCall:Show()
          local head = getglobal(rideCall:GetName() .. "Head")
          local tagBkg = getglobal(rideCall:GetName() .. "TagBkg")
          local tag = getglobal(rideCall:GetName() .. "Tag")
          local name = getglobal(rideCall:GetName() .. "Name")
          local quaBg = getglobal(rideCall:GetName() .. "QuaBg")
          local qua = getglobal(rideCall:GetName() .. "Qua")
          local level = selectLevels[accHorse.horseId] or accHorse.level
          local realId = accHorse.horseId + level
          local storeHorseDef = DefMgr:getStoreHorseByID(realId)
          local monsterDef = MonsterCsv:get(realId)
          if storeHorseDef ~= nil and monsterDef ~= nil then
            head:SetTexture("ui/rideicons/" .. storeHorseDef.HeadID .. ".png")
            name:SetText(monsterDef.Name)
            if 0 > CurMainPlayer:getAccountHorseLiveAge(realId) then
              head:SetGray(true)
              tagBkg:SetGray(true)
              tag:SetText(GetS(3505))
            else
              head:SetGray(false)
              tagBkg:SetGray(false)
              tag:SetText(GetS(3506))
            end
            local HorseTag = storeHorseDef.HorseTag or nil
            UpdateHorseQua(quaBg, qua, realId, rRideHorseTagList, HorseTag)
          end
          rideCall:SetClientID(realId)
          index = index + 1
        end
      end
    end
  else
    for k, v in pairs(horsetab) do
      local key = v.RiderID
      local value = v.RiderLevel
      if not isShapeShiftHorse(key) and 0 < key and index <= Acc_Ride_Max then
        local rideCall = getglobal("AccRideCall" .. index)
        rideCall:Show()
        local head = getglobal(rideCall:GetName() .. "Head")
        local tagBkg = getglobal(rideCall:GetName() .. "TagBkg")
        local tag = getglobal(rideCall:GetName() .. "Tag")
        local name = getglobal(rideCall:GetName() .. "Name")
        local quaBg = getglobal(rideCall:GetName() .. "QuaBg")
        local qua = getglobal(rideCall:GetName() .. "Qua")
        local level = value
        if selectLevels[key] and value > selectLevels[key] then
          level = selectLevels[key]
        end
        local realId = key + level
        local storeHorseDef = DefMgr:getStoreHorseByID(realId)
        local monsterDef = MonsterCsv:get(realId)
        if storeHorseDef ~= nil and monsterDef ~= nil then
          head:SetTexture("ui/rideicons/" .. storeHorseDef.HeadID .. ".png")
          name:SetText(monsterDef.Name)
          if 0 > CurMainPlayer:getAccountHorseLiveAge(realId) then
            head:SetGray(true)
            tagBkg:SetGray(true)
            tag:SetText(GetS(3505))
          else
            head:SetGray(false)
            tagBkg:SetGray(false)
            tag:SetText(GetS(3506))
          end
          local HorseTag = storeHorseDef.HorseTag or nil
          UpdateHorseQua(quaBg, qua, realId, rRideHorseTagList, HorseTag)
        end
        rideCall:SetClientID(realId)
        rideCall:SetClientUserData(0, index)
        index = index + 1
      end
    end
  end
  for i = index, Acc_Ride_Max do
    local rideCall = getglobal("AccRideCall" .. i)
    rideCall:Hide()
  end
  if index - 1 <= 5 then
    getglobal("AccRideCallBoxPlane"):SetSize(800, 220)
  else
    getglobal("AccRideCallBoxPlane"):SetSize(830 + (index - 4) * 154, 220)
  end
end

function OnClickAnimationInRide(...)
  local temp = {
    ...
  }
  local id = this:GetClientID()
  for i = 1, Acc_Ride_Max do
    local rideCall = getglobal("AccRideCall" .. i)
    local clickHorseID = rideCall:GetClientID()
    if rideCall and clickHorseID == id then
      temp[3].realId = rideCall:GetClientUserData(0)
      OnClickAnimation(unpack(temp))
    end
  end
end

function GetAllHorse()
  local allHorse = {}
  local newFunction = false
  if AccountManager:getAccountData().getHorse_all then
    local horsetab = AccountManager:getAccountData():getHorse_all()
    SortHorseIdBigToSmall(horsetab)
    local i = 1
    while horsetab[i] do
      if horsetab[i + 1] and horsetab[i].RiderID == horsetab[i + 1].RiderID then
        if horsetab[i].RiderLevel <= horsetab[i + 1].RiderLevel then
          table.remove(horsetab, i)
        else
          table.remove(horsetab, i + 1)
        end
        i = i - 1
      end
      i = i + 1
    end
    newFunction = true
    return horsetab, newFunction
  end
  return allHorse, newFunction
end

function SortHorseIdBigToSmall(horsetab)
  table.sort(horsetab, function(a, b)
    return a.RiderID > b.RiderID
  end)
end

function AccRideCallBtnTemplate_OnClick()
  local rideId = this:GetClientID()
  Homeland_StandReportSingleEvent("CALL", "MountCard", "click", {
    standby1 = tostring(rideId)
  })
  local time = CurMainPlayer:getAccountHorseLiveAge(rideId) / 20
  if time < 0 then
    time = math.ceil(0 - time)
    ShowGameTips(GetS(561, time), 3)
  else
    PlayMainFrameRideBtn_OnClick()
    CurMainPlayer:summonAccountHorse(this:GetClientID())
    getglobal("AccRideCallFrame"):Hide()
  end
end

function AccRideFrame_InitRideFrame(index)
  local tab = {
    {
      index = 1,
      name = GetS(215),
      nColor = {
        191,
        228,
        227
      },
      cColor = {
        76,
        76,
        76
      }
    },
    {
      index = 2,
      name = GetS(6571),
      nColor = {
        191,
        228,
        227
      },
      cColor = {
        76,
        76,
        76
      }
    }
  }
  for i = 1, #tab do
    local TabType = tab[i]
    local TabBtnName = getglobal("AccRideCallFrameRideBtn" .. i .. "Name")
    local TabBtnCheck = getglobal("AccRideCallFrameRideBtn" .. i .. "Checked")
    local TabBtnNormal = getglobal("AccRideCallFrameRideBtn" .. i .. "Normal")
    TabBtnName:SetText(TabType.name)
    if i == index then
      TabBtnCheck:Show()
      TabBtnNormal:Hide()
      TabBtnName:SetTextColor(tab[i].cColor[1], tab[i].cColor[2], tab[i].cColor[3])
    else
      TabBtnCheck:Hide()
      TabBtnNormal:Show()
      TabBtnName:SetTextColor(tab[i].nColor[1], tab[i].nColor[2], tab[i].nColor[3])
    end
  end
end

function AccRideFrame_RideBtnOnClick()
  Homeland_StandReportSingleEvent("CALL", "MountPage", "click", {})
  AccRideFrame_InitRideFrame(1)
  AccRideFrame_ShowRideOrPet(1)
end

function AccRideFrame_PetBtnOnClick()
  Homeland_StandReportSingleEvent("CALL", "PetPage", "click", {})
  AccRideFrame_InitRideFrame(2)
  AccRideFrame_ShowRideOrPet(2)
end

function AccRideCallFrameGotoHomeLandBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  if AccountManager:getMultiPlayer() == 0 then
    MessageBox(19, GetS(41856), function(btn)
      if btn == "left" and IsEnableHomeLand and IsEnableHomeLand() then
        if isAbroadEvn() then
        else
          EnterMainMenuInfo.GoToHome = true
        end
        GoToMainMenu()
        EnterOwnHomeLand()
      end
    end)
  elseif AccountManager:getMultiPlayer() > 0 then
    if IsRoomClient() then
      MessageBox(19, GetS(41856), function(btn)
        if btn == "left" and IsEnableHomeLand and IsEnableHomeLand() then
          if isAbroadEvn() then
          else
            EnterMainMenuInfo.GoToHome = true
          end
          GoToMainMenu()
          EnterOwnHomeLand()
        end
      end)
    elseif IsRoomOwner() then
      MessageBox(19, GetS(41860), function(btn)
        if btn == "left" and IsEnableHomeLand and IsEnableHomeLand() then
          if isAbroadEvn() then
            AccountManager:sendToClientKickInfo(2)
          else
            EnterMainMenuInfo.GoToHome = true
          end
          GoToMainMenu()
          EnterOwnHomeLand()
        end
      end)
    end
  end
end

function AccRideCallFrameGotoShopBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  getglobal("AccRideCallFrame"):Hide()
  if curShowRideOrPetIndex == 2 then
    GetInst("UIManager"):Open("HomelandShop", {selectType = 5})
  elseif curShowRideOrPetIndex == 1 then
    ShopJumpTabView(4)
  end
end

function AccRideFrame_ShowRideOrPet(index)
  curShowRideOrPetIndex = index
  if index == 1 then
    getglobal("AccRideCallBox"):Show()
    getglobal("AccRideCallFramePetListView"):Hide()
    getglobal("AccRideCallFrameGotoShopBtn"):Hide()
    getglobal("AccRideCallFrameGotoHomeLandBtn"):Hide()
    getglobal("AccRideCallFramePetTipBkg"):Hide()
    getglobal("AccRideCallFramePetTipStr"):Hide()
    local allhorse, isnew = GetAllHorse()
    local rideNum = 0
    if isnew then
      for k, v in pairs(allhorse) do
        if not isShapeShiftHorse(v.RiderID) then
          rideNum = rideNum + 1
        end
      end
    else
      rideNum = AccountManager:getAccountData():getHorseRealNum()
    end
    if rideNum == 0 then
      getglobal("AccRideCallFrameGotoShopBtn"):Show()
      getglobal("AccRideCallFrameGotoHomeLandBtn"):Hide()
      getglobal("AccRideCallFramePetTipBkg"):Show()
      getglobal("AccRideCallFramePetTipStr"):Show()
      getglobal("AccRideCallFramePetTipStr"):SetText(GetS(41859))
    end
    Homeland_StandReportSingleEvent("CALL", "MountCard", "view", {})
  else
    getglobal("AccRideCallBox"):Hide()
    getglobal("AccRideCallFramePetListView"):Show()
    getglobal("AccRideCallFrameGotoShopBtn"):Hide()
    getglobal("AccRideCallFrameGotoHomeLandBtn"):Hide()
    getglobal("AccRideCallFramePetTipBkg"):Hide()
    getglobal("AccRideCallFramePetTipStr"):Hide()
    local petNum = table.getn(t_CanSummonPetInfo)
    if petNum == 0 then
      if HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorld") then
        getglobal("AccRideCallFrameGotoShopBtn"):Show()
      else
        getglobal("AccRideCallFrameGotoHomeLandBtn"):Show()
      end
      getglobal("AccRideCallFramePetTipBkg"):Show()
      getglobal("AccRideCallFramePetTipStr"):Show()
      getglobal("AccRideCallFramePetTipStr"):SetText(GetS(41851))
    end
    Homeland_StandReportSingleEvent("CALL", "PetCard", "view", {})
    AccRideFrame_RefreshPetList()
  end
end

function InitCanSummonPetInfo()
  t_CanSummonPetInfo = {}
  local allpet = GetInst("HomeLandDataManager"):GetAllPetData()
  for _, v in ipairs(allpet) do
    local state = GetStateByServerId(v.pet_server_id, v)
    table.insert(t_CanSummonPetInfo, v)
  end
  table.sort(t_CanSummonPetInfo, function(a, b)
    local stateA = GetStateByServerId(a.pet_server_id, a)
    local stateB = GetStateByServerId(b.pet_server_id, b)
    local qualityIndexA = a.pet_quality + 1
    local qualityIndexB = b.pet_quality + 1
    if stateA == stateB then
      return qualityIndexA > qualityIndexB
    elseif stateA == 3 or stateB == 3 then
      return stateA > stateB
    elseif stateA == 0 or stateB == 0 then
      return stateA < stateB
    else
      return stateA > stateB
    end
    return true
  end)
end

function AccRideCallFramePetListView_tableCellAtIndex(tableView, idx)
  local templateName = "AccPetCallBtnTemplate"
  local tableViewName = "AccRideCallFramePetListView"
  local typeName = "Button"
  local cell, uiidx = tableView:dequeueCell(0, templateName)
  if not cell then
    local itemName = table.concat({
      tableViewName,
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  cell:SetClientID(idx)
  local petCount = table.getn(t_CanSummonPetInfo)
  local head = getglobal(cell:GetName() .. "Head")
  local headBkg = getglobal(cell:GetName() .. "HeadBkg")
  local name = getglobal(cell:GetName() .. "Name")
  local tag = getglobal(cell:GetName() .. "Tag")
  local tagBkg = getglobal(cell:GetName() .. "TagBkg")
  local CancelCallPetBtn = getglobal(cell:GetName() .. "CancelCallPetBtn")
  local nameBkg = getglobal(cell:GetName() .. "NameBkg")
  local grayHeadBkg = getglobal(cell:GetName() .. "GrayHeadBkg")
  CancelCallPetBtn:SetClientID(idx)
  if 0 < petCount then
    local petData = t_CanSummonPetInfo[idx + 1]
    if petData then
      local state = GetStateByServerId(petData.pet_server_id, petData)
      local index = idx + 1
      local qualityIndex = petData.pet_quality + 1
      if qualityIndex == 1 then
        nameBkg:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
        nameBkg:SetTexUV("img_board_load")
      elseif qualityIndex == 2 then
        nameBkg:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
        nameBkg:SetTexUV("img_board_load_blue")
      elseif qualityIndex == 3 then
        nameBkg:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
        nameBkg:SetTexUV("img_board_load_purple")
      elseif qualityIndex == 4 then
        nameBkg:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
        nameBkg:SetTexUV("img_board_load_orange")
      end
      if state == 0 then
        tag:SetText(GetS(3506))
        tagBkg:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
        tagBkg:SetTexUV("label_shop_time")
        getglobal("AccRideCallFramePetListViewItem" .. index .. "CancelCallPetBtn"):Hide()
      elseif state == 1 or state == 2 then
        tag:SetText(GetS(41855))
        tagBkg:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
        tagBkg:SetTexUV("label_shop_time")
        tagBkg:SetGray(true)
        grayHeadBkg:Show()
        nameBkg:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
        nameBkg:SetTexUV("img_board_load_disable")
        getglobal("AccRideCallFramePetListViewItem" .. index .. "CancelCallPetBtn"):Hide()
      elseif state == 3 then
        tag:SetText(GetS(41854))
        tagBkg:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
        tagBkg:SetTexUV("label_shop_green")
        getglobal("AccRideCallFramePetListViewItem" .. index .. "CancelCallPetBtn"):Show()
      end
      local petDef = DefMgr:getPetDef(petData.pet_id, petData.pet_state, petData.pet_quality)
      local monsterDef = MonsterCsv:get(petDef.MonsterID)
      if petDef and monsterDef then
        name:SetText(petData.examine_state and petData.pet_name or monsterDef.Name)
        local path = split(petDef.HeadIcon, ".")
        if path and 0 < #path and path[1] and path[2] then
          head:SetTexture("ui/" .. path[1] .. "/" .. path[2] .. ".png")
        end
      end
    end
  end
  return cell
end

function AccRideCallFramePetListView_numberOfCellsInTableView(tableView)
  local count = table.getn(t_CanSummonPetInfo)
  return count
end

function AccRideCallFramePetListView_tableCellSizeForIndex(tableView, index)
  local count = table.getn(t_CanSummonPetInfo)
  local colidx = math.mod(index, count)
  return 30 + 154 * colidx, 0, 132, 180
end

function AccRideCallFramePetListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function AccRideFrame_RefreshPetList()
  local listview = getglobal("AccRideCallFramePetListView")
  local listviewPlane = getglobal("AccRideCallFramePetListViewPlane")
  local listWidth = listview:GetRealWidth2()
  local listHeight = listview:GetRealHeight2()
  local count = table.getn(t_CanSummonPetInfo)
  listview:initData(listWidth, listHeight, 1, count, false)
  local Width = 158 * count
  listviewPlane:SetWidth(math.max(Width, listWidth))
  listviewPlane:SetPoint("left", "AccRideCallFramePetListView", "left", 0, 0)
end

function AccPetCallBtnTemplate_OnClick()
  local petIndex = this:GetClientID() + 1
  local data = t_CanSummonPetInfo[petIndex]
  if data == nil then
    return
  end
  local state = GetStateByServerId(data.pet_server_id, data)
  if state == 1 or state == 2 then
    ShowGameTipsWithoutFilter(GetS(41555), 3)
    return
  elseif state == 3 then
    return
  end
  local petDef = DefMgr:getPetDef(data.pet_id, data.pet_state, data.pet_quality)
  local monsterDef = MonsterCsv:get(petDef.MonsterID)
  if petDef and monsterDef then
    local userdata = {
      MonsterID = petDef.MonsterID,
      Serverid = data.pet_server_id,
      CarryState = 3,
      Petid = data.pet_id,
      PetState = data.pet_state,
      PetQuality = data.pet_quality,
      PetName = data.examine_state and data.pet_name or monsterDef.Name
    }
    GetInst("HomeLandService"):ReqSummonPet(data.pet_server_id, 3, nil, userdata)
  end
  getglobal("AccRideCallFrame"):Hide()
  Homeland_StandReportSingleEvent("CALL", "PetCard", "click", {
    standby1 = tostring(data.pet_id)
  })
  getglobal("AccRideCallFramePetListViewItem" .. petIndex .. "CancelCallPetBtn"):Show()
  local tag = getglobal("AccRideCallFramePetListViewItem" .. petIndex .. "Tag")
  local tagBkg = getglobal("AccRideCallFramePetListViewItem" .. petIndex .. "TagBkg")
  tag:SetText(GetS(41854))
  tagBkg:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
  tagBkg:SetTexUV("label_shop_green")
  InitCanSummonPetInfo()
end

function AccRideCallFrameCancelCallPetBtn_OnClick()
  local petIndex = this:GetClientID() + 1
  local curPetData = t_CanSummonPetInfo[petIndex]
  if curPetData == nil then
    return
  end
  local state = GetStateByServerId(curPetData.pet_server_id, curPetData)
  if state ~= 3 then
    return
  end
  if curPetData and next(curPetData) then
    local function summonpetCallBack(data)
      if data then
        getglobal("AccRideCallFrame"):Hide()
        
        ShowGameTipsWithoutFilter(GetS(41857), 3)
        getglobal("AccRideCallFramePetListViewItem" .. petIndex .. "CancelCallPetBtn"):Hide()
        GetInst("HomeLandDataManager"):UpdatePetData(data)
        local tag = getglobal("AccRideCallFramePetListViewItem" .. petIndex .. "Tag")
        local tagBkg = getglobal("AccRideCallFramePetListViewItem" .. petIndex .. "TagBkg")
        tag:SetText(GetS(3506))
        tagBkg:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
        tagBkg:SetTexUV("label_shop_time")
        InitCanSummonPetInfo()
      end
    end
    
    local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
    if petDef then
      local userdata = {
        MonsterID = 0,
        Serverid = "",
        CarryState = 0,
        Petid = curPetData.pet_id,
        PetState = curPetData.pet_state,
        PetQuality = curPetData.pet_quality
      }
      GetInst("HomeLandService"):ReqSummonPet(curPetData.pet_server_id, 0, summonpetCallBack, userdata)
    end
  end
end

function GetAllHorseQua()
  local rRideHorseTagList = {}
  local int_version = GetClientInfo():clientVersionFromStr(GetClientInfo():GetClientVersion())
  if ns_version.rider_setting and next(ns_version.rider_setting) then
    for i = 1, #ns_version.rider_setting do
      local version_tabel = ns_version.rider_setting[i]
      local int_version_tag = GetClientInfo():clientVersionFromStr(version_tabel.version_tag)
      if int_version >= int_version_tag then
        table.insert(rRideHorseTagList, version_tabel)
      end
    end
  end
  return rRideHorseTagList
end

function FindHorseQua(horseIdAndLv, rideHorseTagList)
  local qua = 0
  for i = 1, #rideHorseTagList do
    if rideHorseTagList[i].horseid == horseIdAndLv then
      qua = rideHorseTagList[i].horseTag
      break
    end
  end
  return qua
end

function UpdateHorseQua(quaBg, qua, horseIdAndLv, rideHorseTagList, HorseTag)
  local configTag = FindHorseQua(horseIdAndLv, rideHorseTagList)
  local tag = configTag ~= 0 and configTag or HorseTag
  local horseQua = {
    [1] = {
      name = "\231\168\128\230\156\137",
      uvName = "label_quality_blue"
    },
    [2] = {
      name = "\231\143\141\232\180\181",
      uvName = "label_quality_purple"
    },
    [3] = {
      name = "\228\188\160\232\175\180",
      uvName = "label_quality_orange"
    },
    [4] = {
      name = "\229\133\184\232\151\143",
      uvName = "label_quality_colourful"
    }
  }
  if not tag or tag < 1 or 4 < tag then
    quaBg:Hide()
    qua:Hide()
  else
    quaBg:Show()
    qua:Show()
    quaBg:SetTexUV(horseQua[tag].uvName)
    qua:SetText(horseQua[tag].name)
  end
end

function CancelSummonPet()
  if not t_CanSummonPetInfo or #t_CanSummonPetInfo <= 0 then
    InitCanSummonPetInfo()
  end
  if not t_CanSummonPetInfo then
    return
  end
  local curPetData
  for index = 1, #t_CanSummonPetInfo do
    if t_CanSummonPetInfo[index] then
      local state = GetStateByServerId(t_CanSummonPetInfo[index].pet_server_id, t_CanSummonPetInfo[index])
      if state == 3 then
        curPetData = t_CanSummonPetInfo[index]
        break
      end
    end
  end
  if curPetData and next(curPetData) then
    local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
    local monsterDef = MonsterCsv:get(petDef.MonsterID)
    if petDef then
      local userdata = {
        MonsterID = 0,
        Serverid = "",
        CarryState = 0,
        Petid = curPetData.pet_id,
        PetState = curPetData.pet_state,
        PetQuality = curPetData.pet_quality
      }
      GetInst("HomeLandService"):ReqSummonPet(curPetData.pet_server_id, 0, nil, userdata)
    end
  end
end
