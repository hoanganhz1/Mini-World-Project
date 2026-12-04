local FingerStarPosX = 0
local FingerStarPosY = 0
local FingerOffset = 0
local FingerEffectIsShow = false
local FingerEffectSize = 0
local FingerEffectScale = 1
local FingerScale = 1
local ScaleSpeed = 0.1
local FingerTime = 0.5
local FingerDistance = 0
local FingerMotionType = 1
local StepViewEventCode = {
  [1] = "Operation",
  [2] = "MoveGuide",
  [3] = "GoForward",
  [4] = "DrawBack",
  [5] = "TurnLeft",
  [6] = "TurnRight",
  [8] = "MoveToDiamond",
  [9] = "BrokeDiamond",
  [10] = "PickupDiamond",
  [13] = "ChooseDiamond",
  [14] = "PlaceDiamond",
  [15] = "BrokeDiamond2",
  [17] = "MoveToFood",
  [18] = "FullBackPack",
  [19] = "OpenBackPack",
  [20] = "BackPackTips",
  [21] = "ClickProp",
  [22] = "ChangePlace",
  [23] = "ChangeTips",
  [24] = "PickupOthers"
}

function HideGuideFingerFrame()
  local GuideFingerFrame = getglobal("GuideFingerFrame")
  GuideFingerFrame:Hide()
  if getglobal("GuideTipsFrame"):IsShown() then
    getglobal("GuideTipsFrame"):Hide()
  end
  if AccountManager:getCurNoviceGuideTask() == 5 then
    getglobal("GuideTaskFrame"):Show()
    ClientCurGame:stopEffect()
  end
end

function SetGuideFingerInfo(x, y, distance, type, isShowEffect, effectSize, IsShowPushFont)
  FingerStarPosX = x
  FingerStarPosY = y
  FingerMotionType = type
  FingerDistance = distance
  FingerEffectIsShow = isShowEffect
  FingerEffectSize = effectSize
  local GuideFingerFrame = getglobal("GuideFingerFrame")
  local GuideFingerFrameArrow = getglobal("GuideFingerFrameArrow")
  GuideFingerFrame:SetPoint("topleft", "$parent", "topleft", x, y)
  GuideFingerFrameArrow:Hide()
  if IsShowPushFont then
    getglobal("GuideFingerFramePushTitle"):Show()
  else
    getglobal("GuideFingerFramePushTitle"):Hide()
  end
  local GuideFingerFrameEffect = getglobal("GuideFingerFrameEffect")
  if isShowEffect then
    FingerEffectScale = 1
    GuideFingerFrameEffect:SetSize(effectSize, effectSize)
    GuideFingerFrameEffect:SetPoint("center", "GuideFingerFrame", "topleft", 10, 10)
    GuideFingerFrameEffect:Show()
  else
    GuideFingerFrameEffect:Hide()
  end
  if FingerMotionType == 1 then
    GuideFingerFrameArrow:Show()
    GuideFingerFrameArrow:SetAngle(180)
    GuideFingerFrameArrow:SetPoint("topleft", "$parent", "topleft", x, y - 30)
  end
  getglobal("GuideFingerFrameFinger"):SetBlendAlpha(1)
  GuideFingerFrame:Show()
end

function GuideFingerFrame_OnLoad()
  this:setUpdateTime(0.05)
end

function GuideFingerFrame_OnUpdate()
  if FingerEffectIsShow then
    FingerEffectScale = FingerEffectScale - 0.03
    if FingerEffectScale < 0.7 then
      FingerEffectScale = 1
    end
    local size = FingerEffectSize * FingerEffectScale
    getglobal("GuideFingerFrameEffect"):SetSize(size, size)
  end
  local GuideFingerFrame = getglobal("GuideFingerFrame")
  if FingerMotionType == 1 then
    FingerOffset = FingerOffset + 3
    if FingerOffset >= FingerDistance then
      local GuideFingerFrameFinger = getglobal("GuideFingerFrameFinger")
      local alpha = GuideFingerFrameFinger:GetBlendAlpha() - 0.03
      if 0 < alpha then
        GuideFingerFrameFinger:SetBlendAlpha(alpha)
      else
        GuideFingerFrameFinger:SetBlendAlpha(1)
        FingerOffset = 0
      end
    end
    GuideFingerFrame:SetPoint("topleft", "$parent", "topleft", FingerStarPosX + FingerOffset, FingerStarPosY)
  elseif FingerMotionType == 4 then
    FingerOffset = FingerOffset + 5
    if FingerOffset >= FingerDistance then
      FingerOffset = 0
    end
    GuideFingerFrame:SetPoint("topleft", "$parent", "topleft", FingerStarPosX, FingerStarPosY - FingerOffset)
  elseif FingerMotionType == 5 then
    FingerScale = FingerScale + ScaleSpeed
    if 1.5 < FingerScale then
      FingerScale = 1.5
      ScaleSpeed = -0.1
    elseif FingerScale < 1 then
      FingerScale = 1
      ScaleSpeed = 0.1
    end
    local width = 47 * FingerScale
    local height = 61 * FingerScale
    GuideFingerFrame:SetSize(width, height)
  elseif FingerMotionType == 6 then
    FingerScale = FingerScale - 0.025
    if FingerScale <= 0.75 then
      FingerScale = 0.75
      FingerTime = FingerTime - arg1
      if FingerTime < 0 then
        local GuideFingerFrameFinger = getglobal("GuideFingerFrameFinger")
        local alpha = GuideFingerFrameFinger:GetBlendAlpha() - 0.1
        if 0 < alpha then
          GuideFingerFrameFinger:SetBlendAlpha(alpha)
        else
          GuideFingerFrameFinger:SetBlendAlpha(1)
          FingerTime = 0.5
          FingerScale = 1
        end
      else
        FingerScale = 0.75
      end
    end
    local width = 47 * FingerScale
    local height = 61 * FingerScale
    GuideFingerFrame:SetSize(width, height)
  elseif FingerMotionType == 7 then
  end
end

function GuideFingerFrame_OnHide()
end

NoviceClickSwitch = flase
GuideLobby = 0
local StarPointX = 0
local StarPointY = 0
local Direction = 0
local Content = 0

function SetGuideTipsInfo(x, y, direction, text, soundsIdx)
  StarPointX = x
  StarPointY = y
  Direction = direction
  Content = text
  local GuideTipsFrame = getglobal("GuideTipsFrame")
  local GuideTipsFrameHeadIcon = getglobal("GuideTipsFrameHeadIcon")
  local GuideTipsFrameText = getglobal("GuideTipsFrameText")
  local GuideTipsFrameBkg = getglobal("GuideTipsFrameBkg")
  if direction == 0 then
    GuideTipsFrame:SetPoint("topright", "$parent", "topleft", x, y)
    GuideTipsFrameHeadIcon:SetPoint("bottomright", "GuideTipsFrame", "bottomright", 0, 0)
    GuideTipsFrameText:SetText(text, 255, 255, 255)
    local line = GuideTipsFrameText:GetTextLines()
    GuideTipsFrameBkg:SetSize(290, line * 26 + 22)
    GuideTipsFrameBkg:SetPoint("bottomright", "GuideTipsFrame", "bottomright", -30, 0)
    GuideTipsFrameText:SetPoint("topleft", "GuideTipsFrameBkg", "topleft", 20, 15)
  elseif direction == 1 then
    GuideTipsFrame:SetPoint("topleft", "$parent", "topleft", x, y)
    GuideTipsFrameHeadIcon:SetPoint("bottomleft", "GuideTipsFrame", "bottomleft", 0, 0)
    GuideTipsFrameText:SetText(text, 255, 255, 255)
    local line = GuideTipsFrameText:GetTextLines()
    GuideTipsFrameBkg:SetSize(290, line * 26 + 22)
    GuideTipsFrameBkg:SetPoint("bottomleft", "GuideTipsFrame", "bottomleft", 30, 0)
    GuideTipsFrameText:SetPoint("topleft", "GuideTipsFrameBkg", "topleft", 60, 15)
  end
  GuideTipsFrame:Show()
  local taskId = AccountManager:getCurNoviceGuideTask()
  if taskId == 13 then
    getglobal("GuideFontFrame"):Show()
  else
    getglobal("GuideFontFrame"):Hide()
  end
  if soundsIdx ~= nil then
  end
end

function GuideTipsFrame_OnLoad()
  this:setUpdateTime(0.05)
end

function GuideTipsFrame_OnShow()
  NoviceClickSwitch = false
end

local GuideTipsMoveSpeed = 70
local GuideTipsOffset = 0

function GuideTipsFrame_OnUpdate()
  if GuideTipsOffset < 270 then
    GuideTipsOffset = GuideTipsOffset + GuideTipsMoveSpeed
    if 270 < GuideTipsOffset then
      NoviceClickSwitch = true
      GuideTipsOffset = 270
    end
    local GuideTipsFrame = getglobal("GuideTipsFrame")
    if Direction == 0 then
      GuideTipsFrame:SetPoint("topright", "$parent", "topleft", StarPointX - GuideTipsOffset, StarPointY)
    elseif Direction == 1 then
      GuideTipsFrame:SetPoint("topleft", "$parent", "topleft", StarPointX + GuideTipsOffset, StarPointY)
    end
  end
end

function GuideTipsFrame_OnHide()
  GuideTipsOffset = 0
end

local t_GuideTask = {
  {
    taskId = 2,
    finishId = 5,
    lastId = 5,
    goalNum = 0,
    curNum = 0,
    descId = 329
  },
  {
    taskId = 6,
    finishId = 7,
    lastId = 7,
    goalNum = 1,
    curNum = 0,
    descId = 330
  },
  {
    taskId = 8,
    finishId = 11,
    lastId = 11,
    goalNum = 1,
    curNum = 0,
    descId = 331
  },
  {
    taskId = 12,
    finishId = 16,
    lastId = 16,
    goalNum = 1,
    curNum = 0,
    descId = 332
  },
  {
    taskId = 17,
    finishId = 19,
    lastId = 19,
    goalNum = 0,
    curNum = 0,
    descId = 333
  },
  {
    taskId = 20,
    finishId = 25,
    lastId = 25,
    goalNum = 1,
    curNum = 0,
    descId = 334
  }
}

function AddGuideTaskCurNum(taskId, num)
  for i = 1, #t_GuideTask do
    if t_GuideTask[i].taskId == taskId then
      t_GuideTask[i].curNum = t_GuideTask[i].curNum + num
      if t_GuideTask[i].curNum > t_GuideTask[i].goalNum then
        t_GuideTask[i].curNum = t_GuideTask[i].goalNum
      end
    end
  end
end

function NoviceGuideEndFrame_OnShow()
  getglobal("NoviceGuideEndFrameDialogue"):SetText(GetS(850), 55, 54, 49)
  standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "Finish", "view")
  StatisticsTools:send(true, true)
  if not getglobal("NoviceGuideEndFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
end

function NoviceGuideEndFrame_OnHide()
  if not getglobal("NoviceGuideEndFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function GotoNewAdventureWorld()
  EnterMainMenuInfo.DelNoviceMap = true
  EnterMainMenuInfo.GoToGame = true
  RealNameFunc.variable.enterAdventureWorld = true
  EnterMainMenuInfo.GoToGameWorldName = AccountManager:getNickName() .. GetS(59)
  GetClientGameManagerPtr():gotoGame("MainMenuStage")
  if NewbieGuideManager and NewbieGuideManager:IsSwitch() then
    NewbieGuideManager:SetGuideFinishFlag(NewbieGuideManager.GUIDE_FLAG_GO_ALONE, true)
    NewbieGuideManager:SetGuideFlagByPos(NewbieGuideManager.GUIDE_FLAG_GO_ALONE)
  end
end

function NoviceGuideEndFrameStarBtn_OnClick()
  local sconfig = AccountManager.get_antiaddiction_def and AccountManager:get_antiaddiction_def()
  if not gIsSingleGame and not ns_data.hasCheckRealNameAuth and sconfig and sconfig.Auth > 0 and not AccountSafetyCheck:MiniAutonymCheckState() then
    ns_data.hasCheckRealNameAuth = 1
    CheckFcmAccountAudit("NoviceGuideEndFrameStarBtn_OnClick")
  end
  getglobal("NoviceGuideEndFrame"):Hide()
  getglobal("PCInstructionsFrame"):Hide()
  GongNengFrame_SetVipBtnForceHide(false)
  local curOwid = CurWorld:getOWID()
  if IsNewbieWorld(curOwid) then
    StatisticsTools:send(true, true)
    standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "Finish", "click")
  end
  IsFirstEnterNoviceGuide = false
  GotoNewAdventureWorld()
  StatisticsNewWorldType = 1
  GuideLobby = 1
  GetMusicManager():PlaySound2D("sounds/ui/info/guide_info.ogg", 1)
  if GetGuideStep() ~= nil then
    SetGuideStep(3)
  end
  ShopInit()
end

function NoviceGuideEndFrameBackMainMenu_OnClick()
  getglobal("NoviceGuideEndFrame"):Hide()
  getglobal("PCInstructionsFrame"):Hide()
  GongNengFrame_SetVipBtnForceHide(false)
  IsFirstEnterNoviceGuide = false
  GuideLobby = 2
  EnterMainMenuInfo.DelNoviceMap = true
  SetEnterMainMenuBy("NewbieWorld")
  GetClientGameManagerPtr():gotoGame("MainMenuStage")
  GetMusicManager():PlaySound2D("sounds/ui/info/guide_info.ogg", 1)
end

function GuideFontFrame_OnLoad()
  this:setUpdateTime(0.05)
end

local alphaIncSpeed = 0.025
local changeAlpha = alphaIncSpeed
local curAlpha = 0

function GuideFontFrame_OnUpdate()
  curAlpha = curAlpha + changeAlpha
  if 1 < curAlpha then
    curAlpha = 1
    changeAlpha = -alphaIncSpeed * 2
  elseif curAlpha < 0.02 then
    curAlpha = 0.02
    changeAlpha = alphaIncSpeed
  end
  getglobal("GuideFontFrameTips"):SetBlendAlpha(curAlpha)
end

function GuideFontFrame_OnShow()
  getglobal("GuideFontFrameTips"):SetBlendAlpha(1)
end

NpcActor = nil
t_ItemActor = {}
local t_ClientItemId = {}
local CurTaskProgress = 0
local WaitTimeShowEffect = -1
local Finger2_Direction = 0
NewGuideInfo = {statisticsPlotDialogIdx = 1}

function InitNewGuideInfo()
  NewGuideInfo.statisticsPlotDialogIdx = 1
end

function FinishNoviceGuideStep(step)
  local lv = AccountManager:getCurGuideLevel()
  if lv == 1 then
    AccountManager:setCurGuideStep(step + 1)
    ImplementNoviceGuide()
  end
end

function CheckRotateCamera2Npc()
  if NpcActor ~= nil then
    local x = 0
    local y = 0
    local z = 0
    x, y, z = CurMainPlayer:getPointToScreen(x, y, z, NpcActor)
    if 0 <= z and z <= 1 and 500 <= x and x <= 800 and 140 <= y and y <= 580 then
      FinishNoviceGuideStep(1)
    end
  end
end

function CheckMoveCrystal()
  local distance = CurMainPlayer:getDistanceToPos(1500, 9100, 3100)
  if distance <= 380 then
    FinishNoviceGuideStep(8)
    CurMainPlayer:setCameraRotate(25, 1500, 9100, 3150)
    if GetClientInfo():isPC() then
      CurMainPlayer:setMoveInputActive(false)
    end
  elseif distance <= 800 and CurMainPlayer:isShowMoveDir() then
    CurMainPlayer:setTraceBlockState(false)
  elseif 800 < distance and not CurMainPlayer:isShowMoveDir() then
    CurMainPlayer:setTraceBlockState(true)
  end
end

function CheckNoviceGuideProcess()
  local lv = AccountManager:getCurGuideLevel()
  local step = AccountManager:getCurGuideStep()
  if lv == 1 and (step == 10 or step == 11 or step == 13) then
    FinishNoviceGuideStep(step)
  end
end

function MobileNoviceGuide()
  local lv = AccountManager:getCurGuideLevel()
  local step = AccountManager:getCurGuideStep()
  if lv == 1 then
    if step == 1 then
      SetOperateArrowInfo(1, 0, -60)
      SetOperateContent(GetS(819), false, 1)
    elseif step == 2 then
      SetGuideArrowPoint(135, -155, 115, 115, "bottomleft")
      SetOperateFinger2Info(4, 115, -180, 90, "bottomleft")
      SetOperateContent(GetS(822), false, 2)
    elseif step == 3 then
      SetGuideArrowPoint(135, -155, 115, 115, "bottomleft")
      SetOperateFinger2Info(4, 115, -180, 90, "bottomleft")
      SetOperateArrowInfo(1, 0, -60)
      SetOperateContent(GetS(825), false, 3)
    elseif step == 4 then
      SetGuideArrowPoint(135, -155, 115, 115, "bottomleft")
      SetOperateFinger2Info(4, 115, -180, 90, "bottomleft")
      SetOperateArrowInfo(2, 0, -60)
      SetOperateContent(GetS(825))
    elseif step == 5 then
      SetOperateArrowInfo(4, -60, -30)
      SetOperateContent(GetS(826), false, 4)
    elseif step == 6 then
      SetOperateArrowInfo(3, -60, -30)
      SetOperateContent(GetS(826))
    elseif step == 7 then
      SetGuideTask(1)
    elseif step == 8 then
      local itemId = 10
      CurMainPlayer:placeBlock(itemId, 15, 91, 31, DIR_NEG_Y)
      CurMainPlayer:beginTraceBlock(itemId, 1)
      ClientCurGame:playEffect(1550, 9110, 3070, "1027.ent")
      SetOperateContent(GetS(828), false, 6)
    elseif step == 9 then
      Finger2_Direction = 5
      SetOperateContent(GetS(829), false, 7)
    elseif step == 10 then
      ClientCurGame:stopEffect()
      SetOperateContent(GetS(830), false, 8)
      WaitTimeShowEffect = 0.8
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "BrokeDiamond", "click")
    elseif step == 11 then
      ClientCurGame:stopEffect()
      getglobal("PlayShortcut"):Show()
      getglobal("PlayMainFrameBackpack"):Show()
    elseif step == 12 then
      SetGuideArrowPoint(0, -65, 500, 50, "bottom")
      UpdateGuideHollowShade(208, 585, 864, 155, 5)
      SetOperateContent(GetS(832), true, 9)
    elseif step == 13 then
      SetOperatePointArrow2Info(-307, -190, "bottom")
      SetOperateContent(GetS(833), true, 10)
    elseif step == 14 then
      ClientCurGame:playEffectInRoleFront("guide_put.ent")
      SetOperateContent(GetS(834), false, 11)
    elseif step == 15 then
      ClientCurGame:stopEffect()
      Finger2_Direction = 5
      SetOperateContent(GetS(835), false, 12)
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "PlaceDiamond", "click")
    elseif step == 16 then
      SetGuideTask(2)
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "BrokeDiamond2", "click")
    elseif step == 17 then
      CreateGuideClientItem()
      CurMainPlayer:beginTraceBlock(230, 2)
      SetOperateContent(GetS(836), false, 15)
    elseif step == 18 then
      CurMainPlayer:setTraceBlockState(false)
      SetGuideArrowPoint(0, -65, 500, 50, "bottom")
      getglobal("PlayShortcut"):Show()
      getglobal("PlayMainFrameBackpack"):Show()
      UpdateGuideHollowShade(208, 585, 865, 155, 5)
      SetOperateContent(GetS(837), true, 16)
    elseif step == 19 then
      SetOperatePointArrow2Info(330, -190, "bottom")
      SetGuideArrowPoint(360, -65, 50, 50, "bottom")
      SetOperateContent(GetS(838), true, 17)
    elseif step == 20 then
      SetShortcutGuideArrowPoint()
      SetOperateContent(GetS(839), true, 18)
    elseif step == 21 then
      SetGuideArrowPoint(111, -521, 55, 55, "bottom")
      SetOperateFinger2Info(0, 95, -620, 0, "bottom")
      SetOperateContent(GetS(840), true, 19)
    elseif step == 22 then
      SetGuideArrowPoint(-319, -93, 68, 68, "bottom")
      SetOperateFinger2Info(0, -319, -93, 0, "bottom")
      SetOperateContent(GetS(841), true, 20)
    elseif step == 23 then
      SetGuideArrowPoint(-321, -88, 68, 68, "bottom")
      UpdateGuideHollowShade(242, 554, 161, 161, 5)
      SetOperateContent(GetS(842), true, 21)
    elseif step == 24 then
      SetOperateContent(GetS(843), false, 22)
    end
    step = math.floor(step)
    if 1 <= step and step <= 24 then
      local eventName = 9 < step and "G0000" or "G00000"
      eventName = eventName .. step
    end
    if StepViewEventCode[step] then
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", StepViewEventCode[step], "view")
    end
  end
end

function PcNoviceGuide()
  local lv = AccountManager:getCurGuideLevel()
  local step = AccountManager:getCurGuideStep()
  if lv == 1 then
    if step == 1 then
      getglobal("PCInstructionsFrame"):Show()
      getglobal("PCInstructionsFrameContent"):Show()
      getglobal("PCInstructionsFrameContent"):SetClientUserData(0, 1)
      CurMainPlayer:setActionInputActive(false)
    elseif step == 2 then
      SetPcOperateContent(GetS(3531), false, 2)
    elseif step == 3 then
      SetPcOperateContent(GetS(3532), false, 3)
    elseif step == 4 then
      SetPcOperateContent(GetS(3533), false, 4)
    elseif step == 5 then
      SetPcOperateContent(GetS(3534), false, 5)
    elseif step == 6 then
      SetPcOperateContent(GetS(3535), false, 6)
    elseif step == 7 then
      SetGuideTask(1)
    elseif step == 8 then
      local itemId = 10
      CurMainPlayer:placeBlock(itemId, 15, 91, 31, DIR_NEG_Y)
      CurMainPlayer:beginTraceBlock(itemId, 1)
      ClientCurGame:playEffect(1550, 9110, 3070, "1027.ent")
      SetOperateContent(GetS(828), false, 8)
    elseif step == 9 then
      SetPcOperateContent(GetS(3726), false, 9)
      CurMainPlayer:setActionInputActive(true)
    elseif step == 10 then
      CurMainPlayer:setActionInputActive(false)
      CurMainPlayer:setMoveInputActive(true)
      ClientCurGame:stopEffect()
      SetPcOperateContent(GetS(3727), false, 8)
      WaitTimeShowEffect = 0.8
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "BrokeDiamond", "click")
    elseif step == 11 then
      ClientCurGame:stopEffect()
      getglobal("PlayShortcut"):Show()
      getglobal("PlayMainFrameBackpack"):Show()
    elseif step == 12 then
      SetGuideArrowPoint(0, -65, 500, 50, "bottom")
      UpdateGuideHollowShade(208, 585, 864, 155, 5)
      SetPcOperateContent(GetS(832), true, 9)
    elseif step == 13 then
      DisableInput()
      SetPcOperatePointArrow2Info(-220, -150, "bottom")
      SetPcOperateContent(GetS(3537), true, 10)
    elseif step == 14 then
      EnableInput()
      ClientCurGame:playEffectInRoleFront("guide_put.ent")
      SetPcOperateContent(GetS(3539), true, 11)
      CurMainPlayer:setActionInputActive(true)
      CurMainPlayer:setMoveInputActive(false)
    elseif step == 15 then
      ClientCurGame:stopEffect()
      SetPcOperateContent(GetS(835), false, 12)
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "PlaceDiamond", "click")
    elseif step == 16 then
      CurMainPlayer:setActionInputActive(false)
      SetGuideTask(2)
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "BrokeDiamond2", "click")
    elseif step == 17 then
      CreateGuideClientItem()
      CurMainPlayer:setMoveInputActive(true)
      CurMainPlayer:beginTraceBlock(230, 2)
      SetPcOperateContent(GetS(3540), false, 15)
    elseif step == 18 then
      CurMainPlayer:setTraceBlockState(false)
      SetGuideArrowPoint(0, -65, 500, 50, "bottom")
      getglobal("PlayShortcut"):Show()
      getglobal("PlayMainFrameBackpack"):Show()
      UpdateGuideHollowShade(208, 585, 865, 155, 5)
      SetPcOperateContent(GetS(837), true, 16)
    elseif step == 19 then
      CurMainPlayer:setMoveInputActive(false)
      SetPcOperatePointArrow2Info(235, -150, "bottom")
      SetGuideArrowPoint(257, -50, 50, 50, "bottom")
      SetPcOperateContent(GetS(3541), true, 17)
    elseif step == 20 then
      CurMainPlayer:setMoveInputActive(true)
      SetShortcutGuideArrowPoint()
      SetPcOperateContent(GetS(839), true, 18)
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "OpenBackPack", "click")
    elseif step == 21 then
      SetPcOperatePointArrow2Info(95, -620, "bottom")
      SetGuideArrowPoint(111, -521, 55, 55, "bottom")
      SetPcOperateContent(GetS(3542), true, 19)
    elseif step == 22 then
      SetPcOperatePointArrow2Info(-344, -204, "bottom")
      SetGuideArrowPoint(-319, -93, 68, 68, "bottom")
      SetPcOperateContent(GetS(3543), true, 20)
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "ClickProp", "click")
    elseif step == 23 then
      SetGuideArrowPoint(-321, -88, 68, 68, "bottom")
      UpdateGuideHollowShade(242, 554, 161, 161, 5)
      SetPcOperateContent(GetS(842), true, 21)
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "ChangePlace", "click")
    elseif step == 24 then
      SetPcOperateContent(GetS(843), true, 22)
    end
    step = math.floor(step)
    if 1 <= step and step <= 24 then
      local eventName = 9 < step and "G0000" or "G00000"
      eventName = eventName .. step
    end
    if StepViewEventCode[step] then
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", StepViewEventCode[step], "view")
    end
  end
end

function ImplementNoviceGuide()
  ResetGuideOperateFrame()
  if GetClientInfo():isMobile() then
    MobileNoviceGuide()
  else
    PcNoviceGuide()
  end
end

function SetShortcutGuideArrowPoint()
  local num = 0
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = i + BACKPACK_START_INDEX - 1
    if 0 < ClientBackpack:getGridItem(grid_index) then
      num = num + 1
    end
  end
  local rows = math.ceil(num / 6)
  local cols = 6 < num and 6 or num
  local w = cols * 90 + 30
  local h = rows * 90 + 25
  local x = 50 + w / 2
  local y = -582 + h / 2
  SetGuideArrowPoint(x, y, w / 2, h / 2, "bottom")
  UpdateGuideHollowShade(685, 120, w + 30, h + 30, 5)
end

function GetNoviceGuideNpcId()
  local model = AccountManager:getRoleModel()
  if model ~= 8 then
    return 3840
  else
    return 3839
  end
end

function ClearNoviceActor()
  NpcActor = nil
  t_ItemActor = {}
  t_ClientItemId = {}
end

local Plot_Max_Num = 1000
local NoviceStoryFrameBlackOffset = 0
local t_PlotStringId = {}
local t_CurPlotStringId = {}
local CanOnClickNoviceStory = false

function NoviceStoryFrame_OnLoad()
  this:setUpdateTime(0.05)
  LoadPlotStringId()
  if GetClientInfo():isPC() then
    getglobal("NoviceStoryFramePlotContinueFont"):Hide()
    getglobal("NoviceStoryFramePlotContinueIcon"):Hide()
    getglobal("NoviceStoryFramePlotContinueIconPc"):Show()
    getglobal("NoviceStoryFramePlotContinueFontPc"):Show()
  else
    getglobal("NoviceStoryFramePlotContinueFontPc"):Hide()
    getglobal("NoviceStoryFramePlotContinueIconPc"):Hide()
    getglobal("NoviceStoryFramePlotContinueIcon"):Show()
    getglobal("NoviceStoryFramePlotContinueFont"):Show()
  end
end

function LoadPlotStringId()
  for i = 1, Plot_Max_Num do
    local plotDef = DefMgr:getPlotDef(i)
    if plotDef ~= nil then
      table.insert(t_PlotStringId, plotDef.ID)
    end
  end
end

function UpdateCurPlotTable(plotId)
  t_CurPlotStringId = {}
  for i = 1, #t_PlotStringId do
    local plotDef = DefMgr:getPlotDef(i)
    if plotDef ~= nil and plotDef.PlotID == plotId then
      table.insert(t_CurPlotStringId, plotDef.ID)
    end
  end
end

local function UpdatePlotContent_Education(plotId)
  if plotId == 1 then
    local dialog = "\232\131\150\229\147\146\239\188\140\228\189\160\229\156\168\229\190\128\229\147\170\231\156\139\229\145\162\239\188\159\230\136\145\229\156\168\232\191\153\233\135\140"
    getglobal("NoviceStoryFramePlotContent"):SetText(dialog, 67, 80, 82)
    getglobal("NoviceStoryFramePlotRoleName"):SetText("\229\141\161\229\141\161")
    getglobal("NoviceStoryFramePlotRoleIcon"):SetTexture("ui/mobile/texture2/bigtex/edu_kaka.png")
  elseif plotId == 2 then
    local dialog = "\230\136\145\228\187\172\229\142\187\230\137\190\232\191\183\230\150\175\230\139\137\229\144\167"
    getglobal("NoviceStoryFramePlotContent"):SetText(dialog, 67, 80, 82)
    getglobal("NoviceStoryFramePlotRoleName"):SetText("\229\141\161\229\141\161")
    getglobal("NoviceStoryFramePlotRoleIcon"):SetTexture("ui/mobile/texture2/bigtex/edu_kaka.png")
  end
  local plotDef = DefMgr:getPlotDef(t_CurPlotStringId[1])
  if plotDef == nil then
    return
  end
  PlayGuideSounds(plotDef.SoundIdx)
end

function UpdateNoviceStoryFrame(plotId)
  if plotId == 1 then
    NoviceStoryFrameBlackOffset = 60
  else
    NoviceStoryFrameBlackOffset = 0
  end
  getglobal("NoviceStoryFrameUpBlack"):SetPoint("bottom", "NoviceStoryFrame", "top", 0, NoviceStoryFrameBlackOffset)
  getglobal("NoviceStoryFrameDownBlack"):SetPoint("top", "NoviceStoryFrame", "bottom", 0, -NoviceStoryFrameBlackOffset)
  CanOnClickNoviceStory = false
  UpdateCurPlotTable(plotId)
  UpdatePlotContent()
  local name = GetS(820)
  if GetNoviceGuideNpcId() == 3840 then
    name = GetS(821)
    getglobal("NoviceStoryFramePlotRoleIcon"):SetTexture("ui/mobile/texture2/bigtex/img_role_nini_3.png")
  else
    getglobal("NoviceStoryFramePlotRoleIcon"):SetTexture("ui/mobile/texture2/bigtex/img_role_kaka_3.png")
  end
  getglobal("NoviceStoryFramePlotRoleName"):SetText(name)
  if not getglobal("NoviceStoryFrame"):IsShown() then
    getglobal("NoviceStoryFrame"):Show()
  end
end

function UpdatePlotContent()
  local plotDef = DefMgr:getPlotDef(t_CurPlotStringId[1])
  if plotDef == nil then
    return
  end
  local name = GetS(821)
  if GetNoviceGuideNpcId() == 3840 then
    name = GetS(820)
  end
  PlayGuideSounds(plotDef.SoundIdx)
  local dialog = ReplaceContent2Name(plotDef.PlotDialog, name)
  getglobal("NoviceStoryFramePlotContent"):SetText(dialog, 67, 80, 82)
  local lv = AccountManager:getCurGuideLevel()
  local step = AccountManager:getCurGuideStep()
  if lv == 1 then
    if step == 1 then
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "Talk", "view")
    elseif step == 7 then
      if 1 < #t_CurPlotStringId then
        standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "NewTaskTalk_1", "view")
      else
        standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "NewTaskTalk_2", "view")
      end
    elseif step == 16 then
      if 1 < #t_CurPlotStringId then
      else
        standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "Talk_PickUpFood", "view")
      end
    elseif step == 24 then
      if 1 < #t_CurPlotStringId then
        standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "FinishTaskTalk_1", "view")
      else
        standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "FinishTaskTalk_2", "view")
      end
    end
  end
end

function NoviceStoryFrame_OnShow()
  ResetGuideOperateFrame()
  HideAllFrame(nil, true)
  DisableInput()
end

function NoviceStoryFrame_OnHide()
  EnableInput()
end

function Continue2PlotEnd()
  local lv = AccountManager:getCurGuideLevel()
  local step = AccountManager:getCurGuideStep()
  if lv == 1 then
    if step == 1 then
      ImplementNoviceGuide()
    elseif step == 7 then
      RunCutscene(1)
      ImplementNoviceGuide()
    elseif step == 16 then
      RunCutscene(2)
    elseif step == 24 then
      AccountManager:setCurGuideStep(1)
      ClearNoviceActor()
      PlayGuideSounds(23)
      if GetClientInfo():GetAppId() == 345 or GetClientInfo():GetAppId() == 346 or Android:IsBlockArt() then
        StatisticsTools:appsFlyer("tutorial_completed")
      end
      getglobal("NoviceGuideEndFrame"):Show()
      getglobal("PlayMainFrameGuideSkip"):Hide()
      getglobal("PlayMainFrameGuideSkipPc"):Hide()
      getglobal("PCInstructionsFrameHelpBtn"):Hide()
    end
  end
end

function NoviceStoryFrame_OnClick()
  if not CanOnClickNoviceStory then
    return
  end
  ConinuePlot()
end

local m_IsPlotDialogReport = {
  PlotDialog1 = false,
  PlotDialog2 = false,
  PlotDialog3 = false,
  PlotDialog4 = false,
  PlotDialog5 = false,
  PlotDialog6 = false
}

function ConinuePlot()
  local eventName = "PlotDialog" .. NewGuideInfo.statisticsPlotDialogIdx
  if NewGuideInfo.statisticsPlotDialogIdx <= 6 and IsFirstEnterNoviceGuide and not m_IsPlotDialogReport[eventName] and getglobal("NoviceStoryFrame"):IsShown() then
    m_IsPlotDialogReport[eventName] = true
  end
  local lv = AccountManager:getCurGuideLevel()
  local step = AccountManager:getCurGuideStep()
  if lv == 1 then
    if step == 7 then
      if 1 < #t_CurPlotStringId then
        standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "NewTaskTalk_1", "click")
      else
        standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "NewTaskTalk_2", "click")
      end
    elseif step == 16 then
      if 1 < #t_CurPlotStringId then
      else
        standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "Talk_PickUpFood", "click")
      end
    elseif step == 24 then
      if 1 < #t_CurPlotStringId then
        standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "FinishTaskTalk_1", "click")
      else
        standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "FinishTaskTalk_2", "click")
      end
    else
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "Talk", "click")
    end
  end
  NewGuideInfo.statisticsPlotDialogIdx = NewGuideInfo.statisticsPlotDialogIdx + 1
  if 1 < #t_CurPlotStringId then
    table.remove(t_CurPlotStringId, 1)
    UpdatePlotContent()
  else
    getglobal("NoviceStoryFrame"):Hide()
    t_CurPlotStringId = {}
    ShowMainFrame()
    Continue2PlotEnd()
  end
end

function NoviceStoryFrame_OnUpdate()
  if NoviceStoryFrameBlackOffset < 60 then
    NoviceStoryFrameBlackOffset = NoviceStoryFrameBlackOffset + 2
    getglobal("NoviceStoryFrameUpBlack"):SetPoint("bottom", "NoviceStoryFrame", "top", 0, NoviceStoryFrameBlackOffset)
    getglobal("NoviceStoryFrameDownBlack"):SetPoint("top", "NoviceStoryFrame", "bottom", 0, -NoviceStoryFrameBlackOffset)
  elseif not CanOnClickNoviceStory then
    CanOnClickNoviceStory = true
  end
end

local Arrow_Direction = 0
local GuideFingerMoveSpeed = 20
local GuideFingerOffset = 0
local Finger2Offset = 0
local Finger2AddOffset = 0
local Finger2PosX = 0
local Finger2PosY = 0
local Finger2Scale = 1
local Finger2ScaleSpeed = 0.1
local PointArrowAddOffset = 0
local PointArrowSpeed = -2
local PointArrow2AddOffset = 0
local PointArrow2Speed = -4
local PointArrow2PosX = 0
local PointArrow2PosY = 0

function HideGuideOperateFrameArrow()
  for i = 1, 4 do
    local arrow = getglobal("GuideOperateFrameArrow" .. i)
    arrow:Hide()
  end
  getglobal("GuideOperateFrameFinger1"):Hide()
end

function ReplaceContent2Name(content, name)
  local content = string.gsub(content, "@name", name)
  return content
end

function SetOperateContent(content, isUp, soundsIdx)
  if isUp == nil or not isUp then
    getglobal("GuideOperateFrameTips"):SetPoint("bottom", "GuideOperateFrame", "bottom", 0, -70)
  else
    getglobal("GuideOperateFrameTips"):SetPoint("bottom", "GuideOperateFrame", "bottom", 0, -180)
  end
  local name = GetS(820)
  if GetNoviceGuideNpcId() == 3840 then
    name = GetS(821)
  end
  content = ReplaceContent2Name(content, name)
  getglobal("GuideOperateFrameTipsContent"):SetText(content)
  GetMusicManager():PlaySound2D("sounds/ui/info/guide_info.ogg", 1)
  if not getglobal("GuideOperateFrame"):IsShown() then
    getglobal("GuideOperateFrame"):Show()
  end
  if soundsIdx ~= nil then
    PlayGuideSounds(soundsIdx)
  end
end

function PlayGuideSounds(soundsIdx)
  local lang = get_game_lang()
  local soundPath = "sounds/ui/guide/guide_boy/guide_boy_" .. soundsIdx .. ".ogg"
  if GetNoviceGuideNpcId() == 3840 then
    soundPath = "sounds/ui/guide/guide_girl/guide_girl_" .. soundsIdx .. ".ogg"
  end
  if lang == 0 or lang == 2 then
    CurMainPlayer:playGuideSound2D(soundPath)
  end
end

function SetOperateArrowInfo(direction, posX, posY)
  local arrow = getglobal("GuideOperateFrameArrow" .. direction)
  arrow:Show()
  getglobal("GuideOperateFrameFinger1"):Show()
  local cVal = 51
  getglobal("GuideOperateFrameFinger1"):SetColor(cVal, cVal, cVal, cVal)
  GuideFingerOffset = 0
  if arrow ~= nil then
    arrow:SetPoint("center", "GuideOperateFrame", "center", posX, posY)
  end
  if direction == 1 then
    getglobal("GuideOperateFrameFinger1"):SetPoint("center", "GuideOperateFrameArrow1", "right", 0, 80)
  elseif direction == 2 then
    getglobal("GuideOperateFrameFinger1"):SetPoint("center", "GuideOperateFrameArrow2", "left", 0, 80)
  elseif direction == 3 then
    getglobal("GuideOperateFrameFinger1"):SetPoint("center", "GuideOperateFrameArrow3", "top", 80, 0)
  elseif direction == 4 then
    getglobal("GuideOperateFrameFinger1"):SetPoint("center", "GuideOperateFrameArrow4", "bottom", 80, 0)
  end
  Arrow_Direction = direction
end

function SetOperateFinger2Info(direction, posX, posY, offset, relativePoint)
  getglobal("GuideOperateFrameFinger2"):SetSize(121, 121)
  getglobal("GuideOperateFrameFinger2"):Show()
  getglobal("GuideOperateFrameFinger2"):SetClientString(relativePoint)
  getglobal("GuideOperateFrameFinger2"):SetPoint("topleft", "GuideOperateFrame", relativePoint, posX, posY)
  Finger2_Direction = direction
  Finger2Offset = offset
  Finger2PosX = posX
  Finger2PosY = posY
end

function UpdateOperateFinger2Info(posX, posY, posZ)
  local x = 0
  local y = 0
  x, y = CurMainPlayer:getPointToScreen(x, y, posX, posY, posZ)
  local finger = getglobal("GuideOperateFrameFinger2")
  finger:SetPoint("topleft", "GuideOperateFrame", "topleft", x, y)
  if not finger:IsShown() then
    finger:Show()
  end
end

function CreateGuideClientItem()
  local lv = AccountManager:getCurGuideLevel()
  local step = AccountManager:getCurGuideStep()
  if lv == 1 and step == 17 then
    local t_item = {
      {
        id = 12500,
        num = 1,
        posX = 500,
        posY = 9130,
        posZ = 3100
      },
      {
        id = 236,
        num = 1,
        posX = 400,
        posY = 9130,
        posZ = 3100
      },
      {
        id = 239,
        num = 1,
        posX = 300,
        posY = 9130,
        posZ = 2900
      },
      {
        id = 230,
        num = 1,
        posX = 200,
        posY = 9130,
        posZ = 3100
      },
      {
        id = 228,
        num = 1,
        posX = 100,
        posY = 9130,
        posZ = 3100
      },
      {
        id = 229,
        num = 1,
        posX = 100,
        posY = 9130,
        posZ = 2800
      },
      {
        id = 241,
        num = 1,
        posX = 0,
        posY = 9130,
        posZ = 3000
      },
      {
        id = 12052,
        num = 1,
        posX = -100,
        posY = 9130,
        posZ = 3100
      }
    }
    for i = 1, #t_item do
      CurMainPlayer:spawnItem(t_item[i].id, t_item[i].num, t_item[i].posX, t_item[i].posY, t_item[i].posZ)
      ClientCurGame:playEffect(t_item[i].posX, t_item[i].posY, t_item[i].posZ, "guide_put.ent", i)
      table.insert(t_ClientItemId, {
        index = i,
        id = t_item[i].id
      })
    end
  end
end

function GetDistance2Step(step)
  if step == 1 then
    return CurMainPlayer:getDistanceToPos(3400, 9100, 2800)
  elseif step == 17 then
    return CurMainPlayer:getDistanceToPos(-100, 9100, 2400)
  end
  return 0
end

function SetOperatePointArrow2Info(posX, posY, relativePoint)
  PointArrow2PosX = posX
  PointArrow2PosY = posY
  getglobal("GuideOperateFramePointArrow2"):Show()
  getglobal("GuideOperateFrame"):SetClientString(relativePoint)
  getglobal("GuideOperateFramePointArrow2"):SetPoint("topleft", "GuideOperateFrame", relativePoint, posX, posY)
end

function GuideOperateFrame_OnLoad()
  this:setUpdateTime(0.1)
end

function GuideOperateFrame_OnShow()
end

function ResetGuideOperateFrame()
  HideGuideOperateFrameArrow()
  getglobal("GuideOperateFrameFinger2"):Hide()
  getglobal("GuideTargetFrame"):Hide()
  getglobal("GuideOperateFramePointArrow2"):Hide()
  getglobal("PCGuideOperateFramePointArrow2"):Hide()
  getglobal("GuideHollowShade"):Hide()
  getglobal("GuideOperateFrame"):Hide()
  getglobal("PCGuideOperateFrame"):Hide()
  Arrow_Direction = 0
  GuideFingerOffset = 0
  Finger2Offset = 0
  Finger2_Direction = 0
  Finger2AddOffset = 0
  Finger2PosX = 0
  Finger2PosY = 0
  PointArrowAddOffset = 0
  PointArrowSpeed = -2
  PointArrow2AddOffset = 0
  PointArrow2Speed = -4
  PointArrow2PosX = 0
  PointArrow2PosY = 0
  if AccountManager:getCurGuideLevel() == 1 and AccountManager:getCurGuideStep() == 2 then
    t_ItemActor = {}
  end
end

function GuideOperateFrame_OnUpdate()
  if getglobal("GuideOperateFrameFinger1"):IsShown() and 0 < Arrow_Direction then
    GuideFingerOffset = GuideFingerOffset + GuideFingerMoveSpeed
    local alpha = GuideFingerOffset / 280 * 0.8 + 0.2
    if 1 < alpha then
      alpha = 1
    end
    if 280 < GuideFingerOffset then
      GuideFingerOffset = 0
    end
    if Arrow_Direction == 1 then
      getglobal("GuideOperateFrameFinger1"):SetPoint("center", "GuideOperateFrameArrow1", "right", 0 - GuideFingerOffset, 80)
    elseif Arrow_Direction == 2 then
      getglobal("GuideOperateFrameFinger1"):SetPoint("center", "GuideOperateFrameArrow2", "left", 0 + GuideFingerOffset, 80)
    elseif Arrow_Direction == 3 then
      getglobal("GuideOperateFrameFinger1"):SetPoint("center", "GuideOperateFrameArrow3", "top", 80, 0 + GuideFingerOffset)
    elseif Arrow_Direction == 4 then
      getglobal("GuideOperateFrameFinger1"):SetPoint("center", "GuideOperateFrameArrow4", "bottom", 80, 0 - GuideFingerOffset)
    end
    local cVal = alpha * 255
    getglobal("GuideOperateFrameFinger1"):SetColor(cVal, cVal, cVal, cVal)
  end
  if getglobal("GuideOperateFrameFinger2"):IsShown() then
    local effect = getglobal("GuideOperateFrameFinger2Effect")
    if Finger2_Direction == 0 then
      effect:Hide()
      Finger2Scale = Finger2Scale + Finger2ScaleSpeed
      if 1.5 < Finger2Scale then
        Finger2Scale = 1.5
        Finger2ScaleSpeed = -0.1
      elseif Finger2Scale < 1 then
        Finger2Scale = 1
        Finger2ScaleSpeed = 0.1
      end
      getglobal("GuideOperateFrameFinger2Bkg"):SetSize(121 * Finger2Scale, 121 * Finger2Scale)
    elseif Finger2_Direction == 5 then
      if not effect:IsShown() then
        effect:SetUVAnimation(100, true)
        effect:Show()
      end
    elseif 0 < Finger2Offset then
      effect:Hide()
      Finger2AddOffset = Finger2AddOffset + 5
      if Finger2AddOffset > Finger2Offset then
        Finger2AddOffset = 0
      end
      local relativePoint = getglobal("GuideOperateFrameFinger2"):GetClientString()
      if Finger2_Direction == 1 then
        getglobal("GuideOperateFrameFinger2"):SetPoint("topleft", "GuideOperateFrame", relativePoint, Finger2PosX - Finger2AddOffset, Finger2PosY)
      elseif Finger2_Direction == 2 then
        getglobal("GuideOperateFrameFinger2"):SetPoint("topleft", "GuideOperateFrame", relativePoint, Finger2PosX + Finger2AddOffset, Finger2PosY)
      elseif Finger2_Direction == 3 then
        getglobal("GuideOperateFrameFinger2"):SetPoint("topleft", "GuideOperateFrame", relativePoint, Finger2PosX, Finger2PosY + Finger2AddOffset)
      elseif Finger2_Direction == 4 then
        getglobal("GuideOperateFrameFinger2"):SetPoint("topleft", "GuideOperateFrame", relativePoint, Finger2PosX, Finger2PosY - Finger2AddOffset)
      end
    end
  end
  if 0 < #t_ItemActor then
    PointArrowAddOffset = PointArrowAddOffset + PointArrowSpeed
    if PointArrowAddOffset <= -28 then
      PointArrowSpeed = 4
    elseif 0 <= PointArrowAddOffset then
      PointArrowSpeed = -2
    end
  end
  if getglobal("GuideOperateFramePointArrow2"):IsShown() then
    PointArrow2AddOffset = PointArrow2AddOffset + PointArrow2Speed
    if PointArrow2AddOffset <= -28 then
      PointArrow2Speed = 8
    elseif 0 <= PointArrow2AddOffset then
      PointArrow2Speed = -4
    end
    local relativePoint = getglobal("GuideOperateFrame"):GetClientString()
    getglobal("GuideOperateFramePointArrow2"):SetPoint("topleft", "GuideOperateFrame", relativePoint, PointArrow2PosX, PointArrow2AddOffset + PointArrow2PosY)
  end
  if AccountManager:getCurGuideLevel() == 1 then
    local step = AccountManager:getCurGuideStep()
    if step == 1 then
      CheckRotateCamera2Npc()
    elseif step == 8 then
      CheckMoveCrystal()
    elseif step == 9 then
      UpdateOperateFinger2Info(1550, 9150, 3150)
    elseif step == 10 and 0 < WaitTimeShowEffect then
      WaitTimeShowEffect = WaitTimeShowEffect - arg1
      if WaitTimeShowEffect < 0 then
        local x = 0
        local y = 0
        local z = 0
        local hasItem = false
        hasItem, x, y, z = CurMainPlayer:findNearOneClientItemPos(x, y, z, 10)
        if hasItem then
          ClientCurGame:playEffect(x, y + 10, z, "guide_put.ent")
        end
      end
    elseif step == 17 then
      local distance = CurMainPlayer:getDistanceToPos(-200, 9100, 2600)
      if distance <= 800 and CurMainPlayer:isShowMoveDir() then
        CurMainPlayer:setTraceBlockState(false)
      elseif 800 < distance and not CurMainPlayer:isShowMoveDir() then
        CurMainPlayer:setTraceBlockState(true)
      end
    end
  end
end

function PCGuideOperateFrame_OnLoad()
  this:setUpdateTime(0.1)
end

function PCGuideOperateFrame_OnUpdate()
  local lv = AccountManager:getCurGuideLevel()
  local step = AccountManager:getCurGuideStep()
  if lv == 1 then
    if step == 1 then
      CheckRotateCamera2Npc()
    elseif step == 8 then
      CheckMoveCrystal()
    elseif step == 10 and 0 < WaitTimeShowEffect then
      WaitTimeShowEffect = WaitTimeShowEffect - arg1
      if WaitTimeShowEffect < 0 then
        local x = 0
        local y = 0
        local z = 0
        local hasItem = false
        hasItem, x, y, z = CurMainPlayer:findNearOneClientItemPos(x, y, z, 10)
        if hasItem then
          ClientCurGame:playEffect(x, y + 10, z, "guide_put.ent")
        end
      end
    end
  end
  if getglobal("PCGuideOperateFramePointArrow2"):IsShown() then
    PointArrow2AddOffset = PointArrow2AddOffset + PointArrow2Speed
    if PointArrow2AddOffset <= -28 then
      PointArrow2Speed = 8
    elseif 0 <= PointArrow2AddOffset then
      PointArrow2Speed = -4
    end
    local relativePoint = getglobal("PCGuideOperateFrame"):GetClientString()
    getglobal("PCGuideOperateFramePointArrow2"):SetPoint("topleft", "PCGuideOperateFrame", relativePoint, PointArrow2PosX, PointArrow2AddOffset + PointArrow2PosY)
  end
end

function SetPcOperateContent(content, isUp, soundsIdx)
  if isUp == nil or not isUp then
    getglobal("PCGuideOperateFrameTips"):SetPoint("bottom", "PCGuideOperateFrame", "bottom", 0, -70)
  else
    getglobal("PCGuideOperateFrameTips"):SetPoint("bottom", "PCGuideOperateFrame", "bottom", 0, -180)
  end
  local name = GetS(820)
  if GetNoviceGuideNpcId() == 3840 then
    name = GetS(821)
  end
  content = ReplaceContent2Name(content, name)
  getglobal("PCGuideOperateFrameTipsContent"):SetText(content)
  GetMusicManager():PlaySound2D("sounds/ui/info/guide_info.ogg", 1)
  if not getglobal("PCGuideOperateFrame"):IsShown() then
    getglobal("PCGuideOperateFrame"):Show()
  end
  if soundsIdx ~= nil then
  end
end

function SetPcOperatePointArrow2Info(posX, posY, relativePoint)
  PointArrow2PosX = posX
  PointArrow2PosY = posY
  getglobal("PCGuideOperateFramePointArrow2"):Show()
  getglobal("PCGuideOperateFrame"):SetClientString(relativePoint)
  getglobal("PCGuideOperateFramePointArrow2"):SetPoint("topleft", "PCGuideOperateFrame", relativePoint, posX, posY)
end

local CurPage = 1
local PicState = 0
local CurPicScale = 1
local CurPicPosX = -540
local CurPicPosY = -280

function PCInstructionsFrameHelpBtn_OnClick()
  getglobal("PCInstructionsFrameContent"):Show()
end

function PCInstructionsFrameContentCloseBtn_OnClick()
  SetContentShow2PicState(1)
  CurPicScale = 1
  CurPicPosX = 0
  CurPicPosY = 0
  local pic = getglobal("PCInstructionsFrameContentPic")
  pic:SetPoint("center", "PCInstructionsFrameContent", "center", CurPicPosX, CurPicPosY)
  pic:SetSize(952 * CurPicScale, 610 * CurPicScale)
  PicState = 2
end

function PCInstructionsFrameContent_OnLoad()
  this:setUpdateTime(0.05)
end

function PCInstructionsFrameContent_OnUpdate()
  if PicState == 1 then
    local pic = getglobal("PCInstructionsFrameContentPic")
    CurPicPosX = CurPicPosX + 180
    CurPicPosY = CurPicPosY + 93
    CurPicScale = CurPicScale + 0.3
    if 1 <= CurPicScale then
      CurPicScale = 1
    end
    pic:SetPoint("center", "PCInstructionsFrameContent", "center", CurPicPosX, CurPicPosY)
    pic:SetSize(952 * CurPicScale, 610 * CurPicScale)
    if CurPicScale == 1 then
      PicState = 0
      SetContentShow2PicState(2)
    end
  elseif PicState == 2 then
    local pic = getglobal("PCInstructionsFrameContentPic")
    CurPicPosX = CurPicPosX - 180
    CurPicPosY = CurPicPosY - 93
    CurPicScale = CurPicScale - 0.3
    if CurPicScale <= 0.1 then
      CurPicScale = 0.1
    end
    pic:SetPoint("center", "PCInstructionsFrameContent", "center", CurPicPosX, CurPicPosY)
    pic:SetSize(952 * CurPicScale, 610 * CurPicScale)
    if CurPicScale == 0.1 then
      PicState = 0
      if getglobal("PCInstructionsFrameContent"):IsShown() then
        ClientCurGame:setOperateUI(false)
      end
      getglobal("PCInstructionsFrameContent"):Hide()
      if getglobal("PCInstructionsFrameContent"):GetClientUserData(0) == 1 then
        SetPcOperateContent(GetS(3530), false, 1)
        standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "MoveView", "view")
      end
    end
  end
end

function PCInstructionsFrameContent_OnShow()
  SetContentShow2PicState(1)
  CurPicScale = 0.1
  CurPicPosX = -540
  CurPicPosY = -279
  local pic = getglobal("PCInstructionsFrameContentPic")
  pic:SetPoint("center", "PCInstructionsFrameContent", "center", CurPicPosX, CurPicPosY)
  pic:SetSize(952 * CurPicScale, 610 * CurPicScale)
  PicState = 1
  CurPage = 1
  UpdateShowInstructionsPage()
  getglobal("PCInstructionsFrameContent"):SetClientUserData(0, 0)
  DisableInput()
  getglobal("PCInstructionsFrameHelpBtnName"):SetText(GetS(3536))
  CurMainPlayer:playGuideSound2D("sounds/ui/guide/PC_SFX/click_F3.ogg")
end

function PCInstructionsFrameContent_OnHide()
  EnableInput()
  getglobal("PCInstructionsFrameHelpBtnName"):SetText(GetS(4765))
  CurMainPlayer:playGuideSound2D("sounds/ui/guide/PC_SFX/click_F3.ogg")
  ClientCurGame:setOperateUI(false)
end

function SetContentShow2PicState(state)
  if state == 1 then
    getglobal("PCInstructionsFrameContentLeftBtn"):Hide()
    getglobal("PCInstructionsFrameContentRightBtn"):Hide()
    getglobal("PCInstructionsFrameContentPage"):Hide()
    getglobal("PCInstructionsFrameContentCloseBtn"):Hide()
  else
    getglobal("PCInstructionsFrameContentLeftBtn"):Show()
    getglobal("PCInstructionsFrameContentRightBtn"):Show()
    getglobal("PCInstructionsFrameContentPage"):Show()
    if getglobal("PCInstructionsFrameContent"):GetClientUserData(0) == 1 then
      getglobal("PCInstructionsFrameContentCloseBtn"):Hide()
    else
    end
  end
end

function UpdateShowInstructionsPage()
  local pic = getglobal("PCInstructionsFrameContentPic")
  for i = 1, 3 do
    local wordsFrame = getglobal("PCInstructionsFrameContentWords" .. i)
    local picPanel = getglobal("PCInstructionsFrameContentbgPanel" .. i)
    if i == CurPage then
      wordsFrame:Show()
      picPanel:Show()
      if i == 1 then
        ClientCurGame:setOperateUI(true)
      end
    else
      wordsFrame:Hide()
      picPanel:Hide()
    end
  end
  local pageFont = CurPage .. "/3"
  getglobal("PCInstructionsFrameContentPage"):SetText(pageFont)
  if not getglobal("PCInstructionsFrameContentPage"):IsShown() then
    getglobal("PCInstructionsFrameContentPage"):Show()
  end
  local leftBtn = getglobal("PCInstructionsFrameContentLeftBtn")
  local leftNormal = getglobal("PCInstructionsFrameContentLeftBtnNormal")
  local rightBtn = getglobal("PCInstructionsFrameContentRightBtn")
  local rightNormal = getglobal("PCInstructionsFrameContentRightBtnNormal")
  if not leftBtn:IsShown() then
    leftBtn:Show()
  end
  if not rightBtn:IsShown() then
    rightBtn:Show()
  end
  if CurPage == 1 then
    leftNormal:SetGray(true)
    leftBtn:Disable()
  else
    leftNormal:SetGray(false)
    leftBtn:Enable()
  end
  if CurPage == 3 then
    rightNormal:SetGray(true)
    rightBtn:Disable()
    if getglobal("PCInstructionsFrameContent"):GetClientUserData(0) == 1 then
    end
  else
    rightNormal:SetGray(false)
    rightBtn:Enable()
    if getglobal("PCInstructionsFrameContent"):GetClientUserData(0) == 1 then
      getglobal("PCInstructionsFrameContentCloseBtn"):Hide()
    end
  end
end

function PCInstructionsFrameContentLeftBtn_OnClick()
  if CurPage == 1 then
    return
  end
  CurPage = CurPage - 1
  CurMainPlayer:playGuideSound2D("sounds/ui/guide/PC_SFX/page_turning.ogg")
  UpdateShowInstructionsPage()
  standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "Operation", "click", {
    standby1 = tostring(CurPage + 1)
  })
end

function PCInstructionsFrameContentRightBtn_OnClick()
  if CurPage == 3 then
    return
  end
  local eventName = "NoviceGuideRightKey" .. CurPage
  CurPage = CurPage + 1
  CurMainPlayer:playGuideSound2D("sounds/ui/guide/PC_SFX/page_turning.ogg")
  UpdateShowInstructionsPage()
  standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "Operation", "click", {
    standby1 = tostring(CurPage - 1)
  })
end

local HideHollowShadeTime = 5

function UpdateGuideHollowShade(x, y, width, height, type)
  local hollowshade = getglobal("GuideHollowShade")
  if not isRealRect then
    hollowshade:SetShadeRect(x, y, width, height, type)
  else
    hollowshade:SetShadeRealRect(x, y, width, height)
  end
  HideHollowShadeTime = 5
  if not hollowshade:IsShown() then
    hollowshade:Show()
    DisableInput()
  end
end

function GuideHollowShade_OnLoad()
  this:setUpdateTime(0.05)
end

function GuideHollowShade_OnUpdate()
  HideHollowShadeTime = HideHollowShadeTime - arg1
  if HideHollowShadeTime < 0 then
    GuideHollowShadeEnd()
    this:Hide()
  end
end

function GuideHollowShadeEnd()
  EnableInput()
  local step = AccountManager:getCurGuideStep()
  if AccountManager:getCurGuideLevel() == 1 and step == 23 then
    getglobal("RoleAttrFrame"):Hide()
  end
  AccountManager:setCurGuideStep(step + 1)
  ImplementNoviceGuide()
end

function GuideHollowShade_OnHide()
end

function GuideHollowShade_OnClick()
  if HideHollowShadeTime < 3.5 then
    GuideHollowShadeEnd()
    getglobal("GuideHollowShade"):Hide()
  end
end

local GuideTargetArrowInitOffset = 0
local GuideTargetArrowOffsetRatio = 0
local t_GuideArrowAddOffsetX = {
  2,
  -2,
  2,
  -2
}
local t_GuideArrowAddOffsetY = {
  2,
  2,
  -2,
  -2
}
local Guide_ClickHollowCallBack

function SetInputTransparentState()
  local lv = AccountManager:getCurGuideLevel()
  local step = AccountManager:getCurGuideStep()
  if lv == 1 and (step == 19 or step == 21 or step == 22) then
    getglobal("GuideTargetFrame"):setInputTransparent(false)
    getglobal("GuideTargetFrameSon"):setInputTransparent(false)
    return
  end
  getglobal("GuideTargetFrame"):setInputTransparent(true)
  getglobal("GuideTargetFrameSon"):setInputTransparent(true)
end

function SetGuideMaskByParent(parentNodeName, clickHollowBack)
  getglobal("GuideMaskFrame"):Show()
  local btn = getglobal("GuideBtn")
  btn:SetPoint("center", parentNodeName, "center", 0, 0)
  btn:SetSize(55, 55)
  Guide_ClickHollowCallBack = clickHollowBack
  getglobal("GuideMaskFrame"):AddLevelRecursive()
  btn:AddLevelRecursive()
end

function SetGuideMask(posX, posY, offsetX, offsetY, clickHollowBack, relativePointType)
  getglobal("GuideMaskFrame"):Show()
  local btn = getglobal("GuideBtn")
  if relativePointType == nil then
    relativePointType = "top"
  end
  btn:SetPoint("center", "GuideMaskFrame", relativePointType, posX, posY)
  btn:SetSize(offsetX, offsetY)
  Guide_ClickHollowCallBack = clickHollowBack
end

function SetGuideArrowPointByParent(parentNodeName, offsetX, offsetY)
  local frame = GetUIFrame("GuideTargetFrame")
  local arrow = getglobal("GuideTargetFrameSon")
  arrow:SetSize(2 * offsetX, 2 * offsetY)
  arrow:SetPoint("center", parentNodeName, "center", 0, 0)
  getglobal("GuideTargetFrameSonArrow1"):SetPoint("center", "GuideTargetFrameSon", "center", -offsetX, -offsetY)
  getglobal("GuideTargetFrameSonArrow2"):SetPoint("center", "GuideTargetFrameSon", "center", offsetX, -offsetY)
  getglobal("GuideTargetFrameSonArrow3"):SetPoint("center", "GuideTargetFrameSon", "center", -offsetX, offsetY)
  getglobal("GuideTargetFrameSonArrow4"):SetPoint("center", "GuideTargetFrameSon", "center", offsetX, offsetY)
  GuideTargetArrowInitOffset = offsetY
  GuideTargetArrowOffsetRatio = math.floor(offsetX / offsetY)
  InitGuideArrowAddOffset()
  SetInputTransparentState()
  frame:Show()
end

function SetGuideArrowPoint(posX, posY, offsetX, offsetY, relativePointType)
  local frame = GetUIFrame("GuideTargetFrame")
  local arrow = getglobal("GuideTargetFrameSon")
  arrow:SetSize(2 * offsetX, 2 * offsetY)
  if relativePointType == nil then
    relativePointType = "topleft"
  end
  arrow:SetPoint("center", "GuideOperateFrame", relativePointType, posX, posY)
  getglobal("GuideTargetFrameSonArrow1"):SetPoint("center", "GuideTargetFrameSon", "center", -offsetX, -offsetY)
  getglobal("GuideTargetFrameSonArrow2"):SetPoint("center", "GuideTargetFrameSon", "center", offsetX, -offsetY)
  getglobal("GuideTargetFrameSonArrow3"):SetPoint("center", "GuideTargetFrameSon", "center", -offsetX, offsetY)
  getglobal("GuideTargetFrameSonArrow4"):SetPoint("center", "GuideTargetFrameSon", "center", offsetX, offsetY)
  GuideTargetArrowInitOffset = offsetY
  GuideTargetArrowOffsetRatio = math.floor(offsetX / offsetY)
  InitGuideArrowAddOffset()
  SetInputTransparentState()
  if not frame:IsShown() then
    frame:Show()
    frame:SetFrameStrataInt(5)
  end
end

function InitGuideArrowAddOffset()
  t_GuideArrowAddOffsetX[1] = 2 * GuideTargetArrowOffsetRatio
  t_GuideArrowAddOffsetX[2] = -2 * GuideTargetArrowOffsetRatio
  t_GuideArrowAddOffsetX[3] = 2 * GuideTargetArrowOffsetRatio
  t_GuideArrowAddOffsetX[4] = -2 * GuideTargetArrowOffsetRatio
  t_GuideArrowAddOffsetY[1] = 2
  t_GuideArrowAddOffsetY[2] = 2
  t_GuideArrowAddOffsetY[3] = -2
  t_GuideArrowAddOffsetY[4] = -2
end

function GuideTargetFrameSon_OnLoad()
  this:setUpdateTime(0.05)
end

function GuideTargetFrameSon_OnUpdate()
  local offsetY = getglobal("GuideTargetFrameSonArrow1"):GetAnchorOffsetY() + t_GuideArrowAddOffsetY[1]
  if offsetY >= -(GuideTargetArrowInitOffset - 12) then
    t_GuideArrowAddOffsetX[1] = -1 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[2] = 1 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[3] = -1 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[4] = 1 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetY[1] = -1
    t_GuideArrowAddOffsetY[2] = -1
    t_GuideArrowAddOffsetY[3] = 1
    t_GuideArrowAddOffsetY[4] = 1
  elseif offsetY <= -GuideTargetArrowInitOffset then
    t_GuideArrowAddOffsetX[1] = 2 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[2] = -2 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[3] = 2 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[4] = -2 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetY[1] = 2
    t_GuideArrowAddOffsetY[2] = 2
    t_GuideArrowAddOffsetY[3] = -2
    t_GuideArrowAddOffsetY[4] = -2
  end
  for i = 1, 4 do
    local arrow = getglobal("GuideTargetFrameSonArrow" .. i)
    local offsetY1 = arrow:GetAnchorOffsetY() + t_GuideArrowAddOffsetY[i]
    local offsetX1 = arrow:GetAnchorOffsetX() + t_GuideArrowAddOffsetX[i]
    arrow:SetPoint("center", "GuideTargetFrameSon", "center", offsetX1, offsetY1)
  end
end

function GuideMaskFrame_OnClick()
  if Guide_ClickHollowCallBack then
    ShowGameTips(GetS(55314), 3)
  else
    ShowGameTips(GetS(55314), 3)
  end
end

function GuideTargetFrameSon_OnClick()
  if AccountManager:getCurGuideLevel() == 1 then
    local step = AccountManager:getCurGuideStep()
    if step == 19 then
      PlayMainFrameBackpackBtn_OnClick()
    elseif step == 21 then
      SetEquipCheckGrid(nil)
      SetBackpackCheckGrid("RoleFrameBackpackGrid1")
      local itemId = ClientBackpack:getGridItem(0)
      selectBackpackGrid = 0
      if 0 < itemId then
        SetMTipsInfo(0, "RoleFrameBackpackGrid1", false)
      end
    elseif step == 22 then
      SwapGridItem(selectBackpackGrid, 1000, "RoleFrameShortcutGrid1")
    elseif step == 23 then
      RoleAttrFrameCloseBtn_OnClick()
    end
    local t_Step = {
      2,
      7,
      12,
      16,
      18,
      19,
      20,
      21,
      22,
      23
    }
    for i = 1, #t_Step do
      if step == t_Step[i] then
        FinishNoviceGuideStep(step)
        break
      end
    end
  end
end

function GuideMaskFrame_OnHollowClick()
  if Guide_ClickHollowCallBack then
    Guide_ClickHollowCallBack()
    Guide_ClickHollowCallBack = nil
  end
end

function SetGuideTask(id)
  local taskDef = DefMgr:getTaskDef(id)
  if taskDef ~= nil then
    local icon = getglobal("TaskFrameIcon")
    local content = getglobal("TaskFrameContent")
    local attentionIcon = getglobal("TaskFrameAttentionIcon")
    icon:SetTexture("items/" .. taskDef.Icon)
    local text = taskDef.Name
    if taskDef.TargetNum > 0 then
      text = text .. "#c01C210(0/" .. taskDef.TargetNum .. ")#n"
    end
    content:SetText(text, 255, 255, 255)
    attentionIcon:SetTexUV("img_dot_tips.png")
    getglobal("TaskFrame"):SetClientID(id)
    CurTaskProgress = 0
    if not getglobal("TaskFrame"):IsShown() then
      getglobal("TaskFrame"):Show()
    end
    getglobal("TaskTipsFrame"):Show()
  end
end

local TaskTipsFrameAlpha = 0

function TaskTipsFrame_OnLoad()
  this:setUpdateTime(0.1)
end

function TaskTipsFrame_OnUpdate()
  TaskTipsFrameAlpha = TaskTipsFrameAlpha - 0.05
  if 1 < TaskTipsFrameAlpha or TaskTipsFrameAlpha < 0 then
    TaskTipsFrameAlpha = 1
  end
  getglobal("TaskTipsFrameBkg"):SetBlendAlpha(TaskTipsFrameAlpha)
  getglobal("TaskTipsFrameTitle"):SetBlendAlpha(TaskTipsFrameAlpha)
  if TaskTipsFrameAlpha < 0.3 then
    getglobal("TaskTipsFrame"):Hide()
    local lv = AccountManager:getCurGuideLevel()
    local step = AccountManager:getCurGuideStep()
    if lv == 1 then
      if step == 7 then
        SetGuideArrowPoint(-145, 275, 100, 60, "topright")
        if GetClientInfo():isMobile() then
          SetOperateContent(GetS(827), false, 5)
        else
          SetPcOperateContent(GetS(827), false, 5)
        end
        standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "Task_Diamond", "view")
        UpdateGuideHollowShade(1025, 192, 245, 140, 1)
      elseif step == 16 then
        SetGuideArrowPoint(-145, 275, 100, 60, "topright")
        if GetClientInfo():isMobile() then
          SetOperateContent(GetS(3517), false, 14)
        else
          SetPcOperateContent(GetS(3517), false, 14)
        end
        standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "NewTask2", "view")
        UpdateGuideHollowShade(1025, 192, 245, 140, 1)
      end
    end
  end
end

function TaskTipsFrame_OnShow()
  TaskTipsFrameAlpha = 1
  getglobal("TaskTipsFrameBkg"):SetBlendAlpha(TaskTipsFrameAlpha)
  getglobal("TaskTipsFrameTitle"):SetBlendAlpha(TaskTipsFrameAlpha)
  GetMusicManager():PlaySound2D("sounds/ui/info/guide_get.ogg", 1)
end

local t_TaskRewardInfo = {}

function TaskRewardGridTemplate_OnClick()
end

function CheckCurTask(itemId)
  local taskId = getglobal("TaskFrame"):GetClientID()
  if taskId == 1 then
    if itemId == 10 then
      return true
    end
  elseif taskId == 2 then
    local t_TargetItemId = {
      12500,
      236,
      239,
      230,
      228,
      229,
      241,
      12052
    }
    for i = 1, #t_TargetItemId do
      if t_TargetItemId[i] == itemId then
        return true
      end
    end
  end
  return false
end

function CheckTask(itemId)
  if not getglobal("TaskFrame"):IsShown() then
    return
  end
  if not CheckCurTask(itemId) then
    return
  end
  local taskId = getglobal("TaskFrame"):GetClientID()
  local taskDef = DefMgr:getTaskDef(taskId)
  if taskDef ~= nil then
    CurTaskProgress = CurTaskProgress + 1
    local content = getglobal("TaskFrameContent")
    local text = taskDef.Name
    if taskDef.TargetNum > 0 then
      text = text .. "#c01C210(" .. CurTaskProgress .. "/" .. taskDef.TargetNum .. ")#n"
    end
    content:SetText(text, 255, 255, 255)
    if taskDef.TargetNum <= 0 or CurTaskProgress >= taskDef.TargetNum then
      UpdateTaskFrameComplete(taskId)
    end
    if taskId == 1 then
      if taskDef.TargetNum <= 0 or CurTaskProgress >= taskDef.TargetNum then
        CheckNoviceGuideProcess()
      end
    elseif taskId == 2 then
      for i = 1, #t_ClientItemId do
        if itemId == t_ClientItemId[i].id then
          ClientCurGame:stopEffect(t_ClientItemId[i].index)
          table.remove(t_ClientItemId, i)
          break
        end
      end
      if 0 < ClientBackpack:getGridItem(0) and AccountManager:getCurGuideStep() == 17 then
        AccountManager:setCurGuideStep(18)
        ImplementNoviceGuide()
      end
    end
  end
end

local CompleteShowTime = 2
local TaskRewardShowIntervalTime = 0.2

function UpdateTaskFrameComplete(taskId)
  GetMusicManager():PlaySound2D("sounds/ui/info/guide_complete.ogg", 1)
  getglobal("TaskFrameAttentionIcon"):SetTexUV("img_dot_tips.png")
  local taskDef = DefMgr:getTaskDef(taskId)
  if taskDef == nil then
    return
  end
  t_TaskRewardInfo = {}
  for i = 1, 3 do
    table.insert(t_TaskRewardInfo, {
      itemid = taskDef.Reward[i - 1],
      num = taskDef.RewardNum[i - 1]
    })
  end
  getglobal("TaskFrameComplete"):SetClientID(1)
  CompleteShowTime = 2
  TaskRewardShowIntervalTime = 0.2
  getglobal("TaskGetEffectFrameIcon1"):SetPoint("bottomleft", "TaskGetEffectFrame", "bottomleft", 35, -24)
  getglobal("TaskGetEffectFrameIcon2"):SetPoint("bottomleft", "TaskGetEffectFrame", "bottomleft", 162, -24)
  getglobal("TaskGetEffectFrameIcon3"):SetPoint("bottomleft", "TaskGetEffectFrame", "bottomleft", 289, -24)
  if taskId == 1 then
    PlayGuideSounds(13)
    standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "DiamondTaskReward", "view")
  end
  if not getglobal("TaskFrameComplete"):IsShown() then
    getglobal("TaskFrameComplete"):Show()
    if not getglobal("TaskFrameComplete"):IsReshow() then
      ClientCurGame:setOperateUI(true)
    end
  end
  if taskId == 2 then
    ResetGuideOperateFrame()
    standReportEvent("38", "NEWPLAYER_TEACHINGMAP_GUIDE", "TaskReward2", "view")
  end
end

function TaskFrameComplete_OnLoad()
  this:setUpdateTime(0.05)
end

function TaskFrameComplete_OnUpdate()
  local idx = this:GetClientID()
  TaskRewardShowIntervalTime = TaskRewardShowIntervalTime - arg1
  if idx < 4 and TaskRewardShowIntervalTime < 0 then
    TaskRewardShowIntervalTime = 0.5
    local reward = getglobal("TaskFrameCompleteReward" .. idx)
    local icon = getglobal(reward:GetName() .. "Icon")
    local count = getglobal(reward:GetName() .. "Count")
    reward:Show()
    SetItemIcon(icon, t_TaskRewardInfo[idx].itemid)
    count:SetText("\195\151" .. t_TaskRewardInfo[idx].num)
    this:SetClientID(idx + 1)
  else
    CompleteShowTime = CompleteShowTime - arg1
    if CompleteShowTime < 0 then
      for i = 1, 3 do
        getglobal("TaskFrameCompleteReward" .. i):Hide()
        local icon = getglobal("TaskGetEffectFrameIcon" .. i)
        SetItemIcon(icon, t_TaskRewardInfo[i].itemid)
      end
      local taskId = getglobal("TaskFrame"):GetClientID()
      getglobal("TaskFrameComplete"):Hide()
      getglobal("TaskFrame"):Hide()
      SetTaskGetEffectInfo()
      if not getglobal("TaskFrameComplete"):IsRehide() then
        ClientCurGame:setOperateUI(false)
      end
    end
  end
end

local t_IconStarPoint = {}
local TaskGetEffectTime = 0

function SetTaskGetEffectInfo()
  for i = 1, 3 do
    local x = getglobal("TaskGetEffectFrameIcon" .. i):GetRealLeft()
    local y = getglobal("TaskGetEffectFrameIcon" .. i):GetRealTop()
    table.insert(t_IconStarPoint, {posx = x, posy = y})
  end
  local x = getglobal("ToolShortcut5"):GetRealLeft()
  local y = getglobal("ToolShortcut5"):GetRealTop()
  table.insert(t_IconStarPoint, {posx = x, posy = y})
  TaskGetEffectTime = 0
  if not getglobal("TaskGetEffectFrame"):IsShown() then
    getglobal("TaskGetEffectFrame"):Show()
    if not getglobal("TaskGetEffectFrame"):IsReshow() then
      ClientCurGame:setOperateUI(true)
    end
  end
end

function TaskGetEffectFrame_OnLoad()
  this:setUpdateTime(0.05)
end

function TaskGetEffectFrame_OnUpdate()
  TaskGetEffectTime = TaskGetEffectTime + arg1
  local endX = t_IconStarPoint[4].posx
  local endY = t_IconStarPoint[4].posy
  if TaskGetEffectTime <= 0.5 then
    for i = 1, 3 do
      local x = t_IconStarPoint[i].posx
      local y = t_IconStarPoint[i].posy
      x = x + (endX - x) * TaskGetEffectTime / 0.5
      y = y + (endY - y) * TaskGetEffectTime / 0.5
      getglobal("TaskGetEffectFrameIcon" .. i):SetPoint("topleft", "TaskFrame", "topleft", x, y)
    end
  else
    this:Hide()
    if not getglobal("TaskGetEffectFrame"):IsRehide() then
      ClientCurGame:setOperateUI(false)
    end
    for i = 1, #t_TaskRewardInfo do
      ClientBackpack:addItem(t_TaskRewardInfo[i].itemid, t_TaskRewardInfo[i].num)
    end
    if CurWorld:getOWID() == NewbieWorldId then
      CheckNoviceGuideProcess()
      local lv = AccountManager:getCurGuideLevel()
      local step = AccountManager:getCurGuideStep()
      if lv == 1 and step == 24 then
        RunCutscene(3)
      end
    end
  end
end

function SetGuideStep(step)
  local miniId = AccountManager:getUin()
  setkv(miniId .. "_GuideStep", step)
  if step == 7 then
    CheckNewNoviceTask()
  end
end

function GetGuideStep()
  if GetInst("mainDataMgr"):GetSwitch() then
    return 7
  else
    local miniId = AccountManager:getUin()
    return getkv(miniId .. "_GuideStep")
  end
end

function GetUIStepByGuideStep()
  local uiStep = 0
  local guideStep = GetGuideStep()
  if guideStep == 3 then
    uiStep = 1
  elseif guideStep == 4 then
    uiStep = 2
  elseif guideStep == 5 then
    uiStep = 3
  elseif guideStep == 6 then
    uiStep = 4
  end
  return uiStep
end

function EnterGuideForEduVersion()
  AccountManager:createNewbieWorld(8)
  if not ClientCurGame or ClientCurGame:isInGame() then
    GetClientGameManagerPtr():gotoGame("none")
  end
  getglobal("GuideTipsFrame"):Hide()
  HideLobby()
  if getglobal("LoginScreenFrame"):IsShown() then
    getglobal("LoginScreenFrame"):Hide()
  end
  if AccountManager:requestEnterWorld(NewbieWorldId) then
    getglobal("SelectRoleFrame"):Hide()
    ShowLoadingFrame()
  end
  GameUIGuideStep = 1
  SetGuideStep(1)
end

function GetGuideComponent()
  local lv = AccountManager:getCurGuideLevel()
  local step = AccountManager:getCurGuideStep()
  if lv == 1 then
    if getglobal("NoviceStoryFrame"):IsShown() then
      if step == 7 then
        if TaskTipsFrameAlpha < 0.3 then
          return "Task_Diamond"
        elseif 1 < #t_CurPlotStringId then
          return "NewTaskTalk_1"
        else
          return "NewTaskTalk_2"
        end
      elseif step == 16 then
        if TaskTipsFrameAlpha < 0.3 then
          return "NewTask2"
        else
          return "Talk_PickUpFood"
        end
      end
    elseif step == 1 then
      return "Video"
    elseif step == 11 then
      if getglobal("TaskFrameComplete"):GetClientID() == 1 then
        return "DiamondTaskReward"
      end
    elseif step == 16 then
      if getglobal("TaskFrameComplete"):GetClientID() == 2 then
        return "NewTask2"
      end
    else
      local index = step
      while not StepViewEventCode[index] and 0 < index do
        index = index - 1
      end
      return StepViewEventCode[index] or ""
    end
  end
  return ""
end

function SetHasOldGuideDoing()
  local miniId = AccountManager:getUin()
  return setkv(miniId .. "_HasOldGuideDoing", 1)
end

function GetHasOldGuideDoing()
  local miniId = AccountManager:getUin()
  return getkv(miniId .. "_HasOldGuideDoing")
end

function GetIsOldGuideFinish()
  local guideStep = GetGuideStep()
  return guideStep == 7 or guideStep == nil
end
