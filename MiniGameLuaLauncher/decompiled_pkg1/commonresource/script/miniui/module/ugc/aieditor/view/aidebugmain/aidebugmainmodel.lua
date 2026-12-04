local AIDebugMainModel = Class("AIDebugMainModel", ClassList.UIBaseModel)

function AIDebugMainModel:Create(param)
  return ClassList.AIDebugMainModel.new(param)
end

function AIDebugMainModel:Init(param)
  self.super:Init(param)
  self.data.frameState = nil
  self.data.canvasSize = nil
  self.data.stretchCanvasSizeEnable = false
  self.data.dragCanvasEnable = false
  self.data.leftBtnGap = nil
  self.data.runnnigGTween = nil
  self.data.btreeID = nil
  self.data.btreeUUID = nil
  self.data.btreeObjID = nil
  self.data.btreeDepth = 0
  self.data.questionTimer = nil
  self.data.runningExplainGTween = nil
end

function AIDebugMainModel:SetFrameState(state)
  if type(state) ~= "number" then
    return
  end
  self.data.frameState = state
end

function AIDebugMainModel:GetFrameState()
  return self.data.frameState
end

function AIDebugMainModel:SetCanvasSize(canvasSize)
  if type(canvasSize) ~= "table" or type(canvasSize.width) ~= "number" or type(canvasSize.height) ~= "number" then
    return
  end
  self.data.canvasSize = canvasSize
end

function AIDebugMainModel:GetCanvasSize()
  return self.data.canvasSize
end

function AIDebugMainModel:SetStretchCanvasSizeEnable(enable)
  if type(enable) ~= "boolean" then
    return
  end
  self.data.stretchCanvasSizeEnable = enable
end

function AIDebugMainModel:GetStretchCanvasSizeEnable()
  return self.data.stretchCanvasSizeEnable
end

function AIDebugMainModel:SetDragCanvasEnable(enable)
  if type(enable) ~= "boolean" then
    return
  end
  self.data.dragCanvasEnable = enable
end

function AIDebugMainModel:GetDragCanvasEnable()
  return self.data.dragCanvasEnable
end

function AIDebugMainModel:SetLeftBtnGap(gap)
  if type(gap) ~= "number" then
    return
  end
  self.data.leftBtnGap = gap
end

function AIDebugMainModel:GetLeftBtnGap()
  return self.data.leftBtnGap
end

function AIDebugMainModel:SetRunningGTween(tweener)
  self.data.runnnigGTween = tweener
end

function AIDebugMainModel:GetRunningGTween()
  return self.data.runnnigGTween
end

function AIDebugMainModel:SetBTreeID(btreeID)
  self.data.btreeID = btreeID
end

function AIDebugMainModel:GetBTreeID()
  return self.data.btreeID
end

function AIDebugMainModel:SetBTreeUUID(btreeUUID)
  self.data.btreeUUID = btreeUUID
end

function AIDebugMainModel:GetBTreeUUID()
  return self.data.btreeUUID
end

function AIDebugMainModel:GetBTreeObjID()
  return self.data.btreeObjID
end

function AIDebugMainModel:SetBTreeObjID(objID)
  self.data.btreeObjID = objID
end

function AIDebugMainModel:AddBTreeDepth()
  if type(self.data.btreeDepth) ~= "number" then
    return
  end
  self.data.btreeDepth = self.data.btreeDepth + 1
end

function AIDebugMainModel:SetQuestionTimer(timer)
  self.data.questionTimer = timer
end

function AIDebugMainModel:GetQuestionTimer()
  return self.data.questionTimer
end

function AIDebugMainModel:SetRunningExplainGTween(tweener)
  self.data.runningExplainGTween = tweener
end

function AIDebugMainModel:GetRunningExplainGTween()
  return self.data.runningExplainGTween
end
