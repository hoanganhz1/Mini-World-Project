local main_addfriendsView = Class("main_addfriendsView", ClassList.UIBaseView)

function main_addfriendsView:Create(param)
  return ClassList.main_addfriendsView.new(param)
end

function main_addfriendsView:Init(param)
  self.super:Init(param)
end

function main_addfriendsView:InitView()
  self.root:getChildByPath("frame_board.loader_board"):setURL("ui/mobile/texture0/bigtex/img_addfriends_board1.png")
  self.root:getChildByPath("frame_board.loader_avatar"):setURL("ui/mobile/texture0/bigtex/img_addfriends_avatar.png")
  self.root:getChildByPath("frame_board_backflow.loader_board"):setURL("ui/mobile/texture0/bigtex/img_addfriends_board1.png")
  self.root:getChildByPath("frame_board_backflow.loader_avatar"):setURL("ui/mobile/texture0/bigtex/img_addfriends_avatar.png")
  self.root:getChildByPath("frame_board_state.loader_board"):setURL("ui/mobile/texture0/bigtex/img_addfriends_board2.png")
  self.root:getChildByPath("frame_board_state.loader_avatar"):setURL("ui/mobile/texture0/bigtex/img_addfriends_avatar.png")
  self.widgets.title_info00_01 = self.root:getChild("title_info00_01")
  self.widgets.loader_head01 = self.root:getChild("loader_head01")
  self.widgets.loader_head02 = self.root:getChild("loader_head02")
  self.widgets.loader_headframe02 = self.root:getChild("loader_headframe02")
  self.widgets.loader_map01 = self.root:getChild("loader_map01")
  self.widgets.title_info01_01 = self.root:getChild("title_info01_01")
  self.widgets.title_info01_02 = self.root:getChild("title_info01_02")
  self.widgets.title_info02_00 = self.root:getChild("title_info02_00")
  self.widgets.title_info03_00 = self.root:getChild("title_info03_00")
  self.widgets.txt_type = self.root:getChild("txt_type")
  self.widgets.txt_mapname = self.root:getChild("txt_mapname")
end
