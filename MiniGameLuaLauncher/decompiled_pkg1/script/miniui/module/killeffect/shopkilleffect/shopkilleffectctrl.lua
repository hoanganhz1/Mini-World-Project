local ShopKillEffectCtrl = Class("ShopKillEffectCtrl", ClassList.UIBaseCtrl)

function ShopKillEffectCtrl:Create(param)
  return ClassList.ShopKillEffectCtrl.new(param)
end

function ShopKillEffectCtrl:Init(param)
  self.super:Init(param)
end

function ShopKillEffectCtrl:Start()
  self.super:Start()
  self.view:InitView()
  local effectName = self.model:GetIncomingParam().effectName
  effectName = effectName or "shanguang"
  local effect = UIPackage:createObject("zhongzhongyiji", effectName)
  local parent = self.view.root:getChild("n0")
  parent:addChild(effect)
  effect:setPosition(0, 0)
end

function ShopKillEffectCtrl:Refresh()
  self.super:Refresh()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:makeFullScreen()
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end

function ShopKillEffectCtrl:Reset()
  self.super:Reset()
end

function ShopKillEffectCtrl:FGUIHandleEvent(eventName)
end

function ShopKillEffectCtrl:N6Click()
  GetInst("MiniUIManager"):CloseUI("ShopKillEffectAutoGen")
end
