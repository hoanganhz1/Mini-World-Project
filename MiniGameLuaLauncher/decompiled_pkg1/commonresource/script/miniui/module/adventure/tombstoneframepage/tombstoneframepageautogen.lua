local TombStoneFramePageAutoGen = Class("TombStoneFramePageAutoGen", ClassList.MiniUICommonNodeClass)
local TombStoneFramePageCtrl, TombStoneFramePageModel, TombStoneFramePageView = GetInst("MiniUIManager"):GetMVC("TombStoneFramePageAutoGen")

function TombStoneFramePageAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TombStoneFramePageAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
    if param.id == 1201 then
      self.ctrl:ConfigTable()
    elseif param.id == 585 then
      self.ctrl:ConfigStele(false)
    else
      self.ctrl:ConfigStele(true)
    end
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function TombStoneFramePageAutoGen:onShow()
  self.ctrl:ResizeMask()
  self.ctrl:Refresh()
end

function TombStoneFramePageAutoGen:onHide()
  self.ctrl:Reset()
end

function TombStoneFramePageAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TombStoneFramePageCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_Close, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("TombStoneFramePageAutoGen")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root, UIEventType_PositionChange, function(obj, context)
    self:ResizeMask()
  end)
end

function TombStoneFramePageView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_Close = self.root:getChild("btn_Close")
  self.widgets.Table = self.root:getChild("gp_Table")
  self.widgets.Stele = self.root:getChild("gp_Stele")
  self.widgets.Mask = self.root:getChild("icon_Mask")
end

function TombStoneFramePageCtrl:ConfigTable()
  self.view.widgets.Table:setVisible(true)
  self.view.widgets.Stele:setVisible(false)
  local curTitle = OpenContainer:getTombStoneTitle()
  if type(curTitle) == "string" then
    if curTitle == "" then
      self.view.widgets.Table:getChild("lbl_TableTitle"):setText(GetS(35050))
    else
      self.view.widgets.Table:getChild("lbl_TableTitle"):setText(curTitle)
    end
  end
  local hasLootItem = OpenContainer:getMobGiftNum()
  if hasLootItem == 0 then
    self.view.widgets.Table:getChild("lbl_TableContentUp"):setText("")
    self.view.widgets.Table:getChild("lbl_TableContentBottom"):setText("")
  else
    local curContent = OpenContainer:getTombStoneContent()
    if type(curContent) == "string" then
      if curContent == "" then
        local con1, con2 = GetTombStoneContent()
        self.view.widgets.Table:getChild("lbl_TableContentUp"):setText(con1)
        self.view.widgets.Table:getChild("lbl_TableContentBottom"):setText(con2)
      else
        local b_pos, e_pos = string.find(curContent, "||")
        if b_pos then
          local con1 = string.sub(curContent, 1, b_pos - 1)
          local con2 = string.sub(curContent, e_pos + 1)
          self.view.widgets.Table:getChild("lbl_TableContentUp"):setText(con1)
          self.view.widgets.Table:getChild("lbl_TableContentBottom"):setText(con2)
        end
      end
    end
  end
end

function TombStoneFramePageCtrl:ConfigStele(showText)
  self.view.widgets.Table:setVisible(false)
  self.view.widgets.Stele:setVisible(true)
  if showText then
    if OpenContainer and OpenContainer.getTombStoneTitle and OpenContainer.getTombStoneContent then
      self.view.widgets.Stele:getChild("lbl_SteleTitle"):setText(OpenContainer:getTombStoneTitle())
      self.view.widgets.Stele:getChild("lbl_SteleContent"):setText(GenerateUBBStr(OpenContainer:getTombStoneContent()))
      self:ShowStele(true)
    end
  else
    self:ShowStele(false)
  end
end

function TombStoneFramePageCtrl:ShowStele(show)
  self.view.widgets.Stele:getChild("lbl_SteleTitle"):setVisible(show)
  self.view.widgets.Stele:getChild("lbl_SteleContent"):setVisible(show)
  self.view.widgets.Stele:getChild("icon_SteleLine"):setVisible(show)
  self.view.widgets.Stele:getChild("icon_StelePattern"):setVisible(not show)
end

function TombStoneFramePageCtrl:ResizeMask()
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local width = scence:getWidth()
  local height = scence:getHeight()
  self.view.widgets.Mask:setWidth(width)
  self.view.widgets.Mask:setHeight(height)
end
