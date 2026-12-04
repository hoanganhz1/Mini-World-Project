local ItemProcessingFrameView = ClassEx("ItemProcessingFrameView", ClassList.UIBaseView)

function ItemProcessingFrameView:Create(param)
  return ClassList.ItemProcessingFrameView.new(param)
end

function ItemProcessingFrameView:Init(param)
  self.super:Init(param)
end

function ItemProcessingFrameView:InitView()
  if isAbroadEvn() then
    self.widgets.btn_wiki:setVisible(IsOpenWikiBtnShow(WikiConfigEnum.Process))
  end
end
