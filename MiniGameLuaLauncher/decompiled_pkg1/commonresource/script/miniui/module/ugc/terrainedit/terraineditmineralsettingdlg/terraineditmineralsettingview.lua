local TerrainEditMineralSettingView = Class("TerrainEditMineralSettingView", ClassList.UIBaseView)

function TerrainEditMineralSettingView:Create(param)
  return ClassList.TerrainEditMineralSettingView.new(param)
end

function TerrainEditMineralSettingView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(2900)
    self.widgets = {}
    self.widgets.mainFrame = self.root:getChild("mainFrame")
    if self.widgets.mainFrame then
      self.widgets.head = self.widgets.mainFrame:getChild("frameHead")
      if self.widgets.head then
        self.widgets.closeBtn = self.widgets.head:getChild("btn_close")
      end
      self.widgets.sureBtn = self.widgets.mainFrame:getChild("btn_sure")
      self.widgets.delBtn = self.widgets.mainFrame:getChild("btn_del")
      self.widgets.contentFrame = self.widgets.mainFrame:getChild("contentFrame")
      if self.widgets.contentFrame then
        self.widgets.replacePlugin = self.widgets.contentFrame:getChild("replacePlugin")
        if self.widgets.replacePlugin then
          self.widgets.pluginName = self.widgets.replacePlugin:getChild("name")
          if self.widgets.pluginName then
            self.widgets.pluginName:setVisible(false)
          end
          self.widgets.pluginDelBtn = self.widgets.replacePlugin:getChild("delBtn")
          self.widgets.pluginChooseBtn = self.widgets.replacePlugin:getChild("chooseBtn")
        end
        self.widgets.btn_numLeft = self.widgets.contentFrame:getChild("btn_numLeft")
        self.widgets.btn_numRight = self.widgets.contentFrame:getChild("btn_numRight")
        self.widgets.slider_num = self.widgets.contentFrame:getChild("slider_num")
        self.widgets.numText = self.widgets.contentFrame:getChild("numText")
        self.widgets.btn_densityLeft = self.widgets.contentFrame:getChild("btn_densityLeft")
        self.widgets.btn_densityRight = self.widgets.contentFrame:getChild("btn_densityRight")
        self.widgets.slider_density = self.widgets.contentFrame:getChild("slider_density")
        self.widgets.densityText = self.widgets.contentFrame:getChild("densityText")
      end
    end
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
end
