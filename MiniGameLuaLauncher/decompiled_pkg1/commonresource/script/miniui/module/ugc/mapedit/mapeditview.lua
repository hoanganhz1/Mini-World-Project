local MapEditView = Class("MapEditView", ClassList.UIBaseView)

function MapEditView:Create(param)
  return ClassList.MapEditView.new(param)
end

function MapEditView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(2400)
    self.widgets = {}
    self.widgets.areaFuncFrame = self.root:getChild("areaFuncFrame")
    if self.widgets.areaFuncFrame then
      self.widgets.areaSwitchModeBtn = self.widgets.areaFuncFrame:getChild("btn_switchMode")
      self.widgets.areaFuncList = self.widgets.areaFuncFrame:getChild("list_func")
      self.widgets.areaExitBtn = self.widgets.areaFuncFrame:getChild("btn_exit")
      self.widgets.areaModeName = self.widgets.areaFuncFrame:getChild("lbl_modeName")
    end
    self.widgets.areaLeftFrame = self.root:getChild("areaLeftFrame")
    self.widgets.areaMoveFrame = self.root:getChild("areaMoveFrame")
    self.widgets.brushFuncFrame = self.root:getChild("brushFuncFrame")
    if self.widgets.brushFuncFrame then
      self.widgets.brushSwitchModeBtn = self.widgets.brushFuncFrame:getChild("btn_switchMode")
      self.widgets.brushFuncList = self.widgets.brushFuncFrame:getChild("list_func")
      self.widgets.brushExitBtn = self.widgets.brushFuncFrame:getChild("btn_exit")
      self.widgets.brushModeName = self.widgets.brushFuncFrame:getChild("lbl_modeName")
    end
    self.widgets.brushLeftFrame = self.root:getChild("brushLeftFrame")
    self.widgets.rightFuncFrame = self.root:getChild("rightFuncFrame")
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.isShowAreaMoveFrame = false
  end
end

function MapEditView:SetFrameStrataAndLevel(param)
  if param.FrameStrata and param.FrameLevel then
    self.root:SetFrameStrata(param.FrameStrata)
    self.root:SetFrameLevel(param.FrameLevel)
  end
end

function MapEditView:ShowBrushFrame()
  if self.widgets.brushFuncFrame then
    self.widgets.brushFuncFrame:setVisible(true)
  end
  if self.widgets.brushLeftFrame then
    self.widgets.brushLeftFrame:setVisible(true)
  end
  self:HideAreaFrame()
end

function MapEditView:HideBrushFrame()
  if self.widgets.brushFuncFrame then
    self.widgets.brushFuncFrame:setVisible(false)
  end
  if self.widgets.brushLeftFrame then
    self.widgets.brushLeftFrame:setVisible(false)
  end
end

function MapEditView:ShowAreaFrame()
  if self.widgets.areaFuncFrame then
    self.widgets.areaFuncFrame:setVisible(true)
  end
  if self.widgets.areaLeftFrame then
    self.widgets.areaLeftFrame:setVisible(true)
  end
  self:HideBrushFrame()
end

function MapEditView:HideAreaFrame()
  if self.widgets.areaFuncFrame then
    self.widgets.areaFuncFrame:setVisible(false)
  end
  if self.widgets.areaLeftFrame then
    self.widgets.areaLeftFrame:setVisible(false)
  end
end

function MapEditView:ShowAreaMoveFrame()
  if self.widgets.areaMoveFrame then
    self.widgets.areaMoveFrame:setVisible(true)
    self.isShowAreaMoveFrame = true
  end
end

function MapEditView:HideAreaMoveFrame()
  if self.widgets.areaMoveFrame then
    self.widgets.areaMoveFrame:setVisible(false)
    self.isShowAreaMoveFrame = false
  end
end
