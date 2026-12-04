local BattleEndShadeFrameView = Class("BattleEndShadeFrameView", ClassList.UIBaseView)

function BattleEndShadeFrameView:Create(param)
  return ClassList.BattleEndShadeFrameView.new(param)
end

function BattleEndShadeFrameView:Init(param)
end

function BattleEndShadeFrameView:InitView()
  self.widgets.bg:setAlpha(0)
  self.widgets.result:setVisible(false)
  self.widgets.modelview:setVisible(true)
  self:deleteBackgroundEffect("particles/Ribbon_1.ent")
  self:deleteBackgroundEffect("particles/Ribbon_2.ent")
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(1001)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function BattleEndShadeFrameView:deleteBackgroundEffect(effectName)
  if effectName and type(effectName) == "string" then
    self.widgets.modelview:deleteBackgroundEffect(effectName)
  end
end

function BattleEndShadeFrameView:addBackgroundEffect(effectName, x, y, z)
  if not (x and y) or not z then
    return
  end
  if effectName and type(effectName) == "string" then
    self.widgets.modelview:addBackgroundEffect(effectName, x, y, z)
  end
end

function BattleEndShadeFrameView:setResultText(text)
  if text and type(text) == "string" then
    self.widgets.result:setText(text)
  end
end
