function UpdateBossHpFrame(hp, monsterId)
  local BossHpFrame = getglobal("BossHpFrame")
  
  if hp <= 0 then
    getglobal("BossHpFrameHp"):Hide()
    getglobal("BossHpFrameIcon"):Hide()
    getglobal("BossHpFrameName"):Hide()
    getglobal("BossHpFrameHpBkg"):Hide()
    getglobal("BossHpFrameHp"):Hide()
    getglobal("BossHpFrameHpShield"):Hide()
    UpdateBossHpShieldEffect(false)
  else
    getglobal("BossHpFrame"):Show()
    getglobal("BossHpFrameHp"):Show()
    getglobal("BossHpFrameIcon"):Show()
    getglobal("BossHpFrameName"):Show()
    getglobal("BossHpFrameHpBkg"):Show()
    getglobal("BossHpFrameHp"):Show()
    UpdateBossHpShieldEffect(true, 1)
    local monsterDef = MonsterCsv:get(monsterId)
    if monsterDef ~= nil then
      getglobal("BossHpFrameName"):SetText(monsterDef.Name)
      local totalHp = monsterDef.Life
      if CurWorld:isExtremityMode() and 0 < monsterDef.LifeIncrease then
        totalHp = math.floor(totalHp * monsterDef.LifeIncrease)
      end
      width = 442 * (hp / totalHp)
      getglobal("BossHpFrameHp"):SetWidth(width)
    end
  end
end

function UpdateBossHpFrame2(hp, timestep, monsterId)
  local BossHpFrame = getglobal("BossHpFrame")
  if hp <= 0 then
    getglobal("BossHpFrameHp2"):Hide()
    getglobal("BossHpFrameIcon2"):Hide()
    getglobal("BossHpFrameName2"):Hide()
    getglobal("BossHpFrameHpBkg2"):Hide()
    getglobal("BossHpFrameHp2"):Hide()
    getglobal("BossHpFrameTimeBkg2"):Hide()
    getglobal("BossHpFrameTime2"):Hide()
    getglobal("BossHpFrameTime2_1"):Hide()
  else
    getglobal("BossHpFrame"):Show()
    getglobal("BossHpFrameHp2"):Show()
    getglobal("BossHpFrameIcon2"):Show()
    getglobal("BossHpFrameName2"):Show()
    getglobal("BossHpFrameHpBkg2"):Show()
    getglobal("BossHpFrameHp2"):Show()
    getglobal("BossHpFrameTimeBkg2"):Show()
    getglobal("BossHpFrameTime2"):Hide()
    getglobal("BossHpFrameTime2_1"):Hide()
    local monsterDef = MonsterCsv:get(monsterId)
    if monsterDef ~= nil then
      getglobal("BossHpFrameName2"):SetText(monsterDef.Name)
      local totalHp = monsterDef.Life
      if CurWorld:isExtremityMode() and 0 < monsterDef.LifeIncrease then
        totalHp = math.floor(totalHp * monsterDef.LifeIncrease)
      end
      width = 442 * hp
      width_t = 442 * timestep
      getglobal("BossHpFrameHp2"):SetWidth(width)
      getglobal("BossHpFrameTime2"):SetWidth(width_t)
      getglobal("BossHpFrameTime2_1"):SetWidth(width_t)
      if timestep < 0.3 then
        getglobal("BossHpFrameTime2"):Show()
      else
        getglobal("BossHpFrameTime2_1"):Show()
      end
    end
  end
end

function UpdateBossHpShieldEffect(isOpen, type)
  type = type or 1
  if isOpen then
    getglobal("BossHpFrameHpShieldEffect"):Show()
    if type == 1 then
      getglobal("BossHpFrameHpShieldEffect"):addBackgroundEffect("particles/ui_boss_hudun.ent", -1, 100, -400)
    elseif type == 2 then
      getglobal("BossHpFrameHpShieldEffect"):addBackgroundEffect("particles/ui_boss_fire.ent", -1, 100, -400)
    end
  else
    getglobal("BossHpFrameHpShieldEffect"):Hide()
  end
end

local DialogueItems = {}
local DialogueCheck = 0
local DialogueShowTime = 1.5

function BossHpFrame_OnLoad()
  this:setUpdateTime(0.05)
  BossHpFrame_AddGameEvent()
  getglobal("BossHpFrameHp"):Hide()
  getglobal("BossHpFrameIcon"):Hide()
  getglobal("BossHpFrameName"):Hide()
  getglobal("BossHpFrameHpBkg"):Hide()
  getglobal("BossHpFrameHp"):Hide()
  getglobal("BossHpFrameHp2"):Hide()
  getglobal("BossHpFrameIcon2"):Hide()
  getglobal("BossHpFrameName2"):Hide()
  getglobal("BossHpFrameHpBkg2"):Hide()
  getglobal("BossHpFrameHp2"):Hide()
  getglobal("BossHpFrameTimeBkg2"):Hide()
  getglobal("BossHpFrameTime2"):Hide()
  getglobal("BossHpFrameTime2_1"):Hide()
  getglobal("BossHpFrameHpShield"):Hide()
end

function BossHpFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.LeaveWorld, function(context)
    NewEventBridgeOldEvent(GameEventType.LeaveWorld, context)
    arg1 = GameEventType.LeaveWorld
    BossHpFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.GameDialogue, function(context)
    NewEventBridgeOldEvent(GameEventType.GameDialogue, context)
    arg1 = GameEventType.GameDialogue
    BossHpFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.BlockDialogue, function(context)
    NewEventBridgeOldEvent(GameEventType.BlockDialogue, context)
    arg1 = GameEventType.BlockDialogue
    BossHpFrame_OnEvent()
  end)
end

function BossHpFrame_OnEvent()
  if arg1 == "GIE_GAME_DIALOGUE" then
    local ge = GameEventQue:getCurEvent()
    local text = ge.body.dialogue.info
    table.insert(DialogueItems, {text = text})
  elseif arg1 == "GIE_BLOCK_DIALOGUE" then
    local ge = GameEventQue:getCurEvent()
    local title = ge.body.blockdlg.title
    local content = ge.body.blockdlg.content
    newUpdatePlotFrame(title, content)
  elseif arg1 == "GIE_LEAVE_WORLD" then
    DialogueItems = {}
    DialogueCheck = 0
  end
end

function ShowBossDialogue()
  if DialogueItems[1] then
    if getglobal("BossHpFrame"):IsShown() then
      DialogueCheck = 1
      DialogueShowTime = 1.5
      getglobal("BossHpFrameDialogueBkg"):Show()
      getglobal("BossHpFrameDialogue"):SetText(DialogueItems[1].text)
    end
    table.remove(DialogueItems, 1)
  end
end

function BossHpFrame_OnShow()
end

function BossHpFrame_OnHide()
  getglobal("BossHpFrameHp"):Hide()
  getglobal("BossHpFrameHp2"):Hide()
  getglobal("BossHpFrameIcon2"):Hide()
  getglobal("BossHpFrameName2"):Hide()
  getglobal("BossHpFrameHpBkg2"):Hide()
  getglobal("BossHpFrameHp2"):Hide()
  getglobal("BossHpFrameTimeBkg2"):Hide()
  getglobal("BossHpFrameTime2"):Hide()
  getglobal("BossHpFrameTime2_1"):Hide()
end

function BossHpFrame_OnUpdate()
  if DialogueCheck == 0 then
    ShowBossDialogue()
  end
  local BossHpFrameDialogueBkg = getglobal("BossHpFrameDialogueBkg")
  local BossHpFrameDialogue = getglobal("BossHpFrameDialogue")
  if BossHpFrameDialogueBkg:IsShown() then
    DialogueShowTime = DialogueShowTime - arg1
    if DialogueShowTime < 0 then
      BossHpFrameDialogueBkg:Hide()
      BossHpFrameDialogue:SetText("")
      BossHpFrameDialogueBkg:SetBlendAlpha(1)
      BossHpFrameDialogue:SetBlendAlpha(1)
      DialogueCheck = 0
    else
      local alpha = DialogueShowTime / 1.5
      if alpha < 0 then
        alpha = 0
      end
      BossHpFrameDialogueBkg:SetBlendAlpha(alpha)
      BossHpFrameDialogue:SetBlendAlpha(alpha)
    end
  end
end

t_InstanceGoal = {
  {
    id = 1,
    mapid = 1,
    stringId = 2001,
    titleId = 496,
    descId = 2000,
    neednum = 1,
    arrynum = 0
  },
  {
    id = 2,
    mapid = 1,
    stringId = 2003,
    titleId = 496,
    descId = 2002,
    neednum = 1,
    arrynum = 0
  },
  {
    id = 3,
    mapid = 1,
    stringId = 2005,
    titleId = 496,
    descId = 2004,
    neednum = 1,
    arrynum = 0
  },
  {
    id = 4,
    mapid = 1,
    stringId = 2007,
    titleId = 496,
    descId = 2006,
    neednum = 1,
    arrynum = 0
  },
  {
    id = 5,
    mapid = 1,
    stringId = 2009,
    titleId = 496,
    descId = 2008,
    neednum = 1,
    arrynum = 0
  },
  {
    id = 6,
    mapid = 1,
    stringId = 2011,
    titleId = 496,
    descId = 2010,
    neednum = 1,
    arrynum = 0
  },
  {
    id = 2,
    mapid = 0,
    stringId = 85601,
    titleId = 85602,
    descId = 85603,
    neednum = 1,
    arrynum = 0
  },
  {
    id = 3,
    mapid = 0,
    stringId = 85604,
    titleId = 85605,
    descId = 85606,
    neednum = 1,
    arrynum = 0
  },
  {
    id = 4,
    mapid = 0,
    stringId = 85613,
    titleId = 85614,
    descId = 85615,
    neednum = 1,
    arrynum = 0
  }
}
t_CurIntanceGoal = {}
local DelayTime = 2
local IsComplete = false
local IsNeedInit = true
local IsPopup = true
local PopupDistance = 0

function ClearInstanceData()
  for i = 1, #t_InstanceGoal do
    t_InstanceGoal[i].arrynum = 0
  end
  IsNeedInit = true
end

function GetRemainGoalNum()
  for i = 1, #t_CurIntanceGoal do
    if t_CurIntanceGoal[i].neednum > t_CurIntanceGoal[i].arrynum then
      return i
    end
  end
  return #t_CurIntanceGoal + 1
end

function SetCurIntanceGoal(mapid)
  t_CurIntanceGoal = {}
  for i = 1, #t_InstanceGoal do
    if t_InstanceGoal[i].mapid == mapid and t_InstanceGoal[i].arrynum < t_InstanceGoal[i].neednum then
      table.insert(t_CurIntanceGoal, t_InstanceGoal[i])
    end
  end
  IsNeedInit = true
  InstanceTaskFrame_OnShow()
end

function SetNextIntanceGoal()
  local goalDescFont = getglobal("InstanceTaskFrameGoalDescFont")
  local goalDescTick = getglobal("InstanceTaskFrameGoalDescTick")
  for i = 1, #t_CurIntanceGoal do
    if t_CurIntanceGoal[i].neednum > t_CurIntanceGoal[i].arrynum then
      local text = GetS(t_CurIntanceGoal[i].stringId)
      local desc = text .. t_CurIntanceGoal[i].arrynum .. "/" .. t_CurIntanceGoal[i].neednum
      goalDescFont:SetText(desc)
      IsPopup = true
      DelayTime = 2
      local scale = UIFrameMgr:GetScreenScaleY()
      PopupDistance = goalDescFont:GetTextExtentWidth(desc) / scale
      goalDescFont:SetPoint("topleft", "InstanceTaskFrameGoalDesc", "topleft", -PopupDistance, 0)
      goalDescTick:Hide()
      goalDescTick:SetPoint("left", "InstanceTaskFrameGoalDescFont", "left", PopupDistance + 3, -5)
      return
    end
  end
  goalDescFont:SetText("")
  goalDescTick:Hide()
  getglobal("InstanceTaskFrame"):Hide()
  if CurMainPlayer:getCurWorldMapId() == 0 then
    local goalNum = GetRemainGoalNum()
    if goalNum > #t_CurIntanceGoal then
      for k, v in pairs(t_InstanceGoal) do
        v.arrynum = 0
      end
      IsNeedInit = true
    end
  end
end

function InstanceTaskFrame_OnLoad()
  this:setUpdateTime(0.05)
  InstanceTaskFrame_AddGameEvent()
end

function InstanceTaskFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MissionComplete, function(context)
    NewEventBridgeOldEvent(GameEventType.MissionComplete, context)
    arg1 = GameEventType.MissionComplete
    InstanceTaskFrame_OnEvent()
  end)
end

function InstanceTaskFrame_OnEvent()
  if arg1 == "GIE_MISSION_COMPLETE" then
    IsNeedInit = false
    local ge = GameEventQue:getCurEvent()
    local id = ge.body.mission.id
    UpdateInstanceTask(id)
  end
end

function UpdateInstanceTask(id)
  print("UpdateInstanceTask", id, t_CurIntanceGoal)
  for i = 1, #t_CurIntanceGoal do
    if t_CurIntanceGoal[i].id == id then
      t_CurIntanceGoal[i].arrynum = t_CurIntanceGoal[i].arrynum + 1
      if t_CurIntanceGoal[i].arrynum > t_CurIntanceGoal[i].neednum then
        t_CurIntanceGoal[i].arrynum = t_CurIntanceGoal[i].neednum
      end
      getglobal("InstanceTaskFrameGoalBtn"):Show()
      getglobal("InstanceTaskFrameGoalBtnNum"):SetText(i)
      local text = GetS(t_CurIntanceGoal[i].stringId)
      local desc = text .. t_CurIntanceGoal[i].arrynum .. "/" .. t_CurIntanceGoal[i].neednum
      local goalDescFont = getglobal("InstanceTaskFrameGoalDescFont")
      local goalDescTick = getglobal("InstanceTaskFrameGoalDescTick")
      goalDescFont:SetText(desc)
      if t_CurIntanceGoal[i].arrynum == t_CurIntanceGoal[i].neednum then
        IsComplete = true
        DelayTime = 2
        local scale = UIFrameMgr:GetScreenScaleY()
        PopupDistance = goalDescFont:GetTextExtentWidth(desc) / scale
        goalDescFont:SetPoint("topleft", "InstanceTaskFrameGoalDesc", "topleft", -PopupDistance, 0)
        goalDescTick:Show()
        goalDescTick:SetPoint("left", "InstanceTaskFrameGoalDescFont", "left", PopupDistance + 3, -5)
        PopupDistance = PopupDistance + 35
        IsPopup = true
      else
      end
    end
  end
end

function InstanceTaskFrame_OnShow()
  getglobal("InstanceTaskFrame"):Hide()
  do return end
  if IsNeedInit then
    getglobal("InstanceTaskFrameGoalBtn"):Show()
    getglobal("InstanceTaskFrameGoalBtnNum"):SetText(1)
    if #t_CurIntanceGoal == 0 then
      return
    end
    local text = GetS(t_CurIntanceGoal[1].stringId)
    local desc = text .. t_CurIntanceGoal[1].arrynum .. "/" .. t_CurIntanceGoal[1].neednum
    local goalDescFont = getglobal("InstanceTaskFrameGoalDescFont")
    goalDescFont:SetText(desc)
    local scale = UIFrameMgr:GetScreenScaleY()
    PopupDistance = goalDescFont:GetTextExtentWidth(desc) / scale
    goalDescFont:SetPoint("topleft", "InstanceTaskFrameGoalDesc", "topleft", -PopupDistance, 0)
    local goalDescTick = getglobal("InstanceTaskFrameGoalDescTick")
    goalDescTick:Hide()
    goalDescTick:SetPoint("left", "InstanceTaskFrameGoalDescFont", "left", PopupDistance + 3, -5)
    getglobal("InstanceTaskFrameGoalBtnTick"):Hide()
    DelayTime = 2
    IsPopup = true
  end
end

function InstanceTaskFrame_OnClick()
  local IntroduceFrame = getglobal("IntroduceFrame")
  if IntroduceFrame:IsShown() then
    IntroduceFrame:Hide()
  else
    IntroduceFrame:Show()
  end
end

function InstanceTaskFrameGoalBtn_OnClick()
  local IntroduceFrame = getglobal("IntroduceFrame")
  if IntroduceFrame:IsShown() then
    IntroduceFrame:Hide()
  else
    IntroduceFrame:Show()
  end
end

local PopupSpeed = 4

function InstanceTaskFrame_OnUpdate()
  if IsPopup then
    PopupSpeed = (PopupDistance + 3) / DelayTime
    DelayTime = DelayTime - arg1
    if 0 < DelayTime then
      PopupDistance = PopupDistance - PopupSpeed * arg1
      if -3 <= PopupDistance then
        getglobal("InstanceTaskFrameGoalDescFont"):SetPoint("topleft", "InstanceTaskFrameGoalDesc", "topleft", -PopupDistance, 0)
      else
        getglobal("InstanceTaskFrameGoalDescFont"):SetPoint("topleft", "InstanceTaskFrameGoalDesc", "topleft", -3, 0)
      end
    else
      getglobal("InstanceTaskFrameGoalDescFont"):SetPoint("topleft", "InstanceTaskFrameGoalDesc", "topleft", -3, 0)
      IsPopup = false
      PopupDistance = 0
      if IsComplete then
        IsComplete = false
        local goalNum = GetRemainGoalNum()
        local goalBtnNum = getglobal("InstanceTaskFrameGoalBtnNum")
        local goalBtnTick = getglobal("InstanceTaskFrameGoalBtnTick")
        if goalNum <= #t_CurIntanceGoal then
          goalBtnNum:SetText(goalNum)
          goalBtnTick:Hide()
        else
          goalBtnNum:SetText("")
          goalBtnTick:Show()
        end
        SetNextIntanceGoal()
      end
    end
  end
end

function IntroduceFrame_OnShow()
  HideAllFrame("IntroduceFrame", true)
  local goalDesc = getglobal("IntroduceFrameGoalDesc")
  for i = 1, #t_CurIntanceGoal do
    if t_CurIntanceGoal[i].neednum > t_CurIntanceGoal[i].arrynum then
      local text = GetS(t_CurIntanceGoal[i].titleId)
      getglobal("IntroduceFrameTitle"):SetText(text)
      text = GetS(t_CurIntanceGoal[i].descId)
      getglobal("IntroduceFrameDesc"):SetText(text, 224, 220, 202)
      text = GetS(t_CurIntanceGoal[i].stringId)
      goalDesc:Clear()
      goalDesc:SetText(text, 255, 218, 10)
      getglobal("IntroduceFrameTick"):Hide()
      return
    elseif i == #t_CurIntanceGoal then
      local text = GetS(t_CurIntanceGoal[i].titleId)
      getglobal("IntroduceFrameTitle"):SetText(text)
      text = GetS(t_CurIntanceGoal[i].descId)
      getglobal("IntroduceFrameDesc"):SetText(text, 224, 220, 202)
      text = GetS(t_CurIntanceGoal[i].stringId)
      goalDesc:Clear()
      goalDesc:SetText(text, 255, 218, 10)
      local scale = UIFrameMgr:GetScreenScaleY()
      local width = goalDesc:GetTextExtentWidth(text) / scale
      getglobal("IntroduceFrameTick"):SetPoint("center", "IntroduceFrameGoalDesc", "center", width + 30, -8)
      getglobal("IntroduceFrameTick"):Show()
    end
  end
end

function IntroduceFrame_OnHide()
  ShowMainFrame()
end

function IntroduceFrame_OnClick()
  getglobal("IntroduceFrame"):Hide()
end

function UpdatePlotFrame(title, content)
  getglobal("PlotFrameTitle"):SetText(GetS(title))
  getglobal("PlotFrameDesc"):SetText(GetS(content), 216, 187, 142)
  if not getglobal("PlotFrame"):IsShown() then
    getglobal("PlotFrame"):Show()
  end
end

function PlotFrame_OnClick()
  getglobal("PlotFrame"):Hide()
end

function PlotFrame_OnShow()
  if not getglobal("PlotFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
end

function PlotFrame_OnHide()
  if not getglobal("PlotFrame"):IsRehide() and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
end

function MonumentFrame_OnShow()
  HideAllFrame("MonumentFrame", false)
  getglobal("MonumentFrameDesc"):SetText("\228\186\1422015\229\185\1808\230\156\1368\230\151\165\230\136\152\232\131\156\228\186\134\228\184\128\228\187\163\233\187\145\233\190\153!\230\140\145\230\136\152\230\151\182\233\151\1805\229\136\134\233\146\159", 255, 255, 255)
end

function MonumentFrame_OnClick()
  getglobal("MonumentFrame"):Hide()
end

function UpdateHPBuffShield(s)
  print("UpdateHPBuffShield", s)
  if getglobal("BossHpFrameHp"):IsShown() then
    if s == 1 then
      getglobal("BossHpFrameHpShield"):Show()
    else
      getglobal("BossHpFrameHpShield"):Hide()
    end
  end
end
