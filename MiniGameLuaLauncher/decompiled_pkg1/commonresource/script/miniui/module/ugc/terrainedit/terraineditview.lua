local TerrainEditView = Class("TerrainEditView", ClassList.UIBaseView)

function TerrainEditView:Create(param)
  return ClassList.TerrainEditView.new(param)
end

function TerrainEditView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(2253)
    self.widgets = {}
    self.widgets.head = self.root:getChild("headFrame")
    if self.widgets.head then
      self.widgets.closeBtn = self.widgets.head:getChild("btn_close")
    end
    self.widgets.leftFrame = self.root:getChild("leftFrame")
    if self.widgets.leftFrame then
      self.widgets.tablist = self.widgets.leftFrame:getChild("list_tab")
    end
    self.widgets.resetBtn = self.root:getChild("btn_reset")
    self.widgets.saveBtn = self.root:getChild("btn_save")
    self.widgets.formPage = self.root:getChild("formPage")
    self.widgets.surfacePage = self.root:getChild("surfacePage")
    self.widgets.monsterPage = self.root:getChild("monsterPage")
    self.widgets.mineralPage = self.root:getChild("mineralPage")
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
end

function TerrainEditView:ShowFormPage(param)
  if self.widgets.formPage then
    self.widgets.formPage:setVisible(true)
  end
  if self.widgets.surfacePage then
    self.widgets.surfacePage:setVisible(false)
  end
  if self.widgets.monsterPage then
    self.widgets.monsterPage:setVisible(false)
  end
  if self.widgets.mineralPage then
    self.widgets.mineralPage:setVisible(false)
  end
end

function TerrainEditView:ShowSurfacePage(param)
  if self.widgets.formPage then
    self.widgets.formPage:setVisible(false)
  end
  if self.widgets.surfacePage then
    self.widgets.surfacePage:setVisible(true)
  end
  if self.widgets.monsterPage then
    self.widgets.monsterPage:setVisible(false)
  end
  if self.widgets.mineralPage then
    self.widgets.mineralPage:setVisible(false)
  end
end

function TerrainEditView:ShowMonsterPage(param)
  if self.widgets.formPage then
    self.widgets.formPage:setVisible(false)
  end
  if self.widgets.surfacePage then
    self.widgets.surfacePage:setVisible(false)
  end
  if self.widgets.monsterPage then
    self.widgets.monsterPage:setVisible(true)
  end
  if self.widgets.mineralPage then
    self.widgets.mineralPage:setVisible(false)
  end
end

function TerrainEditView:ShowMineralPage(param)
  if self.widgets.formPage then
    self.widgets.formPage:setVisible(false)
  end
  if self.widgets.surfacePage then
    self.widgets.surfacePage:setVisible(false)
  end
  if self.widgets.monsterPage then
    self.widgets.monsterPage:setVisible(false)
  end
  if self.widgets.mineralPage then
    self.widgets.mineralPage:setVisible(true)
  end
end
