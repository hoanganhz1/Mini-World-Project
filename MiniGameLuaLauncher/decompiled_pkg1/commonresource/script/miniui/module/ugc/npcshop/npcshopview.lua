local NpcShopView = ClassEx("NpcShopView", ClassList.UIBaseView)

function NpcShopView:Create(param)
  return ClassList.NpcShopView.new(param)
end

function NpcShopView:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(1200)
  end
end

function NpcShopView:GetHandleNodes()
  self.title = self.root:getChildByPath("Title.BkgName")
  self.closeBtn = self.root:getChildByPath("Title.CloseBtn")
  self.headIcon = self.root:getChild("Icon")
  self.content = self.root:getChild("Content")
  self.list = self.root:getChild("List")
  self.buyFrame = self.root:getChild("Buy")
  self.titleBuy = self.root:getChildByPath("Buy.Title.BkgName")
  self.closeBtnBuy = self.root:getChildByPath("Buy.Title.CloseBtn")
  self.headIconBuy = self.root:getChildByPath("Buy.Icon")
  self.name = self.root:getChildByPath("Buy.Name")
  self.count = self.root:getChildByPath("Buy.Count")
  self.refreshTitle = self.root:getChildByPath("Buy.RefreshTitle")
  self.desc = self.root:getChildByPath("Buy.Desc")
  self.num = self.root:getChildByPath("Buy.Num")
  self.leftNum = self.root:getChildByPath("Buy.LeftNum")
  self.leftBtn = self.root:getChildByPath("Buy.LeftBtn")
  self.rightBtn = self.root:getChildByPath("Buy.RightBtn")
  self.MaxBtn = self.root:getChildByPath("Buy.MaxBtn")
  self.BuyBtn = self.root:getChildByPath("Buy.BuyBtn")
  self.BuyBtn1 = self.root:getChildByPath("Buy.BuyBtn1")
  self.ADBtn = self.root:getChildByPath("Buy.ADBtn")
end
