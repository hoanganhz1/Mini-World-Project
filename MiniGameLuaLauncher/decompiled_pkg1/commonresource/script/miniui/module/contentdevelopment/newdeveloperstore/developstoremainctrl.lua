local DevelopStoreMainCtrl = Class("DevelopStoreMainCtrl", ClassList.UIBaseCtrl)

function DevelopStoreMainCtrl:Create(param)
  return ClassList.DevelopStoreMainCtrl.new(param)
end

function DevelopStoreMainCtrl:Init(param)
  self.super:Init(param)
end

function DevelopStoreMainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.StoreSetChange = false
  self.VipSetChange = false
  self.WelfareSetChange = false
  self.view.widgets.n1Leftbuttons:setTouchable(false)
  self.view.widgets.n1Leftbuttons:setNumItems(#self.model:GetLefNames())
  self.view.widgets.n1Leftbuttons:setTouchable(true)
  if self.model:GetStoreType() == 1 then
    self:RegEvent()
  end
  self:SetSelctTab(1)
end

function DevelopStoreMainCtrl:RegEvent()
  self.storeitemchangeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "STOREITEM_CHANGE", function(context)
    local paramData = context:GetParamData()
    self.StoreSetChange = true
  end)
  self.vipsetchangeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "VIPSET_CHANGE", function(context)
    local paramData = context:GetParamData()
    self.VipSetChange = true
  end)
  self.welfareCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "WELFARE_CHANGE", function(context)
    local paramData = context:GetParamData()
    self.WelfareSetChange = true
  end)
end

function DevelopStoreMainCtrl:RmoveEvent()
  if self.storeitemchangeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "STOREITEM_CHANGE", self.storeitemchangeCall)
  end
  if self.vipsetchangeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "VIPSET_CHANGE", self.vipsetchangeCall)
  end
  if self.welfareCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "WELFARE_CHANGE", self.welfareCall)
  end
end

function DevelopStoreMainCtrl:Refresh()
  self.super:Refresh()
end

function DevelopStoreMainCtrl:Reset()
  self.super:Reset()
end

function DevelopStoreMainCtrl:Remove()
  self.super:Reset()
  if self.model:GetStoreType() == 1 then
    self:RmoveEvent()
  end
end

function DevelopStoreMainCtrl:FGUIHandleEvent(eventName)
end

function DevelopStoreMainCtrl:CloseClick(obj, context)
  self.view:closeAllPage()
  GetInst("MiniUIManager"):CloseUI("DevelopStoreMainAutoGen")
  if obj then
  end
end

function DevelopStoreMainCtrl:N1BeanN3Click(obj, context)
end

function DevelopStoreMainCtrl:N1CoinN3Click(obj, context)
end

function DevelopStoreMainCtrl:N1LeftbuttonsClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(item) + 1
  self:SetSelctTab(index)
end

function DevelopStoreMainCtrl:GetCreateParam(index, callfun)
  local cparam = {}
  local tabClassName = self.model:GetClassName(index)
  if tabClassName then
    cparam.name = tabClassName
    cparam.classlua = tabClassName .. "AutoGen"
    cparam.packagename = "NewDeveloperStore"
    cparam.index = index
    self.model:GetParam(index, function(para)
      cparam.param = para
      if callfun then
        callfun(cparam)
      end
    end)
  end
end

function DevelopStoreMainCtrl:SetSelctTab(luaindex, contentData)
  local c_index = luaindex - 1
  local childnum = self.view.widgets.n1Leftbuttons:numChildren()
  if 0 <= c_index and c_index < childnum then
    self.view.widgets.n1Leftbuttons:setSelectedIndex(c_index)
    self.view.widgets.n1Leftbuttons:scrollToView(c_index)
    local itemIndex = self.view.widgets.n1Leftbuttons:childIndexToItemIndex(c_index) + 1 or 1
    if itemIndex < 1 then
      itemIndex = 1
    end
    if not self.view:GetPageCodeCtrl(itemIndex) then
      ShowLoadLoopFrame(true, "file:DevelopStoreMainCtrl -- func:SetSelctTab")
      self:GetCreateParam(luaindex, function(param)
        ShowLoadLoopFrame(false)
        self.view:CreatePage(param)
        self.view:ShowPage(itemIndex)
      end)
    else
      self.view:ShowPage(itemIndex, {})
    end
  end
end

function DevelopStoreMainCtrl:N1LeftbuttonsItemRenderer(comp, idx, obj)
  local name = self.model:GetLefName(idx + 1)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  if itemObj then
    self.view:LeftButtonRenderer(itemObj, name)
  end
end

function DevelopStoreMainCtrl:N1StorehouseClick(obj, context)
end

function DevelopStoreMainCtrl:N1N13Click(obj, context)
  self.model:SaveData(self.StoreSetChange, self.VipSetChange, self.WelfareSetChange, function()
  end)
end
