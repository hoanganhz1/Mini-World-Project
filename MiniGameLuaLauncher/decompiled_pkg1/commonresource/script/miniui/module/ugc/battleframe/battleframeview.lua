local BattleFrameView = Class("BattleFrameView", ClassList.UIBaseView)

function BattleFrameView:Create(param)
  return ClassList.BattleFrameView.new(param)
end

function BattleFrameView:Init(param)
end

function BattleFrameView:InitView(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(1000)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self:SetNumItems(0)
end

function BattleFrameView:setTitle(text, color)
  if not (text and type(text) == "string" and color) or type(color) ~= "table" then
    return
  end
  if not self.widgets.title then
    return
  end
  self.widgets.title:setText(text)
  self.widgets.title:setColor(color)
end

function BattleFrameView:SetNumItems(num)
  if not num or type(num) ~= "number" or num < 0 then
    return
  end
  self.widgets.list:setNumItems(num)
end
