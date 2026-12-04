local main_birthday_party_countdownView = Class("main_birthday_party_countdownView", ClassList.UIBaseView)

function main_birthday_party_countdownView:Create(param)
  return ClassList.main_birthday_party_countdownView.new(param)
end

function main_birthday_party_countdownView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(100)
  end
end

function main_birthday_party_countdownView:InitView()
  self.root:getChild("loader_bg"):setIcon("ui/mobile/texture0/bigtex/img_bg_birthday.png")
  self.root:getChild("loader_cake"):setIcon("ui/mobile/texture0/bigtex/img_cake_birthday.png")
  self.root:getChild("loader_gift_left"):setIcon("ui/mobile/texture0/bigtex/img_gift_left_birthday.png")
  self.root:getChild("loader_gift_right"):setIcon("ui/mobile/texture0/bigtex/img_gift_right_birthday.png")
  self.root:getChild("loader_title"):setIcon("ui/mobile/texture0/bigtex/img_title.png")
  self.widgets.tips:setVisible(false)
  local data = BirthdayPartyMgr:GetPlayerData()
  if data then
    self.root:getChild("text_time"):setText(GetS(1110100, data.birthMon, data.birthDay))
    local _, desc = BirthdayPartyMgr:GetConstellationByMonDay(data.birthMon, data.birthDay)
    self.root:getChild("text_constellation"):setText(desc)
    local hundred = math.modf(data.leaving_time_day / 100 % 10)
    local ten = math.modf(data.leaving_time_day / 10 % 10)
    local individual = math.modf(data.leaving_time_day % 10)
    self.root:getChild("m1_title_hundred"):setText(hundred)
    self.root:getChild("m1_title_ten"):setText(ten)
    self.root:getChild("m1_title_individual"):setText(individual)
  end
end

return main_birthday_party_countdownView
