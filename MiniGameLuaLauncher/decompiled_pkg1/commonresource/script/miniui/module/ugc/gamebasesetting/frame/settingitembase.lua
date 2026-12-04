local SettingItemBase = ClassEx("SettingItemBase")

function SettingItemBase:Init(param)
  self.id = param and param.id or "0"
  self.idx = param and param.idx or 0
  self.parent = param and param.parent
  self.root = param and param.root
  self.config = param and param.config
  self.param = param and param.param
  self.deep = param.deep
  self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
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
  if self.root then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.root, UIEventType_Exit, function(obj, context)
      if self.OnRemove then
        self:OnRemove()
      end
    end)
  end
end

function SettingItemBase:OnRemove()
  self:RemoveComponentList()
end

function SettingItemBase:RemoveComponentList()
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

function SettingItemBase:SetComponentId(id)
  self.componentId = id
end

function SettingItemBase:GetComponentId()
  return self.componentId
end

function SettingItemBase:RefreshComponentList(list, config, param)
  local height = 0
  if list and config and config.child then
    local childs = config.getChild and config:getChild(param) or config.child
    local itemChilds = list:getChildren()
    if childs and itemChilds then
      if #childs > #itemChilds then
        for i = 1, #childs do
          local cfg = UGCGetInst("GameBaseSetLoad"):GetRuleCfg(childs[i])
          local classType = UGCGetInst("GameBaseSetLoad"):GetClassTypeByUIType(cfg.uiType)
          local item
          if i <= #itemChilds then
            item = itemChilds[i]
          else
            item = self:AddComponent(list, cfg)
          end
          if item and not item.script then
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
      list:setHeight(height)
    end
  end
  self.height = height
end

function SettingItemBase:CreateItemScript(classType, index, item, cfg, parameter)
  local curdeep = 3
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

function SettingItemBase:AddComponent(list, cfg)
  if list and cfg.URL and "" ~= cfg.URL then
    local child = list:addItemFromPool(cfg.URL)
    if child then
      local c1 = child:getController("c1")
      if c1 and cfg.uiSelectedIndex and cfg.uiSelectedIndex >= 0 then
        c1:setSelectedIndex(cfg.uiSelectedIndex)
      end
      if self.root then
        local childBg = child:getChild("bg")
        local selfBg = self.root:getChild("bg")
        if childBg and selfBg then
          local childBgImage = tolua.cast(childBg, "miniui.GImage")
          local selfBgImage = tolua.cast(selfBg, "miniui.GImage")
          if childBgImage and selfBgImage then
            local color = selfBgImage:getColor()
            childBgImage:setColor({
              r = color.r - 9,
              g = color.g - 9,
              b = color.b - 9
            })
          end
        end
      end
    end
    return child
  end
  return nil
end

function SettingItemBase:CreateComponentId(classType, uiType, index)
  return "3" .. classType.className .. "_" .. uiType .. "_" .. tostring(index)
end

function SettingItemBase:DealShrink(bShrink, bAnimate)
  if self.widgets.list then
    if bShrink then
      self.widgets.list:setHeight(0)
    elseif self.height then
      self.widgets.list:setHeight(self.height)
    end
  end
  if self.parent and self.parent.ResetListHeight then
    self.parent:ResetListHeight(bAnimate)
  end
end

function SettingItemBase:ResetListHeight(bAnimate)
  if self.widgets.list then
    local height = 0
    local itemChilds = self.widgets.list:getChildren()
    for i = 1, #itemChilds do
      local item = itemChilds[i]
      height = height + item:getHeight() + self.widgets.list:getLineGap()
    end
    self.widgets.list:setHeight(height)
  end
end
