local activity_douluo_stage2View = Class("activity_douluo_stage2View", ClassList.UIBaseView)

function activity_douluo_stage2View:Create(param)
  return ClassList.activity_douluo_stage2View.new(param)
end

function activity_douluo_stage2View:Init(param)
  self.super:Init(param)
end

function activity_douluo_stage2View:InitView()
  self.root:makeFullScreen()
  self.root:SetFrameLevel(5)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:getChild("loader_img_douluo_breakthrough_bg"):setURL("ui/mobile/texture0/bigtex/img_douluo_breakthrough_bg01.png")
  self.root:getChild("loader_img_douluo_breakthrough_bg02"):setURL("ui/mobile/texture0/bigtex/img_douluo_breakthrough_bg02.png")
  self.root:getChild("loader_img_douluo_breakthrough_bg03"):setURL("ui/mobile/texture0/bigtex/img_douluo_breakthrough_bg03.png")
  self.root:getChild("loader_img_douluo_breakthrough_bg04"):setURL("ui/mobile/texture0/bigtex/img_douluo_breakthrough_bg04.png")
  self.root:getChild("loader_img_douluo_breakthrough_bg05"):setURL("ui/mobile/texture0/bigtex/img_douluo_breakthrough_bg05.png")
  self.widgets.image_title:setURL("ui://activity_douluo_comtitle/c_lang_title/douluo_stage2title_" .. get_game_lang())
end
