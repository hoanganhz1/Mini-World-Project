local main_tangyearView = Class("main_tangyearView", ClassList.UIBaseView)

function main_tangyearView:Create(param)
  return ClassList.main_tangyearView.new(param)
end

function main_tangyearView:Init(param)
  local loader_bg = self.root:getChild("loader_bg")
  loader_bg:setURL("ui/mobile/texture0/bigtex/bg_ytn.png")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function main_tangyearView:OnStart()
  if get_game_lang() == gb_enumLang.LANGUAGE_THA then
    local getBtnTxt1 = self.widgets.task1GetBtn:getChild("title")
    local GoBtnTxt1 = self.widgets.task1GoBtn:getChild("title")
    local getBtnTxt2 = self.widgets.task2GetBtn:getChild("title")
    local GoBtnTxt2 = self.widgets.task2GoBtn:getChild("title")
    local getBtnTxt3 = self.widgets.task3GetBtn:getChild("title")
    local GoBtnTxt3 = self.widgets.task3GoBtn:getChild("title")
    local btnGoTxt = self.widgets.btn_go:getChild("title")
    getBtnTxt1:setFontSize(30)
    GoBtnTxt1:setFontSize(30)
    getBtnTxt2:setFontSize(30)
    GoBtnTxt2:setFontSize(30)
    getBtnTxt3:setFontSize(30)
    GoBtnTxt3:setFontSize(30)
    btnGoTxt:setFontSize(30)
    self.widgets.task1RewardNumTxt:setFontSize(30)
    self.widgets.task2RewardNumTxt:setFontSize(30)
    self.widgets.task3RewardNumTxt:setFontSize(30)
    self.widgets.task3Title:setFontSize(30)
    self.widgets.task2Title:setFontSize(30)
    self.widgets.task1Title:setFontSize(30)
    self.widgets.task1ProTxt:setFontSize(30)
    self.widgets.task2ProTxt:setFontSize(30)
    self.widgets.task3ProTxt:setFontSize(30)
  end
end
