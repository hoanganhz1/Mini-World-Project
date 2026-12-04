local MiniUIChannelBindMain = Class("MiniUIChannelBindMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIChannelBindMain")

function MiniUIChannelBindMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.view = ClassList.MiniUIChannelBindView:new()
  self.model = ClassList.MiniUIChannelBindModel:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIChannelBindMain:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self.view:init()
end

function MiniUIChannelBindMain:onShow()
  self:setOperateUI(true)
  local uinList = self.model:getUinList()
  local curSelIndex = self.model:getCurSelIndex()
  print("MiniUIChannelBindMain uinList, curSelIndex", uinList, curSelIndex)
  self.view:refreshUinList(#uinList, curSelIndex - 1)
  LoginChannelBindMgr:ReportBindPopStandData("-", "view")
  LoginChannelBindMgr:ReportBindPopStandData("BindButton", "view")
end

function MiniUIChannelBindMain:onHide()
  self:setOperateUI(false)
end

function MiniUIChannelBindMain:onRemove()
  self:setOperateUI(false)
end

function MiniUIChannelBindMain:unRegister()
end

function MiniUIChannelBindMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUIChannelBindMain")
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.uin_list, "GList.itemRenderer", function(comp, idx, obj)
    if self.RefreshBindListBtShow then
      self:RefreshBindListBtShow(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_bind, UIEventType_Click, function(obj, context)
    self:BindUinSelected(true)
  end)
end

function MiniUIChannelBindMain:BindUinSelected(bBind)
  local selData = self.model:getCurrentUinData()
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_CHANNEL_BIND_UI_SHOW, {
    event = LoginChannelBindMgr.EVENT_SVR_BIND_UIN,
    data = {
      account = selData,
      bBind = bBind or false,
      enryptPw = true
    }
  })
end

function MiniUIChannelBindMain:RefreshBindListBtShow(comp, idx, obj)
  local itemData = self.model:getUinList()[idx + 1]
  self.view:refreshUinItem(comp, idx, obj, itemData)
  self:ItemEventRegister(comp, idx, obj)
end

function MiniUIChannelBindMain:ItemEventRegister(comp, idx, obj)
  if not obj then
    return
  end
  local keydata = obj:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, keydata.key)
  end
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Click, function(obj, context)
    self:BindItemClicked(idx + 1)
  end)
  obj:setCustomData({
    key = tonumber(key)
  })
end

function MiniUIChannelBindMain:BindItemClicked(idx)
  print("MiniUIChannelBindMain:BindItemClicked idx", idx)
  self.model:setCurrentUinData(idx)
end
