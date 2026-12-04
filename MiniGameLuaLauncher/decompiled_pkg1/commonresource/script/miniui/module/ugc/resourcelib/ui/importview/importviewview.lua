local importViewView = Class("importViewView", ClassList.UIBaseView)

function importViewView:Create(param)
  return ClassList.importViewView.new(param)
end

function importViewView:Init(param)
  self.super:Init(param)
end

function importViewView:InitView()
  self.widgets = {}
  local content = self.root:getChild("content")
  self.widgets.content = content
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.mask2 = self.root:getChild("mask2")
  self.widgets.button1 = content:getChild("button1")
  self.widgets.button2 = content:getChild("button2")
  self.widgets.button3 = content:getChild("button3")
  self.widgets.buttonClose = content:getChild("close")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameStrata(FrameLevelDef.HIGH.Strata)
  self.root:SetFrameLevel(FrameLevelDef.HIGH.ugcImport)
end

function importViewView:ShowThreeBtn(number)
  local cc = self.widgets.content:getController("c1")
  cc:setSelectedIndex(number - 1)
end

function importViewView:RefreshButton(btnMode, def)
  local icon = {
    [def.New] = "ui://ugc_sceneeditor/new",
    [def.ImportFromOtherMap] = "ui://ugc_sceneeditor/fromMap",
    [def.ImportExternal] = "ui://ugc_sceneeditor/external"
  }
  local text = {
    [def.New] = GetS(16178),
    [def.ImportFromOtherMap] = GetS(16179),
    [def.ImportExternal] = GetS(16180)
  }
  for index, value in ipairs(btnMode) do
    self.widgets["button" .. index]:setIcon(icon[value])
    self.widgets["button" .. index]:setTitle(text[value])
  end
end
