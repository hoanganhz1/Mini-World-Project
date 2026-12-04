local main_magicRewardView = Class("main_magicRewardView", ClassList.UIBaseView)

function main_magicRewardView:Create(param)
  return ClassList.main_magicRewardView.new(param)
end

function main_magicRewardView:Init(param)
  self.super:Init(param)
end

function main_magicRewardView:InitView()
  GetInst("MagicForgeActInterface"):setLanguageTexture(self.root:getChild("img_gxhd"), "img_gxhd.png")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end
