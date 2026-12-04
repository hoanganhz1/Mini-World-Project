local MiniUIAgreementMain = Class("MiniUIAgreementMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIAgreementMain")

function MiniUIAgreementMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIAgreementModel:new()
  self.view = ClassList.MiniUIAgreementView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIAgreementMain:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
end

function MiniUIAgreementMain:onShow()
  self:setOperateUI(true)
end

function MiniUIAgreementMain:onHide()
  self:setOperateUI(false)
end

function MiniUIAgreementMain:onRemove()
  self:setOperateUI(false)
end

function MiniUIAgreementMain:unRegister()
end

function MiniUIAgreementMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_agreement_1, UIEventType_Click, function(obj, context)
    ShowGameTips(GetS(100503), 3)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_agreement_2, UIEventType_Click, function(obj, context)
    ShowGameTips(GetS(120131), 3)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_agreement_3, UIEventType_Click, function(obj, context)
    ShowGameTips(GetS(1000601), 3)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_accept, UIEventType_Click, function(obj, context)
    local MiniUIHomepageMain = GetInst("MiniUIManager"):GetUI("MiniUIHomepageMain")
    if MiniUIHomepageMain then
      MiniUIHomepageMain:closeAgreement()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_reject, UIEventType_Click, function(obj, context)
  end)
end
