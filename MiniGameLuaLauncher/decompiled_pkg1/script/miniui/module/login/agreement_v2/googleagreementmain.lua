local GoogleAgreementMain = Class("GoogleAgreementMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("GoogleAgreementMain")

function GoogleAgreementMain:onLoad()
  print("GoogleAgreementMain:onLoad")
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.GoogleAgreementModel:new()
  self.view = ClassList.GoogleAgreementView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function GoogleAgreementMain:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self.view:init(param)
end

function GoogleAgreementMain:onShow()
  self:setOperateUI(true)
end

function GoogleAgreementMain:onHide()
  self:setOperateUI(false)
end

function GoogleAgreementMain:onRemove()
  self:setOperateUI(false)
end

function GoogleAgreementMain:unRegister()
end

function GoogleAgreementMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.text_privacy, UIEventType_ClickLink, function(obj, context)
    print("SdkManager:BrowserShowWebpage ")
    open_http_link(gb_oversea_privacy_web_url)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_accept, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("GoogleAgreementMain")
  end)
end
