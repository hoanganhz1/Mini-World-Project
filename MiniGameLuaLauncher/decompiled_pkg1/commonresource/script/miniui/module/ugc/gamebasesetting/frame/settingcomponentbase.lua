local SettingComponentBase = ClassEx("SettingComponentBase")

function SettingComponentBase:Init(param)
  self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
  if param then
    self.id = param.id
    self.idx = param.idx
    self.root = param.root
    self.param = param.param
    self.parent = param.parent
    self.config = param.config
    self.navigation = param.navi
    self.deep = param.deep
  end
  if self.root and self.config and self.config.tip then
    local tipBtn = self.root:getChild("questionBtn")
    if tipBtn then
      tipBtn:setVisible(true)
      GetInst("MiniUIEventDispatcher"):addEventListener(tipBtn, UIEventType_click, function(obj, context)
        if self.msgHandler then
          local tipParam = {}
          local basePos = tipBtn:localToGlobal({x = 0, y = 0})
          local pos = {x = 0, y = 0}
          pos.x = tipBtn:getWidth() / 2 + basePos.x
          pos.y = tipBtn:getHeight() / 2 + basePos.y
          tipParam.pos = pos
          local strs = self.config.tip
          strs = self.config.gettip and self.config.gettip() or strs
          tipParam.text = strs
          if self.config.uiType == "SwitchButton" and self.config.tip2 then
            tipParam.text = self.config.tip2
          end
          GetInst("GameBaseSettingUIInterface"):ShowTip(tipBtn, tipParam.text)
        end
      end)
    end
  end
end

function SettingComponentBase:OnRemove()
  self:UnRegisterHeightAnimate()
  self:RemoveComponentList()
end

function SettingComponentBase:RemoveComponentList()
  if self.widgets.list then
    local itemChilds = self.widgets.list:getChildren()
    for i = 1, #itemChilds do
      local item = itemChilds[i]
      if item.script and item.script.OnRemove then
        item.script:OnRemove()
      end
    end
  end
end

function SettingComponentBase:SetComponentId(id)
  self.componentId = id
end

function SettingComponentBase:GetComponentId()
  return self.componentId
end

function SettingComponentBase:RefreshComponentList(list, config, param, navi)
  local height = 0
  if list then
    local childs = {}
    if navi.getChild then
      childs = navi:getChild()
    elseif config.getChild then
      childs = config:getChild()
    elseif navi.child then
      childs = navi.child
    elseif config.child then
      childs = config.child
    end
    local itemChilds = list:getChildren()
    if childs and itemChilds then
      if #childs > #itemChilds then
        for i = 1, #childs do
          local cfg = UGCGetInst("GameBaseSetLoad"):GetRuleCfg(childs[i])
          if cfg.id == "GameExpSlider" then
            param = param or {}
            param.level = i
          end
          if not cfg then
            ShowGameTips("\228\184\186\231\169\186\231\154\132\233\133\141\231\189\174ID\239\188\154" .. childs[i], 3)
          end
          local classType = UGCGetInst("GameBaseSetLoad"):GetClassTypeByUIType(cfg.uiType)
          local item
          if i <= #itemChilds then
            item = itemChilds[i]
          else
            item = self:AddComponent(list, cfg.URL)
          end
          if not item.script then
            self:CreateItemScript(classType, i, item, cfg, param)
          else
            local componentId = self:CreateComponentId(classType, cfg.uiType, i)
            local itemComponentId = item.script:GetComponentId()
            if componentId == itemComponentId then
              item.script:Refresh()
            else
              item.script:OnRemove()
              self:CreateItemScript(classType, i, item, cfg, param)
            end
          end
          height = height + item:getHeight() + list:getLineGap()
        end
      else
        for i = 1, #childs do
          local item = itemChilds[i]
          local cfg = UGCGetInst("GameBaseSetLoad"):GetRuleCfg(childs[i])
          local classType = UGCGetInst("GameBaseSetLoad"):GetClassTypeByUIType(cfg.uiType)
          local componentId = self:CreateComponentId(classType, cfg.uiType, i)
          local itemComponentId = item.script:GetComponentId()
          if componentId == itemComponentId then
            item.script:Refresh()
          else
            item.script:OnRemove()
            self:CreateItemScript(classType, i, item, cfg, param)
          end
          height = height + item:getHeight() + list:getLineGap()
        end
        if #childs < #itemChilds then
          list:removeChildren(#childs, #itemChilds - 1)
        end
      end
    end
  end
  self.height = height
end

function SettingComponentBase:AddComponent(list, URL)
  if list and URL and "" ~= URL then
    local child = list:addItemFromPool(URL)
    return child
  end
  return nil
end

function SettingComponentBase:CreateItemScript(classType, index, item, cfg, parameter)
  local curdeep = 2
  if self.deep then
    curdeep = self.deep + 1
  end
  item.script = classType.new({
    parent = self,
    root = item,
    config = cfg,
    param = parameter,
    idx = index,
    deep = curdeep
  })
  local componentId = self:CreateComponentId(classType, cfg.uiType, index)
  item.script:SetComponentId(componentId)
end

function SettingComponentBase:ResetListHeight(bAnimate)
  if self.widgets.list then
    local height = 0
    local itemChilds = self.widgets.list:getChildren()
    for i = 1, #itemChilds do
      local item = itemChilds[i]
      height = height + item:getHeight() + self.widgets.list:getLineGap()
    end
    self.height = height
    if not self.config.bShrink then
      if bAnimate then
        self:SetHeightAnimate(self.height)
      else
        self.widgets.list:setHeight(height)
      end
    end
  end
end

function SettingComponentBase:CreateComponentId(classType, uiType, index)
  return "2" .. classType.className .. "_" .. uiType .. "_" .. tostring(index)
end

function SettingComponentBase:SetHeightAnimate(height)
  if not self.widgets.list or not height then
    return
  end
  local listHeight = self.widgets.list:getHeight()
  local chaHeight = math.abs(listHeight - height)
  if 0 == chaHeight then
    self:UnRegisterHeightAnimate()
    return
  end
  self.animate = true
  self.animateHeight = height
  self.animateRate = chaHeight
  if 0 == self.animateRate then
    self.animateRate = 1
  end
  self.animateRate = self.animateRate / 10
  if not self.schedulerKey then
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:DoUpdate()
    end, 0.01, 86400, nil, false)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_Exit, function(obj, context)
      self:UnRegisterHeightAnimate()
    end)
  end
end

function SettingComponentBase:DoUpdate()
  if self.widgets.list then
    local listHeight = self.widgets.list:getHeight()
    if listHeight == self.animateHeight then
      self:UnRegisterHeightAnimate()
      return
    end
    if not self.animateRate then
      self.animateRate = 1
    end
    if listHeight < self.animateHeight then
      listHeight = listHeight + self.animateRate
      self.widgets.list:setHeight(listHeight)
      if listHeight >= self.animateHeight then
        listHeight = self.animateHeight
        self.widgets.list:setHeight(listHeight)
        self:UnRegisterHeightAnimate()
        if self.OnAnimateEnd then
          self:OnAnimateEnd(0)
        end
      end
    elseif listHeight > self.animateHeight then
      listHeight = listHeight - self.animateRate
      self.widgets.list:setHeight(listHeight)
      if listHeight <= self.animateHeight then
        listHeight = self.animateHeight
        self.widgets.list:setHeight(listHeight)
        self:UnRegisterHeightAnimate()
        if self.OnAnimateEnd then
          self:OnAnimateEnd(1)
        end
      end
    end
  end
end

function SettingComponentBase:UnRegisterHeightAnimate()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  self.animateList = nil
  self.animateHeight = nil
  self.animateRate = nil
  self.animate = false
end
