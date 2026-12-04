local MAX_ACTION_CUT_NUM = 8
local MAX_ACTION_LIBRARY_NUM = 10
local currentSelectActionShortBan = 0
local currentSelectActionLibrary = 0
local isBeInvite = false
local isRefuseCurPlayer = false
local actorInviteTable = {}
local beInviteTable = {}
local briefInfos = {}
local allTimerId = {}
local transferCoolTime = 15
local schedulerTransfer
local bolTransfered = false
local recordTransferTime = 0
local haveDressNums = 0
local leastDressNums = 3
local actHappy2Def
local bolReportSpecial = false
local schedulerTransferSpecUi
local countTime = 3600
local recordCountTime = 0
local countDismissTime = 20
local bolShowSpecUI = true
local transferIndex = 0

local function AccountHasSkin(skinID)
  return AccountManager:getAccountData():getSkinTime(skinID) ~= 0
end

local function CheckOtherSkinIdByActId(targetUin, actId)
  local hasTargetSkin = false
  local targetSkinId = 0
  local otherPlayer = CurWorld:getActorMgr():findPlayerByUin(targetUin)
  if otherPlayer ~= nil and otherPlayer.getSkinID then
    targetSkinId = otherPlayer:getSkinID()
  end
  local num = DefMgr:getPlayActDefNum()
  for i = 1, num do
    local def = DefMgr:getPlayActDefByIndex(i - 1)
    if def and def.ID == actId and (def.SkinID2 == targetSkinId or def.SkinID2 == 1) then
      hasTargetSkin = true
      break
    end
  end
  return hasTargetSkin
end

local listConfig = {
  GoodCell_Rows = 1,
  GoodCell_Cols = 1,
  GoodCell_Width = 240,
  GoodCell_Height = 49,
  GoodCell_TemplateName = "ActorInviteItemTemplate",
  GoodList_Width = 718,
  GoodList_Height = 50,
  GoodList_Name = "PhraseLibraryFrameActorInviteList"
}
local ActionShortCutTable = {}
local ActionLibraryTable = {}
local UserActionSetData = {
  1,
  2,
  3,
  4,
  5,
  6,
  7,
  8
}

function UpdataActionLibraryTable()
  ActionLibraryTable = nil
  ActionLibraryTable = {}
  local skinID = 0
  if CurMainPlayer ~= nil and CurMainPlayer.getSkinID then
    skinID = GetMyInMapCurSkinId()
  end
  local num = DefMgr:getPlayActDefNum()
  for i = 1, num do
    local def = DefMgr:getPlayActDefByIndex(i - 1)
    if def and def.InGame == 1 and (def.SkinType and 0 == def.SkinType and def.SkinID and 0 ~= def.SkinID and skinID == def.SkinID or 0 == def.SkinID) then
      if def.ID == 26 then
        actHappy2Def = def
      else
        table.insert(ActionLibraryTable, def)
      end
    end
  end
end

local function sortActionShortTableByWeight(bol)
  local arrTemp = {}
  for index, value in ipairs(ActionLibraryTable) do
    table.insert(arrTemp, value)
  end
  table.sort(arrTemp, function(a, b)
    if a.SortWeight == b.SortWeight then
      return a.ID < b.ID
    else
      return a.SortWeight < b.SortWeight
    end
  end)
  for i = 1, MAX_ACTION_CUT_NUM do
    table.insert(ActionShortCutTable, arrTemp[i])
  end
end

function loadActionBarData(bolShow)
  local data = getkv("user_action_set")
  local skinID = 0
  if CurMainPlayer ~= nil and CurMainPlayer.getSkinID then
    skinID = GetMyInMapCurSkinId()
  end
  ActionShortCutTable = nil
  ActionShortCutTable = {}
  print("loadActionBarData", skinID)
  if data == nil then
    sortActionShortTableByWeight(bolShow)
  else
    local uin = CurMainPlayer and CurMainPlayer:getUin() or 0
    if bolShow and getkv("user_action_transfer" .. uin) == nil then
      data[1] = 25
      setkv("user_action_transfer" .. uin, 1)
    end
    for i = 1, MAX_ACTION_CUT_NUM do
      if i <= #data then
        local actDef = DefMgr:getPlayActDef(data[i])
        if actDef and (actDef.SkinType and 0 == actDef.SkinType and actDef.SkinID and 0 ~= actDef.SkinID and skinID == actDef.SkinID or 0 == actDef.SkinID) then
          table.insert(ActionShortCutTable, actDef)
        end
      end
    end
    print("loadActionBarData", #ActionShortCutTable, MAX_ACTION_CUT_NUM)
    if #ActionShortCutTable < MAX_ACTION_CUT_NUM then
      local tempAc = {}
      for i = 1, #ActionLibraryTable do
        local isHas = false
        for j = 1, #ActionShortCutTable do
          if ActionShortCutTable[j].ActID == ActionLibraryTable[i].ActID then
            isHas = true
          end
        end
        if not isHas then
          table.insert(tempAc, ActionLibraryTable[i].ID)
        end
      end
      print("loadActionBarData2", tempAc, #ActionShortCutTable)
      if tempAc and 0 < #tempAc then
        for i = #ActionShortCutTable + 1, MAX_ACTION_CUT_NUM do
          table.insert(ActionShortCutTable, DefMgr:getPlayActDef(tempAc[i - #ActionShortCutTable]))
        end
      end
    end
    if IsAccountLastTimeUsedSkin() then
      local index = 0
      for k, v in ipairs(ActionLibraryTable) do
        if 0 < v.SkinID2 then
          index = index + 1
          table.remove(ActionShortCutTable, index)
          table.insert(ActionShortCutTable, index, v)
          break
        end
      end
      for i = 1, MAX_ACTION_CUT_NUM do
        UserActionSetData[i] = ActionShortCutTable[i].ID
      end
      setkv("user_action_set", UserActionSetData)
    end
  end
end

function CharacterActionFrame_OnLoad()
  UpdataActionLibraryTable()
  for i = 1, MAX_ACTION_CUT_NUM do
    local shortAction = getglobal("ExpressionShortcut" .. i)
    shortAction:SetPoint("left", "CharacterActionFrame", "left", (i - 1) * 76 + 68, -2)
    shortAction:SetSize(64, 64)
  end
end

function OnTransferSendData()
  local tblSkinList, lenSkin = GetSkins()
  local len = #tblSkinList
  if len == 0 then
    return
  end
  if transferIndex ~= 0 then
    local index = transferIndex
    local skinDef, aSkinSeatInfo, avatrName
    if 0 < lenSkin and lenSkin >= index then
      skinDef = tblSkinList[index]
      avatrName = skinDef.Name
      if AccountManager:useRoleSkinModel(skinDef.ID) then
        GetInst("ShopDataManager"):InitPlayerUsingSeatInfo()
        RefreshMapArchiveListRoleView()
      end
    end
    transferIndex = 0
  end
end

function CharacterActionFrame_OnShow()
  local isPC = GetClientInfo():isPC() or false
  for i = 1, MAX_ACTION_CUT_NUM do
    local shortTagNum = getglobal("ExpressionShortcut" .. i .. "Num")
    local shortAction = getglobal("ExpressionShortcut" .. i)
    local shortBan = getglobal("ExpressionShortcut" .. i .. "Ban")
    if isPC then
      shortAction:SetPoint("left", "CharacterActionFrame", "left", (i - 1) * 58 + 52, -2)
      shortAction:SetSize(52, 52)
    else
      shortAction:SetPoint("left", "CharacterActionFrame", "left", (i - 1) * 76 + 70, -2)
      shortAction:SetSize(64, 64)
      getglobal("CharacterActionFrameBkgTriangle"):SetPoint("top", "CharacterActionFrame", "top", -320, 74)
    end
    shortTagNum:Hide()
    shortBan:Hide()
  end
  for i = 1, MAX_ACTION_CUT_NUM do
    getglobal("ExpressionShortcut" .. i .. "Check"):Hide()
  end
  local caFrame = getglobal("CharacterActionFrame")
  if caFrame then
    if IsUGCEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD and isPC then
      caFrame:SetPoint("bottom", "PlayShortcut", "top", -112, -26)
    else
      caFrame:SetPoint("bottom", "PlayShortcut", "top", -22, -6)
    end
  end
  if not isAbroadEvn() then
    loadActionBarData(true)
  else
    loadActionBarData()
  end
  updataActionBarData()
  showActionBarReddot()
  displayActionBarHideViewUI()
  local riddlesUI = GetInst("MiniUIManager"):GetUI("MiniUIRiddlesMain")
  if not riddlesUI then
    getglobal("PhraseLibraryFrame"):Show()
    CharacteractionChangeSkin(false)
  end
  getglobal("PhraseLibraryFrameMask"):Show()
  if isAbroadEvn() and GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("PhraseLibraryFrame", {enableEscapeClose = true, onAccelKey_Escape = CharacterActionBtn_OnClick}, true, true)
  end
  Homeland_StandReportSingleEvent("PHRASE", "-", "view", {})
  Homeland_StandReportSingleEvent("PHRASE", "ExpressionArea", "view", {})
  Homeland_StandReportSingleEvent("PHRASE", "ExpressionSetting", "view", {})
  Homeland_StandReportSingleEvent("PHRASE", "ShortcutPhraseClose", "view", {})
  standReportEvent(getReportSceneID(), "MINI_QUICK_WORD", "-", "view")
  standReportEvent(getReportSceneID(), "MINI_TOOL_BAR", "-", "view")
  standReportEvent(getReportSceneID(), "MINI_TOOL_BAR", "ExpressionButton", "view")
  CharacteractionStartScedelerTransfer()
  reportCharacteractionStandData("CharacterAction", "view")
end

function CharacteractionStartScedelerTransfer()
  if schedulerTransfer == nil then
    schedulerTransfer = GetInst("MiniUIScheduler"):regGloabel(function()
      if bolTransfered == true then
        recordTransferTime = recordTransferTime + 1
      end
    end, 1, nil, 0, false)
  end
end

function CharacterActionFrame_OnHide()
  currentSelectActionShortBan = 0
  if CurMainPlayer then
    if CurMainPlayer:getCurToolID() == ITEM_COLORED_GUN or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG_SMALL then
      getglobal("GunMagazine"):Show()
    end
    for i = 1, 7 do
      if CurMainPlayer:getCurToolID() == 14999 + i or CurMainPlayer:getCurToolID() == 12587 then
        getglobal("GunMagazine"):Show()
      end
    end
  end
  getglobal("PhraseLibraryFrame"):Hide()
  getglobal("PhraseLibraryFrameMask"):Hide()
  getglobal("CharacterTipsFrame"):Hide()
  if isAbroadEvn() and GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PopUIViewHistory("PhraseLibraryFrame")
  end
end

function CharacterActionFrameExpandActionBtn_OnClick()
  reportCharacteractionStandData("EditCharacterAction", "click")
  getglobal("ActionLibraryFrame"):Show()
  getglobal("PhraseLibraryFrame"):Hide()
  getglobal("CharacterTipsFrame"):Hide()
  Homeland_StandReportSingleEvent("PHRASE", "ExpressionSetting", "click", {})
  local isFirst = getkv("ExpressionButton_click") and 1 or 0
  standReportEvent(getReportSceneID(), "MINI_TOOL_BAR", "ExpressionButton", "click", {standby1 = isFirst})
  setkv("ExpressionButton_click", true)
end

function CharacterActionGotoShopBtn_OnClick()
  reportCharacteractionStandData("AvatarButton", "click")
  if isAbroadEvn() then
    local shoptabData = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabData.customSkinLib)
  else
    ShopJumpTabView(3)
  end
end

function displayActionLibraryViewUI()
  getglobal("CharacterActionFrameBkgTriangle"):Hide()
  getglobal("CharacterActionFrameExpandActionBtn"):Hide()
  getglobal("CharacterActionFrameBkg"):Hide()
end

function displayActionBarHideViewUI()
  getglobal("CharacterActionFrameBkgTriangle"):Show()
  getglobal("CharacterActionFrameExpandActionBtn"):Show()
  reportCharacteractionStandData("EditCharacterAction", "view")
  getglobal("CharacterActionFrameBkg"):Show()
  getglobal("PcGuideKeySightMode"):Hide()
end

local MAX_ACTION_NUM = 64

function ActionLibraryFrame_OnLoad()
  for i = 1, MAX_ACTION_NUM do
    local row = math.ceil(i / 8)
    local col = (i - 1) % 8 + 1
    local item = getglobal("ActionLibraryBoxItem" .. i)
    item:SetPoint("topleft", "ActionLibraryBoxPlane", "topleft", 26 + (col - 1) * 94, 10 + (row - 1) * 96)
  end
  getglobal("ActionLibraryFrameTitleName"):SetText(GetS(10541))
end

function ActionLibraryFrame_OnShow()
  local isPC = GetClientInfo():isPC() or false
  for i = 1, MAX_ACTION_CUT_NUM do
    local shortAction = getglobal("ExpressionShortcut" .. i)
    local shortTagNum = getglobal("ExpressionShortcut" .. i .. "Num")
    local shortBan = getglobal("ExpressionShortcut" .. i .. "Ban")
    if isPC then
      shortTagNum:Show()
      shortAction:SetPoint("bottomleft", "ActionLibraryFrameBkg", "bottomleft", (i - 1) * 93 + 46, -20)
      shortTagNum:SetText("ctrl+" .. i)
      shortBan:Hide()
    else
      shortTagNum:Hide()
      shortAction:SetPoint("bottomleft", "ActionLibraryFrame", "bottomleft", (i - 1) * 93 + 46, -20)
    end
    shortAction:SetSize(83, 83)
  end
  UpdataActionShow()
  for i = 1, #ActionLibraryTable do
    getglobal("ActionLibraryBoxItem" .. i .. "Check"):Hide()
  end
  for i = 1, #ActionLibraryTable do
    getglobal("ActionLibraryBoxItem" .. i .. "Tick"):Hide()
  end
  for i = 1, MAX_ACTION_CUT_NUM do
    for j = 1, #ActionLibraryTable do
      local tick = getglobal("ActionLibraryBoxItem" .. j .. "Tick")
      if ActionShortCutTable[i].ActID == ActionLibraryTable[j].ActID then
        tick:Show()
      end
    end
  end
  displayActionLibraryViewUI()
  if isAbroadEvn() and GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ActionLibraryFrame", {enableEscapeClose = true, onAccelKey_Escape = ActionLibraryFrameCloseBtn_OnClick}, true, true)
  end
end

function UpdataActionShow()
  UpdataActionDate()
  if GetInst("actionExpressionManager"):IsOpenNew() then
    SandboxLua.eventDispatcher:Emit(nil, "actionExpression_updataActionBarData", MNSandbox.SandboxContext())
  else
    updataActionBarData()
    updataActionLibraryData()
  end
end

function UpdataActionDate()
  if GetInst("actionExpressionManager"):IsOpenNew() then
    GetInst("actionExpressionManager"):UpdataActionLibraryTable()
    GetInst("actionExpressionManager"):loadActionBarData(false)
  else
    UpdataActionLibraryTable()
    loadActionBarData(false)
  end
end

function ActionLibraryFrame_OnHide()
  getglobal("CharacterActionFrame"):Show()
  currentSelectActionLibrary = 0
end

function CharacterActionFrame_OnUpdate()
  if getglobal("CharacterActionFrame"):IsShown() then
    getglobal("GunMagazine"):Hide()
    getglobal("ColoreSelectedFrame"):Hide()
  end
end

function ActionLibraryBox_OnMouseDown()
  UIEndDrag("MousePickItem")
end

function ActionLibraryFrame_OnClick()
  if GetClientInfo():isPC() then
    UIEndDrag("MousePickItem")
    if 0 < currentSelectActionLibrary then
      getglobal("ActionLibraryBoxItem" .. currentSelectActionLibrary .. "Check"):Hide()
      currentSelectActionLibrary = 0
    end
  end
end

function updataActionBarData()
  for i = 1, MAX_ACTION_CUT_NUM do
    local icon = getglobal("ExpressionShortcut" .. i .. "Icon")
    icon:SetTexture("ui/animact/" .. ActionShortCutTable[i].icon .. ".png")
  end
end

function updataActionLibraryData()
  local locAlTab = ActionLibraryTable
  print("updataActionLibraryData4", locAlTab)
  for i = 1, MAX_ACTION_NUM do
    local item = getglobal("ActionLibraryBoxItem" .. i)
    item:Hide()
    if i <= #locAlTab then
      local icon = getglobal("ActionLibraryBoxItem" .. i .. "Icon")
      local check = getglobal("ActionLibraryBoxItem" .. i .. "Check")
      local tick = getglobal("ActionLibraryBoxItem" .. i .. "Tick")
      icon:SetTexture("ui/animact/" .. locAlTab[i].icon .. ".png")
      item:Show()
    end
  end
end

local function getActionLibraryItem(id)
  local locAlTab = ActionLibraryTable
  for i = 1, MAX_ACTION_NUM do
    if locAlTab[i].ID == id then
      return locAlTab[i]
    end
  end
  return nil
end

local function checkAndShowInviteList(actIndex)
  if isActorInviteBtnCoolingTime then
    return
  end
  CurMainPlayer:scanSkinActActorList()
  local playerNum = CurMainPlayer:getSkinActPlayerNum() or 0
  for k in pairs(actorInviteTable) do
    actorInviteTable[k] = nil
  end
  for i = 1, playerNum do
    local targetUin = CurMainPlayer:getSkinActPlayerUinByIndex(i - 1)
    local actId = ActionShortCutTable[actIndex].ID
    if CheckOtherSkinIdByActId(targetUin, actId) then
      local temArr = {}
      temArr.targetUin = targetUin
      temArr.actId = actId
      table.insert(actorInviteTable, temArr)
    end
  end
  if 0 < #actorInviteTable then
    ShowActorInvite(false)
  else
    PhraseLibraryFrameShowPharse(false)
    ShowGameTips(GetS(15283), 3)
  end
  standReportEvent(getReportSceneID(), "MINI_QUICK_WORD", "interaction", "click", {
    standby1 = ActionShortCutTable[actIndex].ID
  })
end

function ActionButtonTemplate_OnClick()
  local num = tonumber(string.sub(this:GetName(), 21, -1))
  for i = 1, #ActionLibraryTable do
    getglobal("ActionLibraryBoxItem" .. i .. "Check"):Hide()
  end
  getglobal("ActionLibraryBoxItem" .. num .. "Check"):Show()
  currentSelectActionLibrary = num
  if GetClientInfo():isPC() then
    local iconbtn = getglobal("MousePickItemIcon")
    iconbtn:SetTexture("ui/animact/" .. ActionLibraryTable[num].icon .. ".png", true)
    UIBeginDrag("MousePickItem", -40, -40)
  end
end

function ActionShortCutButtonTemplate_OnClick()
  local num = tonumber(string.sub(this:GetName(), 19, -1))
  for i = 1, MAX_ACTION_CUT_NUM do
    getglobal("ExpressionShortcut" .. i .. "Check"):Hide()
  end
  getglobal("ExpressionShortcut" .. num .. "Check"):Show()
  local uin = CurMainPlayer and CurMainPlayer:getUin() or 0
  if getkv("user_action_transfer" .. uin) == nil then
    setkv("user_action_transfer" .. uin, 1)
  end
  local beforeSelectActionShortBan = currentSelectActionShortBan
  currentSelectActionShortBan = num
  if currentSelectActionLibrary ~= 0 then
    if GetClientInfo():isPC() then
      UIEndDrag("MousePickItem")
    end
    for i = 1, MAX_ACTION_CUT_NUM do
      if ActionLibraryTable[currentSelectActionLibrary].ActID == ActionShortCutTable[i].ActID then
        swapAcyionFailure(i)
        return
      end
    end
    ActionShortCutTable[num] = ActionLibraryTable[currentSelectActionLibrary]
    for i = 1, MAX_ACTION_CUT_NUM do
      UserActionSetData[i] = ActionShortCutTable[i].ID
    end
    updataActionBarData()
    swapActionSuccess()
    setkv("user_action_set", UserActionSetData)
    currentSelectActionLibrary = 0
    currentSelectActionShortBan = 0
    return
  elseif beforeSelectActionShortBan ~= 0 and currentSelectActionShortBan ~= 0 and getglobal("ActionLibraryFrame"):IsShown() then
    local tempTable1 = ActionShortCutTable[currentSelectActionShortBan]
    local tempTable2 = ActionShortCutTable[beforeSelectActionShortBan]
    ActionShortCutTable[currentSelectActionShortBan] = tempTable2
    ActionShortCutTable[beforeSelectActionShortBan] = tempTable1
    updataActionBarData()
    if GetClientInfo():isPC() then
      UIEndDrag("MousePickItem")
    end
    for i = 1, MAX_ACTION_CUT_NUM do
      UserActionSetData[i] = ActionShortCutTable[i].ID
    end
    setkv("user_action_set", UserActionSetData)
    beforeSelectActionShortBan = 0
    currentSelectActionShortBan = 0
  elseif not getglobal("ActionLibraryFrame"):IsShown() then
    local shortCheck = getglobal("ExpressionShortcut" .. currentSelectActionShortBan .. "Check")
    local RedDot = getglobal("ExpressionShortcut" .. currentSelectActionShortBan .. "RedDot")
    RedDot:Hide()
    shortCheck:Hide()
    threadpool:wait(0.1)
    shortCheck:Show()
    threadpool:wait(0.1)
    shortCheck:Hide()
  end
  if CurMainPlayer ~= nil and not getglobal("ActionLibraryFrame"):IsShown() then
    if ActionShortCutTable[num].SkinID2 and 0 < ActionShortCutTable[num].SkinID2 then
      checkAndShowInviteList(num)
    else
      if ActionShortCutTable[num].ID == 25 then
        CharacteractionPlayTransferAct(num)
      else
        CurMainPlayer:playAct(ActionShortCutTable[num].ID)
      end
      PhraseLibraryFrameShowPharse(false)
    end
    if CurWorld:isGameMakerRunMode() and ClientCurGame:getRuleOptionVal(9) == 3 then
      ShowGameTips(GetS(4897), 3)
    end
    if bolReportSpecial == false then
      NewBattlePassEventOnTrigger("playact", ActionShortCutTable[num].ID)
    end
    standReportEvent(getReportSceneID(), "MINI_TOOL_BAR", "CharacterAction", "click", {
      standby1 = ActionShortCutTable[num].ID
    })
  end
  Homeland_StandReportSingleEvent("PHRASE", "ExpressionArea", "click", {})
end

function GetSkins()
  local skinModel = AccountManager:getRoleSkinModel()
  local seatInfoUsing = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
  local skinDefs = GetInst("ShopDataManager"):GetSkinDefs()
  local tblSkinList = {}
  local lenSkin = 0
  local bVip = GetInst("MembersSysMgr"):IsMember()
  for i = 1, #skinDefs do
    local skinDef = skinDefs[i]
    local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
    if skinTime ~= 0 then
      if 0 < skinModel then
        if skinDef.ID ~= skinModel then
          table.insert(tblSkinList, skinDef)
          lenSkin = lenSkin + 1
        end
      else
        table.insert(tblSkinList, skinDef)
        lenSkin = lenSkin + 1
      end
    end
  end
  local seatInfos = GetInst("ShopDataManager"):GetSkinSeatInfos()
  for i = 1, #seatInfos do
    local aTypeSeatInfos = seatInfos[i]
    for j = 1, #aTypeSeatInfos do
      local aSeatInfo = aTypeSeatInfos[j]
      if aSeatInfo.isOpen and not aSeatInfo.isEmpty then
        if seatInfoUsing then
          if seatInfoUsing.seatid ~= aSeatInfo.def.seatid then
            if aSeatInfo.vip then
              if bVip then
                table.insert(tblSkinList, aSeatInfo)
              end
            else
              table.insert(tblSkinList, aSeatInfo)
            end
          end
        elseif aSeatInfo.vip then
          if bVip then
            table.insert(tblSkinList, aSeatInfo)
          end
        else
          table.insert(tblSkinList, aSeatInfo)
        end
      end
    end
  end
  return tblSkinList, lenSkin
end

function CharacteractionPlayTransferAct(n)
  CharacteractionStartScedelerTransfer()
  local actorbody = CurMainPlayer:getBody()
  local bolCanTransfer = false
  if bolTransfered == false then
    bolTransfered = true
    bolCanTransfer = true
  elseif recordTransferTime > transferCoolTime then
    bolCanTransfer = true
  end
  if bolCanTransfer then
    recordTransferTime = 0
    actorbody:setAnimSwitchIsCall(true)
    if actorbody:isAvatarModel() then
      CurMainPlayer:playAct(ActionShortCutTable[n].ID)
    elseif actHappy2Def ~= nil then
      bolReportSpecial = true
      CurMainPlayer:playAct(actHappy2Def.ID)
      NewBattlePassEventOnTrigger("playact", actHappy2Def.ID)
    end
    ActorComponentCallModule(CurMainPlayer, "SoundComponent", "playSound", ActionShortCutTable[n].Sound, 1, 1, 4)
  else
    local leftTime = transferCoolTime - recordTransferTime
    if 0 < leftTime then
      bolTransfered = true
      ShowGameTips(string.format(GetS(15306), leftTime))
    end
  end
end

function CharacteractionChangeSkin(bolChange)
  local tblSkinList, lenSkin = GetSkins()
  local len = #tblSkinList
  if len == 0 then
    return
  end
  haveDressNums = len + 1
  if bolChange then
    local index = math.random(#tblSkinList)
    local skinDef, aSkinSeatInfo, avatrName
    
    local function callback(ret)
      if ret == 0 then
        transferIndex = index
        local player = MusicClubGetPlayer(AccountManager:getUin())
        if player then
          local aname = "&N&A&M&E$1" .. avatrName
          if 24 < #aname then
            aname = string.sub(aname, 1, 32)
          end
          player:tickNewChat(aname)
        end
        UpdataActionShow()
      else
        ShowGameTips(GetS(15307))
      end
    end
    
    if 0 < lenSkin and lenSkin >= index then
      skinDef = tblSkinList[index]
      avatrName = skinDef.Name
      threadpool:work(function()
        threadpool:wait(0.01)
        if ClientCurGame:isInGame() then
          local model = AccountManager:getRoleModel()
          local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), skinDef.ID)
          local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
          if player then
            CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob())
            callback(0)
          end
        end
      end)
    else
      aSkinSeatInfo = tblSkinList[index]
      avatrName = aSkinSeatInfo.def.name
      if avatrName == nil or avatrName == "" then
        avatrName = GetS(15305)
      end
      GetInst("ShopHelper"):UseSkin(3, {
        skinSeatInfo = aSkinSeatInfo,
        noTips = nil,
        callback = callback
      })
    end
    if AccountManager:avatar_seat_current() then
      transferIndex = index
      threadpool:work(function()
        OnTransferSendData()
      end)
    end
  elseif haveDressNums <= leastDressNums then
    if bolShowSpecUI then
      ShowSpecialUI(true)
    else
      ShowSpecialUI(false)
    end
    if schedulerTransferSpecUi == nil then
      schedulerTransferSpecUi = GetInst("MiniUIScheduler"):regGloabel(function()
        recordCountTime = recordCountTime + 1
        if recordCountTime == countTime then
          recordCountTime = 0
          local tblSkinList, lenSkin = GetSkins()
          local len = #tblSkinList
          if len + 1 <= leastDressNums then
            bolShowSpecUI = true
            ShowSpecialUI(true)
          end
        elseif recordCountTime == countDismissTime then
          bolShowSpecUI = false
          ShowSpecialUI(false)
        elseif recordCountTime < countDismissTime then
          bolShowSpecUI = true
        end
      end, 1, nil, 0, false)
    end
  else
    ShowSpecialUI(false)
  end
end

function ShowSpecialUI(bolShow)
  if bolShow and not isAbroadEvn() then
    reportCharacteractionStandData("AvatarButton", "view")
    getglobal("CharacterTipsFrame"):Show()
    if GetClientInfo():isMobile() then
      getglobal("PhraseLibraryFrame"):SetSize(738, 467)
      getglobal("PhraseLibraryFrameFold"):SetSize(738, 175)
    else
      getglobal("PhraseLibraryFrame"):SetSize(542, 467)
      getglobal("PhraseLibraryFrameFold"):SetSize(542, 175)
    end
    getglobal("PhraseLibraryFrameFoldLine"):SetPoint("bottom", "CharacterTipsFrame", "top", 0, 0)
    getglobal("PhraseLibraryFrameUnFoldLine"):SetPoint("bottom", "CharacterTipsFrame", "top", 0, 0)
    getglobal("PhraseLibraryFrameActorInviteLine"):SetPoint("bottom", "CharacterTipsFrame", "top", 0, 0)
  else
    getglobal("CharacterTipsFrame"):Hide()
    if GetClientInfo():isMobile() then
      getglobal("PhraseLibraryFrame"):SetSize(738, 417)
      getglobal("PhraseLibraryFrameFold"):SetSize(738, 125)
    else
      getglobal("PhraseLibraryFrame"):SetSize(542, 417)
      getglobal("PhraseLibraryFrameFold"):SetSize(542, 125)
    end
    getglobal("PhraseLibraryFrameFoldLine"):SetPoint("bottom", "CharacterActionFrame", "top", 0, 0)
    getglobal("PhraseLibraryFrameUnFoldLine"):SetPoint("bottom", "CharacterActionFrame", "top", 0, 0)
    getglobal("PhraseLibraryFrameActorInviteLine"):SetPoint("bottom", "CharacterActionFrame", "top", 0, 0)
  end
end

function PlayActionExpression(n)
  if CurMainPlayer ~= nil then
    local uin = CurMainPlayer and CurMainPlayer:getUin() or 0
    if getkv("user_action_transfer" .. uin) == nil then
      sortActionShortTableByWeight(true)
    end
    if ActionShortCutTable[n].SkinID2 and 0 < ActionShortCutTable[n].SkinID2 then
      if 0 < #actorInviteTable then
        getglobal("CharacterActionFrame"):Show()
      end
      checkAndShowInviteList(n)
    else
      if ActionShortCutTable[n].ID == 25 then
        CharacteractionPlayTransferAct(n)
      else
        CurMainPlayer:playAct(ActionShortCutTable[n].ID)
      end
      if CurWorld:isGameMakerRunMode() and ClientCurGame:getRuleOptionVal(9) == 3 then
        ShowGameTips(GetS(4897), 3)
      end
    end
  end
end

function swapActionSuccess()
  getglobal("ActionLibraryBoxItem" .. currentSelectActionLibrary .. "Check"):Hide()
  getglobal("ActionLibraryBoxItem" .. currentSelectActionLibrary .. "Tick"):Show()
  for i = 1, #ActionLibraryTable do
    getglobal("ActionLibraryBoxItem" .. i .. "Tick"):Hide()
  end
  for i = 1, MAX_ACTION_CUT_NUM do
    for j = 1, #ActionLibraryTable do
      local tick = getglobal("ActionLibraryBoxItem" .. j .. "Tick")
      if ActionShortCutTable[i].ActID == ActionLibraryTable[j].ActID then
        tick:Show()
      end
    end
  end
  local shortCheck = getglobal("ExpressionShortcut" .. currentSelectActionShortBan .. "Check")
  shortCheck:Hide()
  threadpool:wait(0.1)
  shortCheck:Show()
  threadpool:wait(0.1)
  shortCheck:Hide()
  threadpool:wait(0.1)
  shortCheck:Show()
  threadpool:wait(0.1)
  shortCheck:Hide()
end

function swapAcyionFailure(index)
  getglobal("ActionLibraryBoxItem" .. currentSelectActionLibrary .. "Check"):Hide()
  getglobal("ExpressionShortcut" .. currentSelectActionShortBan .. "Check"):Hide()
  local check = getglobal("ExpressionShortcut" .. index .. "Check")
  check:Hide()
  threadpool:wait(0.1)
  check:Show()
  threadpool:wait(0.1)
  check:Hide()
  threadpool:wait(0.1)
  check:Show()
  threadpool:wait(0.1)
  check:Hide()
  currentSelectActionShortBan = 0
  currentSelectActionLibrary = 0
end

function ActionLibraryFrameCloseBtn_OnClick()
  getglobal("ActionLibraryFrame"):Hide()
  UIEndDrag("MousePickItem")
end

function is_include(value, tab)
  for k, v in ipairs(tab) do
    if v == value then
      return true
    end
  end
  return false
end

PhraseList = {
  15271,
  15272,
  15273,
  15274,
  15275,
  15276,
  15277,
  15278,
  15279,
  15280
}
ShowTenPhrase = 15282
preTime = -1
intervalTime = 1
maxPhraseNum = 10

function PhraseLibraryFrameUnFold_UseClientStr()
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    local customPhraseCnt = maxPhraseNum - 1
    if "table" == type(ns_data.social_phrase_list) and customPhraseCnt == #ns_data.social_phrase_list then
      return true, ns_data.social_phrase_list
    end
  end
  return false, PhraseList
end

function PhraseLibraryFrameUnFold_OnShow()
  local yOffset = 56
  local useClientStr, phlist = PhraseLibraryFrameUnFold_UseClientStr()
  for i = 1, maxPhraseNum do
    local aPhraseItem = getglobal("PhraseLibraryFrameUnFoldPanelItem" .. i)
    if i % 2 ~= 0 then
      aPhraseItem:SetPoint("topright", "PhraseLibraryFrameUnFoldPanel", "top", -5, yOffset)
    else
      aPhraseItem:SetPoint("topleft", "PhraseLibraryFrameUnFoldPanel", "top", 5, yOffset)
    end
    local text = ""
    if i == 10 then
      text = GetS(ShowTenPhrase)
    elseif useClientStr then
      text = phlist[i]
    else
      text = GetS(phlist[i])
    end
    local pos = string.find(text, "#A")
    local nameText, nameIcon
    local reverse = false
    if pos == nil then
      nameText = text
      nameIcon = nil
    elseif pos == 1 then
      local length = 0
      string.gsub(text, "^#A[1-9].-[^%d]", function(str)
        length = #str
        nameIcon = str
      end)
      length = length - 1
      length = 5 < length and 5 or length
      nameIcon = string.sub(nameIcon, 1, length)
      nameText = string.sub(text, length + 1, -1)
      reverse = true
    else
      nameText = string.sub(text, 1, pos - 1)
      nameIcon = string.sub(text, pos, -1)
    end
    local offest = getglobal("PhraseLibraryFrameUnFoldPanelItem" .. i .. "NameText"):GetTextExtentWidth(nameText)
    getglobal("PhraseLibraryFrameUnFoldPanelItem" .. i .. "NameText"):SetWidth(offest + 2)
    getglobal("PhraseLibraryFrameUnFoldPanelItem" .. i .. "NameText"):SetText(nameText)
    local nameWidth = offest + 2 + 53
    if nameIcon then
      getglobal("PhraseLibraryFrameUnFoldPanelItem" .. i .. "NameIcon"):SetText(nameIcon)
    else
      getglobal("PhraseLibraryFrameUnFoldPanelItem" .. i .. "NameIcon"):Hide()
      nameWidth = nameWidth - 53
    end
    if reverse then
      getglobal("PhraseLibraryFrameUnFoldPanelItem" .. i .. "NameIcon"):SetPoint("left", "PhraseLibraryFrameUnFoldPanelItem" .. i .. "Name", "left", 0, 0)
      getglobal("PhraseLibraryFrameUnFoldPanelItem" .. i .. "NameText"):SetPoint("left", "PhraseLibraryFrameUnFoldPanelItem" .. i .. "NameIcon", "right", 0, 2)
    else
      getglobal("PhraseLibraryFrameUnFoldPanelItem" .. i .. "NameIcon"):SetPoint("left", "PhraseLibraryFrameUnFoldPanelItem" .. i .. "Name", "left", offest + 1, 0)
    end
    getglobal("PhraseLibraryFrameUnFoldPanelItem" .. i .. "Name"):SetWidth(nameWidth)
    if GetClientInfo():isPC() then
      getglobal("PhraseLibraryFrameUnFoldPanelItem" .. i .. "AcckeyTips"):Show()
      local altIndex = i
      if altIndex == 10 then
        altIndex = 0
      end
      getglobal("PhraseLibraryFrameUnFoldPanelItem" .. i .. "AcckeyTips"):SetText("alt+" .. altIndex)
    else
      getglobal("PhraseLibraryFrameUnFoldPanelItem" .. i .. "AcckeyTips"):Hide()
    end
    yOffset = 56 + 57 * math.floor(i / 2)
  end
  preTime = -1
  Homeland_StandReportSingleEvent("PHRASE", "ShortcutPhraseShow", "view", {})
end

function PhraseLibraryFrameUnFold_OnHide()
end

function SendPhraseBtnClicked(index, isPhrase)
  local curTime = os.time()
  if curTime - preTime < intervalTime then
    ShowGameTips(GetS(1129))
    return
  end
  preTime = curTime
  local curIndex
  if isAbroadEvn() then
    local effTime = 40
    if isPhrase then
      curIndex = this:GetParentFrame():GetClientID()
      local frameObj = getglobal(this:GetParentFrame():GetName() .. "Effect")
      if frameObj then
        frameObj:SetUVAnimation(effTime, false)
      end
    else
      curIndex = index or this:GetClientID()
      local frameObj = getglobal(this:GetName() .. "Effect")
      if frameObj then
        frameObj:SetUVAnimation(effTime, false)
      end
    end
  elseif isPhrase then
    curIndex = this:GetParentFrame():GetClientID()
  else
    curIndex = index or this:GetClientID()
  end
  local useClientStr, phlist = PhraseLibraryFrameUnFold_UseClientStr()
  if useClientStr and phlist[curIndex] and not curIndex ~= 10 then
    SpamPreventionPresenter:requestSendChat(phlist[curIndex])
  else
    local key = "&"
    local text = key .. curIndex
    SpamPreventionPresenter:requestSendChat(text)
    if isAbroadEvn() then
      inGameReportMgr:GetInst():addOneQuickTalkCount()
    end
    Homeland_StandReportSingleEvent("PHRASE", "ShortcutPhraseShow", "click", {})
  end
end

function PhraseLibraryFrameMask_OnClick()
  CharacterActionBtn_OnClick()
end

function PhraseLibraryFrameShowPharse(bshow)
  if bshow then
    getglobal("PhraseLibraryFrameUnFold"):Show()
    getglobal("PhraseLibraryFrameFold"):Hide()
  else
    getglobal("PhraseLibraryFrameUnFold"):Hide()
    getglobal("PhraseLibraryFrameFold"):Show()
  end
  getglobal("PhraseLibraryFrameActorInvite"):Hide()
end

function PhraseLibraryFrameFoldArrow_OnClick()
  PhraseLibraryFrameShowPharse(false)
  Homeland_StandReportSingleEvent("PHRASE", "ShortcutPhraseClose", "click", {})
end

function PhraseLibraryFrameUnFold_OnClick()
  PhraseLibraryFrameShowPharse(true)
  Homeland_StandReportSingleEvent("PHRASE", "ShortcutPhraseClose", "click", {})
end

function PhraseLibraryFrame_OnShow()
  PhraseLibraryFrameShowPharse(true)
end

function PhraseLibraryFrame_OnHide()
  getglobal("PhraseLibraryFrameUnFold"):Hide()
  getglobal("PhraseLibraryFrameActorInvite"):Hide()
  getglobal("PhraseLibraryFrameFold"):Hide()
  if isPlayingactorInviteAni then
    getglobal("ActorInviteTipBtn"):Show()
  end
  StopComeBackTimer()
end

function setActorInviteInfo(ge)
  table.insert(beInviteTable, ge)
  if getglobal("PhraseLibraryFrameActorInviteRefuseTips"):IsShown() then
    ShowActorInvite(true)
  end
end

function updateActorInviteInfo(info)
  for index, value in ipairs(beInviteTable) do
    if info.targetUin == value.targetUin then
      value.lastTime = info.lastTime
      break
    end
  end
end

function UpdateCountDown(delta)
  if 0 < delta and 0 < #beInviteTable then
    for key, value in pairs(beInviteTable) do
      local lefttime = value.lastTime - os.time()
      if 0 < lefttime then
        value.lastTime = lefttime + os.time()
      else
        ActorInviteBtnTimeout(value)
      end
    end
  end
end

function UpdataActorInviteData()
  local InviteWidth = getglobal("PhraseLibraryFrameActorInvite"):GetWidth()
  local InviteListWidth = getglobal("PhraseLibraryFrameActorInviteList"):GetWidth()
  local len = isBeInvite and #beInviteTable or #actorInviteTable
  if 1 < len then
    getglobal("PhraseLibraryFrameActorInvite"):SetSize(InviteWidth, 374)
    getglobal("PhraseLibraryFrameActorInviteList"):SetSize(InviteListWidth, 240)
    listConfig.GoodList_Height = 300
  else
    listConfig.GoodList_Height = 100
    getglobal("PhraseLibraryFrameActorInvite"):SetSize(InviteWidth, 224)
    getglobal("PhraseLibraryFrameActorInviteList"):SetSize(InviteListWidth, 100)
  end
  getglobal("PhraseLibraryFrameActorInviteList"):initData(listConfig.GoodList_Width, listConfig.GoodList_Height, listConfig.GoodCell_Cols, listConfig.GoodCell_Rows)
end

function removeActorInviteInfo(info)
  local needRefsh = false
  for index, value in ipairs(beInviteTable) do
    if info.targetUin == value.targetUin then
      table.remove(beInviteTable, index)
      needRefsh = true
      break
    end
  end
  if needRefsh then
    StopComeBackTimer()
    if #beInviteTable == 0 then
      isPlayingactorInviteAni = false
      PhraseLibraryFrameShowPharse(false)
    else
      UpdataActorInviteData()
    end
  end
end

function ShowActorInvite(isInvite)
  isBeInvite = isInvite
  getglobal("PhraseLibraryFrameActorInvite"):Show()
  getglobal("PhraseLibraryFrameUnFold"):Hide()
  getglobal("PhraseLibraryFrameFold"):Hide()
  local num = ClientCurGame:getNumPlayerBriefInfo()
  briefInfos = {}
  for i = 0, num - 1 do
    table.insert(briefInfos, ClientCurGame:getPlayerBriefInfo(i))
  end
  local inviteTitle = getglobal("PhraseLibraryFrameActorInviteTitle")
  local inviteTitleShadow = getglobal("PhraseLibraryFrameActorInviteTitleShadow")
  if isBeInvite then
    inviteTitle:SetText(GetS(15292))
    inviteTitleShadow:SetText(GetS(15292))
    getglobal("PhraseLibraryFrameActorInviteRefuseTips"):Show()
    standReportEvent(getReportSceneID(), "MINI_INVITE_START", "-", "view")
    standReportEvent(getReportSceneID(), "MINI_INVITE_START", "InviteButton", "view")
    StopComeBackTimer()
  else
    inviteTitle:SetText(GetS(15293))
    inviteTitleShadow:SetText(GetS(15293))
    getglobal("PhraseLibraryFrameActorInviteRefuseTips"):Hide()
    standReportEvent(getReportSceneID(), "MINI_INVITE_RECEIVE", "-", "view")
    standReportEvent(getReportSceneID(), "MINI_INVITE_RECEIVE", "Receive", "view")
    standReportEvent(getReportSceneID(), "MINI_INVITE_RECEIVE", "Reject", "view")
  end
  UpdataActorInviteData()
end

function UnCheckActorInviteRefuse()
  isRefuseCurPlayer = false
  getglobal("PhraseLibraryFrameActorInviteRefuseTipsUnCheckBt"):Show()
  getglobal("PhraseLibraryFrameActorInviteRefuseTipsCheckBt"):Hide()
end

function CheckActorInviteRefuse()
  isRefuseCurPlayer = true
  getglobal("PhraseLibraryFrameActorInviteRefuseTipsUnCheckBt"):Hide()
  getglobal("PhraseLibraryFrameActorInviteRefuseTipsCheckBt"):Show()
end

local function SetComeBackTimerId(TimerId)
  table.insert(allTimerId, TimerId)
end

function StopComeBackTimer()
  for k, timerId in pairs(allTimerId) do
    if timerId and 0 < timerId then
      threadpool:kick(timerId)
    end
  end
end

function PhraseLibraryFrameActorInviteList_tableCellAtIndex(tableView, idx)
  local view_name = listConfig.GoodList_Name
  local cell_tmpl = listConfig.GoodCell_TemplateName
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local cell_name = view_name .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, cell_tmpl, view_name)
  else
    cell:Show()
  end
  local info = isBeInvite and beInviteTable[idx + 1] or actorInviteTable[idx + 1]
  if info then
    ActorInviteList_ResetCellItemData(cell, info, idx)
  end
  return cell
end

function PhraseLibraryFrameActorInviteList_numberOfCellsInTableView(tableView)
  local len = isBeInvite and #beInviteTable or #actorInviteTable
  return len
end

function PhraseLibraryFrameActorInviteList_tableCellSizeForIndex(tableView, idx)
  local colidx = math.mod(idx, listConfig.GoodCell_Rows)
  local posX = colidx * (listConfig.GoodCell_Width + 15)
  local isPC = GetClientInfo():isPC() or false
  local posY = isPC and 18 or 25
  return posX, posY, listConfig.GoodCell_Width, listConfig.GoodCell_Height
end

function PhraseLibraryFrameActorInviteList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ActorInviteList_ResetCellItemData(cell, InviteInfo, index)
  local isPC = GetClientInfo():isPC() or false
  local scale = isPC and 0.8 or 1
  local head = getglobal(cell:GetName() .. "Icon")
  local headFrame = getglobal(cell:GetName() .. "Frame")
  local NickName = getglobal(cell:GetName() .. "NickName")
  local PlayerUin = getglobal(cell:GetName() .. "PlayerUin")
  local actorIcon = getglobal(cell:GetName() .. "ActorIcon")
  local InviteBtn = getglobal(cell:GetName() .. "InviteBtn")
  local RefuseinviteBtn = getglobal(cell:GetName() .. "RefuseinviteBtn")
  local AcceptInviteBtn = getglobal(cell:GetName() .. "AcceptInviteBtn")
  local InviteBtnTitle = getglobal(InviteBtn:GetName() .. "Title")
  local RefuseinviteBtnTitle = getglobal(RefuseinviteBtn:GetName() .. "Title")
  local AcceptInviteBtnTitle = getglobal(AcceptInviteBtn:GetName() .. "Title")
  local refuseTime = getglobal(AcceptInviteBtn:GetName() .. "Time")
  NickName:SetSelfScale(scale)
  PlayerUin:SetSelfScale(scale)
  InviteBtnTitle:SetSelfScale(scale)
  RefuseinviteBtnTitle:SetSelfScale(scale)
  AcceptInviteBtnTitle:SetSelfScale(scale)
  refuseTime:SetSelfScale(scale)
  for index, value in ipairs(ActionShortCutTable) do
    if value.ID == InviteInfo.actId then
      actorIcon:SetTexture("ui/animact/icon" .. value.ActID .. ".png")
      break
    end
  end
  if isBeInvite then
    InviteBtn:Hide()
    RefuseinviteBtn:Show()
    AcceptInviteBtn:Show()
    refuseTime:SetText(InviteInfo.lastTime - os.time() .. "s")
    local reastTime = InviteInfo.lastTime - os.time()
    local timerId = threadpool:timer(reastTime, 1, function()
      reastTime = reastTime - 1
      refuseTime:SetText(reastTime .. "s")
    end)
    SetComeBackTimerId(timerId)
  else
    InviteBtn:Show()
    RefuseinviteBtn:Hide()
    AcceptInviteBtn:Hide()
  end
  for i, briefInfo in ipairs(briefInfos) do
    if briefInfo.uin == InviteInfo.targetUin then
      local isHeadAvt
      if isAbroadEvn() then
        isHeadAvt = HeadCtrl:CheckHadAvatarByCustomJson(briefInfo.customjson)
      else
        isHeadAvt = 0
        if briefInfo.customjson ~= nil and #briefInfo.customjson > 0 then
          isHeadAvt = tonumber(briefInfo.customjson)
        end
      end
      HeadCtrl:SetPlayerHeadByUin(head:GetName(), briefInfo.uin, briefInfo.model, briefInfo.accountSkinID, isHeadAvt)
      HeadFrameCtrl:SetPlayerheadFrameName(headFrame:GetName(), briefInfo.frameid)
      local filteredName = DefMgr:filterString(briefInfo.nickname)
      NickName:SetText(filteredName)
    end
  end
  PlayerUin:SetText(GetS(359) .. InviteInfo.targetUin)
end

local function checkActorInviteState(info)
  if not CurMainPlayer then
    return false
  end
  local otherPlayer = CurWorld:getActorMgr():findPlayerByUin(info.targetUin)
  local checkOtherPlayer = otherPlayer and otherPlayer:checkCanPlaySkinAct() or nil
  local checkCurPlayer = CurMainPlayer.checkCanPlaySkinAct and CurMainPlayer:checkCanPlaySkinAct() or nil
  if not checkCurPlayer or not checkOtherPlayer then
    ShowGameTips(GetS(15285), 3)
    return false
  end
  if CurMainPlayer.checkHasEnoughSpace2SkinAct and not CurMainPlayer:checkHasEnoughSpace2SkinAct(info.actId) then
    ShowGameTips(GetS(15286), 3)
    return false
  end
  local otherIsDivide = otherPlayer.checkIsDivideByBlock and otherPlayer:checkIsDivideByBlock(CurMainPlayer:getUin()) or false
  local selfIsDivide = CurMainPlayer.checkIsDivideByBlock and CurMainPlayer:checkIsDivideByBlock(info.targetUin) or false
  if selfIsDivide or otherIsDivide then
    ShowGameTips(GetS(15288), 3)
    return false
  end
  if CurMainPlayer.checkNearEnough2SkinAct and not CurMainPlayer:checkNearEnough2SkinAct(info.targetUin) then
    ShowGameTips(GetS(15287), 3)
    return false
  end
  return true
end

local function ShowInviteCoolingTime(barVal)
  for i = 1, MAX_ACTION_CUT_NUM do
    local CoolingBkg = getglobal("ExpressionShortcut" .. i .. "CoolingBkg")
    local CoolingTime = getglobal("ExpressionShortcut" .. i .. "CoolingTime")
    if ActionShortCutTable[i].SkinID2 and ActionShortCutTable[i].SkinID2 > 0 then
      CoolingBkg:Show()
      CoolingTime:Show()
      CoolingTime:SetWidth(48 * barVal)
      if barVal == 0 then
        CoolingBkg:Hide()
        CoolingTime:Hide()
      end
    end
  end
end

function ActorInviteBtn_OnClick()
  local index = getglobal(this:GetParent()):GetClientID() + 1
  local info = actorInviteTable[index]
  if info and CurMainPlayer and CurMainPlayer.sendActorInvite then
    standReportEvent(getReportSceneID(), "MINI_INVITE_START", "InviteButton", "click")
    standReportEvent(getReportSceneID(), "MINI_INVITE_START", "InviteButton", "invite")
    local canInvite = checkActorInviteState(info)
    if not canInvite then
      standReportEvent(getReportSceneID(), "MINI_INVITE_START", "InviteButton", "invite_failed")
      return
    end
    standReportEvent(getReportSceneID(), "MINI_INVITE_START", "InviteButton", "invite_successed")
    CurMainPlayer:sendActorInvite(0, info.targetUin, info.actId)
    isActorInviteBtnCoolingTime = true
    threadpool:work(function()
      local tryTime = MAX_ACTION_INVITE_TIME
      while 0 < tryTime do
        threadpool:wait(1)
        tryTime = tryTime - 1
        ShowInviteCoolingTime(tryTime / MAX_ACTION_INVITE_TIME)
      end
      isActorInviteBtnCoolingTime = false
    end)
    ShowGameTips(GetS(15284))
  else
    ShowGameTips(GetS(15283))
  end
  getglobal("CharacterActionFrame"):Hide()
end

function AcceptActorInviteBtn_OnClick()
  local index = getglobal(this:GetParent()):GetClientID() + 1
  local info = beInviteTable[index]
  if info and CurMainPlayer and CurMainPlayer.sendActorInvite then
    standReportEvent(getReportSceneID(), "MINI_INVITE_RECEIVE", "Receive", "click")
    local canInvite = checkActorInviteState(info)
    if not canInvite then
      return
    end
    CurMainPlayer:sendActorInvite(1, info.targetUin, info.actId)
    table.remove(beInviteTable, index)
    if #beInviteTable == 0 then
      isPlayingactorInviteAni = false
    end
  else
    ShowGameTips(GetS(15285))
  end
  getglobal("CharacterActionFrame"):Hide()
end

function RefuseActorInviteBtn_OnClick()
  local index = getglobal(this:GetParent()):GetClientID() + 1
  local info = beInviteTable[index]
  if info and CurMainPlayer and CurMainPlayer.sendActorInvite then
    standReportEvent(getReportSceneID(), "MINI_INVITE_RECEIVE", "Reject", "click")
    CurMainPlayer:sendActorInvite(2, info.targetUin, info.actId)
    if isRefuseCurPlayer then
      local time = getServerTime()
      local uin = info.targetUin
      setkv("ActorInviteRefuseTime" .. uin, time)
    end
  else
    ShowGameTips(GetS(15285))
  end
  removeActorInviteInfo(info)
end

function ActorInviteBtnTimeout(info)
  for index, value in ipairs(beInviteTable) do
    if info.targetUin == value.targetUin then
      if CurMainPlayer and CurMainPlayer.sendActorInvite then
        CurMainPlayer:sendActorInvite(3, info.targetUin, info.actId)
      end
      removeActorInviteInfo(info)
      break
    end
  end
end

local function SetActionTipsInfo(info, id)
  if not (info and info.Desc) or info.Desc == "" then
    return
  end
  local actionTips = getglobal("characteractionTipsFrame")
  local Icon = getglobal("characteractionTipsFrameIcon")
  local Name = getglobal("characteractionTipsFrameName")
  local Desc = getglobal("characteractionTipsFrameDesc")
  local row = math.ceil(id / 8)
  local col = (id - 1) % 8 + 1
  actionTips:SetPoint("topleft", "ActionLibraryFrame", "topleft", -170 + (col - 1) * 94, 180 + (row - 1) * 96)
  actionTips:Show()
  Icon:SetTexture("ui/animact/" .. info.icon .. ".png")
  Name:SetText(info.Name)
  Desc:SetText(info.Desc)
end

function OnMouseEnter_PCShowActionTips()
  local id = this:GetClientID()
  if ActionLibraryTable and ActionLibraryTable[id] and ActionLibraryTable[id].Desc then
    SetActionTipsInfo(ActionLibraryTable[id], id)
  end
end

function OnMouseLeave_PCShowActionTips()
  getglobal("characteractionTipsFrame"):Hide()
end

function ShowActionTipsMobile_MouseDownUpdate()
  if arg1 >= 0.5 and GetClientInfo():isMobile() then
    local id = this:GetClientID()
    if ActionLibraryTable and ActionLibraryTable[id] and ActionLibraryTable[id].Desc then
      SetActionTipsInfo(ActionLibraryTable, id)
    end
  end
end

function ShowActionTipsMobile_MouseUp()
  if GetClientInfo():isMobile() then
    getglobal("characteractionTipsFrame"):Hide()
  end
end

local function AccountIsUsingSkin(skinID)
  return AccountManager:getRoleSkinModel() == skinID
end

local KEY_SKIN_FIRST_USE_INGAME = "KEY_SKIN_FIRST_USE_INGAME"
local KEY_SKIN_LAST_USE_INGAME = "KEY_SKIN_LAST_USE_INGAME"

local function AccountIsFirstTimeUseSkinInGame(skinID)
  local uin = CurMainPlayer and CurMainPlayer:getUin() or 0
  return getkv(KEY_SKIN_FIRST_USE_INGAME .. uin .. skinID)
end

function IsAccountLastTimeUsedSkin()
  local curSkinID = 0
  local uin = CurMainPlayer and CurMainPlayer:getUin() or 0
  local lastSkinID = getkv(KEY_SKIN_LAST_USE_INGAME .. uin) or 0
  if CurMainPlayer ~= nil and CurMainPlayer.getSkinID then
    curSkinID = GetMyInMapCurSkinId()
  end
  setAccountLastTimeUsedSkin(curSkinID)
  return tonumber(curSkinID) ~= tonumber(lastSkinID)
end

function AccountSetUnFirstTimeUseSkinInGame(skinID)
  local uin = CurMainPlayer and CurMainPlayer:getUin() or 0
  setkv(KEY_SKIN_FIRST_USE_INGAME .. uin .. skinID, true)
end

function setAccountLastTimeUsedSkin(skinID)
  local uin = CurMainPlayer and CurMainPlayer:getUin() or 0
  setkv(KEY_SKIN_LAST_USE_INGAME .. uin, skinID)
end

function showActionBarReddot()
  local isShow = false
  local skinID = 0
  if CurMainPlayer ~= nil and CurMainPlayer.getSkinID then
    skinID = GetMyInMapCurSkinId()
  end
  for i = 1, MAX_ACTION_CUT_NUM do
    local RedDot = getglobal("ExpressionShortcut" .. i .. "RedDot")
    RedDot:Hide()
    if 0 < ActionShortCutTable[i].SkinID2 and skinID == ActionShortCutTable[i].SkinID then
      if not AccountIsFirstTimeUseSkinInGame(skinID) then
        RedDot:Show()
      end
      standReportEvent(getReportSceneID(), "MINI_QUICK_WORD", "interaction", "view", {
        standby1 = ActionShortCutTable[i].ID
      })
    end
  end
  AccountSetUnFirstTimeUseSkinInGame(skinID)
end

function showActorInviteReddot()
  local isShow = false
  local skinID = 0
  if CurMainPlayer ~= nil and CurMainPlayer.getSkinID then
    skinID = GetMyInMapCurSkinId()
  end
  local num = DefMgr:getPlayActDefNum()
  for i = 1, num do
    local def = DefMgr:getPlayActDefByIndex(i - 1)
    if def and 0 < def.SkinID2 and def.SkinID == skinID and not AccountIsFirstTimeUseSkinInGame(skinID) then
      isShow = true
      break
    end
  end
  return isShow
end

function getActInviteDefById(Id)
  local actInviteDef
  local num = DefMgr:getPlayActDefNum()
  for i = 1, num do
    local def = DefMgr:getPlayActDefByIndex(i - 1)
    if def and def.ID == Id then
      actInviteDef = def
      break
    end
  end
  return actInviteDef
end

function getReportSceneID()
  local sceneID = "1003"
  return sceneID
end

function getShedulerTransfer()
  return schedulerTransfer
end

function reportCharacteractionStandData(oID, evCode)
  standReportEvent(getReportSceneID(), "MINI_TOOL_BAR", oID, evCode)
end
