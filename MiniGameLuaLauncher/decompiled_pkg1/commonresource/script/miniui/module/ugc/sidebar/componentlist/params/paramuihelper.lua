local ParamUIHelper = ClassEx("ParamUIHelper")
local PRESS_INTERVAL = 0.5
local PRESS_TIMES = 10
local PRESS_POWER = 1.05
local PRESS_RATE = 0.25
local PRESS_MAX = 30
local instance

function ParamUIHelper:GetInst()
  if not instance then
    instance = ClassList.ParamUIHelper.instance()
  end
  return instance
end

function ParamUIHelper:SetButtonKeepDrag(btn, adjustCB)
  btn:addEventListener(UIEventType_TouchBegin, function(context)
    context:captureTouch()
    local ret, seconds, microseconds = CommonUtil:gettimeofday(0, 0)
    btn.startTime = seconds * 1000 + microseconds / 1000
    btn.startPos = context:getInput():getPosition()
    btn.disOverflow = false
    btn.startDrag = false
    btn.lastPostion = nil
  end)
  btn:addEventListener(UIEventType_TouchMove, function(context)
    if not btn.startPos or not btn.startTime then
      return
    end
    local position = context:getInput():getPosition()
    if not btn.startDrag then
      local ret, seconds, microseconds = CommonUtil:gettimeofday(0, 0)
      local nowTime = seconds * 1000 + microseconds / 1000
      if btn.disOverflow or math.abs(position.x - btn.startPos.x) > 50 then
        btn.disOverflow = true
        return
      end
      if nowTime - btn.startTime < 30 then
        return
      end
      btn.startDrag = true
      adjustCB(position.x - btn.startPos.x, UIEventType_TouchBegin)
    elseif btn.lastPostion and math.abs(position.y - btn.lastPostion.y) < math.abs(position.x - btn.lastPostion.x) then
      adjustCB(position.x - btn.startPos.x, UIEventType_TouchMove)
    end
    btn.startPos = position
    btn.lastPostion = position
  end)
  btn:addEventListener(UIEventType_TouchEnd, function(context)
    local position = context:getInput():getPosition()
    if btn.startPos then
      if btn.startDrag then
        adjustCB(position.x - btn.startPos.x, UIEventType_TouchEnd)
      elseif not btn.timeout then
        adjustCB(position.x - btn.startPos.x, UIEventType_Click)
      end
    end
    btn.disOverflow = false
    btn.startDrag = false
  end)
end

function ParamUIHelper:SetButtonKeepPressing(btn, adjustCB)
  btn:addEventListener(UIEventType_TouchBegin, function(context)
    context:captureTouch()
    context:stopPropagation()
    if btn.handle then
      return
    end
    if adjustCB then
      adjustCB(1, UIEventType_TouchBegin)
    end
    local times = 1
    btn.handle = GetInst("MiniUIScheduler"):regPrivate(btn, function(dt)
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX then
        times = PRESS_MAX
      end
      if adjustCB then
        adjustCB(times, UIEventType_TouchMove)
      end
    end, 1 / PRESS_TIMES, 1000, PRESS_INTERVAL, false)
  end)
  btn:addEventListener(UIEventType_TouchEnd, function(context)
    if btn.handle then
      GetInst("MiniUIScheduler"):unreg(btn.handle)
      btn.handle = nil
    end
    if adjustCB then
      adjustCB(0, UIEventType_TouchEnd)
    end
  end)
  btn:addEventListener(UIEventType_RollOut, function(context)
    if btn.handle then
      GetInst("MiniUIScheduler"):unreg(btn.handle)
      btn.handle = nil
      if adjustCB then
        adjustCB(0, UIEventType_TouchEnd)
      end
    end
  end)
end

function ParamUIHelper:SetObjectComponentListVisible(visible)
  self.componentsVisible = visible
end

function ParamUIHelper:GetObjectComponentListVisible()
  return self.componentsVisible
end

function ParamUIHelper:GotoActionPropertysPage(arrayIdx, componentId, propertyId, displayName, callBack)
  local itemStyle = ActionItemConfig or {}
  local children = GetInst("ParamsManager"):GetMergeItemData(itemStyle, arrayIdx, componentId, propertyId)
  children.style = ComponentUIStyle.MotionItem
  local data = {}
  data.components = {
    {
      id = componentId,
      componentId = componentId,
      children = children
    }
  }
  data.displayName = displayName
  
  function data.callBack()
    if callBack then
      callBack()
    end
  end
  
  GetInst("ParamUIHelper"):SetLayer2Data(componentId, propertyId, arrayIdx)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.show_scenenode_params_layer2, data)
end

function ParamUIHelper:SetLayer2Data(componentId, propertyId, arrayIdx, itemKey, pointIdx, pointKey)
  self.layer2Data = {
    componentId = componentId,
    propertyId = propertyId,
    arrayIdx = arrayIdx,
    itemKey = itemKey,
    pointIdx = pointIdx,
    pointKey = pointKey
  }
end

function ParamUIHelper:GetLayer2Data()
  return self.layer2Data
end

function ParamUIHelper:ClearLayer2Data()
  self.layer2Data = nil
end
