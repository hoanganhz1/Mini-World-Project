local TerrainEditManage = Class("TerrainEditManage")
local instance

function TerrainEditManage:GetInst()
  if instance == nil then
    instance = ClassList.TerrainEditManage.instance()
  end
  return instance
end

function TerrainEditManage:Init()
  self.doubleProgressBars = {}
  self.sliderType = {left = 1, right = 2}
  self.MainTerrain = {}
  self.surfaceTerrainListData = {}
  self.monsterTerrainListData = {}
  self.mineralListData = {}
  self.originalMonsterInfo = {}
end

function TerrainEditManage:GetBlockDefByID(blockID)
  if not blockID then
    return
  end
  local def = ModEditorMgr:getBlockItemDefById(blockID)
  if def == nil then
    def = ModEditorMgr:getItemDefById(blockID)
  end
  if def == nil then
    def = ItemDefCsv:get(blockID)
  end
  return def
end

function TerrainEditManage:GetBlockNameAndId(blockdef)
  if not blockdef then
    return
  end
  local def = BlockDefCsv:get(blockdef.ID, false)
  local def_item = ModEditorMgr:getBlockItemDefById(blockdef.ID)
  local name, id
  if def_item then
    name = def_item.Name
    id = def_item.ID
  elseif def then
    name = def.Name
    id = def.ID
  end
  return name, id
end

function TerrainEditManage:IsSpecialPlant(blockID)
  if not blockID then
    return
  end
  local SpecialList = TerrainParameterBlocks.PlantBlock.SpecialList
  for i = 1, #SpecialList do
    if blockID == SpecialList[i] then
      return true
    end
  end
  return false
end

function TerrainEditManage:GetMonsterDefByID(id)
  local monsterDef = ModEditorMgr:getMonsterDefById(id)
  monsterDef = monsterDef or MonsterCsv:get(id)
  return monsterDef
end

function TerrainEditManage:JumpToItemByIdx(list, idx)
  if list then
    list:scrollToView(idx - 1, false)
  end
end

function TerrainEditManage:SetListTouchable(bEnable, list)
  if list then
    local srollpane = list:getScrollPane()
    if srollpane and srollpane.setTouchable then
      srollpane:setTouchable(bEnable)
      srollpane:setMouseWheelEnabled(bEnable)
    end
  end
end

function TerrainEditManage:RegisterDoubleProgressBarByFrame(frame, name, changeValueCallBack, minValue, maxValue)
  if frame then
    local bg_bar = frame:getChild("bg_bar")
    local btn_bar = frame:getChild("btn_bar")
    local slider_left = frame:getChild("btn_left")
    local slider_right = frame:getChild("btn_right")
    local components = {}
    components.bar = bg_bar
    components.bar_btn = btn_bar
    components.slider_left = slider_left
    components.slider_right = slider_right
    components.changeValueFunc = changeValueCallBack
    components.focusSliderType = self.sliderType.left
    components.minValue = minValue
    components.maxValue = maxValue
    self:RegisterDoubleProgressBar(components, name)
    self:UpdateBar(components)
  end
end

function TerrainEditManage:RegisterDoubleProgressBar(components, name)
  if components then
    if not components.focusSliderType then
      components.focusSliderType = self.sliderType.left
    end
    if self.doubleProgressBars[name] then
      self.UnRegisterDoubleProgressBar(name)
    end
    self.doubleProgressBars[name] = components
    self:RegisterComponentsEvent(self.doubleProgressBars[name])
  end
end

function TerrainEditManage:RegisterComponentsEvent(components)
  if not components then
    return
  end
  local keys = {}
  if not tolua.isnull(components.bar_btn) then
    local barBtnKey = GetInst("MiniUIEventDispatcher"):addEventListener(components.bar_btn, UIEventType_Click, function(obj, context)
      local gPos = context:getInput():getPosition()
      local locationInputPos = components.bar_btn:globalToLocal(gPos)
      local sliderType = components.focusSliderType
      if sliderType then
        if sliderType == self.sliderType.left then
          self:SetLeftSliderPosByPos(components, locationInputPos)
          self:SetProgressValue(components)
        elseif sliderType == self.sliderType.right then
          self:SetRightSliderPosByPos(components, locationInputPos)
          self:SetProgressValue(components)
        end
      end
      context:stopPropagation()
    end)
    keys.barBtnKey = barBtnKey
  end
  if not tolua.isnull(components.slider_left) then
    local sliderLeft_touch_begin_key = GetInst("MiniUIEventDispatcher"):addEventListener(components.slider_left, UIEventType_TouchBegin, function(obj, context)
      self.currentTouchPos = context:getInput():getPosition()
      components.focusSliderType = self.sliderType.left
      context:stopPropagation()
    end)
    local sliderLeft_touch_move_key = GetInst("MiniUIEventDispatcher"):addEventListener(components.slider_left, UIEventType_TouchMove, function(obj, context)
      local gPos = context:getInput():getPosition()
      if not self.isMoving and math.abs(gPos.x - self.currentTouchPos.x) > 2 then
        self.isMoving = true
        local locationInputPos = components.bar_btn:globalToLocal(gPos)
        self:SetLeftSliderPosByPos(components, locationInputPos)
        self.isMoving = false
      end
      context:stopPropagation()
    end)
    local sliderLeft_touch_end_key = GetInst("MiniUIEventDispatcher"):addEventListener(components.slider_left, UIEventType_TouchEnd, function(obj, context)
      self.isMoving = false
      self:SetProgressValue(components)
      context:stopPropagation()
    end)
    keys.sliderLeft_touch_begin_key = sliderLeft_touch_begin_key
    keys.sliderLeft_touch_move_key = sliderLeft_touch_move_key
    keys.sliderLeft_touch_end_key = sliderLeft_touch_end_key
  end
  if not tolua.isnull(components.slider_right) then
    local sliderRight_touch_begin_key = GetInst("MiniUIEventDispatcher"):addEventListener(components.slider_right, UIEventType_TouchBegin, function(obj, context)
      self.currentTouchPos = context:getInput():getPosition()
      components.focusSliderType = self.sliderType.right
      context:stopPropagation()
    end)
    local sliderRight_touch_move_key = GetInst("MiniUIEventDispatcher"):addEventListener(components.slider_right, UIEventType_TouchMove, function(obj, context)
      local gPos = context:getInput():getPosition()
      if not self.isMoving and math.abs(gPos.x - self.currentTouchPos.x) > 2 then
        self.isMoving = true
        local locationInputPos = components.bar_btn:globalToLocal(gPos)
        self:SetRightSliderPosByPos(components, locationInputPos)
        self.isMoving = false
      end
      context:stopPropagation()
    end)
    local sliderRight_touch_end_key = GetInst("MiniUIEventDispatcher"):addEventListener(components.slider_right, UIEventType_TouchEnd, function(obj, context)
      self.isMoving = false
      self:SetProgressValue(components)
      context:stopPropagation()
    end)
    keys.sliderRight_touch_begin_key = sliderRight_touch_begin_key
    keys.sliderRight_touch_move_key = sliderRight_touch_move_key
    keys.sliderRight_touch_end_key = sliderRight_touch_end_key
  end
  components.keys = keys
end

function TerrainEditManage:UnRegisterDoubleProgressBar(name)
  if not name then
    return
  end
  if self.doubleProgressBars[name] then
    local components = self.doubleProgressBars[name]
    if components then
      if components.bar_btn then
        if components.keys.barBtnKey then
          GetInst("MiniUIEventDispatcher"):removeEventListener(components.bar_btn, components.keys.barBtnKey)
          components.keys.barBtnKey = nil
        end
        components.bar_btn = nil
      end
      if components.slider_left then
        if components.keys.sliderLeft_touch_begin_key then
          GetInst("MiniUIEventDispatcher"):removeEventListener(components.slider_left, components.keys.sliderLeft_touch_begin_key)
          components.keys.sliderLeft_touch_begin_key = nil
        end
        if components.keys.sliderLeft_touch_move_key then
          GetInst("MiniUIEventDispatcher"):removeEventListener(components.slider_left, components.keys.sliderLeft_touch_move_key)
          components.keys.sliderLeft_touch_move_key = nil
        end
        if components.keys.sliderLeft_touch_end_key then
          GetInst("MiniUIEventDispatcher"):removeEventListener(components.slider_left, components.keys.sliderLeft_touch_end_key)
          components.keys.sliderLeft_touch_end_key = nil
        end
        components.slider_left = nil
      end
      if components.slider_right then
        if components.keys.sliderRight_touch_begin_key then
          GetInst("MiniUIEventDispatcher"):removeEventListener(components.slider_right, components.keys.sliderRight_touch_begin_key)
          components.keys.sliderRight_touch_begin_key = nil
        end
        if components.keys.sliderRight_touch_move_key then
          GetInst("MiniUIEventDispatcher"):removeEventListener(components.slider_right, components.keys.sliderRight_touch_move_key)
          components.keys.sliderRight_touch_move_key = nil
        end
        if components.keys.sliderRight_touch_end_key then
          GetInst("MiniUIEventDispatcher"):removeEventListener(components.slider_right, components.keys.sliderRight_touch_end_key)
          components.keys.sliderRight_touch_end_key = nil
        end
        components.slider_right = nil
      end
      components.bar = nil
    end
    self.doubleProgressBars[name] = nil
  end
end

function TerrainEditManage:GetPosXArea(components, sliderType)
  if tolua.isnull(components.bar_btn) or tolua.isnull(components.slider_left) or tolua.isnull(components.slider_right) then
    return
  end
  local leftWidth = components.slider_left:getSize().width
  local rightWidth = components.slider_right:getSize().width
  local width = components.bar_btn:getSize().width
  local minX = 0
  local maxX = width
  if sliderType == self.sliderType.left then
    minX = 0
    local rightPosX = components.slider_right:getPosition().x
    if width >= rightPosX then
      maxX = rightPosX - leftWidth / 2 - rightWidth / 2
    else
      maxX = width
    end
  elseif sliderType == self.sliderType.right then
    local leftPosX = components.slider_left:getPosition().x
    if 0 <= leftPosX then
      minX = leftPosX + leftWidth / 2 + rightWidth / 2
    else
      minX = 0
    end
    maxX = width
  end
  return minX, maxX
end

function TerrainEditManage:SetSliderBtnPos(slider, pos, minX, maxX)
  if tolua.isnull(slider) then
    return
  end
  local posS = slider:getPosition()
  if maxX < pos.x then
    pos.x = maxX
    return
  elseif minX > pos.x then
    pos.x = minX
    return
  end
  if not (pos and pos.x) or type(pos.x) ~= "number" then
    return
  end
  slider:setPosition(pos.x, posS.y)
end

function TerrainEditManage:SetProgressValue(components)
  if tolua.isnull(components.bar_btn) or tolua.isnull(components.slider_left) or tolua.isnull(components.slider_right) then
    return
  end
  local maxValue = components.bar_btn:getSize().width
  local leftValue = components.slider_left:getPosition().x
  if maxValue < leftValue then
    leftValue = maxValue
  elseif leftValue < 0 then
    leftValue = 0
  end
  local rightValue = components.slider_right:getPosition().x
  if maxValue < rightValue then
    rightValue = maxValue
  elseif rightValue < 0 then
    rightValue = 0
  end
  leftValue = leftValue / maxValue * 100
  rightValue = rightValue / maxValue * 100
  leftValue = self:ToRealValue(components, leftValue)
  rightValue = self:ToRealValue(components, rightValue)
  local changeValue = components.changeValueFunc
  if changeValue then
    changeValue(leftValue, rightValue)
  end
end

function TerrainEditManage:SetLeftSliderPosByValue(name, value)
  self:SetSliderBtnPosByValue(name, 1, value)
  self:UpdateBar(self.doubleProgressBars[name])
end

function TerrainEditManage:SetLeftSliderPosByPos(components, pos)
  local minX, maxX = self:GetPosXArea(components, self.sliderType.left)
  if minX and maxX then
    self:SetSliderBtnPos(components.slider_left, pos, minX, maxX)
    self:UpdateBar(components)
  end
end

function TerrainEditManage:SetRightSliderPosByValue(name, value)
  self:SetSliderBtnPosByValue(name, 2, value)
  self:UpdateBar(self.doubleProgressBars[name])
end

function TerrainEditManage:SetRightSliderPosByPos(components, pos)
  local minX, maxX = self:GetPosXArea(components, self.sliderType.right)
  if minX and maxX then
    self:SetSliderBtnPos(components.slider_right, pos, minX, maxX)
    self:UpdateBar(components)
  end
end

function TerrainEditManage:SetSliderBtnPosByValue(name, sliderType, value)
  if not value or type(value) ~= "number" then
    return
  end
  local components = self.doubleProgressBars[name]
  if not components then
    return
  end
  value = self:ToPercentage(components, value)
  if tolua.isnull(components.bar_btn) or tolua.isnull(components.slider_left) or tolua.isnull(components.slider_right) then
    return
  end
  local slider
  local width = components.bar_btn:getSize().width
  local minValue = 0
  local maxValue = width
  local leftWidth = components.slider_left:getSize().width
  local rightWidth = components.slider_right:getSize().width
  if sliderType == self.sliderType.left then
    slider = components.slider_left
    local posRight = components.slider_right:getPosition().x
    if maxValue >= posRight then
      maxValue = posRight - leftWidth / 2 - rightWidth / 2
    end
  elseif sliderType == self.sliderType.right then
    slider = components.slider_right
    local posLeft = components.slider_left:getPosition().x
    if minValue <= posLeft then
      minValue = posLeft + leftWidth / 2 + rightWidth / 2
    end
  end
  if slider then
    local posSliderX = width * value / 100
    if minValue > posSliderX then
      posSliderX = minValue
    elseif maxValue < posSliderX then
      posSliderX = maxValue
    end
    slider:setPosition(posSliderX, slider:getPosition().y)
  end
end

function TerrainEditManage:ToPercentage(components, value)
  if components.minValue and components.maxValue then
    value = (value - components.minValue) / (components.maxValue - components.minValue) * 100
  end
  if 100 < value then
    value = 100
  elseif value < 0 then
    value = 0
  end
  return value
end

function TerrainEditManage:ToRealValue(components, value)
  if components.minValue and components.maxValue then
    value = components.minValue + math.floor(value / 100 * (components.maxValue - components.minValue) + 0.5)
  end
  return value
end

function TerrainEditManage:UpdateBar(components)
  if not components then
    return
  end
  if tolua.isnull(components.bar) or tolua.isnull(components.slider_left) or tolua.isnull(components.slider_right) then
    return
  end
  local posRight = components.slider_right:getPosition().x
  local posLeft = components.slider_left:getPosition().x
  local size = components.bar:getSize()
  components.bar:setPosition(posLeft, components.bar:getPosition().y)
  components.bar:setSize(posRight - posLeft, size.height)
end

function TerrainEditManage:SetMainTerrainData(data)
  self.MainTerrain = nil
  self.MainTerrain = data
end

function TerrainEditManage:SetSurfaceTerrainListData(data)
  self.surfaceTerrainListData = nil
  self.surfaceTerrainListData = data
end

function TerrainEditManage:SetMineralListData(data)
  self.mineralListData = nil
  self.mineralListData = data
end

function TerrainEditManage:SetOriginalMonsterInfoData(data)
  self.originalMonsterInfo = nil
  self.originalMonsterInfo = data
end

function TerrainEditManage:GetMainTerrainData()
  return self.MainTerrain
end

function TerrainEditManage:GetSurfaceTerrainListData()
  return self.surfaceTerrainListData
end

function TerrainEditManage:GetMineralListData()
  return self.mineralListData
end

function TerrainEditManage:GetOriginalMonsterInfoData()
  return self.originalMonsterInfo
end

function NewTerrainEditFrame_OnClick()
  Log("NewTerrainEditFrame_OnClick:")
  if not GetInst("MiniUIManager"):IsShown("TerrainEditAutoGen") then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_terrainedit"
    })
    GetInst("MiniUIManager"):OpenUI("TerrainEditMainFrame", "miniui/miniworld/ugc_terrainedit", "TerrainEditAutoGen")
  end
end
