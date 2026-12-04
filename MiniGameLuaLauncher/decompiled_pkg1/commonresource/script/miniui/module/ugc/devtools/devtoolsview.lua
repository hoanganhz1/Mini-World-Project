local DevToolsView = Class("DevToolsView", ClassList.UIBaseView)

function DevToolsView:Create(param)
  return ClassList.DevToolsView.new(param)
end

function DevToolsView:Init()
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(20)
  end
end

function DevToolsView:InitView(isUIScript)
  self.widgets = {}
  self.widgets.titleText = self.root:getChildByPath("titleFrame.Name")
  self.widgets.titleText:setText(GetS(13000))
  self.widgets.resetBtn = self.root:getChild("resetBtn")
  self.widgets.recommendBtn = self.root:getChild("ruleModeBtn")
  self.widgets.varLibBtn = self.root:getChild("varLibBtn")
  self.widgets.ruleConverBtn = self.root:getChild("ruleConverBtn")
  self.widgets.creatorWikiBtn = self.root:getChild("wikiBtn")
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.leftList = self.root:getChild("leftList")
  if isUIScript then
    self.root:SetFrameLevel(2300)
  else
    self.root:SetFrameLevel(20)
  end
  self.btnStateController = self.root:getController("btnState")
end

function DevToolsView:SetUI(isUGC)
  if self.btnStateController then
    self.btnStateController:setSelectedIndex(isUGC and 1 or 0)
  end
end

function DevToolsView:SetBasicSettingsBtns(hide)
  if hide then
    self.widgets.resetBtn:setVisible(false)
    self.widgets.recommendBtn:setVisible(false)
  else
    self.widgets.resetBtn:setVisible(true)
    self.widgets.recommendBtn:setVisible(true)
  end
end
