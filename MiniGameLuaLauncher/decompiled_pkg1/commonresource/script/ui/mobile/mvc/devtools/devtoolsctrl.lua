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
  self.define.boxType = 0
  self.define.musicList = {
    9,
    49,
    50,
    51,
    52,
    53,
    54,
    55,
    56,
    48
  }
  self.define.TeamModeNameId = {
    GetS(34160),
    GetS(34161),
    GetS(34162),
    GetS(34163)
  }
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
end

function DevToolsCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  self:RegisterEvent("GIE_LEAVE_WORLD")
  self.model:SetTitles(self.model:GetIncomingParam())
  UITemplateBaseFuncMgr:registerFunc("DevToolsCloseBtn", function()
    self:CloseBtnClicked()
  end)
  HideAllFrame("DevTools", true)
  ScriptSupportDebug:setDebugOnOff(not ScriptSupportDebug:getDebugOnOff())
  getglobal("DevToolsDETriggerDebugFrameDebugBtnDesc"):SetText(GetS(15450))
  self:DebugBtnClick()
end

function DevToolsCtrl:SelectLeftTab(index)
  if self.define.leftTabBtnState > 0 and self.define.leftTabBtnState < 5 then
    self.define.oldSelectIndex = self.define.leftTabBtnState
  end
  local cid = tostring(G_GetFromMapid() or ScriptSupportCtrl:getCurOwid())
  local num = self.model:GetLeftTabBtnNum()
  for i = 1, num do
    local tabBtnInfo = self.model:LeftTabBtnInfo(i)
    if i == index then
      self.view:SelectLeftTab(i, tabBtnInfo.name)
    else
      self.view:DeselectLeftTab(i, tabBtnInfo.name)
    end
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
  DeveloperSwitchTab(1, index)
end

function DevToolsCtrl:leftTabBtnClicked(tab)
  local index = tab or this:GetClientID()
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

function DevToolsCtrl:UIRefresh()
  local tabBtnInfo = self.model:LeftTabBtnInfo(4)
  local tabBtnInfo1 = self.model:LeftTabBtnInfo(1)
  local tabBtnInfo2 = self.model:LeftTabBtnInfo(2)
  local isUGCMode = false
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    self.view:SetNewUI()
    if tabBtnInfo then
      self.view:HideLeftTab(tabBtnInfo.name)
    end
    if tabBtnInfo1 then
      self.view:HideLeftTab(tabBtnInfo1.name)
    end
    if tabBtnInfo2 then
      self.view:HideLeftTab(tabBtnInfo2.name)
    end
    isUGCMode = true
  else
    if tabBtnInfo1 then
      self.view:SetQuickEntry(tabBtnInfo1.name)
    end
    if tabBtnInfo2 then
      self.view:SetQuickEntry(tabBtnInfo2.name)
    end
    if tabBtnInfo then
      self.view:HideLeftTab(tabBtnInfo.name)
    end
  end
  local count = 1
  local num = self.model:GetLeftTabBtnNum()
  for i = 1, num do
    local tabBtnInfo = self.model:LeftTabBtnInfo(i)
    if tabBtnInfo and getglobal(tabBtnInfo.name):IsShown() then
      local nameId = tabBtnInfo.nameId
      if i == self.define.triggerPosID and isUGCMode then
        nameId = 300251
      end
      self.view:SetLeftTab(count, nameId, tabBtnInfo.name)
      count = count + 1
    end
  end
end

function DevToolsCtrl:Refresh()
  standReportEvent("5001", "DEVELOPER_TOOLS_CONTAINER", "-", "view", {
    cid = tostring(G_GetFromMapid())
  })
  HideAllFrame("DevTools", true)
  local index = self.model:GetLeftTabBtnsIndex()
  if index == 5 and (not UGCModeMgr or not UGCModeMgr:IsUGCMode()) then
    index = 1
  elseif index == 2 and UGCModeMgr and UGCModeMgr:IsUGCMode() then
    index = 1
  end
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    index = 3
  end
  if index == 0 then
    self:SelectLeftTab(1)
  else
    self:SelectLeftTab(index)
  end
  if not AccountManager:getNoviceGuideState("editmode") then
    AccountManager:setNoviceGuideState("editmode", true)
    getglobal("GongNengFrameRuleSetGNBtnRedTag"):Hide()
  end
  self:SetLevel()
  self:UIRefresh()
  local bopen = ScriptSupportDebug:getDebugOnOff()
  local debugBtn_Point = getglobal("DevToolsDETriggerDebugFrameDebugBtnPoint")
  local debugBtn_BkgOff = getglobal("DevToolsDETriggerDebugFrameDebugBtnBkgOff")
  local debugBtn_Bkg = getglobal("DevToolsDETriggerDebugFrameDebugBtnBkg")
  if debugBtn_Point and debugBtn_BkgOff and debugBtn_Bkg then
    if bopen then
      debugBtn_Point:SetPoint("right", "DevToolsDETriggerDebugFrameDebugBtn", "right", 0, 0)
      debugBtn_BkgOff:Hide()
      debugBtn_Bkg:Show()
    else
      debugBtn_Point:SetPoint("left", "DevToolsDETriggerDebugFrameDebugBtn", "left", 0, 0)
      debugBtn_BkgOff:Show()
      debugBtn_Bkg:Hide()
    end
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
  standReportEvent("5001", "DEVELOPER_TOOLS_CONTAINER", "Close", "click", {
    cid = tostring(G_GetFromMapid())
  })
  self.model:SetSelectTimes(0)
  SaveCurWorldArchivePropSetting()
end

function DevToolsCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function DevToolsCtrl:CloseBtnClicked()
  ShowMainFrame()
  local disableOperateUi = false
  if self.model and self.model.GetIncomingParam and self.model:GetIncomingParam() then
    local incomeParam = self.model:GetIncomingParam()
    disableOperateUi = incomeParam.disableOperateUI == true
  end
  if not disableOperateUi then
    ClientCurGame:setOperateUI(false)
  end
  if CurMainPlayer and not CurMainPlayer:isSightMode() then
    if not disableOperateUi then
      CurMainPlayer:setSightMode(true)
    end
    if getglobal("PcGuideKeySightMode"):IsShown() then
      getglobal("PcGuideKeySightMode"):Hide()
    end
  end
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
  GetInst("UIManager"):Close(self.define.uiName)
  getglobal("DevToolsDETriggerDebugFrame"):Hide()
  DeveloperGlobalSwitchTab = true
  g_developerUI:HideMessageBox()
end

function DevToolsCtrl:TransformGameplayMode()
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
end

function DevToolsCtrl:ReSetBtnClicked()
  MessageBox(5, GetS(754))
  GetInst("MessageBoxFrameMgr"):SetClientString("\230\152\175\229\144\166\230\129\162\229\164\141\233\187\152\232\174\164\232\174\190\231\189\174")
end

function DevToolsCtrl:RecommendBtnClicked()
  self.define.boxType = 0
  getglobal("DTOptionMusicFrame"):Show()
end

function DevToolsCtrl:ShowOptionMusic()
  self.define.boxType = 1
  getglobal("DTOptionMusicFrame"):Show()
end

function DevToolsCtrl:SelectTeamDistribute()
  self.define.boxType = 2
  getglobal("DTOptionMusicFrame"):Show()
end

function DevToolsCtrl:OptionMusicShow()
  getglobal("DTOptionMusicFrameTitleFrameName"):SetText(GetS(6140))
  local y = 0
  local frameTitle = getglobal("DTOptionMusicFrameTitleFrameName")
  if self.define.boxType == 0 then
    local RuleModeNameId = {
      752,
      753,
      9005
    }
    frameTitle:SetText(GetS(750))
    for i = 1, 10 do
      local optionObj = getglobal("DTOptionMusicFrameBox" .. i)
      if i <= #RuleModeNameId then
        optionObj:Show()
        optionObj:SetPoint("top", "DTOptionMusicFrameBoxPlane", "top", 0, y)
        y = y + 58
        local curOpId = 0
        local val = 0
        local ruleId = 25
        local desc = getglobal("DTOptionMusicFrameBox" .. i .. "Desc")
        desc:SetText(GetS(RuleModeNameId[i]))
      else
        optionObj:Hide()
      end
    end
  elseif self.define.boxType == 1 then
    frameTitle:SetText(GetS(6198))
    for i = 1, 10 do
      local optionObj = getglobal("DTOptionMusicFrameBox" .. i)
      if i <= #self.define.musicList then
        optionObj:Show()
        optionObj:SetPoint("top", "DTOptionMusicFrameBoxPlane", "top", 0, y)
        y = y + 58
        local curOpId = 0
        local val = 0
        local ruleId = 25
        local desc = getglobal("DTOptionMusicFrameBox" .. i .. "Desc")
        local gameRuleDef = DefMgr:getGameRuleDef(ruleId)
        if gameRuleDef then
          curOpId, val = CurWorld:getRuleOptionID(ruleId, curOpId, val)
          local optionDef = DefMgr:getRuleOptionDef(gameRuleDef.OptionID[i - 1])
          if optionDef then
            desc:SetText(optionDef.DefaultDesc)
          end
        end
      else
        optionObj:Hide()
      end
    end
  elseif self.define.boxType == 2 then
    frameTitle:SetText(GetS(34158))
    for i = 1, 10 do
      local optionObj = getglobal("DTOptionMusicFrameBox" .. i)
      if i <= 4 then
        optionObj:Show()
        optionObj:SetPoint("top", "DTOptionMusicFrameBoxPlane", "top", 0, y)
        y = y + 58
        local desc = getglobal("DTOptionMusicFrameBox" .. i .. "Desc")
        desc:SetText(self.define.TeamModeNameId[i])
      else
        optionObj:Hide()
      end
    end
  end
  local planeObj = getglobal("DTOptionMusicFrameBoxPlane")
  local totalHight = 0
  local totalWidth = planeObj:GetWidth()
  if 349 <= y then
    totalHight = y
  else
    totalHight = 349
  end
  planeObj:SetSize(totalWidth, totalHight)
end

function DevToolsCtrl:OptionMusicCloseBtnClicked()
  getglobal("DTOptionMusicFrame"):Hide()
end

function DevToolsCtrl:OptionMusicClicked()
  local indexId = this:GetClientID()
  if self.define.boxType == 0 then
    CurWorld:resetGameRuleOptions(indexId)
    GetInst("UIManager"):GetCtrl("BasicSetting"):Refresh()
  elseif self.define.boxType == 1 then
    local indexId = this:GetClientID()
    local ruleId = 25
    local curOpId = self.define.musicList[indexId]
    CurWorld:setGameRule(ruleId, curOpId, 0)
    self:SetMusicBtnName()
  else
    local assignModeId = {
      TEAM_ASSIGN_BYORDER,
      TEAM_ASSIGN_RANDOM,
      TEAM_ASSIGN_NOALLOC,
      TEAM_ASSIGN_BYFREE
    }
    GetInst("UIManager"):GetCtrl("BasicSetting"):setTeamAssignMode(assignModeId[indexId])
    getglobal("MapRuleTeamEditSelectTeamDistributeEditBtText"):SetText(self.define.TeamModeNameId[indexId])
  end
  getglobal("DTOptionMusicFrame"):Hide()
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

function DevToolsCtrl:DebugBtnClick()
  local bopen = not ScriptSupportDebug:getDebugOnOff()
  ScriptSupportDebug:setDebugOnOff(bopen)
  local debugBtn_Point = getglobal("DevToolsDETriggerDebugFrameDebugBtnPoint")
  local debugBtn_BkgOff = getglobal("DevToolsDETriggerDebugFrameDebugBtnBkgOff")
  local debugBtn_Bkg = getglobal("DevToolsDETriggerDebugFrameDebugBtnBkg")
  if bopen then
    debugBtn_Point:SetPoint("right", "DevToolsDETriggerDebugFrameDebugBtn", "right", 0, 0)
    debugBtn_BkgOff:Hide()
    debugBtn_Bkg:Show()
  else
    debugBtn_Point:SetPoint("left", "DevToolsDETriggerDebugFrameDebugBtn", "left", 0, 0)
    debugBtn_BkgOff:Show()
    debugBtn_Bkg:Hide()
  end
  local btState = 0
  if bopen then
    btState = 1
  end
  standReportEvent("5001", "DEVELOPER_TOOLS_CONTAINER", "TestButton", "click", {
    cid = tostring(G_GetFromMapid()),
    button_state = tostring(btState)
  })
end

function DevToolsCtrl:DebugInfoBtnClick()
  if CurWorld and CurWorld.getOWID then
    standReportEvent("5001", "DEVELOPER_TOOLS_CONTAINER", "DebugInterfaceButton", "click", {
      cid = tostring(G_GetFromMapid())
    })
    local param = {}
    param.owid = CurWorld:getOWID()
    GetInst("UIManager"):Open("DeveloperRuntimeInfo", param)
  end
end

function DevToolsCtrl:OpenCreatorWiki()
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
  self:SelectLeftTab(self.define.oldSelectIndex)
  self.model:SetLeftTabBtnsIndex(self.define.oldSelectIndex)
end
