local MiniUIPetExploreFoodSelectMain = Class("MiniUIPetExploreFoodSelectMain", ClassList.MiniUICommonNodeClass)

function MiniUIPetExploreFoodSelectMain:init(param)
  if not self.rootNode then
    return
  end
  self.view:init(param)
  self.model:init(param)
end

function MiniUIPetExploreFoodSelectMain:onLoad()
  if not self.rootNode then
    return
  end
  self.view = ClassList.MiniUIPetExploreFoodSelectMainView.new()
  self.model = ClassList.MiniUIPetExploreFoodSelectMainModel.new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function MiniUIPetExploreFoodSelectMain:onShow()
  self:setOperateUI(true)
end

function MiniUIPetExploreFoodSelectMain:onHide()
end

function MiniUIPetExploreFoodSelectMain:onRemove()
end
