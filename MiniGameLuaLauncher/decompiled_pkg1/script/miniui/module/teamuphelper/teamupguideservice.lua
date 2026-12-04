local TeamupGuideService = Class("TeamupGuideService")
local instance

function TeamupGuideService:GetInst()
  instance = instance or ClassList.TeamupGuideService:instance()
  return instance
end

TeamupGuideService.def_Step = {
  Step_Base = 0,
  Step_Start = 1,
  Step_Invite = 2,
  Step_ArchiveEnter = 3,
  Step_ArchiveSelect = 4,
  Step_CallMember = 5,
  Step_Minimize = 6,
  Step_Maximize = 7
}

function TeamupGuideService:Init()
  self.localFileGuideData = {
    finish_guide_flag = "finish_guide_flag"
  }
  local defStep = TeamupGuideService.def_Step
  self.guidStepMap = {
    [defStep.Step_Base] = {
      leaderStep = defStep.Step_Start,
      memberStep = defStep.Step_Start
    },
    [defStep.Step_Start] = {
      leaderStep = defStep.Step_Invite,
      memberStep = defStep.Step_Invite,
      anyTouch = true,
      getStr = GetS(9312311, AccountManager:getNickName())
    },
    [defStep.Step_Invite] = {
      leaderStep = defStep.Step_ArchiveEnter,
      memberStep = defStep.Step_Minimize,
      getStr = GetS(9312312)
    },
    [defStep.Step_ArchiveEnter] = {
      leaderStep = defStep.Step_ArchiveSelect,
      getStr = GetS(9312313)
    },
    [defStep.Step_ArchiveSelect] = {
      leaderStep = defStep.Step_CallMember,
      getStr = GetS(9312314)
    },
    [defStep.Step_CallMember] = {
      leaderStep = defStep.Step_Minimize,
      anyTouch = true,
      getStr = GetS(9312315)
    },
    [defStep.Step_Minimize] = {
      leaderStep = defStep.Step_Maximize,
      memberStep = defStep.Step_Maximize,
      getStr = GetS(9312316)
    },
    [defStep.Step_Maximize] = {
      getStr = GetS(9312317)
    }
  }
  self.curGuideStep = {
    defStep.Step_Base,
    false
  }
  self.FinishGuideFlag = getkv(self.localFileGuideData.finish_guide_flag) or false
  self.hasFinishGuide = self.FinishGuideFlag
end

function TeamupGuideService:IsTeamupGuiding()
  return not self.hasFinishGuide and self.curGuideStep[2]
end

function TeamupGuideService:IsGuideStep(step)
  return self:IsTeamupGuiding() and self.curGuideStep[1] == step
end

function TeamupGuideService:RegGuideObjs(objs)
  for key, value in pairs(objs) do
    if self.guidStepMap[key] then
      value:setCustomData(key)
      value:SetFrameLevel(1507)
      value = tolua.cast(value, "miniui.GObject")
      local richText
      if key == TeamupGuideService.def_Step.Step_Start or key == TeamupGuideService.def_Step.Step_ArchiveSelect then
        richText = value:getChild("Txt")
      else
        richText = value:getChildByPath("root.Txt")
      end
      if not tolua.isnull(richText) and self.guidStepMap[key].getStr then
        richText:setText(GenerateUBBStr(self.guidStepMap[key].getStr))
      end
    end
  end
end

function TeamupGuideService:TryGuide(step)
  if NewbieGuideManager and NewbieGuideManager.GetGuideFinishFlag then
    self.FinishGuideFlag = self.FinishGuideFlag or NewbieGuideManager:GetGuideFinishFlag(NewbieGuideManager.GUIDE_TEAM_UP)
    self.hasFinishGuide = self.FinishGuideFlag
  end
  if NewbieGuideManager and NewbieGuideManager.GetGuideFinishFlag and NewbieGuideManager.SetGuideFinishFlag and NewbieGuideManager.SetGuideFlagByPos and self.FinishGuideFlag and not NewbieGuideManager:GetGuideFinishFlag(NewbieGuideManager.GUIDE_TEAM_UP) then
    NewbieGuideManager:SetGuideFinishFlag(NewbieGuideManager.GUIDE_TEAM_UP, true)
    NewbieGuideManager:SetGuideFlagByPos(NewbieGuideManager.GUIDE_TEAM_UP)
  end
  if self.hasFinishGuide or not step then
    return false
  end
  if not self.guidStepMap[step] then
    return false
  end
  local curStep = self.curGuideStep[1]
  local curStepState = self.curGuideStep[2]
  if not self.guidStepMap[curStep] then
    return false
  end
  if curStep ~= step and curStepState then
    return false
  end
  if curStep == step and curStepState then
    return true
  elseif self.guidStepMap[step] then
    local nextStep
    if self:IsLeader() then
      nextStep = self.guidStepMap[curStep].leaderStep
    else
      nextStep = self.guidStepMap[curStep].memberStep
    end
    if nextStep == step then
      self.curGuideStep[1] = step
      self.curGuideStep[2] = true
      setkv(self.localFileGuideData.finish_guide_flag, true)
      if NewbieGuideManager and NewbieGuideManager.GetGuideFinishFlag and NewbieGuideManager.SetGuideFlagByPos then
        NewbieGuideManager:SetGuideFlagByPos(NewbieGuideManager.GUIDE_TEAM_UP)
      end
      return true
    end
  end
end

function TeamupGuideService:TryCompleteStep(step, obj)
  if self.hasFinishGuide then
    return
  end
  if not self.guidStepMap[step] then
    return
  end
  if self.curGuideStep[1] == step then
    self.curGuideStep[2] = false
    if not tolua.isnull(obj) then
      obj:setVisible(false)
    end
    if not self.guidStepMap[step].leaderStep and not self.guidStepMap[step].memberStep then
      self.hasFinishGuide = true
      if NewbieGuideManager and NewbieGuideManager.GetGuideFinishFlag and NewbieGuideManager.SetGuideFinishFlag and NewbieGuideManager.SetGuideFlagByPos and not NewbieGuideManager:GetGuideFinishFlag(NewbieGuideManager.GUIDE_TEAM_UP) then
        NewbieGuideManager:SetGuideFinishFlag(NewbieGuideManager.GUIDE_TEAM_UP, true)
        NewbieGuideManager:SetGuideFlagByPos(NewbieGuideManager.GUIDE_TEAM_UP)
      end
    end
    local context = MNSandbox.SandboxContext():SetData_Number("step", step)
    SandboxLua.eventDispatcher:Emit(nil, "teamup_guide_complete", context)
  end
end

function TeamupGuideService:IsLeader()
  return GetInst("TeamupService"):IsLeader(AccountManager:getUin())
end

function TeamupGuideService:GuideFrameOnClick(key, obj)
  if not key then
    return
  end
  local defStep = TeamupGuideService.def_Step
  if key and key > defStep.Step_Base and self.guidStepMap[key] and self.guidStepMap[key].anyTouch then
    self:TryCompleteStep(key, obj)
  end
end
