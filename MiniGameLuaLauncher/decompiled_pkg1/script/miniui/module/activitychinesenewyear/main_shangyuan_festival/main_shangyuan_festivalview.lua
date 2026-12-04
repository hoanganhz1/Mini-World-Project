local main_shangyuan_festivalView = Class("main_shangyuan_festivalView", ClassList.UIBaseView)

function main_shangyuan_festivalView:Create(param)
  return ClassList.main_shangyuan_festivalView.new(param)
end

function main_shangyuan_festivalView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function main_shangyuan_festivalView:InitView()
end

function main_shangyuan_festivalView:UpdateTaskPageBg()
  self.widgets.bg:setURL("ui/mobile/texture0/bigtex/bg_shangyuan_festival.png")
  self.widgets.bg2:setURL("ui/mobile/texture0/bigtex/bg_shangyuan_festival_map.png")
end

function main_shangyuan_festivalView:SetLantern(index, status, fireNum)
  local lanterns = {
    self.widgets.btn_lantern1,
    self.widgets.btn_lantern2,
    self.widgets.btn_lantern3,
    self.widgets.btn_lantern4,
    self.widgets.btn_lantern5
  }
  lanterns[index]:getController("light"):setSelectedIndex(status)
  if status == 1 then
    lanterns[index]:getChild("r_title_fire_num"):setText(fireNum)
  end
end

function main_shangyuan_festivalView:init_data(shangyuan_status, shangyuan_config)
  self.widgets.hongbao:getController("isSelect"):setSelectedIndex(0)
  self.widgets.xiwangzhihuo:getController("isSelect"):setSelectedIndex(1)
  local hongbaoText = self.widgets.hongbao:getChild("r_title_number")
  local xiwangzhihuoText = self.widgets.xiwangzhihuo:getChild("r_title_number")
  hongbaoText:setText(shangyuan_status.exchange_num .. "")
  xiwangzhihuoText:setText(shangyuan_status.fire_num .. "")
  local ctrl = GetInst("MiniUIManager"):GetCtrl("main_map")
  if ctrl then
    ctrl:updateExchangeNum(shangyuan_status.exchange_num)
  end
  self.widgets.hadGet:setText(GetS(50551) .. " " .. shangyuan_status.daily_fire_num .. "/" .. shangyuan_config.max_daily_fire)
  if get_game_lang() == gb_enumLang.LANGUAGE_THA then
    local enterTxt = self.widgets.btn_enter:getChild("title")
    local enterTxt01 = self.widgets.btn_enter:getChild("title_01")
    self.widgets.hadGet:setFontSize(30)
    enterTxt:setFontSize(40)
    enterTxt01:setFontSize(40)
  end
end
