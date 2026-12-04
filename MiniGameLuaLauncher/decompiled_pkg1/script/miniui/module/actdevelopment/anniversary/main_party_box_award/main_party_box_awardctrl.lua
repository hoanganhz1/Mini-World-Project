local main_party_box_awardCtrl = Class("main_party_box_awardCtrl", ClassList.UIBaseCtrl)

function main_party_box_awardCtrl:Create(param)
  return ClassList.main_party_box_awardCtrl.new(param)
end

function main_party_box_awardCtrl:Init(param)
  self.super:Init(param)
end

function main_party_box_awardCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_party_box_awardCtrl:Refresh()
  self.super:Refresh()
  local config = GetInst("ActivityAnniversaryManager"):getPartyBoxConfig()
  self.view.widgets.list_reward:setNumItems(#config.shareRoll.awards)
  self.view.widgets.list_probability:setNumItems(#config.shareRoll.awards)
end

function main_party_box_awardCtrl:Reset()
  self.super:Reset()
end

function main_party_box_awardCtrl:FGUIHandleEvent(eventName)
end

function main_party_box_awardCtrl:FrameClosebtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_party_box_awardAutoGen")
end

function main_party_box_awardCtrl:CloseTipsClick(obj, context)
  self.view:showTips(0)
end

function main_party_box_awardCtrl:Btn_award_rateClick(obj, context)
  self.view:showTips(1)
end

function main_party_box_awardCtrl:List_rewardItemRenderer(comp, idx, obj)
  local config = GetInst("ActivityAnniversaryManager"):getPartyBoxConfig()
  if config then
    local index = idx + 1
    local award = config.shareRoll.awards[index]
    if award then
      local item = tolua.cast(obj, "miniui.GComponent")
      local awardIcon = item:getChild("loader_reward")
      local textName = item:getChild("title_name")
      local itemId = award.itemId
      if itemId == "mis_item_3" then
        itemId = GetInst("ActivityAnniversaryManager"):GetSpecialItemId()
      end
      itemId = tonumber(itemId)
      local tex = MiniuiGetItemIconTexture(itemId)
      awardIcon:setTexture(tex)
      local itemDef = ItemDefCsv:get(itemId)
      textName:setText(itemDef.Name .. "X" .. award.num)
      local awardBtn = item:getChild("btn_award")
      GetInst("MiniUIEventDispatcher"):addEventListener(awardBtn, UIEventType_Click, function(obj, context)
        SetMTipsInfo(-1, "", false, itemId)
        UpdateMTipsPosForMiniUINode(obj)
      end)
    end
  end
end

function main_party_box_awardCtrl:List_probabilityItemRenderer(comp, idx, obj)
  local config = GetInst("ActivityAnniversaryManager"):getPartyBoxConfig()
  if config then
    local index = idx + 1
    local awards = config.shareRoll.awards
    local allWeight = 0
    for k, v in pairs(awards) do
      allWeight = allWeight + v.weight
    end
    local award = awards[index]
    if award then
      local item = tolua.cast(obj, "miniui.GComponent")
      local textName = item:getChild("title_name")
      local textPercentage = item:getChild("title_percentage")
      local itemId = award.itemId
      if itemId == "mis_item_3" then
        itemId = GetInst("ActivityAnniversaryManager"):GetSpecialItemId()
      end
      local rate = math.floor(award.weight / allWeight * 10000) / 100
      textPercentage:setText(rate .. "%")
      local itemDef = ItemDefCsv:get(itemId)
      textName:setText(itemDef.Name .. "X" .. award.num)
    end
  end
end

function main_party_box_awardCtrl:getitemdef(Id)
  if not Id or Id <= 0 then
    return nil
  end
  local def = ModEditorMgr:getBlockItemDefById(Id)
  if def == nil then
    def = ModEditorMgr:getItemDefById(Id)
  end
  if def == nil then
    def = ItemDefCsv:get(Id)
  end
  return def
end
