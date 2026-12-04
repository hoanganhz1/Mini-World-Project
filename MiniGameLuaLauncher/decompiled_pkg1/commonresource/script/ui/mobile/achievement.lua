local CurAchievementGroup = 0
local CurChooseAchievementId = 0
local LastChooseAchievementId = 0
local ACHIEVEMENT_NUM_MAX = 100
AchievementFrameType = 0
AchArryNum = 0
AchNeenNum = 0
ACHIEVEMENT_MAX_LIST = 1000
local t_ArrowInfo = {
  brown = {
    r = 116,
    g = 76,
    b = 39,
    uv = {
      x = 1015,
      y = 816,
      w = 8,
      h = 15
    },
    uvname = "cj_jiantou01"
  },
  green = {
    r = 37,
    g = 155,
    b = 0,
    uv = {
      x = 1015,
      y = 835,
      w = 8,
      h = 15
    },
    uvname = "cjjm_jiantou02"
  },
  black = {
    r = 0,
    g = 0,
    b = 0,
    uv = {
      x = 1015,
      y = 854,
      w = 8,
      h = 15
    },
    uvname = "cjjm_jiantou03"
  }
}
local t_achievementLabelBtnInfo = {
  {
    name = "AchievementFrameXinShouBtn",
    rewardNum = 0
  },
  {
    name = "AchievementFrameMainBtn",
    rewardNum = 0
  },
  {
    name = "AchievementFrameProductionBtn",
    rewardNum = 0
  },
  {
    name = "AchievementFrameFightBtn",
    rewardNum = 0
  },
  {
    name = "AchievementFrameOtherBtn",
    rewardNum = 0
  },
  {
    name = "AchievementFrameExtremityBtn",
    rewardNum = 0
  }
}
local t_achivementBtn = {}
local MaxSliderX = 0
local MaxSliderY = 0
local MaxSliderGridX = 0
local MaxSliderGridY = 0
local GroupDefCache = {}

function ShowItemTips()
  SetMTipsInfo(-1, this:GetName(), false, itemId)
end

function UpdateAchievementRewardNum()
  for i = 1, #t_achievementLabelBtnInfo do
    t_achievementLabelBtnInfo[i].rewardNum = 0
    local strIDs = AchievementMgr:getAchievementIDsByGroup(i)
    local t_Task = StringSplit(strIDs, ",")
    if type(t_Task) ~= "table" then
    else
      for j = 1, #t_Task do
        local achievementId = tonumber(t_Task[j]) or 0
        local achievementDef = AchievementMgr:getAchievementDef(achievementId)
        if achievementDef ~= nil then
          local achievementState = GetAchievementState(achievementDef)
          if achievementState == 22 then
            t_achievementLabelBtnInfo[achievementDef.Group].rewardNum = t_achievementLabelBtnInfo[achievementDef.Group].rewardNum + 1
          end
        end
      end
    end
  end
end

function AchievementFrame_OnLoad()
  if AchievementFrame_AddGameEvent then
    AchievementFrame_AddGameEvent()
  end
end

function UpdateAchievementFrameById(achiId)
  local achievementDef = AchievementMgr:getAchievementDef(achiId)
  if achievementDef ~= nil then
    LastChooseAchievementId = CurChooseAchievementId
    CurChooseAchievementId = achiId
    UpdateOneAchievementInfo(achiId)
    UpdateAchievementDescShow(achiId)
    UpdateAchievementBtnHalo(achiId)
    CurAchievementGroup = achievementDef.Group
    UpdateAchievementState()
    UpdateTrackInfo()
  end
end

function UpdateClientAchievementFrameById(objid, achiId)
  threadpool:work(function()
    local achievementDef = AchievementMgr:getAchievementDef(achiId)
    if achievementDef ~= nil then
      local t_info = GetTypeAchievemntTable(achievementDef.Group)
      for k, v in pairs(t_info) do
        local lachievementDef = t_info[k]
        local frontState = AchievementMgr:getAchievementState(objid, lachievementDef.ID)
        local achievementState = GetAchievementOthenPlayState(objid, lachievementDef)
        if achievementState == 0 then
        elseif achievementState == 22 then
          achievementState = 2
        end
        if frontState ~= achievementState and achievementState ~= 0 then
          AchievementMgr:setAchievementState(objid, t_info[k].ID, achievementState)
        end
      end
    end
  end)
end

function ShowAchievementById(achiId)
  local achievementDef = AchievementMgr:getAchievementDef(achiId)
  if achievementDef ~= nil then
    UpdateAchievementLabelBtnState(t_achievementLabelBtnInfo[achievementDef.Group].name)
    CurAchievementGroup = achievementDef.Group
    UpdateAchievementInfo()
    UpdateAchievementFrameById(achiId)
    UpdateSlidingFrameSize()
    AutoJumpToAchievement(achiId)
  end
end

function standReportAchievementFinishEvent(achiId)
  local achievementDef = AchievementMgr:getAchievementDef(achiId)
  if achievementDef then
    local mapid = EnterSurviveGameInfo.StatisticsData.OWID
    local totaltime = EnterSurviveGameInfo.StatisticsData.EnterTime
    local isnew = 0
    if get_account_register_day() < 1 then
      isnew = 1
    end
    standReportEvent(404, "CLASSIC_ADVENTURE_TASK", "AdventureTask", "finish", {
      cid = mapid,
      standby1 = achiId .. "_" .. achievementDef.Goal,
      standby2 = totaltime,
      standby3 = isnew
    })
  end
end

function AchievementFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.AchievementChange, function(context)
    NewEventBridgeOldEvent(GameEventType.AchievementChange, context)
    arg1 = GameEventType.AchievementChange
    AchievementFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.AchievementReward, function(context)
    NewEventBridgeOldEvent(GameEventType.AchievementReward, context)
    arg1 = GameEventType.AchievementReward
    this = getglobal("AchievementFrame")
    AchievementFrame_OnEvent()
  end)
end

function AchievementFrame_OnEvent()
  if arg1 == "GE_ACHIEVEMENT_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local achiId = ge.body.achievementChange.achievementid
    UpdateAchievementFrameById(achiId)
  end
  if arg1 == "GE_ACHIEVEMENT_REWARD" then
    local ge = GameEventQue:getCurEvent()
    local group = ge.body.achievementReward.type
    local achiId = ge.body.achievementReward.achievementid
    local achievementDef = AchievementMgr:getAchievementDef(achiId)
    local hasReward = achievementDef and (0 < achievementDef.RewardNum[0] or 0 < achievementDef.RewardNum[1])
    if achievementDef and t_achievementLabelBtnInfo[group] then
      t_achievementLabelBtnInfo[group].rewardNum = t_achievementLabelBtnInfo[group].rewardNum + 1
    end
    if this:IsShown() then
      UpdateRewardTag()
    elseif achievementDef ~= nil then
      CurAchievementGroup = achievementDef.Group
      if ClientCurGame:isInGame() then
        AchievementFrameType = 1
      else
        AchievementFrameType = 0
      end
      UpdateAchievementState()
    end
    UpdateAchievementFinishTips(achiId)
    UpdateAdvantureRewardTag()
    if not hasReward or achievementDef.RewardDistributionType == 1 then
      ArchievementDecsGetOneTaskReward(achiId)
    end
    standReportAchievementFinishEvent(achiId)
  end
end

function UpdateAchievementState()
  local t_info = GetCurTypeAchievemntTable()
  for i = 1, ACHIEVEMENT_NUM_MAX do
    if i <= #t_info then
      local achievementDef = t_info[i]
      local frontState = AchievementMgr:getAchievementState(CurMainPlayer:getObjId(), achievementDef.ID)
      local achievementState = GetAchievementState(achievementDef)
      if achievementState == 0 then
        if 1 == achievementDef.Type and AccountManager:uniAchievementFinish(achievementDef.ID) then
          achievementState = 1
        end
      elseif achievementState == 22 then
        achievementState = 2
      end
      if frontState ~= achievementState then
        AchievementMgr:setAchievementState(CurMainPlayer:getObjId(), t_info[i].ID, achievementState)
      end
    end
  end
end

local m_AchievementTabBtnInfo = {
  {
    uiName = "AchievementFrameExtremityBtn",
    nameID = 3187
  },
  {
    uiName = "AchievementFrameXinShouBtn",
    nameID = 3024
  },
  {
    uiName = "AchievementFrameMainBtn",
    nameID = 3024
  },
  {
    uiName = "AchievementFrameProductionBtn",
    nameID = 3025
  },
  {
    uiName = "AchievementFrameFightBtn",
    nameID = 3026
  },
  {
    uiName = "AchievementFrameOtherBtn",
    nameID = 3027
  }
}

function AchievementFrame_OnShow()
  HideAllFrame("AchievementFrame", true)
  if not CurWorld:isExtremityMode() then
    TemplateTabBtn2_SetState(m_AchievementTabBtnInfo, 3)
    for i = 2, #t_achievementLabelBtnInfo do
      local btn = getglobal(t_achievementLabelBtnInfo[i].name)
      btn:Show()
    end
    getglobal("AchievementFrameExtremityBtn"):Hide()
    local achievementFrameMainBtn = getglobal("AchievementFrameMainBtn")
    achievementFrameMainBtn:Checked()
    CurAchievementGroup = 2
    UpdateAchievementLabelBtnState("AchievementFrameMainBtn")
  else
    TemplateTabBtn2_SetState(m_AchievementTabBtnInfo, 1)
    for i = 2, #t_achievementLabelBtnInfo do
      local btn = getglobal(t_achievementLabelBtnInfo[i].name)
      btn:Hide()
    end
    getglobal("AchievementFrameExtremityBtn"):Show()
    CurAchievementGroup = 6
    UpdateAchievementLabelBtnState("AchievementFrameExtremityBtn")
  end
  UpdateRewardTag()
  UpdateAchievementInfo()
  SetDefaultAchievementShow()
  UpdateSlidingFrameSize()
  UpdateAchievementPoint()
  if not getglobal("AchievementFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  if isAbroadEvn() and IsOpenWikiBtnShow(WikiConfigEnum.TaskPopup) then
    getglobal("AchievementFrameOpenWikiBtn"):Show()
  end
end

function UpdateRewardTag()
  for i = 1, #t_achievementLabelBtnInfo do
    if 1 < i then
      local rewardTag = getglobal(t_achievementLabelBtnInfo[i].name .. "RewardTag")
      if t_achievementLabelBtnInfo[i].rewardNum > 0 then
        rewardTag:Show()
      else
        rewardTag:Hide()
      end
    end
  end
end

function UpdateAdvantureRewardTag()
  local playAchievementBtnEffect = getglobal("PlayAchievementBtnEffect")
  local playAchievementBtnRewardTag = getglobal("PlayAchievementBtnRewardTag")
  if hasFinishAchievement() then
    playAchievementBtnRewardTag:Show()
    playAchievementBtnEffect:Show()
    playAchievementBtnEffect:SetUVAnimation(100, true)
    threadpool:work(function()
      threadpool:wait(3)
      playAchievementBtnEffect:Hide()
    end)
  else
    playAchievementBtnRewardTag:Hide()
    playAchievementBtnEffect:Hide()
  end
end

function AchievementFrame_OnHide()
  ShowMainFrame()
  local achievementIconInfo = getglobal("AchievementIconInfo")
  achievementIconInfo:resetOffsetPos()
  if not getglobal("AchievementFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function AchievementFrameCloseBtn_OnClick()
  local achievementFrame = getglobal("AchievementFrame")
  achievementFrame:Hide()
end

function AchievementFrameExtremityBtn_OnClick()
end

function AchievementFrameMainBtn_OnClick()
  if CurAchievementGroup ~= 2 then
    CurAchievementGroup = 2
    UpdateAchievementLabelBtnState("AchievementFrameMainBtn")
    UpdateAchievementInfo()
    SetDefaultAchievementShow()
    UpdateSlidingFrameSize()
    AutoJumpToAchievement(CurChooseAchievementId)
  else
    this:SetChecked(false)
  end
end

function AchievementFrameProductionBtn_OnClick()
  if CurAchievementGroup ~= 3 then
    CurAchievementGroup = 3
    UpdateAchievementLabelBtnState("AchievementFrameProductionBtn")
    UpdateAchievementInfo()
    SetDefaultAchievementShow()
    UpdateSlidingFrameSize()
    AutoJumpToAchievement(CurChooseAchievementId)
  else
    this:SetChecked(false)
  end
end

function AchievementFrameFightBtn_OnClick()
  if CurAchievementGroup ~= 4 then
    CurAchievementGroup = 4
    UpdateAchievementLabelBtnState("AchievementFrameFightBtn")
    UpdateAchievementInfo()
    SetDefaultAchievementShow()
    UpdateSlidingFrameSize()
    AutoJumpToAchievement(CurChooseAchievementId)
  else
    this:SetChecked(false)
  end
end

function AchievementFrameOtherBtn_OnClick()
  if CurAchievementGroup ~= 5 then
    CurAchievementGroup = 5
    UpdateAchievementLabelBtnState("AchievementFrameOtherBtn")
    UpdateAchievementInfo()
    SetDefaultAchievementShow()
    UpdateSlidingFrameSize()
    AutoJumpToAchievement(CurChooseAchievementId)
  else
    this:SetChecked(false)
  end
end

function UpdateAchievementLabelBtnState(btnName)
  local achievementLine = getglobal("AchievementLine")
  achievementLine:clearLine()
  local achievementIconInfo = getglobal("AchievementIconInfo")
  achievementIconInfo:resetOffsetPos()
  TemplateTabBtn2_SetState(m_AchievementTabBtnInfo, getglobal(btnName):GetClientID())
end

function GetCurTypeAchievemntTable()
  local t_info = {}
  if GroupDefCache[CurAchievementGroup] then
    return GroupDefCache[CurAchievementGroup]
  end
  if not AchievementMgr.getAchievementIDsByGroup then
    return {}
  end
  local strIDs = AchievementMgr:getAchievementIDsByGroup(CurAchievementGroup)
  local t_Task = StringSplit(strIDs, ",")
  if type(t_Task) ~= "table" then
    return t_info
  end
  table.sort(t_Task, function(a, b)
    local numa = tonumber(a) or 999999999
    local numb = tonumber(b) or 999999999
    return numa < numb
  end)
  for i = 1, #t_Task do
    local achievementId = tonumber(t_Task[i]) or 0
    local achievementDef = AchievementMgr:getAchievementDef(achievementId)
    if achievementDef ~= nil and CurAchievementGroup == achievementDef.Group then
      table.insert(t_info, achievementDef)
    end
  end
  GroupDefCache[CurAchievementGroup] = t_info
  return t_info
end

function GetTypeAchievemntTable(Group)
  local t_info = {}
  if GroupDefCache[Group] then
    return GroupDefCache[Group]
  end
  local strIDs = AchievementMgr:getAchievementIDsByGroup(Group)
  local t_Task = StringSplit(strIDs, ",")
  if type(t_Task) ~= "table" then
    return t_info
  end
  table.sort(t_Task, function(a, b)
    local numa = tonumber(a) or 999999999
    local numb = tonumber(b) or 999999999
    return numa < numb
  end)
  for i = 1, #t_Task do
    local achievementId = tonumber(t_Task[i]) or 0
    local achievementDef = AchievementMgr:getAchievementDef(achievementId)
    if achievementDef ~= nil and Group == achievementDef.Group then
      table.insert(t_info, achievementDef)
    end
  end
  GroupDefCache[Group] = t_info
  return t_info
end

function UpdateSlidingFrameSize()
  local t_info = GetCurTypeAchievemntTable()
  local maxGridX = 0
  local maxGridY = 0
  for i = 1, #t_info do
    if maxGridX < t_info[i].GridX then
      maxGridX = t_info[i].GridX
    end
    if maxGridY < t_info[i].GridY then
      maxGridY = t_info[i].GridY
    end
  end
  local sizeX = 955
  local sizeY = 369
  if sizeX < maxGridX * 81 + 17 then
    sizeX = maxGridX * 81 + 25
  end
  if sizeY < maxGridY * 81 + 17 then
    sizeY = maxGridY * 81 + 25
  end
  local achievementIconInfoPlane = getglobal("AchievementIconInfoPlane")
  MaxSliderX = sizeX
  MaxSliderY = sizeY
  MaxSliderGridX = maxGridX
  MaxSliderGridY = maxGridY
  achievementIconInfoPlane:SetSize(sizeX, sizeY)
end

function UpdateOneAchievementInfo(achiId)
  local achievementDef = AchievementMgr:getAchievementDef(achiId)
  local btn = t_achivementBtn[achievementDef.ID]
  if btn ~= nil then
    local parentName = btn:GetName()
    local btnIcon = getglobal(parentName .. "Icon")
    local btnAward1 = getglobal(parentName .. "Award1")
    local unLock = getglobal(parentName .. "Unlock")
    local lockIcon = getglobal(parentName .. "Lock")
    local btnArrow = getglobal(parentName .. "Arrow")
    local bgNormal = getglobal(parentName .. "Normal")
    local stateIcon = getglobal(parentName .. "State")
    local stateLabel = getglobal(parentName .. "StateLabel")
    local frontState = AchievementMgr:getAchievementState(CurMainPlayer:getObjId(), achievementDef.ID)
    local achievementState = GetAchievementState(achievementDef)
    local hasReward = false
    if achievementDef.RewardID[1] > 0 or 0 < achievementDef.RewardID[0] then
      hasReward = true
    end
    if achievementState == 0 and 1 == achievementDef.Type and AccountManager:uniAchievementFinish(achievementDef.ID) then
      achievementState = 1
    end
    SetDefaultAchievementItemState(btnIcon, bgNormal, lockIcon, stateIcon, stateLabel)
    if achievementState == 0 or achievementState == 1 then
      btnIcon:Show()
      btnIcon:SetGray(true)
      bgNormal:SetGray(true)
      lockIcon:Show()
      btnAward1:Hide()
    elseif achievementState == 2 then
      btnIcon:Show()
      btnIcon:SetGray(true)
      bgNormal:SetGray(true)
      lockIcon:Hide()
      btnAward1:Hide()
    elseif achievementState == 22 then
      btnIcon:Show()
      btnIcon:SetGray(false)
      bgNormal:SetGray(false)
      lockIcon:Hide()
      btnAward1:SetUVAnimation(100, true)
      btnAward1:Show()
      if not hasReward then
        btnAward1:Hide()
      end
    elseif achievementState == 3 then
      btnIcon:Show()
      btnIcon:SetGray(false)
      bgNormal:SetGray(false)
      lockIcon:Hide()
      btnAward1:Hide()
    end
    if frontState < ACTIVATE_UNCOMPLETE and achievementState == 2 then
      unLock:SetUVAnimation(100, false)
    end
    if frontState ~= achievementState then
      if achievementState == 22 then
        AchievementMgr:setAchievementState(CurMainPlayer:getObjId(), achievementDef.ID, 2)
      else
        AchievementMgr:setAchievementState(CurMainPlayer:getObjId(), achievementDef.ID, achievementState)
      end
    end
    btnArrow:Hide()
    SetItemIcon(btnIcon, achievementDef.IconID)
    SetAchievementBtnLine(achievementDef, btnArrow, achievementState)
    btn:SetPoint("topleft", "AchievementLine", "topleft", 81 * (achievementDef.GridX - 1), 81 * (achievementDef.GridY - 1))
    btn:SetClientUserData(0, achievementDef.ID)
    btn:SetClientUserData(1, achievementState)
    UpdateOneAchievementItemState(btn, stateIcon, stateLabel)
    btn:Show()
  end
end

function SetDefaultAchievementItemState(btnIcon, bgNormal, lockIcon, stateIcon, stateLabel)
  btnIcon:Show()
  btnIcon:SetGray(false)
  bgNormal:SetGray(false)
  lockIcon:Hide()
  stateIcon:Hide()
  stateLabel:Hide()
end

function UpdateAchievementInfo()
  local t_info = GetCurTypeAchievemntTable()
  if t_achivementBtn ~= nil and next(t_achivementBtn) ~= nil then
    if t_achivementBtn[CurChooseAchievementId] ~= nil then
      local Halo = getglobal(t_achivementBtn[CurChooseAchievementId]:GetName() .. "Halo")
      Halo:Hide()
    end
    if t_achivementBtn[LastChooseAchievementId] ~= nil then
      local Halo = getglobal(t_achivementBtn[LastChooseAchievementId]:GetName() .. "Halo")
      Halo:Hide()
    end
  end
  local achievementIconInfoPlane = getglobal("AchievementIconInfo")
  local currentOffsetX = achievementIconInfoPlane:getCurOffsetX()
  local currentOffsexY = achievementIconInfoPlane:getCurOffsetY()
  t_achivementBtn = {}
  for i = 1, ACHIEVEMENT_NUM_MAX do
    local btn = getglobal("AchievementBtn" .. i)
    if i <= #t_info then
      local achievementDef = t_info[i]
      t_achivementBtn[achievementDef.ID] = btn
      UpdateOneAchievementInfo(achievementDef.ID)
    else
      btn:Hide()
    end
  end
end

function GetAchievementState(achievementDef)
  for i = 1, 4 do
    local frontId = achievementDef.FrontID[i - 1]
    local frontDef = AchievementMgr:getAchievementDef(frontId)
    if 0 < frontId and frontDef ~= nil and GetAchievementState(frontDef) < 3 then
      return 0
    end
  end
  local goal = AchievementMgr:getAchievementArryNum(CurMainPlayer:getObjId(), achievementDef.ID)
  if gm_task_set and gm_task_set[achievementDef.ID] then
    goal = goal + gm_task_set[achievementDef.ID]
  end
  if goal >= achievementDef.GoalNum then
    if AchievementMgr:getAchievementRewardState(CurMainPlayer:getObjId(), achievementDef.ID) == REWARD_RECEIVED then
      return 3
    else
      if AchievementMgr:getAchievementRewardState(CurMainPlayer:getObjId(), achievementDef.ID) ~= REWARD_CAN_RECEIVE then
        AchievementMgr:setAchievementRewardState(CurMainPlayer:getObjId(), achievementDef.ID, 1)
      end
      return 22
    end
  else
    return 2
  end
end

function GetAchievementOthenPlayState(objid, achievementDef)
  for i = 1, 4 do
    local frontId = achievementDef.FrontID[i - 1]
    local frontDef = AchievementMgr:getAchievementDef(frontId)
    if 0 < frontId and frontDef ~= nil and GetAchievementOthenPlayState(objid, frontDef) < 3 then
      return 0
    end
  end
  local ArryNum = AchievementMgr:getAchievementArryNum(objid, achievementDef.ID)
  if ArryNum >= achievementDef.GoalNum then
    if AchievementMgr:getAchievementRewardState(objid, achievementDef.ID) == REWARD_RECEIVED then
      return 3
    else
      if AchievementMgr:getAchievementRewardState(objid, achievementDef.ID) ~= REWARD_CAN_RECEIVE then
        AchievementMgr:setAchievementRewardState(objid, achievementDef.ID, 1)
      end
      return 22
    end
  else
    return 2
  end
end

function SetAchievementBtnLine(achievementDef, btnArrow, achievementState)
  local color = "black"
  if achievementState == 2 then
    color = "green"
  elseif achievementState == 3 then
    color = "brown"
  elseif achievementState == 22 then
    color = "green"
  end
  btnArrow:SetTexUV(t_ArrowInfo[color].uvname)
  for i = 1, 4 do
    local frontId = achievementDef.FrontID[i - 1]
    local frontDef = AchievementMgr:getAchievementDef(frontId)
    if 0 < frontId and frontDef ~= nil then
      btnArrow:Show()
      local achievementLine = getglobal("AchievementLine")
      achievementLine:AddLine(frontDef.GridX, frontDef.GridY, achievementDef.GridX, achievementDef.GridY, t_ArrowInfo[color].r, t_ArrowInfo[color].g, t_ArrowInfo[color].b)
    end
  end
end

function UpdateAchievementEye()
  for i = 1, ACHIEVEMENT_NUM_MAX do
    local btn = getglobal("AchievementBtn" .. i)
    local stateIcon = getglobal("AchievementBtn" .. i .. "State")
    local stateLabel = getglobal("AchievementBtn" .. i .. "StateLabel")
    UpdateOneAchievementItemState(btn, stateIcon, stateLabel)
  end
end

function UpdateOneAchievementItemState(btn, stateIcon, stateLabel)
  local ID = btn:GetClientUserData(0)
  if AchievementMgr:getCurTrackID() == ID and 0 < AchievementMgr:getCurTrackID() and AchievementFrameType == 1 then
    stateIcon:Show()
    stateLabel:Show()
    stateIcon:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
    stateIcon:SetTexUV("img_tips_black.png")
    stateLabel:SetText(GetS(90012))
  else
    local achievementDef = AchievementMgr:getAchievementDef(ID)
    if achievementDef ~= nil then
      local achievementState = GetAchievementState(achievementDef)
      if achievementState == 0 and 1 == achievementDef.Type and AccountManager:uniAchievementFinish(achievementDef.ID) then
        achievementState = 1
      end
      if achievementState == 0 or achievementState == 1 then
        stateIcon:Hide()
        stateLabel:Hide()
      elseif achievementState == 2 then
        stateIcon:Hide()
        stateLabel:Hide()
      elseif achievementState == 22 then
        stateIcon:Show()
        stateLabel:Show()
        stateIcon:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
        stateIcon:SetTexUV("img_num_tips.png")
        stateLabel:SetText(GetS(90011))
      elseif achievementState == 3 then
        stateIcon:Show()
        stateLabel:Show()
        stateIcon:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
        stateIcon:SetTexUV("img_tips_green.png")
        stateLabel:SetText(GetS(90010))
      end
    end
  end
end

function SetDefaultAchievementShow()
  local t_info = GetCurTypeAchievemntTable()
  local achievementDef = AchievementMgr:getAchievementDef(AchievementMgr:getCurTrackID())
  if achievementDef ~= nil and achievementDef.Group == CurAchievementGroup then
    ShowAchievementById(achievementDef.ID)
    return
  end
  local x, y, ID
  for i = 1, #t_info do
    if AchievementMgr:getAchievementState(CurMainPlayer:getObjId(), t_info[i].ID) == ACTIVATE_UNCOMPLETE and (x == nil or y == nil or x > t_info[i].GridX or y > t_info[i].GridY) then
      x = t_info[i].GridX
      y = t_info[i].GridY
      ID = t_info[i].ID
    end
  end
  UpdateAchievementFrameById(ID)
end

function UpdateAchievementPoint()
end

function AchievementBtn_OnClick()
  local achievementId = this:GetClientUserData(0)
  ChooseAchievement(achievementId)
end

function ChooseAchievement(achievementId)
  local btnAward4 = getglobal("AchievementDecsRewardBtnAward4")
  btnAward4:Hide()
  LastChooseAchievementId = CurChooseAchievementId
  CurChooseAchievementId = achievementId
  UpdateAchievementDescShow(achievementId)
  UpdateAchievementBtnHalo(achievementId)
end

function AutoJumpToAchievement(frontId)
  local frontDef = AchievementMgr:getAchievementDef(frontId)
  if frontDef ~= nil then
    local achievementIconInfoPlane = getglobal("AchievementIconInfo")
    local x = (955 - MaxSliderX) * UIFrameMgr:GetScreenScaleX()
    local y = (369 - MaxSliderY) * UIFrameMgr:GetScreenScaleY()
    local testx = x / MaxSliderGridX
    local testy = y / MaxSliderGridY - 10
    local disx = testx * (frontDef.GridX - 1)
    local disy = testy * (frontDef.GridY - 1)
    achievementIconInfoPlane:setCurOffsetX(disx)
    achievementIconInfoPlane:setCurOffsetY(disy)
    ChooseAchievement(frontId)
  end
end

function UpdateAchievementBtnHalo(achievementId)
  local btn = t_achivementBtn[achievementId]
  local lastBtn = t_achivementBtn[LastChooseAchievementId]
  if lastBtn ~= nil then
    local lastHalo = getglobal(lastBtn:GetName() .. "Halo")
    if LastChooseAchievementId ~= CurChooseAchievementId then
      lastHalo:Hide()
    end
  end
  if btn ~= nil then
    local halo = getglobal(btn:GetName() .. "Halo")
    if btn:GetClientUserData(0) == CurChooseAchievementId then
      halo:SetUVAnimation(50, true)
      halo:Show()
    else
      halo:Hide()
    end
  end
end

function UpdateAchievementDescShow(achievementId)
  UpdateAchievementDesc(achievementId)
  UpdateAchievementFrontCondition(achievementId)
  UpdateAchievementReward(achievementId)
  UpdateUpdateAchievementTrackBtnShow()
end

function Desc_OnClick()
  local achievementDef = AchievementMgr:getAchievementDef(CurChooseAchievementId)
  if achievementDef ~= nil then
    local name = this:GetName()
    SetMTipsInfo(-1, name, false, achievementDef.GoalId)
  end
end

function Condition_OnClick()
  local achievementDef = AchievementMgr:getAchievementDef(CurChooseAchievementId)
  if achievementDef ~= nil then
    for i = 1, 4 do
      local frontId = achievementDef.FrontID[i - 1]
      local frontDef = AchievementMgr:getAchievementDef(frontId)
      if 0 < frontId and frontDef ~= nil and arg1 == frontDef.Name then
        AutoJumpToAchievement(frontId)
      end
    end
  end
end

function UpdateAchievementFrontCondition(achievementId)
  local achievementDef = AchievementMgr:getAchievementDef(achievementId)
  if achievementDef ~= nil then
    local desc = getglobal("AchievementDecsConditionTitle")
    local descStr = ""
    local totalId = 0
    for i = 1, 4 do
      local frontId = achievementDef.FrontID[i - 1]
      local frontDef = AchievementMgr:getAchievementDef(frontId)
      if 0 < frontId and frontDef ~= nil then
        totalId = 1 + totalId
        if AchievementMgr:getAchievementState(CurMainPlayer:getObjId(), frontId) == ACTIVATE_COMPLETE then
          descStr = descStr .. "#L" .. "#cf5aa00" .. frontDef.Name .. "#n\227\128\129"
        else
          descStr = descStr .. "#L" .. "#c626161" .. frontDef.Name .. "#n\227\128\129"
        end
      end
    end
    if totalId ~= 0 then
      local length = string.len(descStr) - 3
      local Str = string.sub(descStr, 1, length)
      Str = Str .. "#cff891f"
      descStr = GetS(90004, Str)
    end
    desc:SetText(descStr, 255, 137, 31)
  end
end

function UpdateAchievementDesc(achievementId)
  local achievementDef = AchievementMgr:getAchievementDef(achievementId)
  local btn = t_achivementBtn[achievementId]
  if achievementDef ~= nil and btn ~= nil then
    local achievementState = btn:GetClientUserData(1)
    local achievementStateStr
    if achievementState == 0 or achievementState == 1 then
      achievementStateStr = GetS(90003)
    elseif achievementState == 22 or achievementState == 3 then
      achievementStateStr = GetS(90001)
    else
      achievementStateStr = GetS(90002)
    end
    local achievementDecsText = getglobal("AchievementDecsText")
    local num = achievementDef.GoalNum
    local arryNum = AchievementMgr:getAchievementArryNum(CurMainPlayer:getObjId(), achievementDef.ID)
    if num < arryNum then
      arryNum = num
    end
    local str = "(" .. arryNum .. "/" .. num .. ")"
    str = HandleString(achievementDef.Desc, str)
    achievementDecsText:SetText(str, 151, 151, 151)
    local achievementDecsName = getglobal("AchievementDecsName")
    achievementDecsName:SetText(achievementDef.Name .. "(" .. achievementStateStr .. ")", 61, 69, 70)
    local achievementDesc = getglobal("AchievementDecsConditionTitle")
    local achievementDesPicture = getglobal("AchievementDecsPicture")
    if achievementDef.GuidePicture ~= nil and achievementDef.GuidePicture ~= "" then
      achievementDesPicture:Show()
      achievementDesPicture:SetTexture("ui/achievement/" .. achievementDef.GuidePicture .. ".png")
      achievementDecsName:SetPoint("bottomleft", "AchievementFrameBkg", "bottomleft", 280, -126)
      achievementDesc:SetSize(480, 24)
    else
      achievementDecsName:SetPoint("bottomleft", "AchievementFrameBkg", "bottomleft", 36, -126)
      achievementDesPicture:Hide()
      achievementDesc:SetSize(700, 24)
    end
  end
end

function UpdateAchievementReward(achievementId)
  local achievementDef = AchievementMgr:getAchievementDef(achievementId)
  if achievementDef == nil then
    return
  end
  local hasReward = false
  for i = 1, 2 do
    local rewardIcon = getglobal("AchievementDecsReward" .. i)
    local numFont = getglobal("AchievementDecsRewardNum" .. i)
    local rewardItemBtn = getglobal("AchievementDecsRewardItemBtn" .. i)
    if achievementDef.RewardID[i - 1] > 0 then
      hasReward = true
      if achievementDef.RewardType[i - 1] == 0 then
        SetItemIcon(rewardIcon, achievementDef.RewardID[i - 1])
        rewardItemBtn:SetClientUserData(0, achievementDef.RewardID[i - 1])
      elseif achievementDef.RewardType[i - 1] == 1 then
        rewardIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
        rewardIcon:SetTexUV("icon_xingxing.png")
        rewardItemBtn:SetClientUserData(0, -1)
      elseif achievementDef.RewardType[i - 1] == 2 then
        rewardIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
        rewardIcon:SetTexUV("icon_coin")
        rewardItemBtn:SetClientUserData(0, -2)
      end
      numFont:SetText("\195\151" .. achievementDef.RewardNum[i - 1])
    else
      rewardIcon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
      numFont:SetText("")
      rewardItemBtn:SetClientUserData(0, 0)
    end
  end
  ShowAchievementDecsReward(hasReward)
  local btn = getglobal("AchievementDecsRewardBtn")
  local btnNormal = getglobal("AchievementDecsRewardBtnNormal")
  local btnName = getglobal("AchievementDecsRewardBtnName")
  local btnAward4 = getglobal("AchievementDecsRewardBtnAward4")
  btnAward4:Hide()
  local state = AchievementMgr:getAchievementRewardState(CurMainPlayer:getObjId(), achievementId)
  local receiveFrame = getglobal("AchievementDecsReceive")
  if state == REWARD_UNRECEIVE then
    btn:Disable()
    btnNormal:SetGray(true)
    btn:Show()
    receiveFrame:Hide()
  elseif state == REWARD_CAN_RECEIVE then
    btn:Enable()
    btnNormal:SetGray(false)
    btnName:SetTextColor(55, 54, 51)
    local btnAward4 = getglobal("AchievementDecsRewardBtnAward4")
    btnAward4:SetUVAnimation(100, true)
    btn:Show()
    receiveFrame:Hide()
  elseif state == REWARD_RECEIVED then
    btn:Disable()
    btnNormal:SetGray(true)
    btn:Hide()
    receiveFrame:Show()
  end
  if AchievementFrameType == 0 and achievementDef.Type == 1 then
    btn:Disable()
    btnNormal:SetGray(true)
    local btnAward4 = getglobal("AchievementDecsRewardBtnAward4")
    btnAward4:Hide()
  end
  local dateText = getglobal("AchievementDecsRewardDate")
  local dateJson = AchievementMgr:getAchievementCompleteDate(CurMainPlayer:getObjId(), achievementId)
  local dateTab = JSON:decode(dateJson)
  if not dateTab or dateTab.year == 0 then
    dateText:SetText("")
  else
    local str = string.format("%d/%02d/%02d", dateTab.year, dateTab.mon, dateTab.day)
    dateText:SetText(str)
  end
end

function ShowAchievementDecsReward(bshow)
  local framenames = {
    "RewardTitle",
    "Reward1",
    "RewardNum1",
    "RewardItemBtn1",
    "Reward2",
    "RewardNum2",
    "RewardItemBtn2",
    "RewardBtn"
  }
  for i = 1, #framenames do
    if bshow then
      getglobal("AchievementDecs" .. framenames[i]):Show()
    else
      getglobal("AchievementDecs" .. framenames[i]):Hide()
    end
  end
end

function AchievementDecsRewardItemBtn_Onclick()
  local itemId = this:GetClientUserData(0)
  local name = this:GetName()
  SetMTipsInfo(-1, name, false, itemId)
end

function UpdateUpdateAchievementTrackBtnShow()
  local btn = t_achivementBtn[CurChooseAchievementId]
  if btn ~= nil then
    local trackBtn = getglobal("AchievementDecsTrackBtn")
    if btn:GetClientUserData(1) == 2 then
      trackBtn:Show()
      UpdateAchievementTrackTag()
    else
      trackBtn:Hide()
    end
  end
end

function UpdateAchievementTrackTag()
  local AchievementDecsTrackBtnTrackTag = getglobal("AchievementDecsTrackBtnTrackTag")
  if AchievementFrameType == 0 then
    AchievementDecsTrackBtnTrackTag:Hide()
    return
  end
  if AchievementMgr:getCurTrackID() == CurChooseAchievementId then
    AchievementDecsTrackBtnTrackTag:Show()
  else
    AchievementDecsTrackBtnTrackTag:Hide()
  end
end

function AchievementDecsTrackBtn_OnClick()
  if AchievementMgr:getAchievementState(CurMainPlayer:getObjId(), CurChooseAchievementId) == ACTIVATE_UNCOMPLETE and AchievementFrameType == 1 then
    local achievementDecsTrackBtnTrackTag = getglobal("AchievementDecsTrackBtnTrackTag")
    if achievementDecsTrackBtnTrackTag:IsShown() then
      achievementDecsTrackBtnTrackTag:Hide()
      AchievementMgr:setCurTrackID(0)
      IsOpenTrack = false
    else
      achievementDecsTrackBtnTrackTag:Show()
      AchievementMgr:setCurTrackID(CurChooseAchievementId)
      IsOpenTrack = true
    end
    UpdateAchievementEye()
    UpdateTaskTrackFrame()
  end
end

function UpdateTrackInfo()
  if AchievementFrameType == 0 then
    return
  end
  if AchievementMgr:getAchievementState(CurMainPlayer:getObjId(), AchievementMgr:getCurTrackID()) == ACTIVATE_UNCOMPLETE then
    local achievementDef = AchievementMgr:getAchievementDef(AchievementMgr:getCurTrackID())
    if achievementDef == nil then
      AchievementMgr:setCurTrackID(0)
    else
      local num = achievementDef.GoalNum
      local arryNum = AchievementMgr:getAchievementArryNum(CurMainPlayer:getObjId(), achievementDef.ID)
      if num <= arryNum then
        local achievementDecsTrackBtnTrackTag = getglobal("AchievementDecsTrackBtnTrackTag")
        achievementDecsTrackBtnTrackTag:Hide()
        if IsOpenTrack then
          AchievementMgr:setCurTrackID(GetCurMainTaskId())
        else
          AchievementMgr:setCurTrackID(0)
        end
        local worldDesc = AccountManager:getCurWorldDesc()
        if worldDesc then
          local since_create = AccountManager:get_time_since_create() or 0
          local playType = "0"
          if since_create < 86400 then
            playType = "1"
          end
          local mapid = 0
          if worldDesc.worldid then
            mapid = worldDesc.worldid
          end
          local fromowid = 0
          if worldDesc.fromowid and 0 < worldDesc.fromowid then
            fromowid = worldDesc.fromowid
          end
          local isOwnMap = 0
          if (AccountManager:getMultiPlayer() == 0 or IsRoomOwner()) and worldDesc.realowneruin == AccountManager:getUin() then
            isOwnMap = 1
          end
          if isOwnMap == 1 and 0 < worldDesc.open and fromowid == 0 then
            fromowid = mapid
          end
          statisticsGameEventNew(1111, achievementDef.ID, achievementDef.Group, mapid, fromowid, playType, isOwnMap)
        end
      end
    end
  end
  UpdateAchievementEye()
  UpdateTaskTrackFrame()
end

function hasFinishAchievement()
  for i = 1, #t_achievementLabelBtnInfo do
    if 1 < i then
      local rewardTag = getglobal(t_achievementLabelBtnInfo[i].name .. "RewardTag")
      if t_achievementLabelBtnInfo[i].rewardNum > 0 then
        return true
      end
    end
  end
  return false
end

function ArchievementDecsGetOneTaskReward(taskId)
  if AchievementMgr:getAchievementRewardState(CurMainPlayer:getObjId(), taskId) == REWARD_RECEIVED then
    return
  end
  local achievementDef = AchievementMgr:getAchievementDef(taskId)
  if achievementDef ~= nil then
    CurAchievementGroup = achievementDef.Group
    for i = 1, 2 do
      local type = achievementDef.RewardType[i - 1]
      local itemId = achievementDef.RewardID[i - 1]
      local num = achievementDef.RewardNum[i - 1]
      if type == 0 then
        if 0 < itemId and CurMainPlayer and ClientCurGame and ClientCurGame:isInGame() then
          local itemdef = DefMgr:getItemDef(itemId)
          local itemName = itemdef.Name .. "*" .. num
          ShowGameTips(GetS(90009, itemName), 5, itemId, num)
        end
      elseif type == 1 then
      elseif type == 2 then
      end
    end
    CurMainPlayer:getAchievementAward(taskId)
    AchievementMgr:setAchievementState(CurMainPlayer:getObjId(), taskId, 3)
    AchievementMgr:setAchievementRewardState(CurMainPlayer:getObjId(), taskId, 2)
    if not t_achievementLabelBtnInfo[CurAchievementGroup] then
    else
      t_achievementLabelBtnInfo[CurAchievementGroup].rewardNum = t_achievementLabelBtnInfo[CurAchievementGroup].rewardNum - 1
    end
    UpdateAchievementState()
    UpdateAchievementInfo()
    UpdateAchievementDescShow(taskId)
    UpdateTrackInfo()
    UpdateRewardTag()
    UpdateAchievementPoint()
    UpdateAdvantureRewardTag()
    ShowAchievementById(CurChooseAchievementId)
    local btnName = GetCurSelectAchievementBtn()
    if btnName ~= nil then
      local btnAward2 = getglobal(btnName .. "Award2")
      btnAward2:SetUVAnimation(100, false)
      local btnAward3 = getglobal("AchievementDecsRewardBtnAward3")
      btnAward3:SetUVAnimation(100, false)
      local btnAward4 = getglobal("AchievementDecsRewardBtnAward4")
      btnAward4:Hide()
    end
    GetMusicManager():PlaySound2D("sounds/ui/info/achievement_complete.ogg", 1)
    StatisticsTools:gameEvent("AchievementTakeReward", "AchievementID", taskId)
    if taskId == 1010 then
      TamedAnimal_RequestReview = 1
    elseif taskId == 1012 then
      TamedAnimal_RequestReview = 2
    end
  end
end

function AchievementDecsRewardBtn_OnClick()
  ArchievementDecsGetOneTaskReward(CurChooseAchievementId)
end

function GetCurSelectAchievementBtn()
  if t_achivementBtn[CurChooseAchievementId] ~= nil then
    return t_achivementBtn[CurChooseAchievementId]:GetName()
  else
    return nil
  end
end

function AchievementFrameArrow_OnLoad()
  this:setUpdateTime(0.05)
end

local changeSpeed = 2
local changeOffset = changeSpeed
local curOffset = 0

function AchievementFrameArrow_OnUpdate()
  curOffset = curOffset + changeOffset
  if 15 < curOffset then
    curOffset = 15
    changeOffset = -changeSpeed * 0.5
  elseif curOffset <= 0 then
    curOffset = 0
    changeOffset = changeSpeed
  end
  local achievementIconInfo = getglobal("AchievementIconInfo")
  local achievementFrameArrowTop = getglobal("AchievementFrameArrowTop")
  if 0 < achievementIconInfo:getCanMoveTopDistance() then
    achievementFrameArrowTop:Show()
  else
    achievementFrameArrowTop:Hide()
  end
  local achievementFrameArrowLeft = getglobal("AchievementFrameArrowLeft")
  if 0 < achievementIconInfo:getCanMoveLeftDistance() then
    achievementFrameArrowLeft:Show()
  else
    achievementFrameArrowLeft:Hide()
  end
  local achievementFrameArrowBottom = getglobal("AchievementFrameArrowBottom")
  if 0 < achievementIconInfo:getCanMoveBottomDistance() then
    achievementFrameArrowBottom:Show()
  else
    achievementFrameArrowBottom:Hide()
  end
  local achievementFrameArrowRight = getglobal("AchievementFrameArrowRight")
  if 0 < achievementIconInfo:getCanMoveRightDistance() then
    achievementFrameArrowRight:Show()
  else
    achievementFrameArrowRight:Hide()
  end
  if achievementFrameArrowTop:IsShown() then
    achievementFrameArrowTop:SetPoint("bottom", "AchievementFrameIconBox", "top", 0, 20 - curOffset)
  end
  if achievementFrameArrowLeft:IsShown() then
    achievementFrameArrowLeft:SetPoint("right", "AchievementFrameIconBox", "left", 20 - curOffset, 0)
  end
  if achievementFrameArrowBottom:IsShown() then
    achievementFrameArrowBottom:SetPoint("bottom", "AchievementFrameIconBox", "bottom", 0, 10 + curOffset)
  end
  if achievementFrameArrowRight:IsShown() then
    achievementFrameArrowRight:SetPoint("right", "AchievementFrameIconBox", "right", 10 + curOffset, 0)
  end
end

function AchievementFrameGuideBtn_OnClick()
  getglobal("AdventureGuideFrame"):Show()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("AchievementFrameGuide", {enableEscapeClose = true, onAccelKey_Escape = AdventureGuideFrameCloseBtn_OnClick}, true, true)
  end
end

function AchievementFrameOpenWikiBtn_OnClick()
  OpenWiki(WikiConfigEnum.TaskPopup)
end
