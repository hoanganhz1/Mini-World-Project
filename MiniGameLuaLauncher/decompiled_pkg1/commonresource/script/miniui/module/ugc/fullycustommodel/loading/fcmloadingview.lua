local FCMLoadingView = Class("FCMLoadingView", ClassList.UIBaseView)

function FCMLoadingView:Create(param)
  return ClassList.FCMLoadingView.new(param)
end

function FCMLoadingView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(11)
  end
end

function FCMLoadingView:GetHandleNodes()
  self.widgets = {}
  self.frame = self.root
  self.bar = self.root:getChild("Bar")
  self.pro = self.bar:getChild("Pro")
  self.val = self.bar:getChild("Val")
  self.name = self.root:getChild("Name")
  self.desc = self.root:getChild("Desc")
end

function FCMLoadingView:InitView()
end

function FCMLoadingView:OpenLoadingFrame(type)
  if type == 1 then
    self.name:setText(GetS(12602))
    self.desc:setText(GetS(12603))
  elseif type == 2 then
    self.name:setText(GetS(12607))
    self.desc:setText(GetS(12608))
  end
  if not self.frame:isVisible() then
    self.frame:setVisible(true)
  end
end

function FCMLoadingView:CloseLoadingFrame()
  if self.frame:isVisible() then
    self.frame:setVisible(false)
  end
end

function FCMLoadingView:SetBarValue(value)
  self.bar:setValue(value)
  self.val:setText(value .. "%")
end

function FCMLoadingView:UpdateBar(width, value)
  self.val:setText(value .. "%")
end
