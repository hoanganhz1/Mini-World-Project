local MiniUIRiddlesMainView = Class("MiniUIRiddlesMainView")

function MiniUIRiddlesMainView:onLoad()
  local obj = self.rootNode:getChild("n6")
  self.ribbon = self.rootNode:getChild("n10")
  self.ribbon:setVisible(false)
  local riddle = tolua.cast(self.rootNode:getChildInGroup(obj, "frame_riddle"), "miniui.GComponent")
  self.closeBtn = riddle:getChild("btn_close")
  self.riddle_text = tolua.cast(self.rootNode:getChildInGroup(obj, "r_title_subject"), "miniui.GComponent")
  self.btn_answer0 = tolua.cast(self.rootNode:getChildInGroup(obj, "btn_answer1"), "miniui.GComponent")
  self.btn_answer1 = tolua.cast(self.rootNode:getChildInGroup(obj, "btn_answer2"), "miniui.GComponent")
  self.btn_answer2 = tolua.cast(self.rootNode:getChildInGroup(obj, "btn_answer3"), "miniui.GComponent")
  self.btn_answer0_text = self.btn_answer0:getChild("title")
  self.btn_answer1_text = self.btn_answer1:getChild("title")
  self.btn_answer2_text = self.btn_answer2:getChild("title")
  self.loader_icon0 = self.btn_answer0:getChild("loader_icon")
  self.loader_icon1 = self.btn_answer1:getChild("loader_icon")
  self.loader_icon2 = self.btn_answer2:getChild("loader_icon")
  self.selectController0 = self.btn_answer0:getController("tpResult")
  self.selectController1 = self.btn_answer1:getController("tpResult")
  self.selectController2 = self.btn_answer2:getController("tpResult")
  self.selectController0:setSelectedIndex(3)
  self.selectController1:setSelectedIndex(3)
  self.selectController2:setSelectedIndex(3)
end

function hideOtherUI()
  getglobal("GongNengFrame"):Hide()
  PlayMainFrameUIHide()
  return true
end

function showOtherUI()
  getglobal("GongNengFrame"):Show()
  PlayMainFrameUIShow()
end
