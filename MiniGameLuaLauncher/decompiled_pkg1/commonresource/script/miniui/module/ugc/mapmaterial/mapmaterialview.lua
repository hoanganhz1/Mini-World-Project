local MapMaterialView = Class("MapMaterialView", ClassList.UIBaseView)

function MapMaterialView:Create(param)
  return ClassList.MapMaterialView.new(param)
end

function MapMaterialView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(2300)
    self.widgets = {}
    self.widgets.leftFrame = self.root:getChild("leftFrame")
    if self.widgets.leftFrame then
      self.widgets.tabList = self.widgets.leftFrame:getChild("list_tab")
    end
    self.widgets.headFrame = self.root:getChild("headFrame")
    if self.widgets.headFrame then
      self.widgets.closeBtn = self.widgets.headFrame:getChild("btn_close")
    end
    self.widgets.startBtn = self.root:getChild("btn_start")
    self.widgets.materialModList = self.root:getChild("materialModList")
    self.widgets.materialInfo = self.root:getChild("materialInfo")
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
end

function MapMaterialView:SetFrameStrataAndLevel(param)
  if param.FrameStrata and param.FrameLevel then
    self.root:SetFrameStrata(param.FrameStrata)
    self.root:SetFrameLevel(param.FrameLevel)
  end
end
