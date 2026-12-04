local activity_douluo_stage1View = Class("activity_douluo_stage1View", ClassList.UIBaseView)

function activity_douluo_stage1View:Create(param)
  return ClassList.activity_douluo_stage1View.new(param)
end

function activity_douluo_stage1View:Init(param)
  self.super:Init(param)
end

function activity_douluo_stage1View:InitView()
  self.root:SetFrameLevel(5)
end

function activity_douluo_stage1View:RefreshBg()
  self.widgets.bg1:setURL("ui/mobile/texture0/bigtex/img_douluobg01_stage01.png")
  self.widgets.bg2:setURL("ui/mobile/texture0/bigtex/img_douluobg02_stage01.png")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.widgets.image_title:setURL("ui://activity_douluo_comtitle/c_lang_title/douluo_stage1title_" .. get_game_lang())
end
