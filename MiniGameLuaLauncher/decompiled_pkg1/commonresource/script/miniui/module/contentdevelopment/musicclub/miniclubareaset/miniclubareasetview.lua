local MiniClubAreaSetView = Class("MiniClubAreaSetView", ClassList.UIBaseView)

function MiniClubAreaSetView:Create(param)
  return ClassList.MiniClubAreaSetView.new(param)
end

function MiniClubAreaSetView:Init(param)
end

function MiniClubAreaSetView:InitUI()
  self.widgets.helpPanel:getChild("lbl_content"):setText(GenerateUBBStr(GetS(111530)))
  self.widgets.lbl_presetSong:setText(GetS(111549))
end

function MiniClubAreaSetView:RenderListItem(itemIdx, itemObj, awardID)
  if awardID then
    local texture = MiniuiGetItemIconTexture(awardID)
    itemObj:getChild("award_img"):setTexture(texture)
  else
    itemObj:getChild("award_img"):setURL("items/unknown.png")
  end
end

function MiniClubAreaSetView:UpdatePresetSongNum(list)
  local data = list or GetInst("musicLibraryManager"):ReadUserData()
  data.presetSongList = data.presetSongList or {}
  self.widgets.lbl_presetSongNum:setText(string.format("%d/15", #data.presetSongList))
end

function MiniClubAreaSetView:UpdateSongBtnCompPos()
  local listData = GetInst("MiniClubInterface"):GetCurBlockSetData() or {}
  self.basePosTbl = self.basePosTbl or {
    self.widgets.btn_addsong:getPosition(),
    self.widgets.lbl_presetSong:getPosition(),
    self.widgets.lbl_presetSongNum:getPosition(),
    self.widgets.lbl_presetSongTitle:getPosition()
  }
  local offsetY = 0
  local num = #listData
  if num == 0 then
    offsetY = -150
  elseif 1 <= num and num <= 5 then
    offsetY = -101
  elseif 6 <= num and num <= 10 then
    offsetY = 0
  end
  self.widgets.btn_addsong:setPosition(self.basePosTbl[1].x, self.basePosTbl[1].y + offsetY)
  self.widgets.lbl_presetSong:setPosition(self.basePosTbl[2].x, self.basePosTbl[2].y + offsetY)
  self.widgets.lbl_presetSongNum:setPosition(self.basePosTbl[3].x, self.basePosTbl[3].y + offsetY)
  self.widgets.lbl_presetSongTitle:setPosition(self.basePosTbl[4].x, self.basePosTbl[4].y + offsetY)
end

return MiniClubAreaSetView
