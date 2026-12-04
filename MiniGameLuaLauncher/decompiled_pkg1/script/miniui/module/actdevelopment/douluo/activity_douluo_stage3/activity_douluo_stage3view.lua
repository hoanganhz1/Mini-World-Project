local activity_douluo_stage3View = Class("activity_douluo_stage3View", ClassList.UIBaseView)

function activity_douluo_stage3View:Create(param)
  return ClassList.activity_douluo_stage3View.new(param)
end

function activity_douluo_stage3View:Init(param)
  self.super:Init(param)
end

function activity_douluo_stage3View:InitView()
  self.root:makeFullScreen()
  self.root:SetFrameLevel(5)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:getChild("loader_img_douluo_stage3_bg01"):setURL("ui/mobile/texture0/bigtex/img_douluo_stage3_bg01.png")
  self.root:getChild("loader_img_douluo_stage3_model01"):setURL("ui/mobile/texture0/bigtex/img_douluo_stage3_model01.png")
  self.root:getChild("loader_img_douluo_stage3_model02"):setURL("ui/mobile/texture0/bigtex/img_douluo_stage3_model02.png")
  self.root:getChild("loader_img_douluo_stage3_model03"):setURL("ui/mobile/texture0/bigtex/img_douluo_stage3_model03.png")
  self.widgets.image_title:setURL("ui://activity_douluo_comtitle/c_lang_title/douluo_stage3title_" .. get_game_lang())
end
