local DevToolsCtrl = Class("DevToolsCtrl", ClassList.UIBaseCtrl)

function DevToolsCtrl:Create(param)
  return ClassList.DevToolsCtrl.new(param)
end

function DevToolsCtrl:Init(param)
  self.define.defaultText = "default"
  self.define.selectTypeEnum = {
    none = 0,
    type1 = 1,
    type2 = 2
  }
  self.define.oldSelectIndex = 0
  self.define.leftTabBtnState = 0
  self.define.Level = 0
  self.define.linkList = {
    [1] = {
      iconPos = {x = -14, y = -5},
      title = GetS(1000401),
      url = ns_version.Dev_wiki_link and ns_version.Dev_wiki_link.jichushezhiWiki or ClientUrl:GetUrlString("HttpDeveloperCollege", "/cyclopdeia?wikiMenuId=1857&wikiId=1304")
    },
    [2] = {
      iconPos = {x = -2, y = -5},
      title = GetS(1000402),
      url = ns_version.Dev_wiki_link and ns_version.Dev_wiki_link.TriWiki or ClientUrl:GetUrlString("HttpDeveloperCollege", "/courses/1154")
    },
    [3] = {
      iconPos = {x = 8, y = -5},
      title = GetS(1000403),
      url = ns_version.Dev_wiki_link and ns_version.Dev_wiki_link.LuaWiki or ClientUrl:GetUrlString("HttpDeveloperCollege", "/courses/1156")
    },
    [4] = {
      iconPos = {x = -2, y = -5},
      title = GetS(20127),
      url = "https://dev-wiki.mini1.cn/?from=100&portrait=1"
    }
  }
  self.define.triggerPosID = 2
  self.CurEditUI = nil
  self.index = 1
  self.isOpen = false
end

function DevToolsCtrl:Start()
  local uiid = self.model:GetIncomingParam() and self.model:GetIncomingParam().OpenUIID or nil
  self.view:InitView(uiid)
  self.widgets = self.view.widgets
  self:RegisterEvents()
  self:GetMusicFrame()
  self:GetDebugFrame()
  if not uiid then
    HideAllFrameMiniUI("DevToolsAutoGen", true)
  end
  local bopen = ScriptSupportDebug:getDebugOnOff()
  if self.debugFrameCtrl then
    self.debugFrameCtrl:SetSwitchTitle(GetS(15450))
    self.debugFrameCtrl:DebugBtnClick(bopen)
  end
  self:DebugBtnClick()
end

function DevToolsCtrl:SelectLeftTab(index)
  if self.define.leftTabBtnState > 0 and self.define.leftTabBtnState < 5 then
    self.define.oldSelectIndex = self.define.leftTabBtnState
  end
  local cid = tostring(G_GetFromMapid() or ScriptSupportCtrl:getCurOwid())
  local link = self.define.linkList[index]
  if link then
    self.widgets.creatorWikiBtn:setTitle(link.title)
  end
  if self.define.leftTabBtnState ~= index then
    local lastBtnInfo = self.model:LeftTabBtnInfo(self.define.leftTabBtnState)
    if lastBtnInfo and UIDisplayStatisticsForShowEndNew then
      UIDisplayStatisticsForShowEndNew(lastBtnInfo.name, {owid = cid})
    end
    local nowBtnInfo = self.model:LeftTabBtnInfo(index)
    if UIDisplayStatisticsForShowStartNew then
      UIDisplayStatisticsForShowStartNew(nowBtnInfo.name, {owid = cid})
    end
    self.define.leftTabBtnState = index
  else
    local lastBtnInfo = self.model:LeftTabBtnInfo(self.define.leftTabBtnState)
    if UIDisplayStatisticsForShowStartNew then
      UIDisplayStatisticsForShowStartNew(lastBtnInfo.name, {owid = cid})
    end
  end
  if index == 1 then
    local param
    if self.model and self.model.GetIncomingParam and self.model:GetIncomingParam() then
      local incomingParam = self.model:GetIncomingParam()
      param = {
        disableOperateUI = incomingParam.disableOperateUI == true
      }
    end
    GetInst("UIManager"):Open("BasicSetting", param)
    self.view:SetBasicSettingsBtns(false)
  else
    GetInst("UIManager"):Close("BasicSetting")
    self.view:SetBasicSettingsBtns(true)
  end
  local uiid = self.model:GetIncomingParam() and self.model:GetIncomingParam().OpenUIID or nil
  if uiid then
    DeveloperSwitchTab(200, index, nil, {uid = uiid})
  else
    DeveloperSwitchTab(1, index)
  end
end

function DevToolsCtrl:leftTabBtnClicked(tab)
  local index = tab
  if not index then
    index = self.widgets.leftList:getSelectedIndex() + 1
    if self.curTabBtnInfos and self.curTabBtnInfos[index] then
      index = self.curTabBtnInfos[index]
    else
      return
    end
  end
  if index == 1 then
    standReportEvent("5001", "TRIGGER_CONTAINER", "BasicContent", "click", {
      cid = tostring(G_GetFromMapid() or ScriptSupportCtrl:getCurOwid())
    })
  end
  if index == 2 then
    standReportEvent("5001", "TRIGGER_CONTAINER", "TriggerContent", "click", {
      cid = tostring(G_GetFromMapid() or ScriptSupportCtrl:getCurOwid())
    })
  end
  if index == 3 then
    standReportEvent("5001", "TRIGGER_CONTAINER", "ScriptContent", "click", {
      cid = tostring(G_GetFromMapid() or ScriptSupportCtrl:getCurOwid())
    })
  end
  self:SelectLeftTab(index)
  self.model:SetLeftTabBtnsIndex(index)
end

function DevToolsCtrl:SelectLeftTabWithUI(index, standReport)
  local uiIndex
  for infoId = 1, #self.curTabBtnInfos do
    if self.curTabBtnInfos[infoId] == index then
      uiIndex = infoId
      break
    end
  end
  if standReport then
    if index == 1 then
      standReportEvent("5001", "TRIGGER_CONTAINER", "BasicContent", "click", {
        cid = tostring(G_GetFromMapid() or ScriptSupportCtrl:getCurOwid())
      })
    end
    if index == 2 then
      standReportEvent("5001", "TRIGGER_CONTAINER", "TriggerContent", "click", {
        cid = tostring(G_GetFromMapid() or ScriptSupportCtrl:getCurOwid())
      })
    end
    if index == 3 then
      standReportEvent("5001", "TRIGGER_CONTAINER", "ScriptContent", "click", {
        cid = tostring(G_GetFromMapid() or ScriptSupportCtrl:getCurOwid())
      })
    end
  end
  if uiIndex then
    self.widgets.leftList:setSelectedIndex(uiIndex - 1)
    self:SelectLeftTab(index)
  end
end

function DevToolsCtrl:UIRefresh()
  self.curTabBtnInfos = {}
  local uiid = self.model:GetIncomingParam() and self.model:GetIncomingParam().OpenUIID or nil
  self.isUGCMode = false
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    self.view:SetUI(true)
    table.insert(self.curTabBtnInfos, 3)
    self.isUGCMode = true
  else
    self.view:SetUI(false)
    if not uiid then
      table.insert(self.curTabBtnInfos, 1)
    end
    local hideTrigger = self.model:GetIncomingParam() and self.model:GetIncomingParam().hideTrigger or nil
    if not hideTrigger then
      table.insert(self.curTabBtnInfos, 2)
    end
    table.insert(self.curTabBtnInfos, 3)
  end
  if uiid then
    self.widgets.creatorWikiBtn:setVisible(false)
    self.widgets.titleText:setText(GetS(100999))
  else
    self.widgets.creatorWikiBtn:setVisible(true)
    self.widgets.titleText:setText(GetS(13000))
  end
  if #self.curTabBtnInfos > 0 then
    self.widgets.leftList:setNumItems(#self.curTabBtnInfos)
  end
end

function DevToolsCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  local uiid = incomingParam and self.model:GetIncomingParam().OpenUIID or nil
  if uiid then
    standReportEvent("3402", "UIEDITE_TRIGGER_TOOLS_CONTAINER", "-", "view", {
      cid = tostring(G_GetFromMapid())
    })
  else
    standReportEvent("5001", "DEVELOPER_TOOLS_CONTAINER", "-", "view", {
      cid = tostring(G_GetFromMapid())
    })
  end
  self:SetLevel()
  self:UIRefresh()
  if not uiid then
    HideAllFrameMiniUI("DevToolsAutoGen", true)
    if not AccountManager:getNoviceGuideState("editmode") then
      AccountManager:setNoviceGuideState("editmode", true)
      getglobal("GongNengFrameRuleSetGNBtnRedTag"):Hide()
    end
  end
  local index = self.model:GetLeftTabBtnsIndex()
  if index == 5 and not self.isUGCMode then
    index = 1
  elseif index == 2 and self.isUGCMode then
    index = 1
  end
  if self.isUGCMode then
    index = 3
  elseif index == 0 then
    if uiid then
      index = 2
    else
      index = 1
    end
  end
  self:SelectLeftTabWithUI(index)
  local bopen = ScriptSupportDebug:getDebugOnOff()
  if self.debugFrameCtrl then
    self.debugFrameCtrl:DebugBtnClick(bopen)
  end
  if uiid then
    local uiid = incomingParam and incomingParam.OpenUIID or nil
    local btnid = incomingParam and incomingParam.btnid or nil
    local indexInComingParam = incomingParam and incomingParam.leftTabBtnIndex or nil
    DeveloperSwitchTab(200, indexInComingParam or index, nil, {uid = uiid})
    self.isOpen = true
    if btnid and GetInst("UIManager"):GetCtrl("DeveloperEditTrigger") then
      GetInst("UIManager"):GetCtrl("DeveloperEditTrigger"):AddCustomUIBtnTrigger(btnid)
      incomingParam.btnid = nil
    end
    if incomingParam and incomingParam.isCreate == true and GetInst("UIManager"):GetCtrl("DeveloperEditTrigger") then
      GetInst("UIManager"):GetCtrl("DeveloperEditTrigger"):AddCustomUIPageTrigger()
      incomingParam.isCreate = nil
    end
  end
end

function DevToolsCtrl:RegisterEvents()
  self.evKey = {}
  self.evKey.resetBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.resetBtn, UIEventType_Click, function(obj, context)
    if self.ResetBtnClick then
      self:ResetBtnClick()
    end
  end)
  self.evKey.recommendBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.recommendBtn, UIEventType_Click, function(obj, context)
    if self.RecommendBtnClick then
      self:RecommendBtnClick()
    end
  end)
  self.evKey.varLibBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.varLibBtn, UIEventType_Click, function(obj, context)
    if self.VarLibBtnClick then
      self:VarLibBtnClick()
    end
  end)
  self.evKey.ruleConverBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.ruleConverBtn, UIEventType_Click, function(obj, context)
    if self.TransformGameplayMode then
      self:TransformGameplayMode()
    end
  end)
  self.evKey.creatorWikiBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.creatorWikiBtn, UIEventType_Click, function(obj, context)
    if self.CreatorWikiBtnClick then
      self:CreatorWikiBtnClick()
    end
  end)
  self.evKey.closeBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  self.evKey.leftListItemClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.leftList, UIEventType_ClickItem, function(obj, context)
    if self.LeftListItemClick then
      self:LeftListItemClick()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.leftList, "GList.itemRenderer", function(comp, idx, obj)
    if self.LeftListItemRenderer then
      self:LeftListItemRenderer(comp, idx, obj)
    end
  end)
end

function DevToolsCtrl:UnRegisterEvents()
  if not self.evKey then
    return
  end
  if self.evKey.resetBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.resetBtn, self.evKey.resetBtnClick)
    self.evKey.resetBtnClick = nil
  end
  if self.evKey.recommendBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.recommendBtn, self.evKey.recommendBtnClick)
    self.evKey.recommendBtnClick = nil
  end
  if self.evKey.varLibBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.varLibBtn, self.evKey.varLibBtnClick)
    self.evKey.varLibBtnClick = nil
  end
  if self.evKey.ruleConverBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.ruleConverBtn, self.evKey.ruleConverBtnClick)
    self.evKey.ruleConverBtnClick = nil
  end
  if self.evKey.creatorWikiBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.creatorWikiBtn, self.evKey.creatorWikiBtnClick)
    self.evKey.creatorWikiBtnClick = nil
  end
  if self.evKey.closeBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKey.closeBtnClick)
    self.evKey.closeBtnClick = nil
  end
  if self.evKey.leftListItemClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.leftList, self.evKey.leftListItemClick)
    self.evKey.leftListItemClick = nil
  end
end

function DevToolsCtrl:SetLevel()
  if not ns_http then
    ShowGameTips(GetS(146))
    return
  end
  if nil == ns_version.map_upload_page then
    ShowGameTips(GetS(41474))
    return
  end
  
  function call_back(ret_)
    if ret_ and ret_.data and ret_.data.creator then
      local creator = ret_.data.creator
      self.define.Level = creator.level
    end
  end
  
  local uin = AccountManager:getUin()
  local url_ = g_http_root_map .. "miniw/profile?act=getCreatorInfo&op_uin=" .. uin .. "&" .. http_getS1Map()
  ns_http.func.rpc(url_, call_back, nil, nil, true)
end

function DevToolsCtrl:GetLevel()
  return self.define.Level
end

function DevToolsCtrl:Reset()
  local uiid = self.model:GetIncomingParam() and self.model:GetIncomingParam().OpenUIID or nil
  if uiid then
    standReportEvent("3402", "UIEDITE_TRIGGER_TOOLS_CONTAINER", "Close", "click", {
      cid = tostring(G_GetFromMapid())
    })
  else
    standReportEvent("5001", "DEVELOPER_TOOLS_CONTAINER", "Close", "click", {
      cid = tostring(G_GetFromMapid())
    })
  end
  SaveCurWorldArchivePropSetting()
end

function DevToolsCtrl:Remove()
  self:UnRegisterEvents()
end

function DevToolsCtrl:CloseBtnClicked()
  local uiid = self.model:GetIncomingParam() and self.model:GetIncomingParam().OpenUIID or nil
  if uiid then
    if UIEditorDef and UIEditorDef.ui_editor_open_ui_project then
      UIEditorDef:ui_editor_open_ui_project({uiid = uiid})
    end
  else
    ShowMainFrame()
    if getglobal("PcGuideKeySightMode"):IsShown() then
      getglobal("PcGuideKeySightMode"):Hide()
    end
  end
  self.model:SetIncomingParam(nil)
  self:Close()
end

function DevToolsCtrl:Close()
  local cid = tostring(G_GetFromMapid() or ScriptSupportCtrl:getCurOwid())
  local BtnInfo = self.model:LeftTabBtnInfo(self.define.leftTabBtnState)
  if BtnInfo and UIDisplayStatisticsForShowEndNew then
    UIDisplayStatisticsForShowEndNew(BtnInfo.name, {owid = cid})
  end
  GetInst("UIManager"):Close("BasicSetting")
  CloseAllDeveloperWindow()
  GetInst("MiniUIManager"):CloseUI("DevToolsAutoGen")
  GetInst("MiniUIManager"):HideUI("DebugFrameAutoGen")
  GetInst("MiniUIManager"):CloseUI("SelectMusicFrameAutoGen")
  self.selectMusicFrame = nil
  self.debugFrameCtrl = nil
  if self.debugFrameCtrl then
    self.debugFrameCtrl:setOwner(nil)
  end
  DeveloperGlobalSwitchTab = true
  g_developerUI:HideMessageBox()
end

function DevToolsCtrl:TransformGameplayMode()
  local uiid = self.model:GetIncomingParam() and self.model:GetIncomingParam().OpenUIID or nil
  if uiid and SceneEditorUIInterface and SceneEditorUIInterface.CloseResourcePool then
    SceneEditorUIInterface:CloseResourcePool()
  end
  CurMainPlayer:changeGameMode(if_open_scene_fallback())
  if CurWorld:isGameMakerRunMode() and (CurMainPlayer:getCurToolID() == ITEM_COLORED_GUN or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG_SMALL) then
    local curOpId = 0
    local val = 0
    curOpId, val = CurWorld:getRuleOptionID(33, curOpId, val)
    if val ~= 0 and CurMainPlayer:getTeam() ~= 0 then
      CurMainPlayer:setSelectedColor(GetTeamColor(CurMainPlayer:getTeam()))
      SetGunMagazine(0, 0)
    end
  end
  self:Close()
  if uiid then
    GetInst("ResourceLibDataManager"):LoadUIProject()
  end
end

function DevToolsCtrl:ResetBtnClick()
  MessageBox(5, GetS(754))
  GetInst("MessageBoxFrameMgr"):SetClientString("\230\152\175\229\144\166\230\129\162\229\164\141\233\187\152\232\174\164\232\174\190\231\189\174")
end

function DevToolsCtrl:LeftListItemClick()
  self:leftTabBtnClicked()
end

function DevToolsCtrl:LeftListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if not item then
    return
  end
  if self.curTabBtnInfos[idx + 1] then
    local tabBtnInfo = self.model:LeftTabBtnInfo(self.curTabBtnInfos[idx + 1])
    if tabBtnInfo and tabBtnInfo.nameId then
      local namdId = tabBtnInfo.nameId
      if idx + 1 == self.define.triggerPosID and self.isUGCMode then
        namdId = 300251
      end
      item:setTitle(GetS(namdId))
    end
  end
end

function DevToolsCtrl:RecommendBtnClick()
  if self.musicFrameCtrl then
    self.musicFrameCtrl:ShowRecommend()
  end
end

function DevToolsCtrl:ShowOptionMusic()
  if self.musicFrameCtrl then
    self.musicFrameCtrl:ShowOptionMusic()
  end
end

function DevToolsCtrl:SelectTeamDistribute()
  if self.musicFrameCtrl then
    self.musicFrameCtrl:SelectTeamDistribute()
  end
end

function DevToolsCtrl:VarLibBtnClick()
  GetInst("UIManager"):GetCtrl("DeveloperEditTrigger"):VarLibBtnClicked()
end

function DevToolsCtrl:DebugBtnClick()
  local bopen = ScriptSupportDebug:getDebugOnOff()
  local btState = 0
  if bopen then
    btState = 1
  end
  standReportEvent("5001", "DEVELOPER_TOOLS_CONTAINER", "TestButton", "click", {
    cid = tostring(G_GetFromMapid()),
    button_state = tostring(btState)
  })
end

function DevToolsCtrl:DebugBtnClickWithUI()
  self.debugFrameCtrl:DebugBtnClick()
end

function DevToolsCtrl:DebugInfoBtnClick()
  if CurWorld and CurWorld.getOWID then
    standReportEvent("5001", "DEVELOPER_TOOLS_CONTAINER", "DebugInterfaceButton", "click", {
      cid = tostring(G_GetFromMapid())
    })
  end
end

function DevToolsCtrl:CreatorWikiBtnClick()
  local index = self.model:GetLeftTabBtnsIndex()
  if index == 4 then
    local url = ClientUrl:GetUrlString("HttpDeveloperCollege", "?openBrowser=2&portrait=1")
    open_http_link(url, "posting")
  else
    local index = self.define.leftTabBtnState
    local link = self.define.linkList[index]
    if link then
      local url = link.url .. "&portrait=1"
      open_http_link(url, "posting")
    end
  end
end

function DevToolsCtrl:BackOldSelect()
  if self.define.oldSelectIndex == 0 or self.define.oldSelectIndex > 4 then
    self.define.oldSelectIndex = 1
  end
  self:SelectLeftTabWithUI(self.define.oldSelectIndex)
  self.model:SetLeftTabBtnsIndex(self.define.oldSelectIndex)
end

function DevToolsCtrl:GetDebugFrame()
  local debugCtrl = GetInst("MiniUIManager"):GetCtrl("DebugFrame")
  if debugCtrl then
    self.debugFrameCtrl = debugCtrl
  else
    GetInst("MiniUIManager"):OpenUI("debugFrame", "miniui/miniworld/ugc_devTools", "DebugFrameAutoGen", {disableOperateUI = true})
    self.debugFrameCtrl = GetInst("MiniUIManager"):GetCtrl("DebugFrame")
  end
  if self.debugFrameCtrl then
    self.debugFrameCtrl:setOwner(self)
  end
end

function DevToolsCtrl:GetMusicFrame()
  local musicFrameCtrl = GetInst("MiniUIManager"):GetCtrl("SelectMusicFrame")
  if musicFrameCtrl then
    self.musicFrameCtrl = musicFrameCtrl
  else
    GetInst("MiniUIManager"):OpenUI("selectMusicFrame", "miniui/miniworld/ugc_devTools", "SelectMusicFrameAutoGen", {disableOperateUI = true})
    self.musicFrameCtrl = GetInst("MiniUIManager"):GetCtrl("SelectMusicFrame")
    GetInst("MiniUIManager"):HideUI("SelectMusicFrameAutoGen")
  end
end

function DevToolsCtrl:OnCloseOuter()
  if self.musicFrameCtrl and self.musicFrameCtrl:isVisible() then
    self.musicFrameCtrl:SelectMusicCloseBtnClick()
  else
    self:CloseBtnClicked()
  end
end

function DevToolsCtrl:SetVarLibBtnVisible(flag)
  local uiid = self.model:GetIncomingParam() and self.model:GetIncomingParam().OpenUIID or nil
  if not uiid or self.widgets.leftList:getNumItems() >= 2 then
    self.widgets.varLibBtn:setVisible(flag)
  else
    self.widgets.varLibBtn:setVisible(false)
  end
end

function DevToolsCtrl:SetMusicBtnName()
  Log("SetMusicBtnName:")
  local NameObj = getglobal("MapRuleStartSettingMusicBtnTitle")
  local curOpId = 0
  local val = 0
  local ruleId = 25
  local gameRuleDef = DefMgr:getGameRuleDef(ruleId)
  if gameRuleDef then
    curOpId, val = CurWorld:getRuleOptionID(ruleId, curOpId, val)
    local optionDef = DefMgr:getRuleOptionDef(curOpId)
    if optionDef then
      NameObj:SetText(optionDef.DefaultDesc)
    end
  end
end
