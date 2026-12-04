local CreateWorldAutoGen = Class("CreateWorldAutoGen", ClassList.MiniUICommonNodeClass)
local CreateWorldCtrl, CreateWorldModel, CreateWorldView = GetInst("MiniUIManager"):GetMVC("CreateWorldAutoGen")

function CreateWorldAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateWorldAutoGen", {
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

function CreateWorldAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateWorldAutoGen:onHide()
  self.ctrl:Reset()
end

function CreateWorldAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateWorldCtrl:RegisterUIEvents()
end

function CreateWorldView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mainController = self.root:getController("c1")
  self.widgets.CloseBtn = self.root:getChildByPath("CloseBtn")
  self.widgets.RevertBtn = self.root:getChildByPath("Revert")
  self.widgets.mainnode = {}
  self.widgets.mainnode[1] = self.root:getChildByPath("ParamFrame0.item1")
  self.widgets.mainnode[2] = self.root:getChildByPath("ParamFrame0.item2")
  self.widgets.mainnode[3] = self.root:getChildByPath("ParamFrame0.item3")
  self.widgets.ParamFrame = {
    {},
    {},
    {},
    {}
  }
  self.widgets.ParamFrame[1].root = self.root:getChildByPath("ParamFrame1")
  self.widgets.ParamFrame[1].DifficultyCtrl = self.root:getChildByPath("ParamFrame1"):getController("c1")
  self.widgets.ParamFrame[1].TerrainCtrl = self.root:getChildByPath("ParamFrame1"):getController("c2")
  self.widgets.ParamFrame[1].SeedCtrl = self.root:getChildByPath("ParamFrame1"):getController("c3")
  self.widgets.ParamFrame[1].AnimCtrl = self.root:getChildByPath("ParamFrame1"):getController("c4")
  self.widgets.ParamFrame[1].leftnode = self.root:getChildByPath("ParamFrame1.leftnode")
  self.widgets.ParamFrame[1].NameEdit = self.root:getChildByPath("ParamFrame1.NameEdit")
  setNeedFilterText(self.widgets.ParamFrame[1].NameEdit)
  self.widgets.ParamFrame[1].SubDifficultyList = self.root:getChildByPath("ParamFrame1.SubDifficultyList")
  self.widgets.ParamFrame[1].SubDifficultyDesc = self.root:getChildByPath("ParamFrame1.SubDifficultyDesc")
  self.widgets.ParamFrame[1].DifficultyList = self.root:getChildByPath("ParamFrame1.DifficultyList")
  self.widgets.ParamFrame[1].DifficultyDesc = self.root:getChildByPath("ParamFrame1.DifficultyDesc")
  self.widgets.ParamFrame[1].TerrainList = self.root:getChildByPath("ParamFrame1.TerrainList")
  self.widgets.ParamFrame[1].TerrainDesc = self.root:getChildByPath("ParamFrame1.TerrainDesc")
  self.widgets.ParamFrame[1].Seedswitch = self.root:getChildByPath("ParamFrame1.Seedswitch")
  self.widgets.ParamFrame[1].SeedEditInput = self.root:getChildByPath("ParamFrame1.SeedEditInput")
  self.widgets.ParamFrame[1].seeddedit = self.root:getChildByPath("ParamFrame1.seeddedit")
  self.widgets.ParamFrame[1].FlatTerrainList = self.root:getChildByPath("ParamFrame1.FlatTerrainList")
  self.widgets.ParamFrame[1].TerrainEdit = self.root:getChildByPath("ParamFrame1.TerrainEdit")
  self.widgets.ParamFrame[1].GuideSwitchTitle = self.root:getChildByPath("ParamFrame1.Guidetitle")
  self.widgets.ParamFrame[1].GuideSwitch = self.root:getChildByPath("ParamFrame1.GuideSwitch")
  self.widgets.ParamFrame[1].ChooseModBtn = self.root:getChildByPath("ParamFrame1.ChooseModBtn")
  self.widgets.ParamFrame[1].ChooseDesc = self.root:getChildByPath("ParamFrame1.ChooseDesc")
  self.widgets.ParamFrame[1].plugintipsbtn = self.root:getChildByPath("ParamFrame1.plugintipsbtn")
  self.widgets.ParamFrame[1].PhysicsSwitch = self.root:getChildByPath("ParamFrame1.AdvancedPhysicsSwitch")
  self.widgets.ParamFrame[1].CopyDefaultMod = self.root:getChildByPath("ParamFrame1.CopyDefaultMod")
  self.widgets.ParamFrame[1].CopyDefaultMod = self.root:getChildByPath("ParamFrame1.CopyDefaultMod")
  self.widgets.ParamFrame[1].CreateMapBtn = self.root:getChildByPath("ParamFrame1.Start")
  self.widgets.ParamFrame[1].mapNameAni = self.root:getChildByPath("ParamFrame1.mapNameAni")
  self.widgets.ParamFrame[2].root = self.root:getChildByPath("ParamFrame2")
  self.widgets.ParamFrame[2].TerrainCtrl = self.root:getChildByPath("ParamFrame2"):getController("c1")
  self.widgets.ParamFrame[2].SeedCtrl = self.root:getChildByPath("ParamFrame2"):getController("c2")
  self.widgets.ParamFrame[2].AnimCtrl = self.root:getChildByPath("ParamFrame2"):getController("c3")
  self.widgets.ParamFrame[2].leftnode = self.root:getChildByPath("ParamFrame2.leftnode")
  self.widgets.ParamFrame[2].NameEdit = self.root:getChildByPath("ParamFrame2.NameEdit")
  setNeedFilterText(self.widgets.ParamFrame[2].NameEdit)
  self.widgets.ParamFrame[2].TerrainList = self.root:getChildByPath("ParamFrame2.TerrainList")
  self.widgets.ParamFrame[2].TerrainDesc = self.root:getChildByPath("ParamFrame2.TerrainDesc")
  self.widgets.ParamFrame[2].Seedswitch = self.root:getChildByPath("ParamFrame2.Seedswitch")
  self.widgets.ParamFrame[2].SeedEditInput = self.root:getChildByPath("ParamFrame2.SeedEditInput")
  self.widgets.ParamFrame[2].FlatTerrainList = self.root:getChildByPath("ParamFrame2.FlatTerrainList")
  self.widgets.ParamFrame[2].PhysicsSwitch = self.root:getChildByPath("ParamFrame2.AdvancedPhysicsSwitch")
  self.widgets.ParamFrame[2].CreateMapBtn = self.root:getChildByPath("ParamFrame2.Start")
  self.widgets.ParamFrame[2].mapNameAni = self.root:getChildByPath("ParamFrame2.mapNameAni")
  self.widgets.ParamFrame[3].root = self.root:getChildByPath("ParamFrame3")
  self.widgets.ParamFrame[3].AnimCtrl = self.root:getChildByPath("ParamFrame3"):getController("c1")
  self.widgets.ParamFrame[3].EnvContrl = self.root:getChildByPath("ParamFrame3"):getController("c2")
  self.widgets.ParamFrame[3].tablist = self.root:getChildByPath("ParamFrame3.tablist")
  self.widgets.ParamFrame[3].maplist = self.root:getChildByPath("ParamFrame3.maplist")
  self.widgets.ParamFrame[3].maplist:setVirtual()
  self.widgets.ParamFrame[3].olddev = self.root:getChildByPath("ParamFrame3.olddev")
  self.widgets.ParamFrame[3].CreateMapBtn = self.root:getChildByPath("ParamFrame3.Start")
  self.widgets.ParamFrame[4].TerrainCtrl = self.root:getChildByPath("ParamFrame4"):getController("c1")
  self.widgets.ParamFrame[4].SeedCtrl = self.root:getChildByPath("ParamFrame4"):getController("c2")
  self.widgets.ParamFrame[4].UGCCtrl = self.root:getChildByPath("ParamFrame4"):getController("c3")
  self.widgets.ParamFrame[4].NameEdit = self.root:getChildByPath("ParamFrame4.NameEdit")
  setNeedFilterText(self.widgets.ParamFrame[4].NameEdit)
  self.widgets.ParamFrame[4].longEdit = self.root:getChildByPath("ParamFrame4.longEdit")
  self.widgets.ParamFrame[4].widthEdit = self.root:getChildByPath("ParamFrame4.widthEdit")
  self.widgets.ParamFrame[4].TerrainList = self.root:getChildByPath("ParamFrame4.TerrainList")
  self.widgets.ParamFrame[4].Seedswitch = self.root:getChildByPath("ParamFrame4.Seedswitch")
  self.widgets.ParamFrame[4].SeedEditInput = self.root:getChildByPath("ParamFrame4.SeedEditInput")
  self.widgets.ParamFrame[4].FlatTerrainList = self.root:getChildByPath("ParamFrame4.FlatTerrainList")
  self.widgets.ParamFrame[4].TerrainEdit = self.root:getChildByPath("ParamFrame4.TerrainEdit")
  self.widgets.ParamFrame[4].LandformsList = self.root:getChildByPath("ParamFrame4.LandformsList")
  self.widgets.ParamFrame[4].MonsterList = self.root:getChildByPath("ParamFrame4.MonsterList")
  self.widgets.ParamFrame[4].ChooseModBtn = self.root:getChildByPath("ParamFrame4.ChooseModBtn")
  self.widgets.ParamFrame[4].ChooseDesc = self.root:getChildByPath("ParamFrame4.ChooseDesc")
  self.widgets.ParamFrame[4].PhysicsSwitch = self.root:getChildByPath("ParamFrame4.AdvancedPhysicsSwitch")
  self.widgets.ParamFrame[4].CreateMapBtn = self.root:getChildByPath("Start")
end

return CreateWorldAutoGen
