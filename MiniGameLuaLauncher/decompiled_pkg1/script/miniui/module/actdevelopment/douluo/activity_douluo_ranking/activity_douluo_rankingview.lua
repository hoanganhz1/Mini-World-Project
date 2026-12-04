local activity_douluo_rankingView = Class("activity_douluo_rankingView", ClassList.UIBaseView)

function activity_douluo_rankingView:Create(param)
  return ClassList.activity_douluo_rankingView.new(param)
end

function activity_douluo_rankingView:Init(param)
  self.super:Init(param)
end

function activity_douluo_rankingView:InitView()
  self.root:SetFrameLevel(5)
  local bg_loader = self.root:getChild("loader_bg01")
  bg_loader:setURL("ui/mobile/texture0/bigtex/img_douluo_rank_bg1.png")
  local bg_loader2 = self.root:getChild("loader_bg02")
  bg_loader2:setURL("ui/mobile/texture0/bigtex/img_douluo_rank_bg2.png")
  local bg_loader3 = self.root:getChild("loader_img_douluo_rank_bg3")
  bg_loader3:setURL("ui/mobile/texture0/bigtex/img_douluo_rank_bg3.png")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.widgets.image_title:setURL("ui://activity_douluo_comtitle/c_lang_title/douluo_ranktitle_" .. get_game_lang())
end
