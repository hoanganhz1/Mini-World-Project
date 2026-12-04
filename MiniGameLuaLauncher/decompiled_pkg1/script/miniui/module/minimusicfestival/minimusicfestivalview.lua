local MiNiMusicFestivalView = Class("MiNiMusicFestivalView", ClassList.UIBaseView)

function MiNiMusicFestivalView:Create(param)
  return ClassList.MiNiMusicFestivalView.new(param)
end

function MiNiMusicFestivalView:Init(param)
end

function MiNiMusicFestivalView:UpdateXuMengYuanBg()
  self.widgets.bg_xumengyuan04:setURL("ui/mobile/texture0/bigtex/bg_xumengyuan04.png")
  self.widgets.img_xumengyuan:setURL("ui/mobile/texture0/bigtex/img_xumengyuan.png")
  self.widgets.img_xumengyuan_title02:setURL("ui/mobile/texture0/bigtex/img_xumengyuan_title02.png")
  self.widgets.bg_xumengyuan01:setURL("ui/mobile/texture0/bigtex/bg_xumengyuan01.png")
  self.widgets.bg_xumengyuan02:setURL("ui/mobile/texture0/bigtex/bg_xumengyuan02.png")
  self.widgets.bg_xumengyuan03:setURL("ui/mobile/texture0/bigtex/bg_xumengyuan03.png")
  self.widgets.img_xumengyuan_title01:setURL("ui/mobile/texture0/bigtex/img_xumengyuan_title01.png")
end

function MiNiMusicFestivalView:UpdateAiQiYiBg()
  self.widgets.bg_musicfestival_hxl:setURL("ui/mobile/texture0/bigtex/bg_musicfestival_hxl.png")
  self.widgets.bg_musicfestival_hxlboard:setURL("ui/mobile/texture0/bigtex/bg_musicfestival_hxlboard.png")
  self.widgets.img_hxl_titel:setURL("ui/mobile/texture0/bigtex/img_hxl_titel.png")
  self.widgets.bg_hxl_unopened01:setURL("ui/mobile/texture0/bigtex/bg_hxl_unopened01.png")
  self.widgets.btnJoinAiQiYI:getChild("n1"):setText("\232\191\155\229\133\165\229\156\176\229\155\190")
end

function MiNiMusicFestivalView:UpdateMusicBg()
  self.widgets.bg_musicfestival_01:setURL("ui/mobile/texture0/bigtex/bg_musicfestival_01.png")
  self.widgets.bg_musicfestival_02:setURL("ui/mobile/texture0/bigtex/bg_musicfestival_02.png")
  self.widgets.img_lingying:setURL("ui/mobile/texture0/bigtex/img_lingying.png")
  self.widgets.img_musicfestival_title:setURL("ui/mobile/texture0/bigtex/img_musicfestival_title.png")
end

function MiNiMusicFestivalView:UpdateShopBg()
  self.widgets.bg_musicfestival_04:setURL("ui/mobile/texture0/bigtex/bg_musicfestival_04.png")
  self.widgets.img_table:setURL("ui/mobile/texture0/bigtex/img_table.png")
end

function MiNiMusicFestivalView:UpdateShopList()
end

function MiNiMusicFestivalView:InitActor()
  local comp = self.widgets.modelview
  if not comp.getOrInitModelView then
    return
  end
  self.player = UIActorBodyManager:getAvatarBody(97, false)
  local view = comp:getOrInitModelView()
  if view then
    view:attachActorBody(self.player)
    self.player:playAnimBySeqId(0)
  end
end

function MiNiMusicFestivalView:GetActor()
  return self.player
end

function MiNiMusicFestivalView:GetActorView()
  return self.widgets.modelview:getOrInitModelView()
end

function MiNiMusicFestivalView:detach()
  self.widgets.modelview:detachActorBody(self.player, 0)
end

function MiNiMusicFestivalView:UpdateMusicMapBg()
  self.widgets.bg_musicfestival_05:setURL("ui/mobile/texture0/bigtex/bg_musicfestival_05.png")
  self.widgets.img_music:setURL("ui/mobile/texture0/bigtex/img_music.png")
  self.widgets.img_musicfestival_title02:setURL("ui/mobile/texture0/bigtex/img_musicfestival_title02.png")
end
