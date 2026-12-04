local SceneEditorObjInspectorView = Class("SceneEditorObjInspectorView", ClassList.UIBaseView)

function SceneEditorObjInspectorView:Create(param)
  return ClassList.SceneEditorObjInspectorView.new(param)
end

function SceneEditorObjInspectorView:Init(param)
  self.curType = -1
  self.curId = -1
  self.itemId = -1
end

function SceneEditorObjInspectorView:InitView()
  self.controller = self.root:getController("c1")
  self.btn_objedit = self.root:getChild("btn_objedit")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_objedit, UIEventType_Click, function(obj, context)
    self:OnBtnObjEditClick()
  end)
  self.panel_inspector = self.root:getChild("panel_inspector")
  self.text_title = self.panel_inspector:getChild("text_title")
  self.icon_btn = self.btn_objedit:getChild("icon")
  local btn_back = self.panel_inspector:getChild("btn_back")
  GetInst("MiniUIEventDispatcher"):addEventListener(btn_back, UIEventType_Click, function(obj, context)
    self:OnBtnBackClicked()
  end)
  local btn_edit_inspector = self.panel_inspector:getChild("btn_edit_inspector")
  GetInst("MiniUIEventDispatcher"):addEventListener(btn_edit_inspector, UIEventType_Click, function(obj, context)
    self:OnBtnEditInspectorClicked()
  end)
  local btn_edit_logic = self.panel_inspector:getChild("btn_edit_logic")
  GetInst("MiniUIEventDispatcher"):addEventListener(btn_edit_logic, UIEventType_Click, function(obj, context)
    self:OnBtnEditLogicClicked()
  end)
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(4)
end

function SceneEditorObjInspectorView:showObjInpectorBtn(params)
  GetInst("MiniUIManager"):ShowUI("SceneEditorObjInspectorAutoGen")
  self.controller:setSelectedIndex(0)
  self.curType = params.choiceType
  self.curId = params.choiceId
  self.objId = params.objId
  self:freshView(params)
end

function SceneEditorObjInspectorView:HideObjInpectorView()
  self.controller:setSelectedIndex(2)
end

function SceneEditorObjInspectorView:freshView(params)
  local choiceType = params.choiceType
  local choiceId = params.choiceId
  local itemId = g_MonsterToEgg[choiceId]
  local icon = self.panel_inspector:getChild("icon")
  local text_name = self.panel_inspector:getChild("text_name")
  local text_desc = self.panel_inspector:getChild("text_desc")
  if choiceType == "actor" then
    MiniuiSetActorIcon(self.icon_btn, choiceId)
    MiniuiSetActorIcon(icon, choiceId)
    local text_title = self.panel_inspector:getChild("text_title")
    text_title:setText(GetS(300315))
    local def = ModEditorMgr:getMonsterDefById(choiceId) or MonsterCsv:get(choiceId)
    if def then
      text_name:setText(def.Name)
      text_desc:setText(def.Desc)
    end
  elseif choiceType == "block" then
    MiniuiSetItemIcon(choiceId, self.icon_btn)
    MiniuiSetItemIcon(choiceId, icon)
    local itemDef = ItemDefCsv:get(choiceId)
    if itemDef then
      text_name:setText(itemDef.Name)
      text_desc:setText(itemDef.Desc)
    end
  end
end

function SceneEditorObjInspectorView:OnBtnObjEditClick()
  self.controller:setSelectedIndex(1)
end

function SceneEditorObjInspectorView:OnBtnBackClicked()
  self.controller:setSelectedIndex(0)
end

function SceneEditorObjInspectorView:OnBtnEditInspectorClicked()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_edit, {
    type = self.curType,
    id = self.curId
  })
end

function SceneEditorObjInspectorView:OnBtnEditLogicClicked()
  if self.curType == "actor" then
    local def = ModEditorMgr:getMonsterDefById(self.curId) or MonsterCsv:get(self.curId)
    if def then
      local param = {
        actorClass = self.curType,
        actorDefId = self.curId,
        actorDefType = def.Type,
        actorName = def.Name,
        callback = function()
        end
      }
      GetInst("VisualCodeInterface"):OpenVisualCode(param)
    end
  else
    local blockdef = BlockDefCsv:get(self.curId)
    if blockdef then
      local param = {
        actorClass = self.curType,
        actorDefId = self.curId,
        actorDefType = blockdef.Type,
        actorName = blockdef.Name,
        callback = function()
        end
      }
      GetInst("VisualCodeInterface"):OpenVisualCode(param)
    end
  end
end
