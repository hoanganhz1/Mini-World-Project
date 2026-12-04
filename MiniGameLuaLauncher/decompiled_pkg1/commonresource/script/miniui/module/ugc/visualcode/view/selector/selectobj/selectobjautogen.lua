local SelectObjAutoGen = Class("SelectObjAutoGen", ClassList.MiniUICommonNodeClass)

function SelectObjAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SelectObjAutoGen", {
      incomingParam = param,
      root = self.rootNode
    })
    self.ctrl:Start()
    self.ctrl:RegisterEvent()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = true
  self.openfream = {}
  self:onShow()
end

function SelectObjAutoGen:onShow()
  self.m_lastToolMode = UGCModeMgr:GetToolType()
  ClientGameMgr:getCurGame():setToolMode(UGCTOOLTYPE_SELECTOR)
  if GetInst("MiniUIManager"):IsShown("SceneEditorMainframeAutoGen") then
    self.openfream.SceneEditorMainframeAutoGen = true
    GetInst("MiniUIManager"):HideUI("SceneEditorMainframeAutoGen")
  end
  if GetInst("MiniUIManager"):IsShown("ResourceSidebarAutoGen") then
    self.openfream.ResourceSidebarAutoGen = true
    GetInst("MiniUIManager"):HideUI("ResourceSidebarAutoGen")
  end
  self.ctrl:Refresh()
end

function SelectObjAutoGen:onHide()
  if self.m_lastToolMode then
    ClientGameMgr:getCurGame():setToolMode(self.m_lastToolMode)
  end
  for k, v in pairs(self.openfream) do
    GetInst("MiniUIManager"):ShowUI(k)
  end
  self.openfream = {}
  self.ctrl:Reset()
end

function SelectObjAutoGen:onRemove()
  for k, v in pairs(self.openfream) do
    GetInst("MiniUIManager"):ShowUI(k)
  end
  self.openfream = {}
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  self.firstInit = false
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
