local PackingCMAdjustView = Class("PackingCMAdjustView", ClassList.UIBaseView)

function PackingCMAdjustView:Create(param)
  return ClassList.PackingCMAdjustView.new(param)
end

function PackingCMAdjustView:Init(param)
  if self.root then
  end
end

function PackingCMAdjustView:Reset()
  local actorbody = CustomModelPacking:getEditActorBody()
  if actorbody and self.modelview then
    self.modelview:detachActorBody(actorbody)
  end
end

function PackingCMAdjustView:InitAll()
  self.widgets = {}
  self.widgets.content = self.root:getChildByPath("content")
  self.widgets.closeBtn = self.widgets.content:getChildByPath("closeBtn")
  self.widgets.modelViewPanel = self.widgets.content:getChildByPath("modelView")
  self.widgets.cubeViewPanel = self.widgets.content:getChildByPath("cubeView")
  self.widgets.lineFrameIcon = self.widgets.content:getChildByPath("lineFrameIcon")
  self.widgets.zoomOutBtn = self.widgets.content:getChildByPath("zoomOutBtn")
  self.widgets.zoomInBtn = self.widgets.content:getChildByPath("zoomInBtn")
  self.widgets.generateBtn = self.widgets.content:getChildByPath("generateBtn")
  self.widgets.opXLeftBtn = self.widgets.content:getChildByPath("operateXPanel.leftBtn")
  self.widgets.opXRightBtn = self.widgets.content:getChildByPath("operateXPanel.rightBtn")
  self.widgets.opYLeftBtn = self.widgets.content:getChildByPath("operateYPanel.leftBtn")
  self.widgets.opYRightBtn = self.widgets.content:getChildByPath("operateYPanel.rightBtn")
  self.widgets.opZLeftBtn = self.widgets.content:getChildByPath("operateZPanel.leftBtn")
  self.widgets.opZRightBtn = self.widgets.content:getChildByPath("operateZPanel.rightBtn")
  self.widgets.opRotateLeftBtn = self.widgets.content:getChildByPath("operateRotatePanel.leftBtn")
  self.widgets.opRotateRightBtn = self.widgets.content:getChildByPath("operateRotatePanel.rightBtn")
  self.widgets.createPanel = self.root:getChildByPath("create")
  self.modelview = self.widgets.modelViewPanel:getOrInitModelView()
  self.cubeview = self.widgets.cubeViewPanel:getOrInitModelView()
  if self.cubeview then
    self.cubeview:setBackground("entity/custommodel/viewcube.omod")
  end
  self.modelview:setActorPosition(0, 30, 0)
  self.modelview:setCameraAngle(0, 0, 0)
  self.modelview:setCameraPosition(0, 100, -500)
  self.cubeview:setBackgroundPos(0, 100, 0)
end

function PackingCMAdjustView:InitView(mode)
  self:attachModelView()
  self:InitOperateView(mode)
end

function PackingCMAdjustView:SetVisible(flag)
  self.root:setVisible(flag)
end

function PackingCMAdjustView:attachModelView()
  local actorbody = CustomModelPacking:getEditActorBody()
  if actorbody and self.modelview then
    self.modelview:attachActorBody(actorbody)
    actorbody:setScale(0.7)
  end
end

function PackingCMAdjustView:InitOperateView(mode)
  if mode == PACKING_CM_MODE_CM then
    self:SetBtnEnabled(self.widgets.opXLeftBtn, false)
    self:SetBtnEnabled(self.widgets.opXRightBtn, false)
    self:SetBtnEnabled(self.widgets.opYLeftBtn, false)
    self:SetBtnEnabled(self.widgets.opYRightBtn, false)
    self:SetBtnEnabled(self.widgets.opZLeftBtn, false)
    self:SetBtnEnabled(self.widgets.opZRightBtn, false)
  else
    self:SetBtnEnabled(self.widgets.opXLeftBtn, true)
    self:SetBtnEnabled(self.widgets.opXRightBtn, true)
    self:SetBtnEnabled(self.widgets.opYLeftBtn, true)
    self:SetBtnEnabled(self.widgets.opYRightBtn, true)
    self:SetBtnEnabled(self.widgets.opZLeftBtn, true)
    self:SetBtnEnabled(self.widgets.opZRightBtn, true)
  end
  self:setlineFrameIconState(true)
end

function PackingCMAdjustView:SetBtnEnabled(btn, flag)
  if btn then
    if flag then
      btn:getChild("bg"):setColor({
        r = 255,
        g = 255,
        b = 255
      })
    else
      btn:getChild("bg"):setColor({
        r = 153,
        g = 153,
        b = 153
      })
    end
    btn:setTouchable(flag)
  end
end

function PackingCMAdjustView:setlineFrameIconState(flag)
  if flag then
    self.widgets.lineFrameIcon:setIcon("ui://common/ico_model_xianshi")
  else
    self.widgets.lineFrameIcon:setIcon("ui://common/ico_model_yincang")
  end
end
