local deleteFunctionTipView = Class("deleteFunctionTipView", ClassList.UIBaseView)

function deleteFunctionTipView:Create(param)
  return ClassList.deleteFunctionTipView.new(param)
end

function deleteFunctionTipView:Init(param)
  self.super:Init(param)
end

function deleteFunctionTipView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end

function deleteFunctionTipView:ListItemRenderer(data, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  if obj then
    local str = string.format("%d.%s: %d%s", idx + 1, data.name, data.count, GetS(300184))
    obj:getChild("text"):setText(str)
  end
end
