local SettingItemTeam = ClassEx("SettingItemTeam", ClassList.SettingItemBase)

function SettingItemTeam:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.config = param.config
    self.param = param.param
  end
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
  end
  self:Refresh()
end

function SettingItemTeam:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.bg = self.root:getChild("bg")
    self.widgets.title = self.root:getChild("title")
    self.widgets.list = self.root:getChild("list")
    self.widgets.addBtn = self.root:getChild("buttonAdd")
    self.widgets.operBtn = self.root:getChild("buttonOper")
    self.manager = false
    self.clickhandler = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_ClickItem, function(obj, context)
      if self.OnItemClick then
        self:OnItemClick(obj, context)
      end
    end)
    self.renderhandler = GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
      if self.OnItemRenderer then
        self:OnItemRenderer(comp, idx, obj)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.addBtn, UIEventType_Click, function()
      self:OnAddTeam()
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.operBtn, UIEventType_Click, function()
      self:OnToggleManager()
    end)
  end
end

function SettingItemTeam:Refresh(bAnimate)
  if self.config then
    self.widgets.list:removeChildren()
    if self.config and self.config.getValue then
      self.m_curData = self.config:getValue()
      if self.m_curData and type(self.m_curData) == "table" then
        local num = #self.m_curData
        self.widgets.list:setNumItems(num)
        local height = num * (80 + self.widgets.list:getLineGap())
        self.widgets.list:setHeight(height)
        if self.parent and self.parent.ResetListHeight then
          self.parent:ResetListHeight(bAnimate)
        end
        if num >= self.config.maxValue then
          self.widgets.addBtn:setTouchable(false)
          self.widgets.addBtn:setAlpha(0.5)
        else
          self.widgets.addBtn:setTouchable(true)
          self.widgets.addBtn:setAlpha(1)
        end
        if 0 < num then
          self.widgets.operBtn:setTouchable(true)
          self.widgets.operBtn:setAlpha(1)
        else
          self.widgets.operBtn:setTouchable(false)
          self.widgets.operBtn:setSelected(false)
          self.widgets.operBtn:setAlpha(0.5)
          self.manager = false
        end
      end
    end
    local num = #self.m_curData
    local tx = self.config.text or ""
    tx = tx .. "  " .. tostring(num) .. "/" .. self.config.maxValue
    self.widgets.title:setText(tx)
  end
end

function SettingItemTeam:OnItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    item:setCustomData(idx)
    self:RefreshItem(item, self.m_curData[idx], idx)
  end
end

function SettingItemTeam:RefreshItem(item, config, index, bmove)
  if item and config then
    local bg = item:getChild("bg")
    if self.widgets.bg and bg then
      local color = self.widgets.bg:getColor()
      bg:setColor({
        r = color.r - 9,
        g = color.g - 9,
        b = color.b - 9
      })
    end
    local controller = item:getController("c1")
    if controller then
      if self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankEnable then
        controller:setSelectedIndex(0)
      else
        controller:setSelectedIndex(2)
      end
    end
    local controller = item:getController("c2")
    if controller then
      local isSelected = self.widgets.operBtn:isSelected()
      if isSelected then
        if self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankEnable then
          controller:setSelectedIndex(2)
        else
          controller:setSelectedIndex(1)
        end
      else
        controller:setSelectedIndex(0)
      end
    end
    local title = item:getChild("title")
    if title and config.name then
      local nameText = DefMgr:filterString(config.name, false)
      title:setText(nameText)
    end
    local icon = item:getChild("icon")
    if icon then
      icon:setURL("ui://ugc_common/image/icon_circle")
      if config.ix and self.config.teamColor and self.config.teamColor[config.ix] then
        icon:setColor(self.config.teamColor[config.ix])
      end
    end
    local turnBtn = item:getChild("turnBtn")
    if turnBtn and config.num then
      turnBtn:setTitle(GetS(28807, config.num))
      local title = turnBtn:getChild("title")
      if title then
        local pos = title:getPosition()
        title:setPosition(pos.x - 18, pos.y)
      end
      if turnBtn.listenerKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(turnBtn, turnBtn.listenerKey)
        turnBtn.listenerKey = nil
      end
      turnBtn.listenerKey = GetInst("MiniUIEventDispatcher"):addEventListener(turnBtn, UIEventType_Click, function(obj, context)
        self:OnItemClick(obj, context)
      end)
    else
      turnBtn:setTitle("")
    end
    local deleteBtn = item:getChild("btnDelete")
    if deleteBtn then
      if deleteBtn.listenerKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(deleteBtn, deleteBtn.listenerKey)
        deleteBtn.listenerKey = nil
      end
      deleteBtn.listenerKey = GetInst("MiniUIEventDispatcher"):addEventListener(deleteBtn, UIEventType_Click, function(obj, context)
        self:OnItemDelete(item)
      end)
    end
    if bmove then
      return
    end
    local btnMove = item:getChild("MoveBtn")
    if item.btnTouchBeginKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(btnMove, item.btnTouchBeginKey)
      item.btnTouchBeginKey = nil
    end
    item.btnTouchBeginKey = GetInst("MiniUIEventDispatcher"):addEventListener(btnMove, UIEventType_TouchBegin, function(obj, context)
      self.start_pos = context:getInput():getPosition()
      context:captureTouch()
      self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_ListTouchable, false)
      self.everyItemPos = {}
      local children = self.widgets.list:getChildren()
      for i = 1, #children do
        local childItem = self.widgets.list:getChildAt(i - 1)
        self.everyItemPos[i] = childItem:getPosition()
      end
      self.moveStartIndex = index
      self.beginPosition = item:getPosition()
      self.moveItem = self.widgets.list:addItemFromPool()
      self:RefreshItem(self.moveItem, config, index, true)
      self.moveItem:setPosition(self.beginPosition.x, self.beginPosition.y)
    end)
    if item.btnTouchMoveKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(btnMove, item.btnTouchMoveKey)
      item.btnTouchMoveKey = nil
    end
    item.btnTouchMoveKey = GetInst("MiniUIEventDispatcher"):addEventListener(btnMove, UIEventType_TouchMove, function(obj, context)
      item:setAlpha(0)
      self.cur_pos = context:getInput():getPosition()
      local chaY = self.cur_pos.y - self.start_pos.y
      local orignPosY = self.moveItem:getPosition().y
      local finalPosY = self.beginPosition.y + chaY
      local posY = self.beginPosition.y + chaY
      if 0 > self.beginPosition.y + chaY then
        posY = 0
      end
      if self.beginPosition.y + chaY + self.moveItem:getHeight() > self.widgets.list:getHeight() then
        posY = self.widgets.list:getHeight() - self.moveItem:getHeight()
      end
      self.moveItem:setPosition(self.beginPosition.x, posY)
      for i = 1, #self.everyItemPos do
        local pos = self.everyItemPos[i]
        if orignPosY < pos.y and finalPosY >= pos.y then
          if i > self.moveStartIndex and 1 < i then
            local childItem = self.widgets.list:getChildAt(i - 1)
            local pos = self.everyItemPos[i - 1]
            childItem:setPosition(pos.x, pos.y)
          elseif 1 < i then
            local childItem = self.widgets.list:getChildAt(i - 2)
            local pos = self.everyItemPos[i - 1]
            childItem:setPosition(pos.x, pos.y)
          end
          self.moveEndIndex = i
          break
        elseif orignPosY > pos.y and finalPosY <= pos.y and i < #self.everyItemPos then
          if i < self.moveStartIndex then
            local childItem = self.widgets.list:getChildAt(i - 1)
            local pos = self.everyItemPos[i + 1]
            childItem:setPosition(pos.x, pos.y)
          else
            local childItem = self.widgets.list:getChildAt(i)
            local pos = self.everyItemPos[i + 1]
            childItem:setPosition(pos.x, pos.y)
          end
          self.moveEndIndex = i
          break
        end
      end
    end)
    if item.btnTouchEndKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(btnMove, item.btnTouchEndKey)
      item.btnTouchEndKey = nil
    end
    item.btnTouchEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(btnMove, UIEventType_TouchEnd, function(obj, context)
      if self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankEnable and self.moveEndIndex then
        local curdata = self.m_curData
        local startIndex = self.moveStartIndex
        local endIndex = self.moveEndIndex
        if curdata and startIndex < endIndex then
          for i = 1, #curdata do
            local data = curdata[i]
            if endIndex >= data.ix and startIndex <= data.ix then
              if data.ix == startIndex then
                data.ix = endIndex
              else
                data.ix = data.ix - 1
              end
            end
          end
          for i = 1, #curdata do
            self.config:setValue(curdata[i])
          end
        elseif curdata and startIndex > endIndex then
          for i = 1, #curdata do
            local data = curdata[i]
            if endIndex <= data.ix and startIndex >= data.ix then
              if data.ix == startIndex then
                data.ix = endIndex
              else
                data.ix = data.ix + 1
              end
            end
          end
          for i = 1, #curdata do
            self.config:setValue(curdata[i])
          end
        end
      end
      self.moveStartIndex = nil
      self.moveEndIndex = nil
      self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_ListTouchable, true)
      self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_RefreshMain)
    end)
  end
end

function SettingItemTeam:OnItemClick(obj, context)
  if self.manager then
    return
  end
  local item = tolua.cast(context:getData(), "miniui.GObject")
  if item then
    local ix = item:getCustomData()
    if ix and self.msgHandler and self.config then
      local curdata = self.config:getValue()
      local param
      if self.config.ruleid == GameBaseSettingUtils.RuleId.GameTeamEnable then
        param = {
          teamid = curdata[ix].ix
        }
        if not param then
          return
        end
      elseif curdata and curdata[ix] then
        param = {
          ix = curdata[ix].ix
        }
      end
      self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_SwitchToBranch, {
        detailView = self.config.childView,
        param = param
      })
    end
  end
end

function SettingItemTeam:OnAddTeam()
  self.config:addValue()
  if self.config.nextplayer and self.config.nextplayer == 0 then
    ShowGameTipsWithoutFilter(GetS(34228, 0), 3)
  end
  local curdata = self.config:getValue()
  if #curdata >= self.config.maxValue then
    self.widgets.addBtn:setTouchable(false)
    self.widgets.addBtn:setAlpha(0.5)
  end
  if 0 < #curdata then
    self.widgets.operBtn:setTouchable(true)
    self.widgets.operBtn:setAlpha(1)
  end
  self:Refresh()
  self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_RefreshMain)
end

function SettingItemTeam:OnToggleManager()
  if self.widgets.operBtn and self.widgets.list then
    local isSelected = self.widgets.operBtn:isSelected()
    local children = self.widgets.list:getChildren()
    for i, item in ipairs(children) do
      if item then
        local controller = item:getController("c2")
        if isSelected then
          if self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankEnable then
            controller:setSelectedIndex(2)
          else
            controller:setSelectedIndex(1)
          end
        else
          controller:setSelectedIndex(0)
        end
      end
    end
  end
  self.manager = not self.manager
end

function SettingItemTeam:OnItemDelete(item)
  if not item then
    return
  end
  local ix = item:getCustomData()
  local curdata = self.config:getValue()
  local cfg = curdata[ix]
  if not cfg or not cfg.ix then
    return
  end
  local param = {}
  table.insert(param, {
    ix = cfg.ix,
    value = false
  })
  if self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankEnable then
    self.config:removeValue(param)
  else
    self.config:setValue(param)
  end
  if #curdata < self.config.maxValue then
    self.widgets.addBtn:setTouchable(true)
    self.widgets.addBtn:setAlpha(1)
  end
  if #curdata == 0 then
    self.widgets.operBtn:setTouchable(false)
    self.widgets.operBtn:setSelected(false)
    self.widgets.operBtn:setAlpha(0.5)
    self.manager = false
  end
  self:Refresh(true)
  self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_RefreshMain)
end
