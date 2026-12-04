local DeveloperObjEditCtrl = Class("DeveloperObjEditCtrl", ClassList.UIBaseCtrl)

function DeveloperObjEditCtrl:Create(param)
  return ClassList.DeveloperObjEditCtrl.new(param)
end

function DeveloperObjEditCtrl:Init(param)
  self.define.itemEnum = {
    none = 0,
    script = 1,
    trigger = 2
  }
  self.define.infoDefine = {
    [0] = {
      idPrefix = "ID: ",
      typePrefix = 15212,
      defIDPrefix = 15211,
      explodeAti = 4200,
      hardness = 4202,
      slipperiness = 4204,
      burnSpeed = 4206,
      catchFire = 4208,
      lightSrc = 4210,
      moveCollide = 4462,
      breakable = 4596
    },
    [1] = {
      idPrefix = "ID: ",
      defIDPrefix = 15211,
      typePrefix = 15212,
      teamPrefix = 711,
      hpPrefix = 4300,
      attack = 4302,
      attacktype = 4410,
      attackmode = 6175,
      isdrop = 8579
    }
  }
  self.define.typeDefine = {
    3528,
    3965,
    3964,
    8549,
    8550,
    8551,
    8552,
    8553,
    8554,
    8555,
    15213
  }
  self.define.teamDefine = {
    1060,
    713,
    714
  }
  self.define.attackType = {
    [0] = 4152,
    [1] = 4153,
    [2] = 4154
  }
  self.define.attackMode = {
    [0] = 6246,
    [1] = 3655
  }
  self.define.drop = {
    [0] = 15206,
    [1] = 15205
  }
  self.define.breakable = {
    [0] = 21743,
    [1] = 21742
  }
  self.define.moveCollide = {
    [0] = 4464,
    [1] = 4466,
    [2] = 4468,
    [3] = 4470,
    [4] = 6375,
    [5] = 6375
  }
end

function DeveloperObjEditCtrl:Start()
end

function DeveloperObjEditCtrl:Refresh()
  print("DeveloperObjEditCtrl:Refresh()")
  local info = self.model:GetIncomingParam()
  self.view:UpdateLeftPanelInfo(info)
  self.view:UpdateBtnState(info)
  self.view:ClearRightPanelInfo()
  self.view:UpdateRightPanelInfo(info)
  local obj = self.model:GetIncomingParam().obj
  if obj then
    obj:setAIActive(false)
  end
end

function DeveloperObjEditCtrl:Reset()
  local obj = self.model:GetIncomingParam().obj
  if obj then
    obj:setAIActive(true)
  end
end

function DeveloperObjEditCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  if not CurMainPlayer or not CurMainPlayer:isSightMode() then
  end
  if getglobal("DeveloperObjEdit"):IsShown() then
    getglobal("DeveloperObjEdit"):Hide()
  end
end

function DeveloperObjEditCtrl:PropertyBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  self:OpenPluginPropertyView()
  DeveloperObjEditType = 1
end

function DeveloperObjEditCtrl:AddTriggerBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  self:OpenPluginTriggerView()
  DeveloperObjEditType = 2
end

function DeveloperObjEditCtrl:AddScriptBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  self:OpenPluginScriptView()
  DeveloperObjEditType = 3
end

function DeveloperObjEditCtrl:OpenPluginPropertyView()
  self:OpenPluginViewAndChangeTab(2)
end

function DeveloperObjEditCtrl:OpenPluginScriptView()
  local info = self.model:GetIncomingParam()
  local objType = info.objType
  if objType == -1 then
    self:OpenPluginViewAndChangeTab(4)
  else
    self:OpenPluginViewAndChangeTab(7)
  end
end

function DeveloperObjEditCtrl:OpenPluginTriggerView()
  local info = self.model:GetIncomingParam()
  local objType = info.objType
  if objType == -1 then
    self:OpenPluginViewAndChangeTab(3)
  else
    self:OpenPluginViewAndChangeTab(6)
  end
end

function DeveloperObjEditCtrl:OpenPluginViewAndChangeTab(tabIndex)
  local info = self.model:GetIncomingParam()
  local defId = info.defId
  local objType = info.objType
  local curTableIndex = tabIndex
  local typeName = ""
  local def, tab
  local editType = 0
  if objType == -1 and info.blockDef then
    editType = info.blockDef.EditType
  elseif info.monsterdef then
    editType = info.monsterdef.EditType
  end
  if editType == 0 then
    return ShowGameTips(GetS(15208), 3)
  end
  if UGCModeMgr and UGCModeMgr:IsEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
    _G.NewInterfaceEditPlugin = true
  end
  GongNengFramePluginLibBtn_OnClick()
  if objType == -1 then
    typeName = "block"
    defId = info.objId
    def = ModEditorMgr:getBlockDefById(defId)
    def = def or BlockDefCsv:get(defId, false)
    tab = getglobal("ModEditorTab3")
  else
    typeName = "actor"
    def = ModEditorMgr:getMonsterDefById(defId)
    def = def or MonsterCsv:get(defId)
    tab = getglobal("ModEditorTab4")
  end
  SetSingleEditorFrame(typeName, def)
  ChangeSingleEditor2Tab(curTableIndex)
end

function DeveloperObjEditCtrl:GetEventHandleType()
  local info = self.model:GetIncomingParam()
  local objType = info.objType
  local typeName = ""
  local typeRequire = {}
  if objType == -1 then
    typeName = "block"
    typeRequire.blockid = info.defId
  else
    typeName = "actor"
    typeRequire.actorid = info.defId
  end
  local handleType = {name = typeName, require = typeRequire}
  return handleType
end
