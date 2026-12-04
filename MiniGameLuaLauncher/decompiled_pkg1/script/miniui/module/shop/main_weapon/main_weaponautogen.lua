local main_weaponAutoGen = Class("main_weaponAutoGen", ClassList.MiniUICommonNodeClass)
local main_weaponCtrl, main_weaponModel, main_weaponView = GetInst("MiniUIManager"):GetMVC("main_weaponAutoGen")

function main_weaponAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_weaponAutoGen", {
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

function main_weaponAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_weaponAutoGen:onHide()
  self.ctrl:Reset()
end

function main_weaponAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_weaponCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ownWeaponList, UIEventType_ClickItem, function(obj, context)
    if self.OwnWeaponListClickItem then
      self:OwnWeaponListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.ownWeaponList, "GList.itemRenderer", function(comp, idx, obj)
    if self.OwnWeaponListItemRenderer then
      self:OwnWeaponListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.weaponTypeTabList, UIEventType_ClickItem, function(obj, context)
    if self.WeaponTypeTabListClickItem then
      self:WeaponTypeTabListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.weaponTypeTabList, "GList.itemRenderer", function(comp, idx, obj)
    if self.WeaponTypeTabListItemRenderer then
      self:WeaponTypeTabListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.propertyList1, UIEventType_ClickItem, function(obj, context)
    if self.PropertyList1ClickItem then
      self:PropertyList1ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.propertyList1, "GList.itemRenderer", function(comp, idx, obj)
    if self.PropertyList1ItemRenderer then
      self:PropertyList1ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.propertyList2, UIEventType_ClickItem, function(obj, context)
    if self.PropertyList2ClickItem then
      self:PropertyList2ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.propertyList2, "GList.itemRenderer", function(comp, idx, obj)
    if self.PropertyList2ItemRenderer then
      self:PropertyList2ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_save, UIEventType_Click, function(obj, context)
    if self.Btn_saveClick then
      self:Btn_saveClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_strengthen1, UIEventType_Click, function(obj, context)
    if self.Btn_strengthen1Click then
      self:Btn_strengthen1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_help, UIEventType_Click, function(obj, context)
    if self.Btn_helpClick then
      self:Btn_helpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ironWeaponList, UIEventType_ClickItem, function(obj, context)
    if self.IronWeaponListClickItem then
      self:IronWeaponListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.ironWeaponList, "GList.itemRenderer", function(comp, idx, obj)
    if self.IronWeaponListItemRenderer then
      self:IronWeaponListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tipsMaskbtn, UIEventType_Click, function(obj, context)
    if self.TipsMaskbtnClick then
      self:TipsMaskbtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.maskbtn, UIEventType_Click, function(obj, context)
    if self.MaskbtnClick then
      self:MaskbtnClick(obj, context)
    end
  end)
end

function main_weaponView:GetHandleNodes()
  self.widgets = {}
  self.widgets.ownWeaponList = self.root:getChild("ownWeaponList")
  self.widgets.weaponTypeTabList = self.root:getChild("weaponTypeTabList")
  self.widgets.bg = self.root:getChild("m1_bg")
  self.widgets.propertyList1 = self.root:getChild("propertyList1")
  self.widgets.propertyList2 = self.root:getChild("propertyList2")
  self.widgets.btn_save = self.root:getChild("btn_save")
  self.widgets.btn_strengthen1 = self.root:getChild("btn_strengthen1")
  self.widgets.weaponAvater = self.root:getChild("m1_weaponAvater")
  self.widgets.weaponName = self.root:getChild("m1_weaponName")
  self.widgets.btn_help = self.root:getChild("btn_help")
  self.widgets.ironWeaponList = self.root:getChild("ironWeaponList")
  self.widgets.tipsCount1 = self.root:getChildByPath("m1_tips.m1_count1")
  self.widgets.tipsCount2 = self.root:getChildByPath("m1_tips.m1_count2")
  self.widgets.tipsCount3 = self.root:getChildByPath("m1_tips.m1_count3")
  self.widgets.tipsCount4 = self.root:getChildByPath("m1_tips.m1_count4")
  self.widgets.tipsMaskbtn = self.root:getChildByPath("m1_tips.m1_maskbtn")
  self.widgets.tips = self.root:getChild("m1_tips")
  self.widgets.aniputong = self.root:getChild("m1_aniputong")
  self.widgets.anilanse = self.root:getChild("m1_anilanse")
  self.widgets.anichuanshuo = self.root:getChild("m1_anichuanshuo")
  self.widgets.anizise = self.root:getChild("m1_anizise")
  self.widgets.maskbtn = self.root:getChild("maskbtn")
end
