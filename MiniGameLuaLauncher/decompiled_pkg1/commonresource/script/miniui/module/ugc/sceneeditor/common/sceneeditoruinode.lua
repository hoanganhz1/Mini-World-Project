local SeceneEditorUINode = ClassEx("SeceneEditorUINode")
local nodeRecode = {}
local count = 1

local function addNode(node)
  local curNum = count
  nodeRecode[curNum] = node
  count = curNum + 1
  if 500000000 < count then
    count = 1
  end
  return curNum
end

function SeceneEditorUINode:Init(param)
  self.fuiNode = param.node
  self._customData = {}
  if param.closeEventInit then
    self.hasInitEvent = true
  end
  if not param.parentNode then
    assert("not parentNode")
  end
  self._keyEvents = {}
  self.removeEventKey = GetInst("MiniUIEventDispatcher"):addEventListener(param.parentNode, UIEventType_Exit, function(obj, context)
    if self.OnExit then
      self:OnExit()
    end
    GetInst("MiniUIEventDispatcher"):removeEventListener(param.parentNode, self.removeEventKey)
    for _, value in ipairs(self._keyEvents) do
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.fuiNode, value[1])
    end
    self.fuiNode.luaScript = nil
    self.fuiNode = nil
    self._keyEvents = {}
  end)
  self._isInPool = false
  GetInst("MiniUIEventDispatcher"):addEventListener(self.fuiNode, UIEventType_Exit, function(obj, context)
    self._isInPool = true
    self._customData = {}
  end)
end

function SeceneEditorUINode:AddEventListener(...)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(self.fuiNode, ...)
  self._keyEvents[#self._keyEvents + 1] = {key}
  return key
end

function SeceneEditorUINode:RemoveEventListener(key)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.fuiNode, key)
end

function SeceneEditorUINode:SetCustomData(data)
  self._customData = data
end
