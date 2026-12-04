local main_birthday_partyCtrl = Class("main_birthday_partyCtrl", ClassList.UIBaseCtrl)

function main_birthday_partyCtrl:Create(param)
  return ClassList.main_birthday_partyCtrl.new(param)
end

function main_birthday_partyCtrl:Init(param)
  self.super:Init(param)
end

function main_birthday_partyCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.entermake_controller = self.view.root:getController("button")
  self.entermake_controller:setSelectedIndex(0)
  self.img_cake_controller = self.view.widgets.loader_img_cake:getController("isSelect")
  self.img_cake_controller:setSelectedIndex(1)
  self:initPos()
end

function main_birthday_partyCtrl:initPos()
  self.iconPos = {}
  for i = 1, 6 do
    local pos = self.view.widgets["icon" .. i]:getPosition()
    table.insert(self.iconPos, pos)
  end
  self.view.widgets.loader_img_cake:getChild("n50").yl_pos = self.view.widgets.loader_img_cake:getChild("n50"):getPosition()
  self.view.widgets.loader_img_cake:getChild("n51").yl_pos = self.view.widgets.loader_img_cake:getChild("n51"):getPosition()
  self.view.widgets.loader_img_cake:getChild("n52").yl_pos = self.view.widgets.loader_img_cake:getChild("n52"):getPosition()
  self.view.widgets.loader_img_cake:getChild("n49").yl_pos = self.view.widgets.loader_img_cake:getChild("n49"):getPosition()
end

function main_birthday_partyCtrl:Refresh()
  self.super:Refresh()
  local mapId = GetInst("ActivityAnniversaryManager"):getPartyMapId()
  GetInst("RoomService"):ReqMapSupportQuickupRent(mapId)
  self.view.widgets.n95:setVisible(true)
  self.view.widgets.n95:setPlaying(true)
  self.view.widgets.n97:setVisible(false)
  self.view.widgets.n97:setPlaying(false)
  self.view.widgets.n96:setVisible(false)
  self.view.widgets.n96:setPlaying(false)
  local t = self.view.root:getTransition("birthday_party_main")
  GetInst("MiniUIComponents"):run(t, "Transition.play", function()
    self.view.widgets.n95:setVisible(true)
    self.view.widgets.n95:setPlaying(true)
  end)
  local itemId = GetInst("ActivityAnniversaryManager"):GetSpecialItemId()
  local itemDef = DefMgr:getItemDef(itemId)
  self.view.widgets.icon_currency:setURL("items/" .. itemDef.Icon .. ".png")
  self.view.widgets.icon_currency1:setURL("items/" .. itemDef.Icon .. ".png")
  self:RefreshView()
  standReportEvent("9808", "MINI_PARTY", "", "view")
end

function main_birthday_partyCtrl:RefreshView()
  local msg = GetInst("ActivityAnniversaryManager"):getPartymsg()
  local config = GetInst("ActivityAnniversaryManager"):getPartyConfig()
  local sm = string.sub(config.startTime, 6, 7)
  local sd = string.sub(config.startTime, 9, 10)
  local em = string.sub(config.endTime, 6, 7)
  local ed = string.sub(config.endTime, 9, 10)
  local str = string.format("%s%s%s%s-%s%s%s%s", sm, GetS(102604), sd, GetS(102605), em, GetS(102604), ed, GetS(102605))
  self.view.widgets.title_time:setText(str)
  self.view.widgets.title_currencies2:setText(config.bonus.num)
  self.view.widgets.title_currencies1:setText(msg.exchange_num)
  for i = 1, 6 do
    local task = msg.tasks[i]
    local mission = config.mission[i]
    self.view.widgets["title_num" .. i]:setText(task.total)
    self.view.widgets["title_today_num" .. i]:setText(string.format(GetS(102602), task.progress, mission.target))
  end
  for i = 1, 6 do
    local task = msg.tasks[i]
    local giftId = config.giftIds[i]
    local itemDef = DefMgr:getItemDef(giftId.itemId)
    self.view.widgets["icon" .. i]:setURL("items/" .. itemDef.Icon .. ".png")
  end
  self.entermake_controller:setSelectedIndex(self:isEnoughCake() and 1 or 0)
  self.view.widgets.n96:setVisible(self:isEnoughCake())
  self.view.widgets.n96:setPlaying(self:isEnoughCake())
  if self:isEnoughCake() then
    self.img_cake_controller:setSelectedIndex(1)
  else
    self.img_cake_controller:setSelectedIndex(0)
  end
end

function main_birthday_partyCtrl:isEnoughCake()
  local config = GetInst("ActivityAnniversaryManager"):getPartyConfig()
  local msg = GetInst("ActivityAnniversaryManager"):getPartymsg()
  for i = 1, 6 do
    local task = msg.tasks[i]
    if task.total < config.cake[i].num then
      return false
    end
  end
  return true
end

function main_birthday_partyCtrl:Reset()
  self.super:Reset()
end

function main_birthday_partyCtrl:ResetPos()
  for i = 1, 6 do
    self.view.widgets["icon" .. i]:setPosition(self.iconPos[i].x, self.iconPos[i].y)
    self.view.widgets["icon" .. i]:setAlpha(1)
  end
  local n50xy = self.view.widgets.loader_img_cake:getChild("n50"):getPosition()
  self.view.widgets.loader_img_cake:getChild("n50"):setPosition(n50xy.x, n50xy.y)
  self.view.widgets.loader_img_cake:getChild("n50"):setAlpha(1)
  self.view.widgets.loader_img_cake:getChild("n50"):setRotation(0)
  local n51xy = self.view.widgets.loader_img_cake:getChild("n51"):getPosition()
  self.view.widgets.loader_img_cake:getChild("n51"):setPosition(n51xy.x, n51xy.y)
  self.view.widgets.loader_img_cake:getChild("n51"):setAlpha(1)
  self.view.widgets.loader_img_cake:getChild("n51"):setRotation(0)
  local n52xy = self.view.widgets.loader_img_cake:getChild("n52"):getPosition()
  self.view.widgets.loader_img_cake:getChild("n52"):setPosition(n52xy.x, n52xy.y)
  self.view.widgets.loader_img_cake:getChild("n52"):setAlpha(1)
  self.view.widgets.loader_img_cake:getChild("n52"):setRotation(0)
  local n49xy = self.view.widgets.loader_img_cake:getChild("n49"):getPosition()
  self.view.widgets.loader_img_cake:getChild("n49"):setPosition(120, 35)
  self.view.widgets.loader_img_cake:getChild("n49"):setAlpha(1)
  self.view.widgets.loader_img_cake:getChild("n49"):setRotation(0)
end

function main_birthday_partyCtrl:FGUIHandleEvent(eventName)
end

function main_birthday_partyCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_birthday_partyAutoGen", true)
end

function main_birthday_partyCtrl:Btn_enterClick(obj, context)
  local mapId = GetInst("ActivityAnniversaryManager"):getPartyMapId()
  threadpool:work(function()
    local ret, tips = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(mapId, {forceQuickUpCSRoom = true}, nil, nil, 5)
    if not ret then
      ShowGameTips(tips or GetS(35888))
    else
      GetInst("ActivityAnniversaryManager"):SetBackUI(105)
      GetInst("MiniUIManager"):CloseUI("main_birthday_partyAutoGen", true)
      GetInst("MiniUIManager"):CloseUI("main_hallAutoGen", true)
    end
  end)
  standReportEvent("9808", "MINI_PARTY", "EnterButton", "click")
end

function main_birthday_partyCtrl:Btn_makeClick(obj, context)
  self.view.widgets.n97:setVisible(true)
  self.view.widgets.n97:setPlaying(true)
  local t = self.view.root:getTransition("zuodangao")
  local t2 = self.view.widgets.loader_img_cake:getTransition("chaikai")
  GetInst("MiniUIComponents"):run(t, "Transition.play", function()
    GetInst("MiniUIComponents"):run(t2, "Transition.play", function()
      GetInst("MiniUIScheduler"):regGloabel(function()
        self.view.widgets.n97:setVisible(false)
        self.view.widgets.n97:setPlaying(false)
        self.img_cake_controller:setSelectedIndex(0)
        GetInst("ActivityAnniversaryManager"):ReqBirthdayMakeCake(function(award_num)
          self:RefreshView()
          local itemId = GetInst("ActivityAnniversaryManager"):GetSpecialItemId()
          GetInst("ActivityAnniversaryManager"):OpenAnniversaryReward(itemId, award_num)
        end)
        self:ResetPos()
      end, 1, 0, nil, false)
    end)
  end)
  standReportEvent("9808", "MINI_PARTY", "MakeCakeButton", "click")
end

function main_birthday_partyCtrl:Btn_tipsClick(obj, context)
  GetInst("ActivityAnniversaryManager"):OpenHelpView(102612)
end
