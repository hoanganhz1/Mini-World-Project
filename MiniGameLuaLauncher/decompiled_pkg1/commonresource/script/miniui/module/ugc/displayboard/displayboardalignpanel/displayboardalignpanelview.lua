local DisplayBoardAlignPanelView = Class("DisplayBoardAlignPanelView", ClassList.UIBaseView)

function DisplayBoardAlignPanelView:Create(param)
  return ClassList.DisplayBoardAlignPanelView.new(param)
end

function DisplayBoardAlignPanelView:Init(param)
  self.super:Init(param)
end

function DisplayBoardAlignPanelView:Start()
  self.widgets.con = self.root:getChild("con")
  self:appendEvent()
  self.root:makeFullScreen()
  self.root:SetFrameLevel(10)
end

function DisplayBoardAlignPanelView:followNode(obj)
  obj = tolua.cast(obj, "miniui.GObject")
  if not obj then
    return
  end
  local nodePos = obj:localToGlobal({x = 0, y = 0})
  local height = self.widgets.con:getHeight()
  nodePos.y = nodePos.y - height
  nodePos.y = 0 > nodePos.y and 0 or nodePos.y
  self.widgets.con:setPosition(nodePos.x, nodePos.y)
end

function DisplayBoardAlignPanelView:appendEvent()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.root, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):GetCtrl("DisplayBoardAlignPanel"):close()
  end)
end

function DisplayBoardAlignPanelView:showSelect(idx)
  if type(idx) == "number" and 1 <= idx and idx <= 9 then
    self.widgets["con" .. idx]:getChild("selected"):setVisible(true)
  end
end
