local countryTreasureView = Class("countryTreasureView", ClassList.UIBaseView)

function countryTreasureView:Create(param)
  return ClassList.countryTreasureView.new(param)
end

function countryTreasureView:Init(param)
end

function countryTreasureView:UpdateBg()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.widgets.bg_mapplan:setURL("ui/mobile/texture0/bigtex/bg_mapplan01.png")
  self.widgets.bg_mapplan02_bottom:setURL("ui/mobile/texture0/bigtex/bg_mapplan02_bottom.png")
  self.widgets.bg_mapplan03:setURL("ui/mobile/texture0/bigtex/m1_bg_mapplan03.png")
end

function countryTreasureView:UpdateText(desc, text, count)
  if 10000000 < count then
    text:setText(desc .. math.floor(count / 10000) .. GetS(3841))
  elseif 1000000 < count then
    text:setText(desc .. string.format("%0.1f", count / 10000) .. GetS(3841))
  elseif 100000 < count then
    text:setText(desc .. string.format("%0.2f", count / 10000) .. GetS(3841))
  elseif 10000 < count then
    text:setText(desc .. string.format("%0.3f", count / 10000) .. GetS(3841))
  else
    text:setText(desc .. count)
  end
end

function countryTreasureView:UpdateMapItem(obj, mapName, mapDownloadNum, mapVoteNum, mapPic)
  local nameTxt = obj:getChild("mapName")
  local mapPicLoader = obj:getChild("mapPic")
  local downloadNumTxt = obj:getChild("downLoadNum")
  local voteNumTxt = obj:getChild("voteNum")
  nameTxt:setText(mapName)
  mapPicLoader:setURL(mapPic)
  local desc1 = "\228\184\139\232\189\189:"
  local desc2 = "\231\165\168\230\149\176:"
  self:UpdateText(desc1, downloadNumTxt, mapDownloadNum)
  self:UpdateText(desc2, voteNumTxt, mapVoteNum)
end

function countryTreasureView:RefreshRewardItem(obj, data)
  local loader = obj:getChildByPath("n11.iconLoader")
  local receive = obj:getChild("n3")
  local itemName = obj:getChild("itemName")
  local goalNum = obj:getChild("goalNum")
  local reachGoalIcon = obj:getChild("n10")
  local normalGoalIcon = obj:getChild("n9")
  print(" data.reward.id", data.reward.id)
  loader:setTexture(MiniuiGetItemIconTexture(data.reward.id))
  local name = DefMgr:getItemDef(data.reward.id).Name
  itemName:setText(name .. " * " .. data.reward.num)
  receive:setVisible(data.reward.haveGot)
  goalNum:setText(data.voteNum)
  reachGoalIcon:setVisible(GetInst("countryTreasureDataMgr").accVoteNum >= data.voteNum)
  normalGoalIcon:setVisible(GetInst("countryTreasureDataMgr").accVoteNum < data.voteNum)
end
