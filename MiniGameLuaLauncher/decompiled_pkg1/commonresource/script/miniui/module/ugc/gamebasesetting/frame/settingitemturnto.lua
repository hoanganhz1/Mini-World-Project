local SettingItemTurnTo = ClassEx("SettingItemTurnTo", ClassList.SettingItemBase)

function SettingItemTurnTo:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
  end
  self:Refresh()
end

function SettingItemTurnTo:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.turnBtn = self.root:getChild("turnBtn")
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.turnBtn, UIEventType_click, function(obj, context)
      self:OnTurnTo()
    end)
    if self.widgets.turnBtn then
      self.widgets.arrow = self.widgets.turnBtn:getChild("arrow")
    end
  end
end

function SettingItemTurnTo:Refresh()
  if self.root and self.config then
    if self.widgets.title then
      self.widgets.title:setText(self.config.text or "")
    end
    if self.widgets.turnBtn then
      self.widgets.turnBtn:setTitle(self.config.editText or "")
    end
    if self.widgets.arrow then
      if self.config.editText and self.config.editText ~= "" then
        self.widgets.arrow:setVisible(false)
      else
        self.widgets.arrow:setVisible(true)
      end
    end
    if self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerAttrModelSet then
      local curvalue = self.config:getValue(self.param.teamid)
      local icon = self.root:getChild("icon")
      if icon and curvalue.value ~= "" then
        GetInst("UGCCommon"):RefItemIcon(icon, 12, curvalue.value)
      end
      local titlestr = GetInst("VisualCodeDataManager"):GetResoureName(12, curvalue.value)
      if titlestr ~= "" then
        self.widgets.title:setText(titlestr or self.config.text)
      end
    end
    local controller1 = self.root:getController("c1")
    if controller1 then
      controller1:setSelectedIndex(0)
    end
    local controller2 = self.root:getController("c2")
    if controller2 then
      controller2:setSelectedIndex(0)
    end
  end
end

function SettingItemTurnTo:OnTurnTo()
  if self.config then
    if self.config.childView and self.msgHandler then
      if self.config.id == "GamelevelEdit" then
        self.config.recordValue()
      end
      self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_SwitchToBranch, {
        detailView = self.config.childView,
        param = {
          teamid = self.param.teamid,
          idx = self.idx
        }
      })
    elseif not self.config.viewId or self.config.viewId == "ResourceMainFrame" then
    elseif self.config.viewId == "PlayerModelSelector" then
      local function OnOkBtnClick(strModelID, curScale)
        self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_MainVisible, true)
        
        if strModelID ~= "" then
          local param = {}
          param.value = strModelID
          param.scale = curScale or 1
          local teamid = -1
          if type(self.param) == "table" then
            teamid = self.param.teamid or -1
          else
            teamid = self.param
          end
          self.config:setValue(param, teamid)
          self:Refresh()
        end
      end
      
      local openparam = {}
      openparam.OnOkBtnClick = OnOkBtnClick
      openparam.curScale = 1
      openparam.changemgr = 1
      GetInst("UIManager"):Open("PlayerModelSelector", openparam)
      self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_MainVisible, false)
    end
  end
end
