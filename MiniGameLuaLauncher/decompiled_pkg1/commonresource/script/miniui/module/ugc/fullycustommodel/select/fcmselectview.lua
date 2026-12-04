local FCMSelectView = Class("FCMSelectView", ClassList.UIBaseView)

function FCMSelectView:Create(param)
  return ClassList.FCMSelectView.new(param)
end

function FCMSelectView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(11)
  end
end

function FCMSelectView:GetHandleNodes()
  self.widgets = {}
  self.typeBtn = {
    self.root:getChild("typeBtn1"),
    self.root:getChild("typeBtn2"),
    self.root:getChild("typeBtn3")
  }
  self.desc = self.root:getChild("desc")
  self.createBtn = self.root:getChild("createBtn")
  self.importBtn = self.root:getChild("importBtn")
  self.closeBtn = self.root:getChild("closeBtn")
end

function FCMSelectView:InitView()
end

function FCMSelectView:UpdateSelectType(selectType)
  for i = 1, self.define.selectTypeNum do
    if selectType == i then
      self.typeBtn[i]:getChild("Select"):setVisible(true)
      self.desc:setFontSize(18)
      self.desc:setText(GetS(self.define.descStringID[i]))
    else
      self.typeBtn[i]:getChild("Select"):setVisible(false)
    end
  end
end
