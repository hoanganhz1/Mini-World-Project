local MiniUICommonNodeClass = Class("MiniUICommonNodeClass")

function MiniUICommonNodeClass:setRoot(rootNode)
  self.rootNode = rootNode
end

function MiniUICommonNodeClass:init(param)
end

function MiniUICommonNodeClass:onLoad()
end

function MiniUICommonNodeClass:onShow()
end

function MiniUICommonNodeClass:onHide()
end

function MiniUICommonNodeClass:onRemove()
end

function MiniUICommonNodeClass:setOperateUI(bOper)
  if not ClientCurGame or not ClientCurGame.setOperateUI then
    return
  end
  self.operateCount = self.operateCount or 0
  if bOper then
    if self.operateCount == 0 then
      self.operateCount = self.operateCount + 1
      ClientCurGame:setOperateUI(true)
    end
  elseif self.operateCount > 0 then
    self.operateCount = self.operateCount - 1
    ClientCurGame:setOperateUI(false)
  end
end
