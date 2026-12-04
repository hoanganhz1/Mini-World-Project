local VisualCodeInterface = Class("VisualCodeInterface")
local instance

function VisualCodeInterface:GetInst()
  if instance == nil then
    instance = ClassList.VisualCodeInterface.instance()
  end
  return instance
end

function VisualCodeInterface:Init()
  self._isOpen = false
  self._callBack = nil
  self._backpackItemShow = false
  self._flyBtnEnterVisible = nil
  self._eventKeys = {}
  self._callBacks = {}
  self._commonScale = 1
  self._rootScaleWidth = 1
  self._rootScaleHeight = 1
  self._workSpaceInitFlg = true
  self._picPrepareDataTime = nil
end

function VisualCodeInterface:SwitchOpenStatus(isClose)
  if self._isOpen or isClose then
    self:ClearUpData()
    self:CloseView()
  else
    if GetClientInfo():isPC() then
      UIPackage:removePackage("miniui/miniworld/ugc_visualcode")
    end
    self:InitData()
    self:OpenView()
  end
end

function VisualCodeInterface:ChangeActor(param)
  self:InitData(param)
  self:OpenView(param)
end

function VisualCodeInterface:OpenVisualCode(param)
  if UGCModeMgr and UGCModeMgr:IsRunning() and not self:IsDebugMode() then
    return
  end
  if param then
    self.openParam = nil
    if param.fromId and param.fromId > 0 then
      self.openParam = param
    end
  elseif self.resumeFlag then
    self.resumeFlag = false
    if self.openParam then
      param = copy_table(self.openParam)
      param.callback = nil
      param.runCallback = nil
    end
  end
  if not param then
    return
  end
  self._callBack = param.callback
  self._runCallback = param.runCallback
  self:InitData(param)
  self:OpenView(param)
end

function VisualCodeInterface:ExitVisualCode(isToRunModel)
  if ClientCurGame and ClientCurGame:isInGame() then
    if self._callBack and not isToRunModel then
      self._callBack(self.operateObjParam)
      self._callBack = nil
      if self._flyBtnEnterVisible and GetClientInfo():isMobile() then
        getglobal("PlayMainFrameFly"):Show()
      end
    elseif isToRunModel then
      if self._runCallback then
        self._runCallback()
        self._runCallback = nil
      end
      GetInst("SingleEditorFrameManager"):CloseUI()
      GetInst("MiniUIManager"):CloseUI("ModsLibPkgAutoGen")
      CloseAllDeveloperWindow()
    end
  end
  self._flyBtnEnterVisible = nil
  GetInst("CodeActorMgr"):CloseVisualCode()
  GetInst("CodeAnswerMgr"):CloseVisualCode()
  GetInst("BlockRefsMgr"):CloseVisualCode()
  GetInst("VisualCodeInterface"):SwitchOpenStatus(true)
  GetInst("VisualCodeArrangeWorkSpace"):CloseVisualCode()
  local gameType = GetInst("SceneEditorUIDataCenter"):GetGameType()
  if gameType == SceneEditorUIDef.GAME_TYPE.OBJECT then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type_ok)
  elseif gameType == SceneEditorUIDef.GAME_TYPE.CREATE then
    GetInst("UGCCommon"):ShowGongnengFrame()
  end
  local eventTb = UgcDeepCopy(GetInst("VisualCodeUIHelper").enterEventTab or {})
  eventTb.standby1 = (os.time() - (GetInst("VisualCodeUIHelper").enterTime or 0)) * 1000
  eventTb.standby3 = "0"
  local wdesc = AccountManager:getCurWorldDesc()
  if wdesc and wdesc.pwid and 0 < wdesc.pwid then
    eventTb.standby3 = "" .. wdesc.pwid
  else
    local worldParam = GetInst("UGCCommon"):GetWorldDescExKeyValue("theMapFromWorldParam")
    if worldParam then
      eventTb.standby3 = "" .. worldParam
    end
  end
  GetInst("UGCCommon"):UGCStandReportEvent("5010", "MINI_CODE_MAININTERFACE", "-", "mode_exit", eventTb)
end

function VisualCodeInterface:OpenView(param)
  if GetInst("MiniUIManager"):IsShown("chat_viewAutoGen") then
    GetInst("MiniUIManager"):HideUI("chat_viewAutoGen")
  end
  if isAbroadEvn() then
    local chatframe = getglobal("ChatContentFrame")
    if chatframe then
      chatframe:Hide()
    end
  end
  if self._isOpen then
    GetInst("MiniUIManager"):ShowUI("VisualCodeMainViewAutoGen")
    GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.recover_message_frame)
    if not self:IsDebugMode() then
      GetInst("UGCCommon"):SetOldUIFrameVisible("GongNengFrame", false)
    end
    GetInst("MiniUIManager"):HideUI("ResourceBagMainAutoGen")
    return
  end
  OnClickSceneBlankArea()
  local owid
  if CurWorld and CurWorld:getOWID() then
    owid = CurWorld:getOWID()
  end
  self._isOpen = true
  param = param or {}
  if not self:IsDebugMode() then
    GetInst("UGCCommon"):SetOldUIFrameVisible("GongNengFrame", false)
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/ugc_visualcode",
    "miniui/miniworld/UIEditor"
  })
  self:OpenUI("VisualCodeMainView", "miniui/miniworld/ugc_visualcode", "VisualCodeMainViewAutoGen", param)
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
      if GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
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
  GetInst("VisualCodeArrangeWorkSpace"):OpenVisualCode()
end

function VisualCodeInterface:OpenCanvasList()
  GetInst("VisualCodeInterface"):OpenUI("VisualCodeCanvasList", "miniui/miniworld/ugc_visualcode", "VisualCodeCanvasListAutoGen")
end

function VisualCodeInterface:HideView()
  GetInst("MiniUIManager"):HideUI("VisualCodeMainViewAutoGen")
end

function VisualCodeInterface:CloseView()
  GetInst("MiniUIManager"):CloseUI("VisualCodeMainViewAutoGen")
  GetInst("MiniUIManager"):CloseUI("VisualCodeCanvasListView")
  GetInst("MiniUIManager"):CloseUI("deleteFunctionTipAutoGen")
  GetInst("MiniUIManager"):CloseUI("confirmTipAutoGen")
  GetInst("MiniUIManager"):CloseUI("BlockDescTipAutoGen")
  GetInst("MiniUIManager"):CloseUI("VarlibPreviewAutoGen")
  GetInst("MiniUIManager"):ShowUI("ResourceBagMainAutoGen")
  local eventDispatcher = GetInst("MiniUIEventDispatcher")
  for i = 1, #self._eventKeys do
    eventDispatcher:clearCallback(self._eventKeys[i])
  end
  local miniFunction = ClassList.MiniUIFunction
  local MiniUIComponents = GetInst("MiniUIComponents")
  for i = 1, #self._callBacks do
    miniFunction.clearCallback(MiniUIComponents, self._callBacks[i])
  end
  self._eventKeys = {}
  self._callBacks = {}
  self._isOpen = false
  if ClientCurGame and ClientCurGame:isInGame() and not self:IsDebugMode() then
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
end

function VisualCodeInterface:InitData(param)
  GetInst("VisualCodeMsgHandler"):InitHandlers()
  GetInst("VisualCodeUIHelper"):OnEnter(param)
end

function VisualCodeInterface:ClearUpData()
  GetInst("VisualCodeDataManager"):ClearUp()
  GetInst("VisualCodeCmdManager"):ClearUp()
  GetInst("VisualCodeMsgHandler"):ClearUp()
  GetInst("VisualCodeUIHelper"):ClearUp()
end

function VisualCodeInterface:EnterEditor()
  print("VisualCodeInterface:EnterEditor")
  local owid
  if CurWorld and CurWorld:getOWID() then
    owid = CurWorld:getOWID()
  end
  local uin = AccountManager:getUin() ~= 0 and AccountManager:getUin()
  GetInst("BlockRefsMgr"):OpenVisualCode(owid)
  GetInst("VisualCodeInfoManager"):OnEnterWorld(owid)
  GetInst("VCActorMgr"):EnterWorld(owid, uin)
  GetInst("CodeActorMgr"):OpenVisualCode(owid)
  GetInst("CodeAnswerMgr"):OpenVisualCode(owid)
  self:InitGlobalActor()
end

function VisualCodeInterface:LeaveEditor()
  print("VisualCodeInterface:LeaveEditor")
  GetInst("UGCCommon"):SetGongnengShowOnlyUI(false)
  GetInst("MiniUIManager"):CloseUI("VisualCodeDebugAutoGen", true)
  GetInst("VCActorMgr"):LeaveWorld()
  GetInst("VisualCodeInfoManager"):OnLeaveWorld()
end

function VisualCodeInterface:EnterUGCWorld()
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    self:EnterEditor()
  end
  self.resumeFlag = false
  self._commonScale = 1
  self._rootScaleWidth = 1
  self._rootScaleHeight = 1
  self._workSpaceInitFlg = true
end

function VisualCodeInterface:QuitWorld()
  self:LeaveEditor()
  self.resumeFlag = false
  self._commonScale = 1
  self._rootScaleWidth = 1
  self._rootScaleHeight = 1
  self._workSpaceInitFlg = true
  if GetInst("VisualCodeUIHelper") then
    GetInst("VisualCodeUIHelper"):ClearCopy()
  end
  GetInst("VisualCodeArrangeWorkSpace"):QuitWorld()
end

function VisualCodeInterface:GameExit()
  if GetInst("VCWorkSpaceMgr") then
    GetInst("VCActorMgr"):LeaveWorld()
    GetInst("VisualCodeInfoManager"):OnLeaveWorld()
    GetInst("VisualCodeUIHelper"):WorkSapceEventAndBlockCount()
    GetInst("VCWorkSpaceMgr"):SaveMainWorkspace()
  end
  if GetInst("VCActorMgr") then
    GetInst("VCActorMgr"):Save()
  end
end

function VisualCodeInterface:InitGlobalActor()
  local param = {
    fromId = 1,
    actorType = VisualCodeDef.ActorType.Global
  }
  local vcActorMgr = GetInst("VCActorMgr")
  local sstype = vcActorMgr:InitSsType(param)
  local actorPath = vcActorMgr:GetActorPath(param)
  local vcActorId = ScriptSupportSetting:typeToName(sstype)
  local actor = vcActorMgr:GetActorById(actorPath, vcActorId)
  if not actor then
    actor = vcActorMgr:CreateActor(actorPath, vcActorId)
    vcActorMgr:Save()
    GetInst("VisualCodeUIHelper"):SetVCActor(actor)
    GetInst("VisualCodeInfoManager"):AddActor(vcActorId)
    vcActorMgr:SelectActor(actorPath, actor.id, sstype)
    actor:Load()
    local count = actor:GetWorkspaceCount()
    if count == 0 then
      local workSpace = actor:CreateWorkspace()
      if workSpace then
        local name = GetInst("VisualCodeUIHelper"):GetNewWorkSpaceName()
        if name then
          actor:SetWorkspaceName(workSpace.id, name)
          GetInst("CodeActorMgr"):ModifyWorkSpaceName(workSpace.id, name)
        end
        local ok = actor:SelectWorkspace(workSpace.id)
        GetInst("VCWorkSpaceMgr"):SaveMainWorkspace()
        actor:Save()
      end
    end
  end
end

function VisualCodeInterface:OpenConfirmTip(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/ugc_visualcode",
    "miniui/miniworld/UIEditor"
  })
  GetInst("VisualCodeInterface"):OpenUI("confirmTip", "miniui/miniworld/ugc_visualcode", "confirmTipAutoGen", param)
end

function VisualCodeInterface:HotFixMvcClass(pClassName, pOnlyFunction)
  GetInst("UGCCommon"):HotFixMvcClass(pClassName, pOnlyFunction)
end

function VisualCodeInterface:OpenUI(...)
  local args = {
    ...
  }
  local name = args[1]
  pcall(self.HotFixMvcClass, self, name .. "Ctrl", true)
  pcall(self.HotFixMvcClass, self, name .. "Model", true)
  pcall(self.HotFixMvcClass, self, name .. "View", true)
  pcall(self.HotFixMvcClass, self, name .. "AutoGen", true)
  GetInst("MiniUIManager"):OpenUI(unpack(args))
end

function VisualCodeInterface:CalRange(rectTab)
  local ret = {
    min = {
      x = math.pow(2, 31),
      y = math.pow(2, 31)
    },
    max = {
      x = -math.pow(2, 31),
      y = -math.pow(2, 31)
    }
  }
  for _, value in pairs(rectTab) do
    if value[1] and value[2] and value[1].x and value[1].y and value[2].x and value[2].y then
      ret.min.x = math.min(value[1].x, value[2].x, ret.min.x)
      ret.max.x = math.max(value[1].x, value[2].y, ret.max.x)
      ret.min.y = math.min(value[1].y, value[2].x, ret.min.y)
      ret.max.y = math.max(value[1].y, value[2].y, ret.max.y)
    end
  end
  return {
    ret.min,
    ret.max
  }
end

function VisualCodeInterface:ShowRect(tab, node, idx, nodeId)
  do return end
  nodeId = nodeId or ""
  if not tab or not node then
    return
  end
  local key = "theDebugShowRectNode" .. nodeId
  local child = node:getChild(key)
  if child then
    node:removeChild(child)
  end
  local newNode = GComponent:create()
  newNode:setName(key)
  if idx then
    node:addChildAt(newNode, idx)
  else
    node:addChild(newNode)
  end
  for _, value in pairs(tab) do
    if value[1] and value[1].x and value[1].y then
      local width = math.abs(value[2].x - value[1].x)
      local height = math.abs(value[2].y - value[1].y)
      local node = UIPackage:createObject("ugc_visualcode", "overNode")
      newNode:addChild(node)
      node:setSize(width, height)
      node:setPosition(value[1].x, value[1].y)
    end
  end
end

function VisualCodeInterface:FuiRegisterType()
  return false
end

function VisualCodeInterface:GetLayer1TypeName(ty)
  local def = GetInst("VisualCodeDataManager").define.toolSortDef
  local cfg = def[ty] or def[1]
  return cfg.name
end

function VisualCodeInterface:GetColorShowblockType(ty)
  local def = GetInst("VisualCodeDataManager").define.toolSortDef
  local cfg = def[ty] or def[1]
  return cfg.color
end

function VisualCodeInterface:GetLayer2Name(ty)
  local cfg = {
    [1] = GetS(8507),
    [2] = GetS(300152),
    [3] = GetS(3817),
    [4] = GetS(3932),
    [5] = GetS(3931),
    [6] = GetS(3933),
    [7] = GetS(15452),
    [8] = GetS(588),
    [9] = GetS(4544),
    [10] = GetS(300153),
    [11] = GetS(300154),
    [12] = GetS(300155),
    [13] = GetS(300156),
    [14] = GetS(25410),
    [15] = GetS(16107),
    [16] = GetS(300157),
    [17] = GetS(20135),
    [18] = GetS(300260),
    [19] = GetS(300261),
    [21] = 1001,
    [22] = 1002,
    [23] = 1005,
    [24] = 1010,
    [25] = 1014,
    [26] = 1032,
    [27] = 1084,
    [28] = 1085,
    [29] = 1037,
    [10001] = GetS(300167),
    [10002] = GetS(300178)
  }
  ty = tonumber(ty)
  if type(cfg[ty]) == "number" then
    local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", cfg[ty])
    if paramCsvDef then
      return paramCsvDef.Name
    end
    return cfg[1]
  end
  return cfg[ty] or cfg[1]
end

function VisualCodeInterface:GetVarlibName(sortix, group)
  local cfg = {
    [3] = {1018, 1019},
    [4] = {1031, 1033},
    [5] = {1025, 1067},
    [6] = {1028, 1068},
    [12] = {1040, 1070},
    [14] = {1045, 1071},
    [21] = {1001, 1063},
    [22] = {1002, 1062},
    [23] = {1005, 1064},
    [24] = {1010, 1065},
    [25] = {1014, 1066},
    [26] = {1032, 1069},
    [27] = {1084},
    [28] = {1085}
  }
  if cfg[sortix] then
    local id = cfg[sortix][group and 2 or 1]
    local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", id)
    if paramCsvDef then
      return paramCsvDef.Name
    end
  end
end

function VisualCodeInterface:GetMouseIsRightButton(context)
  return self:GetMouseButton(context) == 1
end

function VisualCodeInterface:GetMouseButton(context)
  if not GetClientInfo():isPC() then
    return 0
  end
  if not context then
    return 0
  end
  return context:getInput():getButton()
end

function VisualCodeInterface:SetRootScale(width, height)
  self._rootScaleWidth = width
  self._rootScaleHeight = height
end

function VisualCodeInterface:GetRootScale()
  return self._rootScaleWidth, self._rootScaleHeight
end

function VisualCodeInterface:SetWorkSpaceInit(flg)
  self._workSpaceInitFlg = flg
end

function VisualCodeInterface:GetWorkSpaceInit()
  return self._workSpaceInitFlg
end

function VisualCodeInterface:SetPicPrepareDataTime(num)
  self._picPrepareDataTime = num
end

function VisualCodeInterface:GetPicPrepareDataTime()
  return self._picPrepareDataTime
end

function VisualCodeInterface:GetBaseSize()
  local screenSize = GRoot:getInstance():getSize()
  return {
    width = screenSize.width / self._rootScaleWidth,
    height = screenSize.height / self._rootScaleHeight
  }
end

function VisualCodeInterface:SetScale(scale)
  self._commonScale = scale
end

function VisualCodeInterface:GetScale(param)
  return self._commonScale
end

function VisualCodeInterface:SetUIParam(param)
  self.uiParam = param
end

function VisualCodeInterface:SetOperateObjParam(param)
  self.operateObjParam = param
end

function VisualCodeInterface:GetOperateObjParam()
  return self.operateObjParam
end

function VisualCodeInterface:ClearOpenParam()
  self.uiParam = nil
  self.operateObjParam = nil
  self.openParam = nil
end

function VisualCodeInterface:SetResumeFlag(flag)
  self.resumeFlag = flag
end

function VisualCodeInterface:GetResumeFlag(flag)
  return self.resumeFlag
end

function VisualCodeInterface:IsDebugMode()
  return false
end

function UnFuiRegisterEvent(node, eventType, tag)
  if node == nil or eventType == nil then
    return
  end
  if GetInst("VisualCodeInterface"):FuiRegisterType() then
  else
    tag = tag or 0
    local Key = string.format("event_%d_%d_key", eventType, tag)
    if node[Key] then
      GetInst("MiniUIEventDispatcher"):removeEventListener(node, node[Key])
      node[Key] = nil
    end
  end
end

function FuiRegisterEvent(node, eventType, func, tag)
  if node == nil or eventType == nil or func == nil then
    return
  end
  if GetInst("VisualCodeInterface"):FuiRegisterType() then
  else
    local tmpTag = tag or 0
    local Key = string.format("event_%d_%d_key", eventType, tmpTag)
    if node[Key] then
      GetInst("MiniUIEventDispatcher"):removeEventListener(node, node[Key])
    end
    
    local function tmpFunc(...)
      local a = {
        ...
      }
      if a[3] then
        a[2] = a[3]
      end
      if not a[3] then
        a[1] = a[2]
      end
      func(unpack(a))
    end
    
    node[Key] = GetInst("MiniUIEventDispatcher"):addEventListener(node, eventType, tmpFunc)
    return node[Key]
  end
end

function FuiRegEventAutoRecycle(...)
  local key = FuiRegisterEvent(...)
  if key then
    table.insert(GetInst("VisualCodeInterface")._eventKeys, key)
  end
  return key
end

function FuiRegCallBack(...)
  local key = GetInst("MiniUIComponents"):setCallbackNew(...)
  if key then
    table.insert(GetInst("VisualCodeInterface")._callBacks, key)
  end
  return key
end

function FuiUnRegCallBack(obj, key)
  ClassList.MiniUIFunction.clearCallback(GetInst("MiniUIComponents"), key)
end

function ConvertBlockFile(filename, wid, newuin)
  if not (filename and wid) or not newuin then
    return
  end
  local json = GetInst("VCBlockMgr"):ReadFile(filename)
  if not json or json == "" then
    return
  end
  local info = GetInst("UgcFileSystem"):Json2Table(json)
  if info.owid and (type(info.owid) == "string" or type(info.owid) == "number") then
    info.owid = wid
  end
  if not string.find(filename, "/modpkg/") and info.uin and (type(info.uin) == "string" or type(info.uin) == "number") then
    info.uin = newuin
  end
  local json = GetInst("UgcFileSystem"):Table2Json(info)
  if json and json ~= "" then
    GetInst("VCBlockMgr"):SaveFile(filename, json)
  end
end
