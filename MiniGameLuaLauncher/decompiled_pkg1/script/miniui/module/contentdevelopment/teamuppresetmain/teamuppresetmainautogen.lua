local TeamupPreSetMainAutoGen = Class("TeamupPreSetMainAutoGen", ClassList.MiniUICommonNodeClass)
local TeamupPreSetMainCtrl, TeamupPreSetMainModel, TeamupPreSetMainView = GetInst("MiniUIManager"):GetMVC("TeamupPreSetMainAutoGen")

function TeamupPreSetMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TeamupPreSetMainAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function TeamupPreSetMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function TeamupPreSetMainAutoGen:onHide()
  self.ctrl:Reset()
end

function TeamupPreSetMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
  if not ClientCurGame:isInGame() then
    local lobbyUI = MainLobbyMgr:GetLobbyUI()
    local isFirst = lobbyUI == nil
    print("[TeamupPreSetMainAutoGen]isFirst=", isFirst)
    ShowMiniLobby(isFirst)
  else
    print("[TeamupPreSetMainAutoGen]\233\156\128\232\166\129\230\163\128\230\159\165\229\189\147\229\137\141\229\156\176\229\155\190\231\138\182\230\128\129\228\186\134")
  end
end

function TeamupPreSetMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_backBtn, UIEventType_Click, function(obj, context)
    if self.M_backBtnClick then
      self:M_backBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_refreshBtn, UIEventType_Click, function(obj, context)
    if self.M_refreshBtnClick then
      self:M_refreshBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_createTeamUiBtn, UIEventType_Click, function(obj, context)
    if self.M_createTeamUiBtnClick then
      self:M_createTeamUiBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_searchUiBtn, UIEventType_Click, function(obj, context)
    if self.M_searchUiBtnClick then
      self:M_searchUiBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_listTeam, UIEventType_ClickItem, function(obj, context)
    if self.M_listTeamClickItem then
      self:M_listTeamClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.m_listTeam, "GList.itemRenderer", function(comp, idx, obj)
    if self.M_listTeamItemRenderer then
      self:M_listTeamItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_createTeamUiBtn1, UIEventType_Click, function(obj, context)
    if self.M_createTeamUiBtn1Click then
      self:M_createTeamUiBtn1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_SearchUiSUi_topSUi_backBtn, UIEventType_Click, function(obj, context)
    if self.M_SearchUiSUi_topSUi_backBtnClick then
      self:M_SearchUiSUi_topSUi_backBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_SearchUiSUi_topSUi_deleteSearch, UIEventType_Click, function(obj, context)
    if self.M_SearchUiSUi_topSUi_deleteSearchClick then
      self:M_SearchUiSUi_topSUi_deleteSearchClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_SearchUiSUi_topSUi_searchBtn, UIEventType_Click, function(obj, context)
    if self.M_SearchUiSUi_topSUi_searchBtnClick then
      self:M_SearchUiSUi_topSUi_searchBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_SearchUiSUi_list, UIEventType_ClickItem, function(obj, context)
    if self.M_SearchUiSUi_listClickItem then
      self:M_SearchUiSUi_listClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.m_SearchUiSUi_list, "GList.itemRenderer", function(comp, idx, obj)
    if self.M_SearchUiSUi_listItemRenderer then
      self:M_SearchUiSUi_listItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_face_gameUiBtn, UIEventType_Click, function(obj, context)
    if self.Btn_FaceGameClick then
      self:Btn_FaceGameClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_face_gameUiBtn1, UIEventType_Click, function(obj, context)
    if self.Btn_FaceGameClick then
      self:Btn_FaceGameClick(obj, context)
    end
  end)
end

function TeamupPreSetMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.m_backBtn = self.root:getChild("m_backBtn")
  self.widgets.m_refreshBtn = self.root:getChild("m_refreshBtn")
  self.widgets.m_createTeamUiBtn = self.root:getChild("m_createTeamUiBtn")
  self.widgets.m_searchUiBtn = self.root:getChild("m_searchUiBtn")
  self.widgets.m_listTeam = self.root:getChild("m_listTeam")
  self.widgets.m_createTeamUiBtn1 = self.root:getChild("m_createTeamUiBtn1")
  self.widgets.m_SearchUiSUi_topSUi_backBtn = self.root:getChildByPath("m_SearchUi.sUi_top.sUi_backBtn")
  self.widgets.m_SearchUiSUi_topSUi_deleteSearch = self.root:getChildByPath("m_SearchUi.sUi_top.sUi_deleteSearch")
  self.widgets.m_SearchUiSUi_topSUi_searchBtn = self.root:getChildByPath("m_SearchUi.sUi_top.sUi_searchBtn")
  self.widgets.m_SearchUiSUi_list = self.root:getChildByPath("m_SearchUi.sUi_list")
  self.widgets.m_face_gameUiBtn = self.root:getChild("m_face_gameUiBtn")
  self.widgets.m_face_gameUiBtnBubble = self.root:getChild("bubble")
  self.widgets.m_face_gameUiBtn1 = self.root:getChild("m_face_gameUiBtn1")
end

return TeamupPreSetMainAutoGen
