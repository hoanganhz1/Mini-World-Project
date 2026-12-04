local SceneEditorPanelView = Class("SceneEditorPanelView", ClassList.UIBaseView)

function SceneEditorPanelView:Create(param)
  return ClassList.SceneEditorPanelView.new(param)
end

function SceneEditorPanelView:Init(param)
  self.super:Init(param)
end

function SceneEditorPanelView:InitView()
end

function SceneEditorPanelView:SetNumItems(count)
  self.widgets.n0PicList:setNumItems(count)
end

function SceneEditorPanelView:ReloadPlayerList()
end

function SceneEditorPanelView:ListItemRenderer(item, itemInfo)
  local bg = item:getChild("n3")
  local text = item:getChild("n2")
  bg:setVisible(true)
  text:setVisible(true)
  text:setColor({
    r = 255,
    g = 255,
    b = 255
  })
  if itemInfo.type == self.define.Empty then
    bg:setVisible(false)
    text:setVisible(false)
  elseif itemInfo.type == self.define.TiTle then
    bg:setVisible(false)
    text:setText(itemInfo.data.text)
    text:setColor({
      r = 250,
      g = 100,
      b = 20
    })
  else
    text:setText(itemInfo.data.text)
  end
end
