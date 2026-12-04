local GObjectEx = {}
local objMeta = getmetatable(GObject)
for k, v in pairs(objMeta) do
  GObjectEx[k] = v
end
local refMeta = getmetatable(UIEventDispatcher)
for k, v in pairs(refMeta) do
  GObjectEx[k] = v
end
GObjectEx.__index = GObjectEx
setmetatable(GObject, GObjectEx)

function GObjectEx:setEnabled(enable)
  self:setGrayed(not enable)
  self:setTouchable(enable)
end

function GObjectEx:addClickListener(cb, tag)
  if tag then
    self:addEventListener(UIEventType_Click, cb, tag)
  else
    self:addEventListener(UIEventType_Click, cb)
  end
end

GObjectEx.onClick = GObjectEx.addClickListener
GObjectEx.on = GObjectEx.addEventListener

function GObjectEx:removeClickListener(tag)
  if tag then
    self:removeEventListener(UIEventType_Click, tag)
  else
    self:removeEventListener(UIEventType_Click)
  end
end

GObjectEx.offClick = GObjectEx.removeClickListener
GObjectEx.off = GObjectEx.removeEventListener

function GObjectEx:delayCall(time, cb)
  local tweener = GTween:delayedCall(time):setTarget(self):onComplete(cb)
end
