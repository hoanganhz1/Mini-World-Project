local PackingCMAjustView = Class("PackingCMAjustView", ClassList.UIBaseView)

function PackingCMAjustView:Create(param)
  return ClassList.PackingCMAjustView.new(param)
end

function PackingCMAjustView:Init()
  print("PackingCMAjustView:Init:")
  self.operateUI = {
    getglobal("PackingCMAjustOperateX"),
    getglobal("PackingCMAjustOperateY"),
    getglobal("PackingCMAjustOperateZ")
  }
  self.modelview = getglobal("PackingCMAjustOperateModelView")
  self.cubeview = getglobal("PackingCMAjustOperateCubeView")
  self.lineFrameIcon = getglobal("PackingCMAjustOperateLineFrameCtrlBtnIcon")
end

function PackingCMAjustView:Reset()
  print("PackingCMAjustView:Reset:")
  local actorbody = CustomModelPacking:getEditActorBody()
  if actorbody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.modelview:detachActorBody(actorbody)
    else
      actorbody:detachUIModelView(self.modelview)
    end
  end
end

function PackingCMAjustView:InitView(mode)
  self:attachModelView()
  self:InitOperateView(mode)
end

function PackingCMAjustView:InitOperateView(mode)
  for i = 1, #self.operateUI do
    local leftBtnUI = self:GetChild("LeftBtn", self.operateUI[i])
    local rightBtnUI = self:GetChild("RightBtn", self.operateUI[i])
    if mode == PACKING_CM_MODE_CM then
      leftBtnUI:Disable()
      rightBtnUI:Disable()
    else
      leftBtnUI:Enable()
      rightBtnUI:Enable()
    end
  end
  self.lineFrameIcon:SetTexUV("ico_model_xianshi")
end

function PackingCMAjustView:InitModelView()
  print("PackingCMAjustView:InitModelView:")
  self.modelview:setActorPosition(0, 30, 0)
  self.modelview:setCameraAngle(0, 0, 0)
  self.modelview:setCameraPosition(0, 1000, -5000)
  self.cubeview:setBackgroundPosition(0, 100, 0)
end

function PackingCMAjustView:attachModelView()
  local actorbody = CustomModelPacking:getEditActorBody()
  if actorbody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.modelview:attachActorBody(actorbody)
    else
      actorbody:attachUIModelView(self.modelview)
    end
    actorbody:setScale(0.7)
  end
end
