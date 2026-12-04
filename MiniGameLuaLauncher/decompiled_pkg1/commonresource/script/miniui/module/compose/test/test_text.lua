local MiniUITest = Class("MiniUITest", ClassList.MiniUICommonNodeClass)

function MiniUITest:init(param)
  if not self.rootNode then
    return
  end
end

function MiniUITest:onLoad()
  if not self.rootNode then
    return
  end
  self.view = {}
  self:registerEventCallbacks()
end

function MiniUITest:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.rootNode, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUITest")
  end)
end
