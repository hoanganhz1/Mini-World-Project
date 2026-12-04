local CreateRoleAgeCtrl = Class("CreateRoleAgeCtrl", ClassList.UIBaseCtrl)

function CreateRoleAgeCtrl:Create(param)
  return ClassList.CreateRoleAgeCtrl.new(param)
end

function CreateRoleAgeCtrl:Init(param)
  self.age = 0
  self.completeCallback = nil
end

function CreateRoleAgeCtrl:Start()
  self.view.root:makeFullScreen()
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  local param = self.model:GetIncomingParam()
  self.view:InitView(param)
  if param.callback then
    self.completeCallback = param.callback
    self.main = param.main
  end
  self.view.widgets.bubbleAge:setText(GetS(55498, 0))
  if ns_version.agecollection_v2_config and ns_version.agecollection_v2_config.filling_requirement and ns_version.agecollection_v2_config.filling_requirement == 1 then
    self.view.widgets.closeBtn:setVisible(false)
  else
    self.view.widgets.closeBtn:setVisible(true)
  end
end

function CreateRoleAgeCtrl:Refresh()
end

function CreateRoleAgeCtrl:Reset()
end

function CreateRoleAgeCtrl:CloseBtn_OnClick()
  self:Close()
end

function CreateRoleAgeCtrl:CompleteBtn_OnClick()
  if self.age == 0 then
    ShowGameTips(GetS(55494))
    return
  end
  if self.completeCallback then
    local year = tonumber(os.date("%Y", os.time()))
    if year then
      self.completeCallback(self.main, year - self.age)
    end
  end
  self:Close()
end

function CreateRoleAgeCtrl:ChangeAge(obj, context)
  local ageValue = tonumber(obj:getValue())
  if ageValue then
    self.view.widgets.bubbleAge:setText(GetS(55498, ageValue))
    self.age = ageValue
  end
end

function CreateRoleAgeCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("CreateRoleAgeAutoGen")
end
