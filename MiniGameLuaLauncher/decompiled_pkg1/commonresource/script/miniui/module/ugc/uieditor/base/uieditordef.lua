UIEditorDef = {
  isRelease = false,
  UIEDITOR_LIB_TYPE = {
    EDITOR = 1,
    MAP = 2,
    TOTAL = 3,
    TEMPLATE = 4,
    OFFICIAL = 5
  },
  getRootSize = function()
    local root = GRoot:getInstance()
    return root:getSize()
  end,
  TREE_ITEM_TYPE = {
    BLOOD = 1,
    OBJECT = 2,
    OPERATION = 3,
    MAP = 4,
    SHOP = 5,
    INVITE = 6,
    SCORE = 7,
    MOUNT = 8,
    CHAT = 9,
    CAMERA = 10,
    REDPAPER = 11,
    HPBAR = 12,
    HUNGER = 13,
    BUFF = 14,
    OXYGEN = 15,
    ROCKER = 16,
    JUMP = 17,
    SNEAK = 18,
    ACTION = 19,
    SIGHT = 20,
    POINTS = 21,
    TIME = 22,
    MAIN = 100,
    TOPRIGHT = 101,
    STATUS = 102,
    NEWOPERATION = 103,
    NEWSCORE = 104
  },
  SIDE_STATUS = {normal = 1, switch = 2},
  UIEDITOR_STATUS = {
    normal = 1,
    choose = 2,
    snapShoot = 3,
    stateChoose = 4
  },
  SIZE_CHANGE_MODE = {free = 1, percent = 2},
  SET_VAL_KEY = {project_bg_color = 1},
  newUIprojectName = GetS(4093) .. "UI",
  btnName = GetS(101025),
  textureName = GetS(16105),
  labName = GetS(16395),
  editBoxName = GetS(100970),
  copyNameTemp = GetS(903),
  holdMiniUI = {
    isCreate = false,
    UIList = {}
  },
  propertyPos = {
    pagePosx = nil,
    propertyPosx = nil,
    treePosx = nil
  },
  EXCHANGE_OP = {
    UP = 1,
    DOWN = 2,
    CHILD = 3
  },
  TEMPLATE_OFFICIAL_PATH = "data/customui/template/",
  TEMPLATE_USER_PATH = "data/customui/template_user/",
  FrameLevel = {
    confirmTipView = 40,
    componentTip = 24,
    setNode = 25,
    tipRoot = 30
  },
  UINODE_IS_ADDTOROOT = false,
  last_open_id = nil,
  resumeFlag = false
}

function UIEditorDef:addFrame(node)
  if not node or not tolua.cast(node, "miniui.GObject") then
    return
  end
  local size = node:getSize()
  local parent = node:getParent()
  local selCom = UIPackage:createObject("UIEditor", "selectCom")
  selCom:setSize(size.width, size.height)
  node:addChild(selCom)
  selCom:setSortingOrder(10000)
end

function UIEditorDef:loadHoldMiniUi()
end

function UIEditorDef:closeHoldMiniUi()
end

function UIEditorDef:openUI(viewType, param)
  if viewType == 1 then
    GetInst("MiniUIManager"):OpenUI("CreateUI", "miniui/miniworld/UIEditor", "PicSelectorController", param)
  elseif viewType == 2 then
    param = param or {}
    GetInst("MiniUIManager"):OpenUI("baseComponent", "miniui/miniworld/UIEditor", "DeveloperUIRoot", param)
  end
end

function UIEditorDef:openUIEditorRoot(owid)
  if self.isRelease then
    return
  end
  print("--------------------------------------- openUIEditorRoot", debug.traceback())
  UIPackage:addPackage("miniui/miniworld/common")
  UIPackage:addPackage("miniui/miniworld/c_miniwork")
  UIPackage:addPackage("miniui/miniworld/c_ingame")
  UIPackage:addPackage("miniui/miniworld/c_shop")
  UIPackage:addPackage("miniui/miniworld/c_playercenter")
  owid = owid or WorldMgr and WorldMgr:getWorldId()
  owid = owid or UGCGetInst("UGCMgr"):GetCurOwid()
  MiniLog("openUIEditorRoot", owid)
  if owid then
    local param = {}
    param.owid = owid
    self:openUI(2, param)
  end
end

function UIEditorDef:toggleGameModel()
  if self:rootNodeIsExist() then
    g_developerUI:closeOldNode()
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.toggle_game_model)
    GetInst("UIEditorInfo"):toggleGameModel()
  end
end

function UIEditorDef:closeRootNode()
  print("UIEditorDef:closeRootNode called")
  GetInst("MiniUIManager"):CloseUI("DeveloperUIRoot")
  GetInst("UIEditorModelManager"):ReleaseMapProject()
end

function UIEditorDef:GameExit()
  self.isRelease = true
  self:closeRootNode()
end

function UIEditorDef:hideRooteNode(uiid, elId, alpha)
  GetInst("MiniUIManager"):HideUI("DeveloperUIRoot")
end

function UIEditorDef:add_ui_editor_root_node(owid)
  if self:UIEditorModuleIsOpen() and (not (g_developerUI and g_developerUI.rootNode) or tolua.isnull(g_developerUI.rootNode)) then
    self:openUIEditorRoot(owid)
  end
end

function UIEditorDef:rootNodeIsExist()
  if self:UIEditorModuleIsOpen() and g_developerUI and tolua.cast(g_developerUI.rootNode, "miniui.GObject") then
    return true
  end
  return false
end

function UIEditorDef:isShowingDeveloperUI()
  if self:rootNodeIsExist() then
    return g_developerUI.devUINode:hasShowUI()
  end
end

function UIEditorDef:isMainUICanShow(uiType)
  if uiType and self:isShowingDeveloperUI() then
    return g_developerUI.devUINode:isMainUICanShow(uiType)
  end
  return true
end

function UIEditorDef:escBtnClick()
  if self:rootNodeIsExist() then
    return g_developerUI.devUINode:escBtnClick()
  end
  return false
end

function UIEditorDef:UIHideModelQuite()
  if self:rootNodeIsExist() then
    g_developerUI.devUINode.rootNode:setVisible(true)
  end
end

function UIEditorDef:canforceShowRootNode()
  if IsUIFrameShown("CreateBackpackFrame") then
    return false
  end
  if IsUIFrameShown("MapFrame") then
    return false
  end
  return true
end

function UIEditorDef:checkCondition(noForceOpen)
  if self:UIEditorModuleIsOpen() then
    if g_developerUI then
      if not tolua.isnull(g_developerUI.rootNode) then
        if not noForceOpen and self:canforceShowRootNode() then
          self:openUI(2)
        end
        return true
      else
        MiniLog("!!! error g_developerUI.rootNode not a gRoot!!!")
      end
    elseif noForceOpen then
      MiniLog("!!! error not DeveloperUIRoot!!!  open it")
    end
  end
  self:add_ui_editor_root_node()
  return true
end

function UIEditorDef:ui_editor_choose_component(param)
  if param and self:checkCondition() and not self.projectOpening then
    self.projectOpening = true
    self.selectMode = true
    local uiid = param.uiid
    MiniLog("[UIEditorDef:ui_editor_choose_component] :", param)
    g_developerUI:closeOldNode()
    threadpool:work(function()
      while true do
        threadpool:wait(0.02)
        if not UIEditorMgr.GetIsSaving or not UIEditorMgr:GetIsSaving() then
          self.projectOpening = false
          local uiid = GetInst("UIEditorModelManager"):openMapModel(uiid)
          if nil == uiid then
            if param.callback then
              param.callback({id = ""})
            end
            return
          end
          g_developerUI:showUiEditorNode({uiid = uiid})
          GetInst("UIEditorInfo"):setChooseType(param.uiTypesTab)
          GetInst("UIEditorInfo"):changeEditorModel(self.UIEDITOR_STATUS.choose)
          g_developerUI:dispatcher(UIEditorMsg.UIEDITOR_MSG.change_editor_mode, self.UIEDITOR_STATUS.choose)
          if param.callback then
            GetInst("UIEditorInfo"):addCallBackTrace(param.callback, self.UIEDITOR_STATUS.choose)
          end
          return
        end
      end
    end)
  end
end

function UIEditorDef:ui_editor_choose_state(param)
  if param and self:checkCondition() and not self.projectOpening then
    self.projectOpening = true
    self.selectMode = true
    local uiid = param.uiid
    MiniLog("[UIEditorDef:ui_editor_choose_state] :", param)
    g_developerUI:closeOldNode()
    threadpool:work(function()
      while true do
        threadpool:wait(0.02)
        if not UIEditorMgr.GetIsSaving or not UIEditorMgr:GetIsSaving() then
          self.projectOpening = false
          local uiid = GetInst("UIEditorModelManager"):openMapModel(uiid)
          if nil == uiid then
            if param.callback then
              param.callback({})
            end
            return
          end
          g_developerUI:showUiEditorNode({uiid = uiid})
          GetInst("UIEditorInfo"):changeEditorModel(self.UIEDITOR_STATUS.stateChoose)
          g_developerUI:dispatcher(UIEditorMsg.UIEDITOR_MSG.change_editor_mode, self.UIEDITOR_STATUS.stateChoose)
          if param.callback then
            GetInst("UIEditorInfo"):addCallBackTrace(param.callback, self.UIEDITOR_STATUS.stateChoose)
          end
          return
        end
      end
    end)
  end
end

function UIEditorDef:ui_editor_show_ui(uiid)
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    return
  end
  MiniLog("[UIEditorDef:ui_editor_show_ui 1] uiid:", uiid)
  if self:checkCondition() then
    MiniLog("[UIEditorDef:ui_editor_show_ui] uiid:", uiid)
    if g_developerUI then
      g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.show_dev_ui, {uiid = uiid})
    end
  end
end

function UIEditorDef:ui_editor_close_ui(uiid)
  if self:checkCondition() then
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.hide_dev_ui, {uiid = uiid})
  end
end

function UIEditorDef:ui_editor_close_all_ui()
  if self:checkCondition() then
    MiniLog("[UIEditorDef:ui_editor_close_all_ui]")
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.hide_all_dev_ui)
  end
end

function UIEditorDef:ui_editor_open_ui_project(param)
  GetInst("UIEditorFunction"):ReloadFile()
  GetInst("VisualCodeInterface"):SetUIParam(param)
  if self.open_ui_time_record and os.time() - self.open_ui_time_record <= 1 then
    return
  end
  self.open_ui_time_record = os.time()
  if self:checkCondition() and not self.projectOpening then
    self.projectOpening = true
    local uiid = param.uiid
    MiniLog("[UIEditorDef:ui_editor_open_ui_project] uiid3:", uiid)
    g_developerUI:closeOldNode()
    threadpool:work(function()
      while true do
        threadpool:wait(0.02)
        if not UIEditorMgr.GetIsSaving or not UIEditorMgr:GetIsSaving() then
          self.projectOpening = false
          uiid = GetInst("UIEditorModelManager"):openMapModel(uiid)
          if not uiid then
            ShowGameTips(GetS(300138))
            return
          end
          self:SetResumeFlag(false)
          self.last_open_id = uiid
          g_developerUI:showUiEditorNode({uiid = uiid, isNew = false})
          GetInst("UIEditorInfo"):changeEditorModel(self.UIEDITOR_STATUS.normal)
          g_developerUI:dispatcher(UIEditorMsg.UIEDITOR_MSG.change_editor_mode, self.UIEDITOR_STATUS.normal)
          if param and param.callback then
            GetInst("UIEditorInfo"):addCallBackTrace(param.callback)
          end
          return
        end
      end
    end)
  end
end

function UIEditorDef:ui_editor_create_ui_project(param)
  if self:checkCondition() and not self.projectOpening then
    g_developerUI:closeOldNode()
    self.projectOpening = true
    threadpool:work(function()
      while true do
        threadpool:wait(0.02)
        if not UIEditorMgr.GetIsSaving or not UIEditorMgr:GetIsSaving() then
          self.projectOpening = false
          local uiid = GetInst("UIEditorModelManager"):addEditorModel()
          if not uiid then
            ShowGameTips(GetS(300138))
            return
          end
          self:SetResumeFlag(false)
          self.last_open_id = uiid
          g_developerUI:showUiEditorNode({uiid = uiid, isNew = true})
          self:autoAddTrigger(uiid)
          if param and param.callback then
            GetInst("UIEditorInfo"):addCallBackTrace(param.callback)
          end
          return
        end
      end
    end)
  end
end

function UIEditorDef:autoAddTrigger(uid)
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    local param = {
      uiid = uid,
      notReport = true,
      actorType = VisualCodeDef.ActorType.UI
    }
    GetInst("VisualCodeUIHelper"):OnEnter(param)
    local PrefabcfgTab = PrefabBlockCfg_StringToTable(PrefabBlockCfg_UiEditInit)
    if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
      PrefabcfgTab.x = 0
      PrefabcfgTab.y = 0
    end
    GetInst("VisualCodeUIHelper"):CreateBlockToWorkSpaceByCfg(PrefabcfgTab)
    GetInst("VCActorMgr"):ExitSelect()
  else
    GetInst("UIEditorModelManager"):saveEditorProject()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/commonTexture"
    })
    GetInst("MiniUIManager"):OpenUI("devToolsMain", "miniui/miniworld/ugc_devTools", "DevToolsAutoGen", {OpenUIID = uid, isCreate = true})
    GetInst("MiniUIManager"):CloseUI("DevToolsAutoGen")
    GetInst("MiniUIManager"):CloseUI("DebugFrameAutoGen")
    CloseAllDeveloperWindow()
  end
end

function UIEditorDef:checkUI(idx)
  if self:checkCondition() then
    g_developerUI:showCheckUI(idx)
  end
end

function UIEditorDef:UIEditorModuleIsOpen()
  return true
end

function UIEditorDef:SetResumeFlag(flag)
  self.resumeFlag = flag
end

function UIEditorDef:ResumeUI()
  if self.resumeFlag and self.last_open_id then
    self:ui_editor_open_ui_project({
      uiid = self.last_open_id
    })
    self.resumeFlag = false
  end
end

function UIEditorDef:gongNengBtnSwitch()
  if not self:UIEditorModuleIsOpen() then
    return false
  end
  local data = ns_version.UI_edit_switch
  if data then
    local uin = AccountManager:getUin()
    local api = GetClientInfo():getApiId()
    local superUinList = data.super_uin_list
    if superUinList and type(superUinList) == "string" and superUinList ~= "" and string.find("," .. superUinList .. ",", "," .. uin .. ",") then
      return true
    end
    local uinOk = true
    local uinList = data.uin_list
    if uinList and type(uinList) == "string" and uinList ~= "" then
      uinOk = string.find("," .. uinList .. ",", "," .. uin .. ",") ~= nil
    end
    local apiOk = true
    local apiids = data.apiids_no
    if apiids and type(apiids) == "string" and apiids ~= "" then
      apiOk = string.find("," .. apiids .. ",", "," .. api .. ",") == nil
    end
    local versionOk = true
    local versionMin = data.version_min
    if versionMin and versionMin ~= "" then
      local version_min = GetClientInfo():clientVersionFromStr(versionMin)
      local version_now = GetClientInfo():GetClientVersion()
      versionOk = version_min <= version_now
    end
    return uinOk and apiOk and versionOk and data.open == 1
  end
  return false
end

function UIEditorDef:setElementText(elId, text)
  local data = utils.split(elId, "_")
  local uiid = data[1]
  local param = {
    uiid = uiid,
    id = elId,
    text = text
  }
  if self:checkCondition(true) then
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_change_element_text, param)
    return true
  end
  return false
end

function UIEditorDef:setElementTexture(elId, url)
  local data = utils.split(elId, "_")
  local uiid = data[1]
  local param = {
    uiid = uiid,
    id = elId,
    url = url
  }
  if self:checkCondition(true) then
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_change_element_texture, param)
    return true
  end
  return false
end

function UIEditorDef:setElementSize(elId, width, height)
  local data = utils.split(elId, "_")
  local uiid = data[1]
  local param = {
    uiid = uiid,
    id = elId,
    width = width,
    height = height
  }
  if self:checkCondition(true) then
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_change_element_size, param)
    return true
  end
  return false
end

function UIEditorDef:setElementFontSize(elId, size)
  local data = utils.split(elId, "_")
  local uiid = data[1]
  local param = {
    uiid = uiid,
    id = elId,
    fontSize = size
  }
  if self:checkCondition(true) then
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_change_element_fontsize, param)
    return true
  end
  return false
end

function UIEditorDef:setElementColor(elId, color)
  local data = utils.split(elId, "_")
  local uiid = data[1]
  local param = {
    uiid = uiid,
    id = elId,
    color = color
  }
  if self:checkCondition(true) then
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_change_element_color, param)
    return true
  end
  return false
end

function UIEditorDef:setElementShow(elId)
  local data = utils.split(elId, "_")
  local uiid = data[1]
  local param = {uiid = uiid, id = elId}
  if self:checkCondition(true) then
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_change_element_show, param)
    return true
  end
  return false
end

function UIEditorDef:setElementHide(elId)
  local data = utils.split(elId, "_")
  local uiid = data[1]
  local param = {uiid = uiid, id = elId}
  if self:checkCondition(true) then
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_change_element_hide, param)
    return true
  end
  return false
end

function UIEditorDef:setElementRotation(elId, rotate)
  local data = utils.split(elId, "_")
  local uiid = data[1]
  local param = {
    uiid = uiid,
    id = elId,
    rotate = rotate
  }
  if self:checkCondition(true) then
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_change_element_rotate, param)
    return true
  end
  return false
end

function UIEditorDef:setElementAlpha(elId, alpha)
  local data = utils.split(elId, "_")
  local uiid = data[1]
  if not alpha then
    return
  end
  alpha = 100 < alpha and 100 or alpha
  alpha = alpha < 0 and 0 or alpha
  alpha = alpha / 100
  local param = {
    uiid = uiid,
    id = elId,
    alpha = alpha
  }
  if self:checkCondition(true) then
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_change_element_alpha, param)
    return true
  end
  return false
end

function UIEditorDef:setElementPosition(elId, x, y)
  local data = utils.split(elId, "_")
  local uiid = data[1]
  local param = {
    uiid = uiid,
    id = elId,
    x = x,
    y = y
  }
  if self:checkCondition(true) then
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_change_element_position, param)
    return true
  end
  return false
end

function UIEditorDef:setElementState(uiid, pageIndex, easetype, time)
  local param = {
    uiid = uiid,
    pageIndex = pageIndex,
    easetype = easetype,
    time = time
  }
  if self:checkCondition(true) then
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_change_element_state, param)
    return true
  end
  return false
end

function UIEditorDef:setElementSmoothAnim(uiid, animateId, time, endValue)
  self:setElementAnimation(uiid, animateId, time, endValue)
end

function UIEditorDef:setElementAnimEffect(uiid, animateId, time, loopMode, extra)
  self:setElementAnimation(uiid, animateId, time, nil, loopMode, 0, extra)
end

function UIEditorDef:setElementAnimation(elId, animateId, time, endValue, loopMode, delayTime, extra)
  if elId == nil then
    return false
  end
  local data = utils.split(elId, "_")
  local uiid = data[1]
  if type(animateId) ~= "number" then
    return false
  end
  if type(time) ~= "number" or time < 0 then
    return false
  end
  local loopCount = 0
  if type(loopMode) == "number" and loopMode == 1 then
    loopCount = -1
  end
  if delayTime == nil then
    delayTime = 0
  end
  if type(delayTime) ~= "number" then
    return false
  end
  local param = {
    uiid = uiid,
    elId = elId,
    animateId = animateId,
    duration = time,
    loopCount = loopCount,
    delayTime = delayTime,
    endValue = endValue,
    extra = extra
  }
  if self:checkCondition(true) and g_developerUI then
    g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_change_element_animate, param)
    return true
  end
  return false
end

function CustomuiEditBoxGetFocus(editBox)
  if ResourceCenterInputDisabled("") and editBox then
    local input = tolua.cast(editBox, "miniui.GTextInput")
    if input then
      local curText = input:getText()
      input:setFocus(false)
      input:setText(curText or "")
      return
    end
  end
  local open = true
  if checkSafetyIMRoomRef and not checkSafetyIMRoomRef() then
    open = false
  end
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.DEVELOP_EDITBOX, function()
  end) or not open then
    local input = tolua.cast(editBox, "miniui.GTextInput")
    input:setVisible(false)
    input:setVisible(true)
    return
  end
end

function CustomuiEditBoxLostFocus(editBox, text)
  local input = tolua.cast(editBox, "miniui.GTextInput")
  local open = true
  if checkSafetyIMRoomRef and not checkSafetyIMRoomRef() then
    open = false
  end
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.DEVELOP_EDITBOX, nil, true) or not open then
    text = ""
  end
  input:setText(text or "")
end

function GetUiEditorEditBoxComponent(childsPathStr, strRealId)
  if type(childsPathStr) ~= "string" or #childsPathStr == 0 then
    return nil
  end
  local childsPath = StringSplit(childsPathStr, "|")
  if not childsPath or #childsPath == 0 then
    return nil
  end
  local lastChildPath = childsPath[#childsPath]
  if type(lastChildPath) == "string" and #lastChildPath == 0 then
    table.remove(childsPath, #childsPath)
  end
  local parentComp = GRoot:getInstance()
  for index = #childsPath, 1, -1 do
    local childUid = tonumber(childsPath[index])
    if type(childUid) ~= "number" then
      return nil
    end
    local children = parentComp:getChildren()
    for _, child in ipairs(children or {}) do
      if child:getUid() == childUid then
        parentComp = tolua.cast(child, "miniui.GComponent")
        break
      end
    end
  end
  local obj = parentComp:getChildById(strRealId)
  if not obj then
    return nil
  end
  local textInput = tolua.cast(obj, "miniui.GTextInput")
  if not textInput then
    return nil
  end
  return textInput
end

function UiEditorEditBoxLostFocus(childsPathStr, editContent, strRealId, strFrameID, strID, eventType)
  if type(childsPathStr) ~= "string" or #childsPathStr == 0 then
    return
  end
  if type(editContent) ~= "string" then
    return
  end
  local uin = AccountManager:getUin() or get_default_uin()
  local extendData = {
    type = "UIEditorTextInput",
    content = editContent,
    childId = strRealId,
    childsPath = childsPathStr,
    frameId = strFrameID,
    strId = strID,
    eventType = eventType
  }
  if #editContent == 0 then
    RespCheckUIEditorTextInput(extendData, false)
    return
  end
  local text = DefMgr:filterString(editContent, false)
  extendData.content = text
  local textInputComp = GetUiEditorEditBoxComponent(childsPathStr, strRealId)
  if textInputComp then
    textInputComp:setText(text or "")
  end
  if isAbroadEvn() then
    RespCheckUIEditorTextInput(extendData, true)
  else
    ReqCheckString(text, extendData, uin, "uieditor_editbox")
  end
end

function RespCheckUIEditorTextInput(extendData, isLegal)
  if type(extendData) ~= "table" then
    return
  end
  local editContent = extendData.content
  local strRealId = extendData.childId
  local childsPathStr = extendData.childsPath
  local strFrameID = extendData.frameId
  local strID = extendData.strId
  local eventType = extendData.eventType
  if type(eventType) ~= "number" then
    return
  end
  local textInput = GetUiEditorEditBoxComponent(childsPathStr, strRealId)
  if not textInput then
    return
  end
  if isLegal then
    CustomuiEditBoxLostFocus(textInput, editContent)
    DevUIFrameMgr:OnTriggerEvent(0, eventType, strFrameID, strID, editContent)
  else
    CustomuiEditBoxLostFocus(textInput, "")
  end
end

function UIEditorIsEqual(a, b, epsilon)
  return math.abs(a - b) < (epsilon or 1.0E-6)
end

function UIEditorHideFrame(uiid)
  g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.hide_dev_ui, {uiid = uiid})
end
