local IceFieldGetPageView = Class("IceFieldGetPageView", ClassList.UIBaseView)

function IceFieldGetPageView:Create(param)
  return ClassList.IceFieldGetPageView.new(param)
end

function IceFieldGetPageView:Init(param)
  self.super:Init(param)
end

function IceFieldGetPageView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end

function IceFieldGetPageView:List_propsItemRenderer(comp, idx, obj, award)
  local item = tolua.cast(obj, "miniui.GComponent")
  local loader_icon = item:getChild("loader_icon")
  local title_number = item:getChild("title_number")
  local title_name = item:getChild("title_name")
  title_number:setText("x" .. award.num)
  if award.id then
    item:getController("c1"):setSelectedIndex(1)
    loader_icon:setTexture(MiniuiGetItemIconTexture(award.id))
    local itemDef = ItemDefCsv:get(award.id)
    if itemDef then
      title_name:setText(itemDef.Name)
    end
  else
    title_name:setText(GetS(9320001))
    item:getController("c1"):setSelectedIndex(0)
  end
end
