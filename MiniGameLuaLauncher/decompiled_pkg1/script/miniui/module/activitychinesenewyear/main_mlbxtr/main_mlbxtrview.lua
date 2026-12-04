local main_mlbxtrView = Class("main_mlbxtrView", ClassList.UIBaseView)

function main_mlbxtrView:Create(param)
  return ClassList.main_mlbxtrView.new(param)
end

function main_mlbxtrView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function main_mlbxtrView:UpdateTaskBtn(taskData, controller)
end

function main_mlbxtrView:OnStart()
  if get_game_lang() == gb_enumLang.LANGUAGE_THA then
    local enterMapTitle = self.widgets.btnEnterMap:getChild("title")
    local enterMapTitle_01 = self.widgets.btnEnterMap:getChild("title_01")
    local timeTxt = self.root:getChild("n8")
    enterMapTitle:setFontSize(40)
    enterMapTitle_01:setFontSize(40)
    timeTxt:setFontSize(40)
    timeTxt:setPosition(183, 533)
  end
end
