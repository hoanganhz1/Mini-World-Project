local AIDebugMainAutoGen = Class("AIDebugMainAutoGen", ClassList.MiniUICommonNodeClass)
local AIDebugMainCtrl, AIDebugMainModel, AIDebugMainView = GetInst("MiniUIManager"):GetMVC("AIDebugMainAutoGen")

function AIDebugMainAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("AIDebugMainAutoGen", {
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

function AIDebugMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function AIDebugMainAutoGen:onHide()
  self.ctrl:Reset()
end

function AIDebugMainAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function AIDebugMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.stretchCanvasBtn, UIEventType_TouchBegin, function(obj, context)
    if self.StretchCanvasBtnTouchBegin then
      self:StretchCanvasBtnTouchBegin(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.stretchCanvasBtn, UIEventType_TouchMove, function(obj, context)
    local movePos = context:getInput():getPosition()
    if self.StretchCanvasBtnTouchMove then
      self:StretchCanvasBtnTouchMove(obj, context, movePos)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.stretchCanvasBtn, UIEventType_TouchEnd, function(obj, context)
    if self.StretchCanvasBtnTouchEnd then
      self:StretchCanvasBtnTouchEnd(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.stretchBtn, UIEventType_Click, function(obj, context)
    if self.StretchBtnClick then
      self:StretchBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.startStopBtn, UIEventType_Click, function(obj, context)
    if self.StartStopBtnClick then
      self:StartStopBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.runOneFrameBtn, UIEventType_Click, function(obj, context)
    if self.RunOneFrameBtnClick then
      self:RunOneFrameBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.pickActorBtn, UIEventType_Click, function(obj, context)
    if self.PickActorBtnClick then
      self:PickActorBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.dragFrameBtn, UIEventType_TouchBegin, function(obj, context)
    if self.DragFrameBtnTouchBegin then
      self:DragFrameBtnTouchBegin(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.dragFrameBtn, UIEventType_TouchMove, function(obj, context)
    local movePos = context:getInput():getPosition()
    if self.DragFrameBtnTouchMove then
      self:DragFrameBtnTouchMove(obj, context, movePos)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.dragFrameBtn, UIEventType_TouchEnd, function(obj, context)
    if self.DragFrameBtnTouchEnd then
      self:DragFrameBtnTouchEnd(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.questionBtn, UIEventType_Click, function(obj, context)
    if self.QuestionBtnClick then
      self:QuestionBtnClick(obj, context)
    end
  end)
end

function AIDebugMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.canvasContainer = self.root:getChild("container")
  self.widgets.canvas = self.root:getChild("canvas")
  self.widgets.stretchCanvasBtn = self.root:getChild("stretch_canvas")
  self.widgets.verticalContainer = self.root:getChild("vertical")
  self.widgets.stretchBtn = self.root:getChild("stretch")
  self.widgets.startStopBtn = self.root:getChild("start_stop")
  self.widgets.runOneFrameBtn = self.root:getChild("run_one_frame")
  self.widgets.pickActorBtn = self.root:getChild("pick")
  self.widgets.dragFrameBtn = self.root:getChild("drag")
  self.widgets.questionBtn = self.root:getChild("question")
  self.widgets.explainVertical = self.root:getChild("explain_vertical")
  self.widgets.stretchExplain = self.root:getChild("stretch_explain")
  self.widgets.startStopExplain = self.root:getChild("start_stop_explain")
  self.widgets.runOneFrameExplain = self.root:getChild("run_one_frame_explain")
  self.widgets.pickExplain = self.root:getChild("pick_explain")
  self.widgets.dragExplain = self.root:getChild("drag_explain")
  self.widgets.emptyTip = self.root:getChild("empty_tip")
end
