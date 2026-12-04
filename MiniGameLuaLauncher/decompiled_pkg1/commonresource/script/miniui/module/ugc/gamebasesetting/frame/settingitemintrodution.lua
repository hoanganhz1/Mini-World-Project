local SettingItemIntrodution = ClassEx("SettingItemIntrodution", ClassList.SettingItemBase)

function SettingItemIntrodution:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
  end
  self.m_curData = {}
  self.maxItem = 4
  self:Refresh()
end

function SettingItemIntrodution:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.list = self.root:getChild("list")
    self.widgets.buttonAdd = self.root:getChild("buttonAdd")
    self.widgets.buttonOper = self.root:getChild("buttonOper")
    self.evKeyBtnAddDown = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonAdd, UIEventType_click, function(obj, context)
      self:OnBtnAddDown()
    end)
    self.evKeyBtnOperDown = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonOper, UIEventType_click, function(obj, context)
      self:OnBtnOperDown()
    end)
    self.renderhandler = GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
      if self.OnItemRenderer then
        self:OnItemRenderer(comp, idx, obj)
      end
    end)
    self.listPos = self.widgets.list:getPosition()
  end
end

function SettingItemIntrodution:Refresh()
  if self.config then
    self.widgets.list:removeChildren()
    self.m_curData = self.config:getValue()
    self.maxItem = self.config:getMaxSize()
    local num = #self.m_curData
    if num >= self.maxItem and self.config.ruleid == GameBaseSettingUtils.RuleId.Introduction then
      self.widgets.buttonAdd:setTouchable(false)
      self.widgets.buttonAdd:setAlpha(0.5)
    else
      self.widgets.buttonAdd:setTouchable(true)
      self.widgets.buttonAdd:setAlpha(1)
    end
    if num == 0 then
      self.widgets.buttonOper:setSelected(false)
      self.widgets.buttonOper:setTouchable(false)
      self.widgets.buttonOper:setAlpha(0.5)
    else
      self.widgets.buttonOper:setTouchable(true)
      self.widgets.buttonOper:setAlpha(1)
    end
    self:RefreshTitle()
    self.widgets.list:setNumItems(num)
    local height = 0
    if num == 0 then
      self.widgets.list:setPosition(self.listPos.x, self.listPos.y - 24)
    else
      self.widgets.list:setPosition(self.listPos.x, self.listPos.y)
      height = num * 80 + (num - 1) * self.widgets.list:getLineGap()
    end
    self.widgets.list:setHeight(height)
    if self.parent and self.parent.ResetListHeight then
      self.parent:ResetListHeight(false)
    end
  end
end

function SettingItemIntrodution:OnItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    self:RefreshItem(item, self.m_curData[idx], idx)
  end
end

function SettingItemIntrodution:RefreshItem(item, config, index, bmove)
  local icon = item:getChild("icon")
  local idxText = item:getChild("index")
  local introText = item:getChild("introText")
  local btnMove = item:getChild("btnMove")
  local btnDelete = item:getChild("btnDelete")
  local btnTurnTo = item:getChild("btnTurnTo")
  if btnDelete then
    if btnDelete.listenerKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(btnDelete, btnDelete.listenerKey)
      btnDelete.listenerKey = nil
    end
    btnDelete.listenerKey = GetInst("MiniUIEventDispatcher"):addEventListener(btnDelete, UIEventType_TouchBegin, function(obj, context)
      context:stopPropagation()
      self:OnItemRemove(item)
    end)
  end
  if self.config.ruleid == GameBaseSettingUtils.RuleId.Introduction then
    local isSelected = self.widgets.buttonOper:isSelected()
    local controller = item:getController("c1")
    if controller then
      controller:setSelectedIndex(isSelected and 1 or 0)
    end
    controller = item:getController("c2")
    if config.enableimg and config.enabletxt then
      controller:setSelectedIndex(0)
    elseif config.enableimg then
      controller:setSelectedIndex(2)
    elseif config.enabletxt then
      controller:setSelectedIndex(1)
    end
    if icon then
      local picPath = SnapshotForGame:getSnapshotPath(config.imgix)
      if picPath and picPath ~= "" and gFunc_isStdioFileExist(picPath) then
        icon:setURL(picPath)
      else
        icon:setURL("ui://ugc_common/image/icon_default")
      end
    end
    if introText and config.txt then
      self:OnSetIntroText(introText, config.txt)
    end
    if idxText then
      idxText:setText(tostring(index))
    end
  end
  if bmove then
    return
  end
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
    if self.config.ruleid == GameBaseSettingUtils.RuleId.Introduction and self.moveEndIndex then
      local curdata = self.m_curData
      local startIndex = self.moveStartIndex - 1
      local endIndex = self.moveEndIndex - 1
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
  if item.btnDeleteKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnDelete, item.btnDeleteKey)
    item.btnDeleteKey = nil
  end
  item.btnDeleteKey = GetInst("MiniUIEventDispatcher"):addEventListener(btnDelete, UIEventType_Click, function(obj, context)
    context:stopPropagation()
    self:OnItemRemove(item, index)
  end)
  if item.btnTurnToKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnTurnTo, item.btnTurnToKey)
    item.btnTurnToKey = nil
  end
  item.btnTurnToKey = GetInst("MiniUIEventDispatcher"):addEventListener(btnTurnTo, UIEventType_Click, function(obj, context)
    self:OnItemClick(index)
  end)
end

function SettingItemIntrodution:OnBtnOperDown()
  if self.widgets.buttonOper and self.widgets.list then
    local isSelected = self.widgets.buttonOper:isSelected()
    local children = self.widgets.list:getChildren()
    for i, item in ipairs(children) do
      if item then
        local controller = item:getController("c1")
        if controller then
          controller:setSelectedIndex(isSelected and 1 or 0)
        end
      end
    end
  end
end

function SettingItemIntrodution:OnBtnAddDown()
  if self.msgHandler and self.config and self.config.childView then
    local curdata = self.config:getValue()
    local param
    if self.config.ruleid == GameBaseSettingUtils.RuleId.Introduction then
      if #curdata < self.maxItem then
        param = {
          ix = -1,
          enableimg = true,
          imgix = -1,
          enabletxt = true,
          txt = ""
        }
        self.config:setValue(param)
        param.ix = #curdata
        param.imgix = self:getFirstValidImgIx(curdata)
        self.config:setValue(param)
      else
        self.widgets.buttonAdd:setTouchable(false)
        self.widgets.buttonAdd:setAlpha(0.5)
        return
      end
    end
    self:Refresh()
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_SwitchToBranch, {
      detailView = self.config.childView,
      param = param
    })
  end
end

function SettingItemIntrodution:OnItemClick(index)
  if self.msgHandler and self.config then
    local curdata = self.config:getValue()
    local param
    if self.config.ruleid == GameBaseSettingUtils.RuleId.Introduction then
      param = curdata[index]
      if not param then
        return
      end
    end
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_SwitchToBranch, {
      detailView = self.config.childView,
      param = param
    })
  end
end

function SettingItemIntrodution:OnItemRemove(item, index)
  if item then
    local cfg = self.m_curData[index]
    if cfg then
      if self.config.removeValue then
        self.config:removeValue(cfg)
      end
      self:Refresh()
    end
  end
end

function SettingItemIntrodution:getFirstValidImgIx(dataList)
  local imgIdxUsedList = {}
  for index = 1, #dataList do
    local imgIdx = dataList[index].imgix
    if 0 < imgIdx then
      imgIdxUsedList[imgIdx] = true
    end
  end
  local validIdx = -1
  for index = 1, self.maxItem do
    if not imgIdxUsedList[index] then
      validIdx = index
      break
    end
  end
  return validIdx
end

function SettingItemIntrodution:RefreshTitle()
  if self.widgets.title and type(self.m_curData) == "table" then
    local text = self.config.text .. "  " .. tostring(#self.m_curData) .. "/" .. tostring(self.maxItem)
    text = DefMgr:filterString(text, false)
    self.widgets.title:setText(text)
  end
end

function SettingItemIntrodution:OnRemove()
  if self.evKeyBtnAddDown then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.buttonAdd, self.evKeyBtnAddDown)
    self.evKeyBtnAddDown = nil
  end
  if self.evKeyBtnOperDown then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.buttonOper, self.evKeyBtnOperDown)
    self.evKeyBtnOperDown = nil
  end
end

function SettingItemIntrodution:OnSetIntroText(textUI, newText)
  if not textUI then
    return
  end
  if newText then
    local text = GetInst("UGCCommon"):ClampString(newText, 25, 1)
    if #newText > #text then
      text = text .. "..."
    end
    textUI:setText(text)
  end
end
