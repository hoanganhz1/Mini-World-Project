local weaponUseDescView = Class("weaponUseDescView", ClassList.UIBaseView)

function weaponUseDescView:Create(param)
  return ClassList.weaponUseDescView.new(param)
end

function weaponUseDescView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function weaponUseDescView:InitView()
end

function weaponUseDescView:UpdateItem1(item, desc, pic)
  local title = item:getChild("title")
  title:setText(desc)
  local icon = item:getChild("icon")
  icon:setIcon(pic)
end

function weaponUseDescView:UpdateItem2(item, pic1, pic2)
  local icon1 = item:getChild("icon1")
  icon1:setIcon(pic1)
  local icon2 = item:getChild("icon2")
  icon2:setIcon(pic2)
end

function weaponUseDescView:UpdateItem3(item, pic1, pic2, pic3, pic4)
  local icon1 = item:getChild("item1"):getChild("icon")
  icon1:setIcon(pic1)
  local icon2 = item:getChild("item2"):getChild("icon")
  icon2:setIcon(pic2)
  local icon3 = item:getChild("item3"):getChild("icon")
  icon3:setIcon(pic3)
  local icon4 = item:getChild("item4"):getChild("icon")
  icon4:setIcon(pic4)
end

function weaponUseDescView:UpdateView(index)
  local title = self.root:getChild("title")
  local btnDesc = self.root:getChild("btn_next"):getChild("title")
  local progressTitle = self.root:getChild("progress_title")
  progressTitle:setText(string.format("%d/3", index))
  local layer1 = self.root:getChild("layer1")
  local layer2 = self.root:getChild("layer2")
  local layer3 = self.root:getChild("layer3")
  layer1:setVisible(index == 1)
  layer2:setVisible(index == 2)
  layer3:setVisible(index == 3)
  if index == 1 then
    title:setText(GetS(120250))
    btnDesc:setText(GetS(120249))
    self:UpdateItem1(layer1:getChild("item1"), GetS(120251), "ui/mobile/texture0/bigtex/img_gmpf.png")
    self:UpdateItem1(layer1:getChild("item2"), GetS(120252), "ui/mobile/texture0/bigtex/img_sy.png")
  elseif index == 2 then
    title:setText(GetS(120253))
    btnDesc:setText(GetS(120249))
    self:UpdateItem2(layer2:getChild("item1"), "ui/mobile/texture0/bigtex/img_pifuqian.png", "ui/mobile/texture0/bigtex/img_pifuqian2.png")
    self:UpdateItem2(layer2:getChild("item2"), "ui/mobile/texture0/bigtex/img_syq.png", "ui/mobile/texture0/bigtex/img_syq2.png")
    local title1 = layer2:getChild("title1")
    local title2 = layer2:getChild("title2")
    title1:setText(GetS(120254))
    title2:setText(GetS(120255))
  elseif index == 3 then
    title:setText(GetS(120256))
    btnDesc:setText(GetS(969))
    self:UpdateItem3(layer3:getChild("item1"), "items/icon12003.png", "items/icon12005.png", "items/icon11061.png", "ui/gunicons/1.png")
    self:UpdateItem3(layer3:getChild("item2"), "items/icon12050.png", "items/icon12056.png", "items/icon12291.png", "items/icon12291.png")
    layer3:getChild("item2"):setVisible(false)
    local title1 = layer3:getChild("title1")
    local title2 = layer3:getChild("title2")
    title1:setText(GetS(120257))
    title2:setText(GetS(120258))
  end
end

return weaponUseDescView
