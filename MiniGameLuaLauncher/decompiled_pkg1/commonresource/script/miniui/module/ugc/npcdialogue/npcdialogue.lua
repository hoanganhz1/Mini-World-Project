local npcDialogue = Class("npcDialogue")
local instance

function npcDialogue:GetInst()
  if instance == nil then
    instance = ClassList.npcDialogue.instance()
  end
  return instance
end

function npcDialogue:Init()
  MiniLog(" npcDialogue:Init")
  self.t_InteractListData = {}
  self.OpenDialogueByItemID = 0
  SubscribeGameEvent(nil, GameEventType.OpenDialogue, function(context)
    NewEventBridgeOldEvent(GameEventType.OpenDialogue, context)
    local ge = GameEventQue:getCurEvent()
    local param = {}
    param.x = ge.body.opendialogueinfo.x or 0
    param.y = ge.body.opendialogueinfo.y or 0
    param.z = ge.body.opendialogueinfo.z or 0
    param.itemid = ge.body.opendialogueinfo.itemid
    self:OpenNpcDialogueFrame(param)
  end)
  SubscribeGameEvent(nil, GameEventType.CloseDialogue, function(context)
    NewEventBridgeOldEvent(GameEventType.CloseDialogue, context)
    local ge = GameEventQue:getCurEvent()
    self:CloseNpcDialogueFrame()
    if GetInst("MiniUIManager"):IsShown("NpcTaskAutoGen") then
      GetInst("MiniUIManager"):CloseUI("NpcTaskAutoGen")
    end
  end)
  SubscribeGameEvent(nil, GameEventType.NpcShopOpen, function(context)
    NewEventBridgeOldEvent(GameEventType.NpcShopOpen, context)
    SceneEditorUIInterface:OpenUI("NpcShop", "miniui/miniworld/NpcTalkSet", "NpcShopAutoGen", {})
  end)
  SubscribeGameEvent(nil, GameEventType.NpcShopRefreshShop, function(context)
    NewEventBridgeOldEvent(GameEventType.NpcShopRefreshShop, context)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("NpcShop")
    if ctrl then
      local ge = GameEventQue:getCurEvent()
      ctrl:notifyBuyResult(ge.body.gameevent.result)
    end
  end)
end

function npcDialogue:Reset()
  self.t_InteractListData = {}
end

function npcDialogue:GetOpenDialogueByItemID()
  return self.OpenDialogueByItemID
end

function npcDialogue:SetOpenDialogueByItemID(id)
  self.OpenDialogueByItemID = id
end

function npcDialogue:LoadNpcInteractDefData(OpenDialogueByItemID)
  local interactPlotType = CurMainPlayer:getCurInteractPlotType()
  local num = DefMgr:getNpcPlotConfigurableDefNum()
  for i = 1, num do
    local curdef = DefMgr:getNpcPlotConfigurableDefByIndex(i - 1)
    if curdef and curdef.InteractID == OpenDialogueByItemID and curdef.InteractType == interactPlotType then
      table.insert(self.t_InteractListData, {
        InteractionType = DIRECT_INTERACT,
        ID = OpenDialogueByItemID,
        def = curdef
      })
    end
  end
end

function npcDialogue:AddInteractByItemSkill(skillfuncDef, t, index)
  local funcDef = skillfuncDef:getSkillFunction(index)
  if funcDef and funcDef.oper_id == 10 then
    table.insert(t, {
      InteractionType = funcDef.func.interactfun.type,
      ID = funcDef.func.interactfun.id
    })
  end
end

function npcDialogue:LoadNpcInteractData(OpenDialogueByItemID)
  self.t_InteractListData = {}
  self:LoadNpcInteractDefData(OpenDialogueByItemID)
  if OpenedDialogueMob then
    local interactNum = 0
    local num = OpenedDialogueMob:getInteractNum()
    for i = 1, num do
      local interactDef = OpenedDialogueMob:getInteractDef(i - 1)
      if interactDef and interactDef.Show then
        table.insert(self.t_InteractListData, interactDef)
        if interactDef.InteractionType == PLOT_INTERACT then
          interactNum = interactNum + 1
        end
      end
    end
    local can_opendev = OpenedDialogueMob:getCanOpenDevStore()
    if can_opendev then
      table.insert(self.t_InteractListData, 1, {InteractionType = DSTORE_INTERACT})
    end
  else
    local itemDef = ItemDefCsv:get(OpenDialogueByItemID) or MonsterCsv:get(OpenDialogueByItemID)
    if not itemDef then
      return
    end
    local skillidNum = itemDef.getSkinIDNum and itemDef:getSkinIDNum() or 0
    for i = 1, skillidNum do
      local skillfuncDef = ItemSkillDefCsv:get(itemDef:getSkinID(i - 1))
      if skillfuncDef then
        local funcNum = skillfuncDef:getSkillFunctionNum()
        for j = 1, funcNum do
          self:AddInteractByItemSkill(skillfuncDef, self.t_InteractListData, j - 1)
        end
      end
    end
  end
  table.insert(self.t_InteractListData, {InteractionType = EXIT_INTERACT})
end

function npcDialogue:OpenNpcDialogueFrame(param)
  self:CloseNpcDialogueFrame()
  local OpenDialogueByItemID = param.itemid or 0
  self:SetOpenDialogueByItemID(OpenDialogueByItemID)
  if not OpenedDialogueMob and OpenDialogueByItemID == 0 then
    return
  end
  self:LoadNpcInteractData(OpenDialogueByItemID)
  local t_InteractListData = self.t_InteractListData
  if #t_InteractListData < 2 then
    self:Reset()
    return
  end
  if #t_InteractListData == 2 then
    if t_InteractListData[1].InteractionType == STORE_INTERACT then
      CurMainPlayer:reqGetNpcShopInfo(t_InteractListData[1].ID)
      self:Reset()
      return
    elseif t_InteractListData[1].InteractionType == DSTORE_INTERACT then
      if not CurWorld:isGameMakerMode() then
        if OpenedDialogueMob then
          local monsterDef = OpenedDialogueMob:getMonsterDef()
          if monsterDef then
            local config = monsterDef.OpenStoreConfig or ""
            ShowDeveloperStoreTab(config)
          else
            ShowDeveloperStore()
          end
        else
          ShowDeveloperStore()
        end
      end
      self:Reset()
      return
    end
  end
  param.t_InteractListData = t_InteractListData
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/c_ingame",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/adventure",
    "miniui/miniworld/c_login"
  })
  SceneEditorUIInterface:OpenUI("npcDialogueFrame", "miniui/miniworld/adventure", "npcDialogueFrameAutoGen", param)
end

function npcDialogue:CloseNpcDialogueFrame()
  if GetInst("MiniUIManager"):IsShown("npcDialogueFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("npcDialogueFrameAutoGen")
  end
end

function NpcInteractAnswerOnClick(answerDef)
  if GetInst("MiniUIManager"):GetCtrl("npcDialogueFrame") then
    return GetInst("MiniUIManager"):GetCtrl("npcDialogueFrame"):NpcInteractAnswerOnClick(answerDef)
  end
end

function CompleteTask(taskid)
  if GetInst("MiniUIManager"):GetCtrl("npcDialogueFrame") then
    return GetInst("MiniUIManager"):GetCtrl("npcDialogueFrame"):CompleteTask(taskid)
  end
end

function AcceptTask(taskid, plotid)
  if GetInst("MiniUIManager"):GetCtrl("npcDialogueFrame") then
    return GetInst("MiniUIManager"):GetCtrl("npcDialogueFrame"):AcceptTask(taskid, plotid)
  end
end

function OpenFarmStore()
  local ctr = GetInst("UIManager"):GetCtrl("HomeMain")
  ctr:OpenFarmStore()
  GetInst("npcDialogue"):CloseNpcDialogueFrame()
  standReportEvent("623", "MINI_MY_HOMELAND_FARM_NPC_CHAT", "FarmShop", "click")
end

function OpenProcessingManure()
  local ctr = GetInst("UIManager"):GetCtrl("HomeMain")
  ctr:OpenProcessingManure()
  GetInst("npcDialogue"):CloseNpcDialogueFrame()
  standReportEvent("623", "MINI_MY_HOMELAND_FARM_NPC_CHAT", "ManureMaking", "click")
end

function OpenProcessingFodder()
  local ctr = GetInst("UIManager"):GetCtrl("HomeMain")
  ctr:OpenProcessingFodder()
  GetInst("npcDialogue"):CloseNpcDialogueFrame()
  standReportEvent("624", "MINI_MY_HOMELAND_RANCH_NPC_CHAT", "FodderMaking", "click")
end

function OpenExpandFarm()
  HomeLandFarmOpen()
  GetInst("npcDialogue"):CloseNpcDialogueFrame()
  standReportEvent("623", "MINI_MY_HOMELAND_FARM_NPC_CHAT", "FarmAmountUp", "click")
end

function OpenRanchStore()
  local ctr = GetInst("UIManager"):GetCtrl("HomeMain")
  ctr:OpenRanchStore()
  GetInst("npcDialogue"):CloseNpcDialogueFrame()
  standReportEvent("624", "MINI_MY_HOMELAND_RANCH_NPC_CHAT", "RanchShop", "click")
end

function OpenExpandRanch()
  HomeLandRanchOpen()
  GetInst("npcDialogue"):CloseNpcDialogueFrame()
  standReportEvent("624", "MINI_MY_HOMELAND_RANCH_NPC_CHAT", "BreedingLevelUp", "click")
end

function OpenCookStore()
  local ctr = GetInst("UIManager"):GetCtrl("HomeMain")
  ctr:OpenCookStore()
  GetInst("npcDialogue"):CloseNpcDialogueFrame()
  standReportEvent("625", "MINI_MY_HOMELAND_COOKING_NPC_CHAT", "CookingShop", "click")
end

function OpenMenuStore()
  local ctr = GetInst("UIManager"):GetCtrl("HomeMain")
  ctr:OpenMenuStore()
  GetInst("npcDialogue"):CloseNpcDialogueFrame()
  standReportEvent("625", "MINI_MY_HOMELAND_COOKING_NPC_CHAT", "DailyMenu", "click")
end

function OpenCooking()
  local ctr = GetInst("UIManager"):GetCtrl("HomeMain")
  ctr:OpenCooking()
  GetInst("npcDialogue"):CloseNpcDialogueFrame()
end

function OpenMaking()
  local ctr = GetInst("UIManager"):GetCtrl("HomeMain")
  ctr:OpenMaking()
  GetInst("npcDialogue"):CloseNpcDialogueFrame()
end

function openMaterialStore()
  local ctr = GetInst("UIManager"):GetCtrl("HomeMain")
  ctr:openMaterialStore()
  GetInst("npcDialogue"):CloseNpcDialogueFrame()
  standReportEvent("632", "MINI_MY_HOMELAND_CRAFTMAN_NPC_CHAT", "CraftShop", "click")
end

function openDismantle()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("main_disassemble", "miniui/miniworld/homechest", "MiniUIFurnitureMain", {})
  GetInst("npcDialogue"):CloseNpcDialogueFrame()
  standReportEvent("632", "MINI_MY_HOMELAND_CRAFTMAN_NPC_CHAT", "Dismantle", "click")
end

function openGratiaFurniture()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("main_spcialfurniture", "miniui/miniworld/homechest", "MiniUISpecialFurnitureMain", {})
  GetInst("npcDialogue"):CloseNpcDialogueFrame()
  standReportEvent("632", "MINI_MY_HOMELAND_CRAFTMAN_NPC_CHAT", "GratiaFurniture", "click")
end

function ConvertDialogueStr(src)
  if not src then
    return ""
  end
  if string.sub(src, 1, 1) == "@" then
    local stringId = tonumber(string.sub(src, 2, -1))
    if stringId and type(stringId) == "number" then
      return GetS(stringId)
    end
  end
  return src
end

function NpcDialogueSetString(str)
  if GetInst("MiniUIManager"):GetCtrl("npcDialogueFrame") then
    return GetInst("MiniUIManager"):GetCtrl("npcDialogueFrame"):NpcDialogueSetString(str)
  end
end

function CheckHomeLandGuideTaskCall(type)
  if not IsMyHomeMap() then
    return false
  end
  if type == HOMELAND_NPC_HACIENDA then
    standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "FarmBusinessman", "click")
    local res = HomeLandGuideTaskCall("CheckShowTaskDialog", 2)
    if not res then
      standReportEvent("623", "MINI_MY_HOMELAND_FARM_NPC_CHAT", "-", "view")
      standReportEvent("623", "MINI_MY_HOMELAND_FARM_NPC_CHAT", "Close", "view")
      standReportEvent("623", "MINI_MY_HOMELAND_FARM_NPC_CHAT", "FarmShop", "view")
      standReportEvent("623", "MINI_MY_HOMELAND_FARM_NPC_CHAT", "ManureMaking", "view")
      standReportEvent("623", "MINI_MY_HOMELAND_FARM_NPC_CHAT", "FarmAmountUp", "view")
      NpcDialogueSetString("HOMELAND_NPC_HACIENDA")
    end
    return res
  elseif type == HOMELAND_NPC_RANCH then
    standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "RanchBusinessman", "click")
    local res = HomeLandGuideTaskCall("CheckShowTaskDialog", 6)
    if not res then
      standReportEvent("624", "MINI_MY_HOMELAND_RANCH_NPC_CHAT", "-", "view")
      standReportEvent("624", "MINI_MY_HOMELAND_RANCH_NPC_CHAT", "Close", "view")
      standReportEvent("624", "MINI_MY_HOMELAND_RANCH_NPC_CHAT", "RanchShop", "view")
      standReportEvent("624", "MINI_MY_HOMELAND_RANCH_NPC_CHAT", "FodderMaking", "view")
      standReportEvent("624", "MINI_MY_HOMELAND_RANCH_NPC_CHAT", "BreedingLevelUp", "view")
      NpcDialogueSetString("HOMELAND_NPC_RANCH")
    end
    return res
  elseif type == HOMELAND_NPC_PETEXPEDITION then
    return HomeLandGuideTaskCall("CheckShowTaskDialog", 8)
  elseif type == HOMELAND_NPC_SMITH then
    standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "ProductionNPC", "click")
    local res = HomeLandGuideTaskCall("CheckShowTaskDialog", 14)
    if not res then
      standReportEvent("632", "MINI_MY_HOMELAND_CRAFTMAN_NPC_CHAT", "-", "view")
      standReportEvent("632", "MINI_MY_HOMELAND_CRAFTMAN_NPC_CHAT", "Close", "view")
      standReportEvent("632", "MINI_MY_HOMELAND_CRAFTMAN_NPC_CHAT", "CraftShop", "view")
      standReportEvent("632", "MINI_MY_HOMELAND_CRAFTMAN_NPC_CHAT", "Dismantle", "view")
      standReportEvent("632", "MINI_MY_HOMELAND_CRAFTMAN_NPC_CHAT", "GratiaFurniture", "view")
      NpcDialogueSetString("HOMELAND_NPC_SMITH")
    end
    return res
  elseif type == HOMELAND_NPC_COOK then
    standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "CookingNPC", "click")
    local res = HomeLandGuideTaskCall("CheckShowTaskDialog", 12)
    if not res then
      standReportEvent("625", "MINI_MY_HOMELAND_COOKING_NPC_CHAT", "-", "view")
      standReportEvent("625", "MINI_MY_HOMELAND_COOKING_NPC_CHAT", "Close", "view")
      standReportEvent("625", "MINI_MY_HOMELAND_COOKING_NPC_CHAT", "CookingShop", "view")
      standReportEvent("625", "MINI_MY_HOMELAND_COOKING_NPC_CHAT", "DailyMenu", "view")
      NpcDialogueSetString("HOMELAND_NPC_COOK")
    end
    return res
  end
  return false
end

function GetOpenDialogueByItemID()
  return GetInst("npcDialogue"):GetOpenDialogueByItemID()
end

function SetOpenDialogueByItemID(id)
  GetInst("npcDialogue"):SetOpenDialogueByItemID(id)
end

function HomeLandShowNpcDialogueFrame(id)
  CurMainPlayer:setCurInteractPlotType(1)
  local param = {itemid = id}
  GetInst("npcDialogue"):OpenNpcDialogueFrame(param)
end

function NpcShopAdGetItem()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("NpcShop")
  if ctrl then
    ctrl:NpcShopAdGetItem()
  end
end

function IsNpcShopBuyFrameShown()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("NpcShop")
  if ctrl then
    ctrl:IsNpcShopBuyFrameShown()
  end
end

function HideNpcShopBuyFrame()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("NpcShop")
  if ctrl then
    ctrl:onBuyFrameClose()
  end
end

GetInst("npcDialogue")
