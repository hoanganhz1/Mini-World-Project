local TeachingMessageView = Class("TeachingMessageView", ClassList.UIBaseView)

function TeachingMessageView:Create(param)
  return ClassList.TeachingMessageView.new(param)
end

function TeachingMessageView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_BACKGROUND)
    self.root:SetFrameLevel(3)
    self.widgets = {}
    self.widgets.messageFrame = self.root:getChild("messageFrame")
    self.widgets.messagePage = self.root:getChild("messagePage")
    self.widgets.maskBtn = self.root:getChild("maskBtn")
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
end

function TeachingMessageView:SetFrameLayout(farmeParam)
  if farmeParam.strata and farmeParam.level then
    self.root:SetFrameStrata(farmeParam.strata)
    self.root:SetFrameLevel(farmeParam.level)
  end
end

function TeachingMessageView:ShowMessageFrame()
  if self.widgets.messageFrame then
    self.widgets.messageFrame:setVisible(true)
  end
end

function TeachingMessageView:HideMessageFrame()
  if self.widgets.messageFrame then
    self.widgets.messageFrame:setVisible(false)
  end
end

function TeachingMessageView:ShowMessagePage()
  if self.widgets.messagePage then
    self.widgets.messagePage:setVisible(true)
  end
end

function TeachingMessageView:HideMessagePage()
  if self.widgets.messagePage then
    self.widgets.messagePage:setVisible(false)
  end
end

function TeachingMessageView:ShowMaskBtn()
  if self.widgets.maskBtn then
    self.widgets.maskBtn:setVisible(true)
  end
end

function TeachingMessageView:HideMaskBtn()
  if self.widgets.maskBtn then
    self.widgets.maskBtn:setVisible(false)
  end
end

function TeachingMessageView:SetFlip(frameParam)
  local messageFrame = self.root:getChild("messageFrame")
  local messagePage = self.root:getChild("messagePage")
  if not messagePage or not messageFrame then
    return
  end
  local icon1 = self.root:getChildByPath("messageFrame.message.icon")
  local icon2 = self.root:getChildByPath("messagePage.n2")
  if not icon1 or not icon2 then
    return
  end
  if frameParam.from == "visualCode" then
    icon1:setFlip(1)
    icon2:setFlip(1)
    icon2:setPosition(14, 0)
    messageFrame:setPivot(1, 0, true)
    messagePage:setPivot(1, 0, true)
  else
    icon1:setFlip(0)
    icon2:setFlip(0)
    messageFrame:setPivot(0, 0, true)
    messagePage:setPivot(0, 0, true)
  end
end
