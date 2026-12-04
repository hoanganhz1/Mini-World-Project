local GuideStepView_CreateRole = Class("GuideStepView_CreateRole", ClassList.MiniUICommonNodeClass)

local function _DebugGuideLog(...)
  DebugGuideLog("GuideStepView_CreateRole", ...)
end

function GuideStepView_CreateRole:OnEnterGuideView(_guideStep, _stepData, _vieCfg)
  self.componentList = {}
  self.owner = _guideStep
  self.stepData = _stepData
  self.viewCfg = _vieCfg
  if not self.viewCfg then
    _DebugGuideLog("self.viewCfg is nil stepData=", _stepData)
  end
  self.stepData.Content = self.viewCfg.content
  _DebugGuideLog("[GuideStepView_CreateRole:OnEnterGuideView]", self.stepData)
  self:OnScreenAdapt()
end

function GuideStepView_CreateRole:OnScreenAdapt()
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.rootNode:SetFrameStrata(FS_HIGH)
  self.rootNode:SetFrameLevel(2000)
end

function GuideStepView_CreateRole:GetRoot(root)
  return self.rootNode
end

function GuideStepView_CreateRole:SetComponentList(componentList)
  self.componentList = componentList
end

function GuideStepView_CreateRole:GetComponentList()
  return self.componentList
end

function GuideStepView_CreateRole:OnExitGuide()
  threadpool:work(function()
    local guideStepList = GetInst("MiniUIGuideMgr"):GetGuideUnFinishedStepList()
    if guideStepList then
      local firstStep = guideStepList[1]
      if firstStep and firstStep.SceneId == EGuideScene.CreateRole then
        GetInst("MiniUIGuideMgr"):U1CheckGuide({
          SceneId = EGuideScene.CreateRole
        })
        return
      end
    end
    self:CheckOpenLobby()
    threadpool:wait(0)
    self:CloseCreatRole()
  end)
end

function GuideStepView_CreateRole:CheckOpenLobby(isSkipRecommMap)
  _DebugGuideLog("\230\163\128\230\181\139\230\152\175\229\144\166\230\137\167\232\161\140OldPlayerBtn_OnClick isSkipRecommMap=", isSkipRecommMap)
  local needOpenLobby = true
  if not GetInst("GuideConfig"):IsUseOldConfig() then
    local ui = GetMainV2LobbyCtrl()
    if ui then
      _DebugGuideLog("\230\150\176\229\164\167\229\142\133\229\183\178\231\187\143\230\152\190\231\164\186\228\184\173")
      needOpenLobby = false
    end
  elseif IsUIFrameShown("MiniLobbyFrame") then
    _DebugGuideLog("\230\151\167\229\164\167\229\142\133\229\183\178\231\187\143\230\152\190\231\164\186\228\184\173")
    needOpenLobby = false
  end
  if GetIsShowLobby() then
    _DebugGuideLog("\229\183\178\231\187\143\232\176\131\231\148\168\232\191\135OldPlayerBtn_OnClick\231\154\132\229\164\167\229\142\133\229\177\149\231\164\186")
    needOpenLobby = false
  end
  if GetInst("MiniUIGuideMgr"):IsGotoLogin() then
    _DebugGuideLog("\229\136\135\229\155\158\231\153\187\229\189\149\233\161\181\228\186\134\239\188\140\228\184\141\230\152\190\231\164\186\229\164\167\229\142\133")
    needOpenLobby = false
  end
  if ClientCurGame and ClientCurGame:isInGame() or IsUIFrameShown("ConcelHUDFrame") then
    _DebugGuideLog("\229\189\147\229\137\141\233\161\181\233\157\162\229\156\168\230\184\184\230\136\143\228\184\173")
    needOpenLobby = false
  end
  if needOpenLobby then
    OldPlayerBtn_OnClick(isSkipRecommMap)
  else
    _DebugGuideLog("\231\166\129\230\173\162\233\135\141\229\164\141\232\176\131\231\148\168 OldPlayerBtn_OnClick")
  end
end

function GuideStepView_CreateRole:CheckUIResName(SceneId, ResType)
  if SceneId == EGuideScene.CreateRole then
    return "GuideMain_CreateRole"
  end
end

function GuideStepView_CreateRole:CloseCreatRole()
  if self.exitRoleGuide then
    GetInst("MiniUIGuideMgr"):U1CheckGuide({
      SceneId = EGuideScene.CreateRole
    }, true)
  elseif GetInst("MiniUIManager"):IsShown("CreateRoleWithSkinMain") then
    GetInst("MiniUIManager"):CloseUI("CreateRoleWithSkinMain")
  end
end
