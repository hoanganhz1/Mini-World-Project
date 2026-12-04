local SceneEditorToolConformityAutoGen = Class("SceneEditorToolConformityAutoGen", ClassList.MiniUICommonNodeClass)
local SceneEditorToolConformityCtrl, SceneEditorToolConformityModel, SceneEditorToolConformityView = GetInst("MiniUIManager"):GetMVC("SceneEditorToolConformityAutoGen")

function SceneEditorToolConformityAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SceneEditorToolConformityAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function SceneEditorToolConformityAutoGen:onShow()
  self.ctrl:Refresh()
end

function SceneEditorToolConformityAutoGen:onHide()
  self.ctrl:Reset()
end

function SceneEditorToolConformityAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SceneEditorToolConformityCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bg, UIEventType_Click, function(obj, context)
    if self.BgClick then
      self:BgClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fg, UIEventType_Click, function(obj, context)
    if self.BgClick then
      self:BgClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fill, UIEventType_Click, function(obj, context)
    if self.FillClick then
      self:FillClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.delete, UIEventType_Click, function(obj, context)
    if self.DeleteClick then
      self:DeleteClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.replace, UIEventType_Click, function(obj, context)
    if self.ReplaceClick then
      self:ReplaceClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.area, UIEventType_Click, function(obj, context)
    if self.AreaClick then
      self:AreaClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.indicator, UIEventType_Click, function(obj, context)
    if self.IndicatorClick then
      self:IndicatorClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shrink, UIEventType_Click, function(obj, context)
    if self.ShrinkClick then
      self:ShrinkClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rect, UIEventType_Click, function(obj, context)
    if self.RectClick then
      self:RectClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.line, UIEventType_Click, function(obj, context)
    if self.LineClick then
      self:LineClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.circle, UIEventType_Click, function(obj, context)
    if self.CircleClick then
      self:CircleClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.extend, UIEventType_Click, function(obj, context)
    if self.ExtendClick then
      self:ExtendClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.curve, UIEventType_Click, function(obj, context)
    if self.CurveClick then
      self:CurveClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.linear, UIEventType_Click, function(obj, context)
    if self.LinearClick then
      self:LinearClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rect_solid, UIEventType_Click, function(obj, context)
    if self.Rect_solidClick then
      self:Rect_solidClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rect_hollow, UIEventType_Click, function(obj, context)
    if self.Rect_hollowClick then
      self:Rect_hollowClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.circle_solid, UIEventType_Click, function(obj, context)
    if self.Circle_solidClick then
      self:Circle_solidClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.circle_hollow, UIEventType_Click, function(obj, context)
    if self.Circle_hollowClick then
      self:Circle_hollowClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cylinder_solid, UIEventType_Click, function(obj, context)
    if self.Cylinder_solidClick then
      self:Cylinder_solidClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cylinder_hollow, UIEventType_Click, function(obj, context)
    if self.Cylinder_hollowClick then
      self:Cylinder_hollowClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.trapezoid_x, UIEventType_Click, function(obj, context)
    if self.Trapezoid_xClick then
      self:Trapezoid_xClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.trapezoid_y, UIEventType_Click, function(obj, context)
    if self.Trapezoid_yClick then
      self:Trapezoid_yClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.trapezoid_z, UIEventType_Click, function(obj, context)
    if self.Trapezoid_zClick then
      self:Trapezoid_zClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.color, UIEventType_Click, function(obj, context)
    if self.ColorClick then
      self:ColorClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.geometry, UIEventType_Click, function(obj, context)
    if self.GeometryClick then
      self:GeometryClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.brush_cancel, UIEventType_Click, function(obj, context)
    if self.BrushCancel then
      self:BrushCancel(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.brush_sure, UIEventType_Click, function(obj, context)
    if self.BrushSure then
      self:BrushSure(obj, context)
    end
  end)
end

function SceneEditorToolConformityView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bg = self.root:getChild("bg")
  self.widgets.fg = self.root:getChild("fg")
  self.widgets.tool_container = self.root:getChild("tool_container")
  self.widgets.mode_container = self.root:getChild("mode_container")
  self.widgets.fill = self.root:getChild("fill")
  self.widgets.delete = self.root:getChild("delete")
  self.widgets.replace = self.root:getChild("replace")
  self.widgets.area = self.root:getChild("area")
  self.widgets.indicator = self.root:getChild("indicator")
  self.widgets.shrink = self.root:getChild("shrink")
  self.widgets.rect = self.root:getChild("rect")
  self.widgets.rect_indicator = self.widgets.rect:getChild("indicator")
  self.widgets.rect_indicator:setVisible(false)
  self.widgets.line = self.root:getChild("line")
  self.widgets.circle = self.root:getChild("circle")
  self.widgets.extend = self.root:getChild("extend")
  self.widgets.type_line = self.root:getChild("type_line")
  self.widgets.curve = self.root:getChildByPath("type_line.m2_curve")
  self.widgets.linear = self.root:getChildByPath("type_line.m2_linear")
  self.widgets.type_circle = self.root:getChild("type_circle")
  self.widgets.rect_solid = self.root:getChildByPath("type_circle.m2_rect_solid")
  self.widgets.rect_hollow = self.root:getChildByPath("type_circle.m2_rect_hollow")
  self.widgets.circle_solid = self.root:getChildByPath("type_circle.m2_circle_solid")
  self.widgets.circle_hollow = self.root:getChildByPath("type_circle.m2_circle_hollow")
  self.widgets.cylinder_solid = self.root:getChildByPath("type_circle.m2_cylinder_solid")
  self.widgets.cylinder_hollow = self.root:getChildByPath("type_circle.m2_cylinder_hollow")
  self.widgets.trapezoid_x = self.root:getChildByPath("type_circle.m2_trapezoid_x")
  self.widgets.trapezoid_y = self.root:getChildByPath("type_circle.m2_trapezoid_y")
  self.widgets.trapezoid_z = self.root:getChildByPath("type_circle.m2_trapezoid_z")
  self.widgets.type_extend = self.root:getChild("type_extend")
  self.widgets.color = self.root:getChildByPath("type_extend.m2_color")
  self.widgets.geometry = self.root:getChildByPath("type_extend.m2_geometry")
  self.widgets.brush_cancel = self.root:getChild("brush_cancel")
  self.widgets.brush_sure = self.root:getChild("brush_sure")
end
