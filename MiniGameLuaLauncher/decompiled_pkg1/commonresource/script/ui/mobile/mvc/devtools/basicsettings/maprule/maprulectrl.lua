local MapRuleCtrl = Class("MapRuleCtrl", ClassList.UIBaseCtrl)

function MapRuleCtrl:Create(param)
  return ClassList.MapRuleCtrl.new(param)
end

function MapRuleCtrl:Init(param)
  self.mainCtrl = GetInst("UIManager"):GetCtrl("BasicSetting")
  self.define.gallery = {
    {},
    {
      pname = "MapRuleTarget",
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6157),
        widgetName = "MapRuleTargetTitle1",
        pname = "MapRuleTarget",
        id = 1
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = 14,
        name = GetS(6158),
        widgetName = "MapRuleTargetSwitch1",
        pname = "MapRuleTarget",
        id = 2,
        curState = true,
        OnInit = function(self, ctrl)
          local option = ctrl:getRuleOptionID(self.ruleId)
          self.curState = option ~= 2 and option ~= 33
          self.CallBack(self)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, value and 1 or 2)
          self.CallBack(self)
        end,
        relativeIds = {3, 4},
        CallBack = function(widget)
          if widget.curState == true then
            BasicSetting_ShowRelativeFrame(self.define.gallery[2], widget.relativeIds)
          else
            BasicSetting_CloseRelativeFrame(self.define.gallery[2], widget.relativeIds)
          end
          BasicSetting_UpdateFrame(self.define.gallery[2])
        end
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = 14,
        optionId = 37,
        name = GetS(6159),
        minValue = 1,
        maxValue = 60,
        widgetName = "MapRuleTargetSlider1",
        pname = "MapRuleTarget",
        id = 3,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.optionChoice,
        ruleId = 22,
        name = GetS(6160),
        optionId = 8,
        optionIds = {
          75,
          76,
          77
        },
        optionNames = {
          GetS(6161),
          GetS(6162),
          GetS(6163)
        },
        widgetName = "MapRuleTargetOptionChoice1",
        pname = "MapRuleTarget",
        id = 4,
        curIndex = 1,
        OnInit = function(self, ctrl)
          self.curIndex = ctrl:getRuleOptionIndex(self.ruleId, self.optionIds)
        end,
        OnChanged = function(self, ctrl, selIndx)
          self.curIndex = selIndx
          ctrl:setRuleOptionIndex(self.ruleId, self.optionIds, selIndx)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6164),
        widgetName = "MapRuleTargetTitle2",
        pname = "MapRuleTarget",
        id = 5
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = 16,
        optionId = 8,
        name = GetS(6165),
        minValue = 0,
        maxValue = 99,
        widgetName = "MapRuleTargetSlider2",
        pname = "MapRuleTarget",
        id = 6,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = 17,
        optionId = 8,
        name = GetS(6166),
        minValue = 0,
        maxValue = 99,
        widgetName = "MapRuleTargetSlider3",
        pname = "MapRuleTarget",
        id = 7,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = 18,
        optionId = 8,
        name = GetS(6167),
        minValue = 0,
        maxValue = 99,
        widgetName = "MapRuleTargetSlider4",
        pname = "MapRuleTarget",
        id = 8,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = 33,
        optionId = 8,
        name = GetS(21582),
        minValue = 0,
        maxValue = 99,
        widgetName = "MapRuleTargetSlider5",
        pname = "MapRuleTarget",
        id = 9,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6168),
        widgetName = "MapRuleTargetTitle3",
        pname = "MapRuleTarget",
        id = 10
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = 15,
        name = GetS(6169),
        widgetName = "MapRuleTargetSwitch2",
        pname = "MapRuleTarget",
        id = 11,
        curState = true,
        OnInit = function(self, ctrl)
          local option = ctrl:getRuleOptionID(self.ruleId)
          self.curState = option ~= 2 and option ~= 61
          self.CallBack(self)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, value and 1 or 2)
          self.CallBack(self)
        end,
        relativeIds = {12},
        CallBack = function(widget)
          if widget.curState == true then
            BasicSetting_ShowRelativeFrame(self.define.gallery[2], widget.relativeIds)
          else
            BasicSetting_CloseRelativeFrame(self.define.gallery[2], widget.relativeIds)
          end
          BasicSetting_UpdateFrame(self.define.gallery[2])
        end
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = 15,
        optionId = 8,
        name = GetS(6170),
        minValue = 1,
        maxValue = 999,
        widgetName = "MapRuleTargetSlider6",
        pname = "MapRuleTarget",
        id = 12,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(1346),
        widgetName = "MapRuleTargetTitle4",
        pname = "MapRuleTarget",
        id = 13
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = 43,
        name = GetS(1346),
        widgetName = "MapRuleTargetSwitch4",
        pname = "MapRuleTarget",
        id = 14,
        curState = true,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, value and 1 or 2)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = 44,
        optionId = 8,
        name = GetS(1347),
        minValue = 1,
        maxValue = 100,
        widgetName = "MapRuleTargetSlider7",
        pname = "MapRuleTarget",
        id = 15,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(8004),
        widgetName = "MapRuleTargetTitle5",
        pname = "MapRuleTarget",
        id = 16
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = 35,
        name = GetS(8000),
        widgetName = "MapRuleTargetSwitch5",
        pname = "MapRuleTarget",
        id = 17,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getRuleOptionVal(self.ruleId) == 1
          self.CallBack(self)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, value and 1 or 2)
          self.CallBack(self)
        end,
        relativeIds = {18, 19},
        CallBack = function(widget)
          if widget.curState == true then
            BasicSetting_ShowRelativeFrame(self.define.gallery[2], widget.relativeIds)
          else
            BasicSetting_CloseRelativeFrame(self.define.gallery[2], widget.relativeIds)
          end
          if widget.curState == false and CurWorld then
            CurWorld:clearGmaeMakerEventScripts()
          end
          BasicSetting_UpdateFrame(self.define.gallery[2])
        end
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = 36,
        optionId = 8,
        name = GetS(8001),
        minValue = 1,
        maxValue = 100,
        widgetName = "MapRuleTargetSlider8",
        pname = "MapRuleTarget",
        id = 18,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
          getglobal("MapRuleTargetSlider8BarRightTxt"):SetText(value .. GetS(8005))
        end
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = 37,
        optionId = 8,
        name = GetS(8002),
        minValue = 1,
        maxValue = 600,
        widgetName = "MapRuleTargetSlider9",
        pname = "MapRuleTarget",
        id = 19,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
          getglobal("MapRuleTargetSlider9BarRightTxt"):SetText(value .. GetS(559))
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6172),
        widgetName = "MapRuleTargetTitle6",
        pname = "MapRuleTarget",
        id = 20
      },
      {
        templateType = BasicSettingTemType.templateType.optionChoice,
        ruleId = 23,
        name = GetS(34634),
        optionNames = {
          GetS(34635),
          GetS(34636)
        },
        id = 21,
        widgetName = "MapRuleTargetChoice",
        curIndex = 1,
        OnInit = function(self, ctrl)
          self.curIndex = ctrl:getRuleOptionVal(self.ruleId) == 1 and 1 or 2
        end,
        OnChanged = function(self, ctrl, selIndx)
          self.curIndex = selIndx
          ctrl:setRuleOptionVal(self.ruleId, selIndx)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = 48,
        name = "#L" .. GetS(34601),
        widgetName = "MapRuleTargetSwitch6",
        pname = "MapRuleTarget",
        id = 22,
        curState = true,
        tips = GetS(34637),
        OnInit = function(self, ctrl)
          self.curState = ctrl:getRuleOptionVal(self.ruleId) == 1
          self.CallBack(self)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, value and 1 or 2)
          self.CallBack(self)
          BasicSettingArchiveState = true
        end,
        relativeIds = {23},
        CallBack = function(widget)
          if widget.curState == true then
            BasicSetting_ShowRelativeFrame(self.define.gallery[2], widget.relativeIds)
          else
            BasicSetting_CloseRelativeFrame(self.define.gallery[2], widget.relativeIds)
          end
          BasicSetting_UpdateFrame(self.define.gallery[2])
        end
      },
      {
        templateType = BasicSettingTemType.templateType.setBtn,
        name = GetS(34602),
        widgetName = "MapRuleTargetSetBtn1",
        pname = "MapRuleTarget",
        id = 23
      }
    },
    {},
    {}
  }
  self:ShowCloudMapSwitchUI()
end

function MapRuleCtrl:Start()
end

function MapRuleCtrl:Refresh()
  self.view:Init()
end

function MapRuleCtrl:OnHandleUI(templateType, widgetIndex, curValue)
  local childIdx = self.model:GetIncomingParam().tabChildIndex
  if not childIdx then
    return
  end
  local gallery = self.define.gallery[childIdx]
  if not gallery or #gallery == 0 then
    return
  end
  local content = gallery[widgetIndex]
  if not content then
    return
  end
  if content.OnChanged then
    if content.templateType == BasicSettingTemType.templateType.switch then
      curValue = curValue == 1 and true or false
    end
    content.OnChanged(content, self.mainCtrl, curValue)
  end
  if content.OnLinkBtnClick then
    if content.templateType == BasicSettingTemType.templateType.switch then
      curValue = curValue == 1 and true or false
    end
    content.OnLinkBtnClick(content, self.mainCtrl)
  end
end

function MapRuleCtrl:ShowCloudMapSwitchUI()
  if not check_apiid_ver_conditions(ns_version.isCloud_map, false) then
    return
  end
  local switchUI = {
    templateType = BasicSettingTemType.templateType.optionChoice,
    ruleId = 51,
    name = GetS(301122),
    optionNames = {
      GetS(301124),
      GetS(301123)
    },
    optionDescs = {
      GetS(301126),
      GetS(301125)
    },
    widgetName = "MapRuleTargetChoice7",
    pname = "MapRuleTarget",
    descWidgetName = "MapRuleTargetChoice7Desc",
    id = 24,
    curIndex = 1,
    OnInit = function(self, ctrl)
      if self.configData then
        self:configData()
      end
      local value = 2
      local wid = G_GetFromMapid()
      if CSOWorldMgr and wid then
        value = CSOWorldMgr:GetWDescExtValue(wid, "cloudMapSwitch")
      end
      if value == 1 then
        self.curIndex = 2
      else
        self.curIndex = 1
      end
      ctrl:setRuleOptionVal(self.ruleId, self.curIndex)
      local descWidgetContent = getglobal(self.descWidgetName .. "Content")
      if descWidgetContent and self.optionDescs[self.curIndex] then
        descWidgetContent:SetText(self.optionDescs[self.curIndex], 74, 76, 73)
      end
      local tickTexture = getglobal(self.widgetName .. "Btn" .. tostring(self.curIndex) .. "Tick")
      if self.checkIsUpdate and self:checkIsUpdate() then
        BasicSetting_SetTickStateGray(self.widgetName, self.curIndex, true)
      else
        BasicSetting_SetTickStateGray(self.widgetName, self.curIndex, false)
      end
    end,
    OnChanged = function(self, ctrl, selIndx)
      if self.checkIsUpdate and self:checkIsUpdate() then
        BasicSetting_SetTickState(self.widgetName, self.curIndex)
        BasicSetting_SetTickStateGray(self.widgetName, self.curIndex, true)
        ShowGameTips(GetS(301128))
        return
      end
      self.curIndex = selIndx
      ctrl:setRuleOptionVal(self.ruleId, selIndx)
      local value = 2
      if self.curIndex == 2 then
        value = 1
      end
      local wid = G_GetFromMapid()
      if CSOWorldMgr and wid then
        if not CSOWorldMgr:findWDescExt(wid) then
          CSOWorldMgr:loadDescExt(wid)
        end
        CSOWorldMgr:UpdateWDescExt(wid, "cloudMapSwitch", value)
      end
      local descWidgetContent = getglobal(self.descWidgetName .. "Content")
      if descWidgetContent and self.optionDescs[self.curIndex] then
        descWidgetContent:SetText(self.optionDescs[self.curIndex])
      end
      local SelfCtrl = GetInst("UIManager"):GetCtrl("MapRule")
      if SelfCtrl and SelfCtrl.define.gallery[2][25] then
        SelfCtrl.define.gallery[2][25].tips = selIndx == 2 and GetS(301325) or GetS(301326)
        SelfCtrl.define.gallery[2][25]:OnChanged(nil, selIndx == 1)
      end
    end,
    checkIsUpdate = function(self)
      local value = 2
      local wid = G_GetFromMapid()
      if CSOWorldMgr and wid then
        value = CSOWorldMgr:GetWDescExtValue(wid, "cloudMapSwitch_isHadOpenUp")
      end
      if value == 1 then
        return true
      end
      if ClientCurGame:isInGame() then
        local worldInfo = AccountManager:getCurWorldDesc()
        local isCloudInSvr = false
        local cacheSelfMap
        if mapservice and mapservice.selfMapInfoList and mapservice.selfMapInfoList[wid] then
          cacheSelfMap = mapservice.selfMapInfoList[wid]
        elseif mapservice and mapservice.selfRecreationInfoList and mapservice.selfRecreationInfoList[wid] then
          cacheSelfMap = mapservice.selfRecreationInfoList[wid]
        end
        if cacheSelfMap then
          isCloudInSvr = cacheSelfMap.cloud == 1
        end
        if worldInfo and worldInfo.open and worldInfo.open == 1 and isCloudInSvr then
          if CSOWorldMgr and wid then
            if not CSOWorldMgr:findWDescExt(wid) then
              CSOWorldMgr:loadDescExt(wid)
            end
            CSOWorldMgr:UpdateWDescExt(wid, "cloudMapSwitch_isHadOpenUp", 1)
            local valueLocal = CSOWorldMgr:GetWDescExtValue(wid, "cloudMapSwitch")
            if valueLocal and valueLocal == 1 then
            else
              CSOWorldMgr:UpdateWDescExt(wid, "cloudMapSwitch", 1)
            end
          end
          return true
        end
      end
    end,
    configData = function(self)
      self:checkIsUpdate()
    end
  }
  table.insert(self.define.gallery[2], switchUI)
  local siglegame = {
    templateType = BasicSettingTemType.templateType.switch,
    name = GetS(301327),
    widgetName = "MapRuleTargetSingleGame8",
    pname = "MapRuleTarget",
    id = 25,
    curState = true,
    OnInit = function(self, ctrl)
      local wid = G_GetFromMapid()
      if CSOWorldMgr and wid and not CSOWorldMgr:findWDescExt(wid) then
        CSOWorldMgr:loadDescExt(wid)
      end
      local value = CSOWorldMgr:GetWDescExtValue(wid, "singleplay")
      self.curState = value and value == 1
      self.CallBack(self)
    end,
    OnChanged = function(self, ctrl, value)
      self.curState = value
      local wid = G_GetFromMapid()
      if CSOWorldMgr and wid and not CSOWorldMgr:findWDescExt(wid) then
        CSOWorldMgr:loadDescExt(wid)
      end
      local value = self.curState and 1 or 0
      CSOWorldMgr:UpdateWDescExt(wid, "singleplay", value)
      self.CallBack(self)
    end,
    CallBack = function(widget)
      TemplateSwitchBtn_SetState("MapRuleTargetSingleGame8Switch", widget.curState and 1 or 0, true)
      BasicSetting_UpdateFrame(self.define.gallery[2])
    end
  }
  table.insert(self.define.gallery[2], siglegame)
  local descUI = {
    templateType = BasicSettingTemType.templateType.descText,
    ruleId = 52,
    widgetName = "MapRuleTargetChoice7Desc",
    pname = "MapRuleTarget",
    id = 26,
    OnLinkBtnClick = function(self, ctrl)
      open_http_link("https://kfz.mini1.cn/create-center/#/official-news-details/15?openBrowser=3&portrait=2", "posting")
    end
  }
  table.insert(self.define.gallery[2], descUI)
end
