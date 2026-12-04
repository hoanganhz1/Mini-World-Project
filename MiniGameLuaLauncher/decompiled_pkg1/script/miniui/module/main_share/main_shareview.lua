local main_shareView = Class("main_shareView", ClassList.UIBaseView)

function main_shareView:Create(param)
  return ClassList.main_shareView.new(param)
end

function main_shareView:Init(param)
  self.super:Init(param)
end

function main_shareView:InitView(param)
  self.backCom = self.root:getChild("backComponent")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(1000)
  local _trans = self.root:getTransition("paizhao")
  GetInst("MiniUIComponents"):run(_trans, "Transition.play", function()
  end, 1, 0)
  if param.shareType == MapShareType.Map then
    self:MapShareInit(param)
    GetClientInfo():setClickEffectEnabled(false)
  elseif param.shareType == MapShareType.MiniBeans then
    self.widgets.typeCtrl:setSelectedIndex(1)
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(1000)
    self:MiniBeansShareInit(param)
    self.widgets.back:setIcon(param.pixPath)
  elseif param.shareType == MapShareType.WeekendGift then
    self.widgets.typeCtrl:setSelectedIndex(2)
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(5500)
    self:WeekendGiftShareInit(param)
    self.widgets.back:setIcon(param.imgPath)
  elseif param.shareType == MapShareType.Treasure then
    self.widgets.typeCtrl:setSelectedIndex(3)
    self:TreasureShareInit(param)
    self.widgets.back:setIcon(param.imgPath)
    self:HideWeekendGiftTitle()
  elseif param.shareType == MapShareType.TangPeople then
    self.widgets.typeCtrl:setSelectedIndex(4)
    self:TangPeopleInit(param)
    self.widgets.back:setIcon(param.imgPath)
    self:HideWeekendGiftTitle()
    self.root:getChildByPath("n59"):setText(GetS(102075))
  end
  if check_apiid_ver_conditions(ns_version.qq_share.qq) then
    self.widgets.buttonfxQQ:setVisible(true)
  end
  if check_apiid_ver_conditions(ns_version.qq_share.wx) then
    self.widgets.buttonfxWx:setVisible(true)
  end
  self:RefreshBtn()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function main_shareView:RefreshBtn()
  local bShow = false
  if GetClientInfo and GetClientInfo():isPC() then
    bShow = false
  end
  self.widgets.buttonfxWx:setVisible(bShow)
  self.widgets.buttonfxQQ:setVisible(bShow)
end

function main_shareView:MapShareInit(param)
  self.widgets.back:setIcon(param.imagePath)
end

function main_shareView:MiniBeansShareInit(param)
  t_share_data.imgPath = param.imgPath and param.imgPath or ""
  t_share_data.title = GetS(1000277)
  local temp = tostring(50) .. GetS(3841)
  t_share_data.text = GetS(1000281, temp)
end

function main_shareView:SetMapInfo(param)
  if param.map then
    t_share_data.title = param.map.name
    MapDescShareSetIcoAndFrame(self.widgets.ico, self.widgets.icoFrame, param.map)
    local download_num = param.map.download_count or 0
    param.shareNum = GetSharePercentage(download_num)
    local sharetext = param.shareNum .. "%"
  elseif param.worldDesc then
    MapShareSetIcoAndFrame(self.widgets.ico, self.widgets.icoFrame, param.worldDesc)
    t_share_data.imgPath = param.pixPath
    if IsInHomeLandMap and IsInHomeLandMap() then
      t_share_data.title = GetS(1000276)
      t_share_data.text = GetS(1000280)
    else
      t_share_data.title = GetS(1000275, param.worldDesc.realNickName)
      t_share_data.text = GetS(1000279)
    end
  end
end

function main_shareView:WeekendGiftShareInit(param)
  t_share_data.imgPath = ""
  t_share_data.title = param.title and param.title or "\229\145\168\230\156\171\233\153\144\230\151\182\229\165\189\231\164\188"
  t_share_data.text = param.content and param.content or "\229\145\168\230\156\171\229\188\128\229\165\189\231\164\188\239\188\129\233\162\134\233\153\144\229\174\154\230\176\184\228\185\133\231\154\174\232\130\164\231\162\142\231\137\135"
end

function main_shareView:TreasureShareInit(param)
  t_share_data.imgPath = ""
  t_share_data.title = param.title and param.title or "\229\191\171\230\157\165\228\184\186\229\155\189\229\174\157\229\187\186\231\173\145\230\138\149\231\165\168\229\144\167"
  t_share_data.text = param.content and param.content or "\229\155\189\229\174\157\229\164\141\229\136\187\232\174\161\229\136\146\229\134\179\232\181\155\232\191\155\232\161\140\228\184\173\239\188\140\230\157\165\228\184\186\228\189\160\229\150\156\230\172\162\231\154\132\228\189\156\229\147\129\230\138\149\231\165\168\232\181\162\229\165\150\229\138\177~\227\128\130"
end

function main_shareView:HideWeekendGiftTitle()
  self.root:getChildByPath("n71"):setVisible(false)
  self.root:getChildByPath("n50"):setVisible(false)
end

function main_shareView:TangPeopleInit(param)
  t_share_data.imgPath = ""
  t_share_data.title = param.title and param.title or GetS(102081)
  t_share_data.text = param.content and param.content or GetS(102082)
end

return main_shareView
