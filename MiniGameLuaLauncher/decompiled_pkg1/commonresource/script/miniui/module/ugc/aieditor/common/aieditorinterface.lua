local AIEditorInterface = ClassEx("AIEditorInterface")
local instance

function AIEditorInterface:GetInst()
  if instance == nil then
    instance = ClassList.AIEditorInterface.instance()
  end
  return instance
end

function AIEditorInterface:Init()
  self.debugSwitch = false
  self._isOpenEditor = false
  self._isOpenDebug = false
  self._backpackItemShow = false
  self._flyBtnEnterVisible = false
  self._commonScale = 1
  self._rootScaleWidth = 1
  self._rootScaleHeight = 1
  self._callBack = nil
  self.resumeFlag = false
  self.lastOpenParams = nil
end

function AIEditorInterface:SetResumeFlag(flag)
  self.resumeFlag = flag
end

function AIEditorInterface:GetResumeFlag(flag)
  return self.resumeFlag
end

function AIEditorInterface:ResumeUI()
  if self.lastOpenParams then
    self.resumeFlag = false
    self.lastOpenParams.callBack = nil
    self._callBack = nil
    self:EnterWorldAiTree(self.lastOpenParams)
  end
end

function AIEditorInterface:ChangeLastOpenParams(params)
  self.lastOpenParams = params
end

function AIEditorInterface:GetDebugModeState()
  return self.debugSwitch
end

function AIEditorInterface:SetDebugModeState(state)
  if type(state) ~= "boolean" then
    return
  end
  self.debugSwitch = state
  if AIDebugMgr and type(AIDebugMgr.SetBtreeDebugMode) == "function" then
    AIDebugMgr:SetBtreeDebugMode(state)
  end
end

function AIEditorInterface:EnterWorldAiTree(params)
  self.lastOpenParams = params
  GetInst("MiniUIManager"):HideUI("SingleEditorFrameAutoGen")
  GetInst("MiniUIManager"):CloseUI("AIEditorEntranceAutoGen")
  
  function params.callBack()
    _G.NewInterfaceEditPlugin = true
    GetInst("MiniUIManager"):ShowUI("SingleEditorFrameAutoGen")
  end
  
  self:OpenEditor(params)
  local project = GetInst("AIProjectManager"):GetCurProject()
  if project then
    project:CheckItemArg()
  end
end

function AIEditorInterface:OpenEditor(params)
  MiniLog("AIEditorInterface:OpenEditor", params)
  self:InitData(params)
  GetInst("AIEditorUIHelper"):EnterTree(params)
  self:OpenEditorView(params)
end

function AIEditorInterface:InitData(param)
  GetInst("UgcMsgHandler"):ClearAIEditor()
  GetInst("AIEditorFactory"):InitData()
  GetInst("AIEditorUIHelper"):ClearUp()
  GetInst("AIEditorUIHelper"):InitData()
end

function AIEditorInterface:OpenEditorView(params)
  GetInst("AIEditorFunction"):HotFiles()
  self._callBack = params and params.callBack
  if GetInst("MiniUIManager"):IsShown("chat_viewAutoGen") then
    GetInst("MiniUIManager"):HideUI("chat_viewAutoGen")
  end
  if isAbroadEvn() then
    local chatframe = getglobal("ChatContentFrame")
    if chatframe then
      chatframe:Hide()
    end
  end
  if self._isOpenEditor then
  else
    params = params or {}
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/ugc_visualcode",
      "miniui/miniworld/UIEditor"
    })
    GetInst("UGCCommon"):OpenUI("AIEditorMain", "miniui/miniworld/ugc_aieditor", "AIEditorMainAutoGen", params)
  end
  OnClickSceneBlankArea()
  GetInst("UGCCommon"):SetOldUIFrameVisible("GongNengFrame", false)
  if GetInst("MiniUIManager"):IsShown("SceneEditorMainframeAutoGen") then
    GetInst("MiniUIManager"):HideUI("SceneEditorMainframeAutoGen")
  end
  if GetInst("MiniUIManager"):IsShown("ResourceSidebarAutoGen") then
    GetInst("MiniUIManager"):HideUI("ResourceSidebarAutoGen")
  end
  if GetInst("MiniUIManager"):IsShown("SceneEditorResourceMainFrameAutoGen") then
    GetInst("MiniUIManager"):HideUI("SceneEditorResourceMainFrameAutoGen")
  end
  threadpool:work(function()
    if getglobal("PlayMainFrameFly"):IsShown() then
      self._flyBtnEnterVisible = true
      getglobal("PlayMainFrameFly"):Hide()
    end
    if GetInst("SceneEditorMsgHandler") then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.OUT)
    end
    for i = 1, 10 do
      threadpool:wait(0.5)
      if GetInst("MiniUIManager"):IsShown("AIEditorMainAutoGen") then
        if GetInst("SceneEditorMsgHandler") then
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.OUT)
        end
        if getglobal("PlayMainFrameFly"):IsShown() then
          self._flyBtnEnterVisible = true
          getglobal("PlayMainFrameFly"):Hide()
        end
      end
    end
  end)
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.recover_message_frame)
  if getglobal("PlayMainFrameBackpack"):IsShown() then
    self._backpackItemShow = true
    getglobal("PlayMainFrameBackpack"):Hide()
  end
  GetInst("MiniUIManager"):HideUI("ResourceBagMainAutoGen")
end

function AIEditorInterface:CloseEditorView()
  self._isOpenEditor = false
  if GetClientInfo():isPC() then
    UIPackage:removePackage("miniui/miniworld/ugc_aieditor")
  end
  GetInst("MiniUIManager"):CloseUI("AIEditorMainAutoGen")
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.recover_resource_shortcut)
  GetInst("AIEditorFunction"):ClearUp()
  GetInst("AIEditorFactory"):CleanUp()
  GetInst("AIEditorUIHelper"):ClearUp()
  GetInst("UgcMsgHandler"):ClearAIEditor()
  if self._callBack then
    self._callBack()
    self._callBack = nil
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    if not GetInst("MiniUIManager"):IsShown("SceneEditorMainframeAutoGen") then
      GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
    end
    if UGCModeMgr and UGCModeMgr:IsEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_HIGH then
      GetInst("MiniUIManager"):OpenUI("ResourceSidebar", "miniui/miniworld/ugc_resourcesidebar", "ResourceSidebarAutoGen", {disableOperateUI = true})
    end
    if self._backpackItemShow then
      getglobal("PlayMainFrameBackpack"):Show()
    end
  end
  self._backpackItemShow = false
  GetInst("UGCCommon"):AddComonPackage(true)
  local eventTb = {}
  eventTb.standby1 = (os.time() - (GetInst("AIEditorUIHelper").enterTime or 0)) * 1000
  eventTb.standby2 = "CREATURE_PAGE"
  GetInst("AIEditorInterface"):StandReportEventEditor("AITREE_MAININTERFACE", "-", "mode_exit", eventTb)
end

function AIEditorInterface:HideEditorView()
  GetInst("MiniUIManager"):HideUI("AIEditorMainAutoGen")
end

function AIEditorInterface:ShowEditorView()
  GetInst("MiniUIManager"):ShowUI("AIEditorMainAutoGen")
end

function AIEditorInterface:OpenDebugView(params)
  local isDebugMode = self:GetDebugModeState()
  if not isDebugMode then
    return
  end
  GetInst("AIEditorFunction"):HotFiles()
  self:InitData(params)
  GetInst("UGCCommon"):OpenUI("AIDebugMain", "miniui/miniworld/ugc_aieditor", "AIDebugMainAutoGen", params)
  ClientCurGame:setOperateUI(false)
end

function AIEditorInterface:CloseDebugView()
  GetInst("MiniUIManager"):CloseUI("AIDebugMainAutoGen")
  GetInst("AIEditorFunction"):ClearUp()
  GetInst("AIEditorFactory"):CleanUp()
  GetInst("AIEditorUIHelper"):ClearUp()
  GetInst("UgcMsgHandler"):ClearAIEditor()
end

function AIEditorInterface:ShrinkDebugView()
  local isShow = GetInst("MiniUIManager"):IsShown("AIDebugMain")
  if not isShow then
    return
  end
  local AIDebugMain = GetInst("MiniUIManager"):GetCtrl("AIDebugMain")
  if not (AIDebugMain and AIDebugMain.model) or type(AIDebugMain.model.GetFrameState) ~= "function" or type(AIDebugMain.ShrinkAnimation) ~= "function" then
    return
  end
  if not (AIDebugMain.define and AIDebugMain.define.FRAMESTATE) or type(AIDebugMain.define.FRAMESTATE.EXPAND) ~= "number" then
    return
  end
  local frameState = AIDebugMain.model:GetFrameState()
  if frameState == AIDebugMain.define.FRAMESTATE.EXPAND then
    AIDebugMain:StretchBtnClick()
  end
end

function AIEditorInterface:ToggleGameMode()
  GetInst("UgcMsgHandler"):ClearAIEditor()
  GetInst("AIProjectManager"):CloseProject()
end

function AIEditorInterface:GetEnterLib()
  return self.editorPath
end

function AIEditorInterface:EnterWorld(uin, lib)
  uin = uin or AccountManager:getUin()
  if AIDebugMgr and type(AIDebugMgr.IsBtreeDebugMode) == "function" then
    self.debugSwitch = AIDebugMgr:IsBtreeDebugMode()
  else
    self.debugSwitch = false
  end
  if not self.editorPath or self.loginUin ~= uin then
    self.loginUin = uin
    GetInst("AIProjectManager"):LogOff()
    GetInst("AIProjectManager"):LogOn(self.loginUin)
    if self.editorPath then
      GetInst("AIProjectManager"):UnPlugLib(self.editorPath)
    end
    if lib then
      self.editorPath = lib
    else
      local path = GetInst("AIEditorUIHelper"):GetOfficalAIPath()
      local wdesc = AccountManager:getCurWorldDesc()
      if wdesc then
        path = "data/w" .. wdesc.worldid .. "/CustomAI"
      end
      self.editorPath = path
    end
    self.resumeFlag = false
    GetInst("AIProjectManager"):PlugLib(self.editorPath)
  end
  local offpath = GetInst("AIEditorUIHelper"):GetOfficalAIPath()
  local projectlib2 = GetInst("AIProjectManager"):GetLib(offpath)
  if not projectlib2 or not next(projectlib2) then
    GetInst("AIProjectManager"):PlugLib(offpath)
  end
end

function AIEditorInterface:QuitWorld()
  self:CloseDebugView()
  if self.editorPath then
    GetInst("AIProjectManager"):UnPlugLib(self.editorPath)
  end
  GetInst("AIProjectManager"):LogOff()
  GetInst("AIEditorFunction"):ClearUp()
  GetInst("AIEditorFactory"):CleanUp()
  GetInst("AIEditorUIHelper"):QuitWorld()
  self.loginUin = nil
  self.editorPath = nil
  self._commonScale = 1
  self._rootScaleWidth = 1
  self._rootScaleHeight = 1
  self.resumeFlag = false
  MiniLog("AIEditorInterface:QuitWorld")
end

function AIEditorInterface:GameExit()
end

function AIEditorInterface:GetBaseSize()
  local screenSize = GRoot:getInstance():getSize()
  return {
    width = screenSize.width / self._rootScaleWidth,
    height = screenSize.height / self._rootScaleHeight
  }
end

function AIEditorInterface:SetRootScale(width, height)
  self._rootScaleWidth = width
  self._rootScaleHeight = height
end

function AIEditorInterface:GetRootScale()
  return self._rootScaleWidth, self._rootScaleHeight
end

function AIEditorInterface:SetScale(scale)
  self._commonScale = scale
end

function AIEditorInterface:GetScale(param)
  return self._commonScale
end

function AIEditorInterface:AIDebugPickupActor(actorDefID, btreeID, actorObjID)
  if type(actorDefID) ~= "number" or type(btreeID) ~= "number" or type(actorObjID) ~= "number" then
    return
  end
  local AILibDBManager = GetInst("AILibDBManager")
  if not AILibDBManager or type(AILibDBManager.GetActorBindedProjectUUID) ~= "function" then
    return
  end
  if not MonsterCsv then
    return
  end
  local bindedBtUUID = AILibDBManager:GetActorBindedProjectUUID(actorDefID)
  if type(bindedBtUUID) ~= "string" or #bindedBtUUID == 0 then
    local monsterDef = MonsterCsv:get(actorDefID)
    if monsterDef and monsterDef.AIConfig then
      bindedBtUUID = monsterDef.AIConfig
    end
  end
  if type(bindedBtUUID) ~= "string" then
    return
  end
  local AIEditorUIHelper = GetInst("AIEditorUIHelper")
  if not AIEditorUIHelper or type(AIEditorUIHelper.EnterTree) ~= "function" then
    return
  end
  AIEditorUIHelper:EnterTree({uuid = bindedBtUUID})
  local aiDebugMainCtrl = GetInst("MiniUIManager"):GetCtrl("AIDebugMain")
  if not aiDebugMainCtrl or type(aiDebugMainCtrl.StageRefresh) ~= "function" or type(aiDebugMainCtrl.StretchBtnClick) ~= "function" then
    return
  end
  if not aiDebugMainCtrl.model or type(aiDebugMainCtrl.model.SetBTreeID) ~= "function" or type(aiDebugMainCtrl.model.SetBTreeUUID) ~= "function" then
    return
  end
  aiDebugMainCtrl:StretchBtnClick()
  aiDebugMainCtrl:StageRefresh()
  aiDebugMainCtrl.model:SetBTreeID(btreeID)
  aiDebugMainCtrl.model:SetBTreeUUID(bindedBtUUID)
  aiDebugMainCtrl.model:SetBTreeObjID(actorObjID)
  InitTreeSendDada(btreeID)
  if not aiDebugMainCtrl.view or type(aiDebugMainCtrl.view.SetEmptyTipVisible) ~= "function" then
    return
  end
  aiDebugMainCtrl.view:SetEmptyTipVisible(false)
end

function AIEditorInterface:BTreePassRuntimeParam(btreeID, btreeNodeID, paramTb)
  if type(btreeID) ~= "number" or type(btreeNodeID) ~= "string" or type(paramTb) ~= "table" then
    return
  end
  local aiDebugMainCtrl = GetInst("MiniUIManager"):GetCtrl("AIDebugMain")
  if not aiDebugMainCtrl or type(aiDebugMainCtrl.UpdateBtNodeBlockValue) ~= "function" then
    return
  end
  aiDebugMainCtrl:UpdateBtNodeBlockValue(btreeID, btreeNodeID, paramTb)
end

function AIEditorInterface:StandReportEventEnter(cID, oID, event, eventTb)
  local sceneID = "5016"
  if CurEditorClass ~= "actor" then
    return
  end
  self:StandReportEvent(sceneID, cID, oID, event, eventTb)
end

function AIEditorInterface:StandReportEventEditor(cID, oID, event, eventTb)
  local sceneID = "5017"
  self:StandReportEvent(sceneID, cID, oID, event, eventTb)
end

function AIEditorInterface:StandReportEvent(sceneID, cID, oID, event, eventTb)
  if not UGCModeMgr or not UGCModeMgr:IsUGCMode() then
    return
  end
  local owid = G_GetFromMapid()
  local strCid = owid and tostring(owid) or "0"
  eventTb = eventTb or {cid = strCid}
  eventTb.cid = eventTb.cid or strCid
  eventTb.game_session_id = get_game_session_id()
  standReportEvent(sceneID, cID, oID, event, eventTb)
end

_G.AIEditorInterface = GetInst("AIEditorInterface")
