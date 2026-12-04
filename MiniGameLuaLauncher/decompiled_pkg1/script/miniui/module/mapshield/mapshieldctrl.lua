local MapShieldCtrl = Class("MapShieldCtrl", ClassList.UIBaseCtrl)
local modelParam

function MapShieldCtrl:Create(param)
  return ClassList.MapShieldCtrl.new(param)
end

function MapShieldCtrl:Init(param)
end

function MapShieldCtrl:Start()
  self.view.root:makeFullScreen()
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  local param = self.model:GetIncomingParam()
  modelParam = deep_copy_table(param)
  self.view:InitView(param)
end

function MapShieldCtrl:Refresh()
end

function MapShieldCtrl:Reset()
end

function MapShieldCtrl:AuthorBtn_OnClick()
  local param = modelParam
  MiniLog("AuthorBtn_OnClick invoke", table2json(param))
  AddMapShield(1, param.mapID, param.author)
  MiniLog("Close invoke")
  self:Close()
end

function MapShieldCtrl:SimilarBtn_OnClick()
  local param = modelParam
  AddMapShield(2, param.mapID)
  self:Close()
end

function MapShieldCtrl:NotInterestBtn_OnClick()
  local param = modelParam
  AddMapShield(3, param.mapID)
  self:Close()
end

function MapShieldCtrl:BgBtn_OnClick()
  self:Close()
end

function MapShieldCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("MapShieldAutoGen")
end
