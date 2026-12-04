local AdvertiseComponentCtrl = Class("AdvertiseComponentCtrl", ClassList.UIBaseCtrl)

function AdvertiseComponentCtrl:Create(param)
  return ClassList.AdvertiseComponentCtrl.new(param)
end

function AdvertiseComponentCtrl:Init(param)
  self.super:Init(param)
  self.addbuttomItem = {}
end

function AdvertiseComponentCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.model:Initdata()
  self:RegEvent()
  self.view:SetParam(self.model:GetAds())
end

function AdvertiseComponentCtrl:RegEvent()
  self.WelfareitemchangeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "WELFARE_CHANGE", function(context)
    local paramData = context:GetParamData()
    local strdata = paramData.data
    local ret, data = pcall(JSON.decode, JSON, strdata)
    local needResh = false
    if ret then
      if data.changetype == 1 then
        self.model:AdsAdd(data.comment)
        needResh = true
      elseif data.changetype == 2 then
        if self.CurrentIndex > 0 then
          local ads = self.model:GetAds()
          if ads[self.CurrentIndex] then
            table.remove(ads, self.CurrentIndex)
          end
        end
        needResh = true
      elseif data.changetype == 3 then
        local ad = self.model:GetAdByindex(self.CurrentIndex)
        if ad.id then
          ad.id = nil
        end
        ad.cost_num = data.comment.cost_num
        ad.item_id = data.comment.item_id
        ad.item_num = data.comment.item_num
        ad.open = data.comment.open
        needResh = true
      elseif data.changetype == 7 then
        local ad = self.model:GetAdByindex(self.CurrentIndex)
        if self.model:GetIsUpLoad() and ad.id then
          GetInst("NewDeveloperStoreServer"):SetWelfareInfoOpen(self.model:GetMapid(), 3, ad.id, data.comment.open, function(code, msg)
            if code == 0 then
              ad.open = data.comment.open
              self.model:DataChange()
              self.view:SetParam(self.model:GetAds())
            else
              ShowGameTipsWithoutFilter(msg)
            end
          end)
          return
        end
        ad.open = data.comment.open
        needResh = true
      end
    end
    if needResh then
      self.model:DataChange()
      self.view:SetParam(self.model:GetAds())
      if data.changetype == 1 or data.changetype == 2 then
        SandboxLua.eventDispatcher:Emit(nil, "DEV_NUMRESH", MNSandbox.SandboxContext():SetData_Number("fromtype", 1))
      end
    end
  end)
end

function AdvertiseComponentCtrl:RmoveEvent()
  if self.WelfareitemchangeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "WELFARE_CHANGE", self.WelfareitemchangeCall)
  end
end

function AdvertiseComponentCtrl:Refresh()
  self.super:Refresh()
  self.CurrentIndex = -1
  standReportEvent("6002", "PROP_ADAWARD", "-", "view", {
    cid = self.model:GetMapid()
  })
end

function AdvertiseComponentCtrl:Reset()
  self.super:Reset()
end

function AdvertiseComponentCtrl:Remove()
  self.super:Reset()
  self:RmoveEvent()
end

function AdvertiseComponentCtrl:FGUIHandleEvent(eventName)
end

function AdvertiseComponentCtrl:N0ClickItem(obj, context)
  if self.UpButtonclick then
    self.UpButtonclick = false
    return
  end
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local viewIndex = tablist:getChildIndex(item)
  local index = tablist:childIndexToItemIndex(viewIndex)
  index = index + 1
  self.CurrentIndex = index
  local ad = self.model:GetAdByindex(index)
  local param = {
    fullScreen = {Type = "Normal"},
    para = ad,
    isUpload = self.model:GetIsUpLoad(),
    Storetype = self.model:GetStoreType(),
    mapid = self.model:GetMapid(),
    authorUin = self.model:GetAuthorUin()
  }
  GetInst("MiniUIManager"):OpenUI("AdvertiseSetFrom", "miniui/miniworld/NewDeveloperStore", "AdvertiseSetFromAutoGen", param)
end

function AdvertiseComponentCtrl:N0ItemRenderer(comp, idx, obj)
  local ad = self.model:GetAdByindex(idx + 1)
  self.view:ItemRenderer(comp, idx, obj, ad)
  self:AddItemEvent(comp, idx, obj)
end

function AdvertiseComponentCtrl:AddItemEvent(comp, idx, obj)
  if self.addbuttomItem[obj] then
    return
  end
  self.addbuttomItem[obj] = obj
  local cobj = obj:getChild("n5")
  GetInst("MiniUIEventDispatcher"):addEventListener(cobj, UIEventType_Click, function(lbj, context)
    self.UpButtonclick = true
    if self.UpLoadButtonClick then
      self:UpLoadButtonClick(lbj, context)
    end
  end)
end

function AdvertiseComponentCtrl:UpLoadButtonClick(obj, context)
  local item = obj:getParent()
  if item then
    local index = self.view.widgets.n0:getChildIndex(item)
    if index then
      index = self.view.widgets.n0:childIndexToItemIndex(index)
      index = index + 1
    end
    index = index or 1
    local itemIndex = self.view.widgets.n0:childIndexToItemIndex(index) or 1
    self.CurrentIndex = itemIndex
    local ads = self.model:GetAdByindex(itemIndex)
    local ad = {}
    if ads.open == 1 then
      if self.model:GetIsUpLoad() then
        MessageBox(28, GetS(23152), function(btn)
          if btn == "left" then
            ad.open = 2
            self:SendUpchange(ad)
          elseif btn == "right" then
          end
        end)
      else
        ad.open = 2
        self:SendUpchange(ad)
      end
    else
      ad.open = 1
      self:SendUpchange(ad)
    end
  end
end

function AdvertiseComponentCtrl:SendUpchange(ad)
  local changedate = {}
  changedate.changetype = 7
  changedate.comment = ad
  local ret, senddata = pcall(JSON.encode, JSON, changedate)
  if ret then
    SandboxLua.eventDispatcher:Emit(nil, "WELFARE_CHANGE", MNSandbox.SandboxContext():SetData_String("data", senddata))
  end
end

function AdvertiseComponentCtrl:AddButtonClick(obj, context)
  local param = {
    fullScreen = {Type = "Normal"},
    isUpload = self.model:GetIsUpLoad(),
    Storetype = self.model:GetStoreType(),
    mapid = self.model:GetMapid(),
    authorUin = self.model:GetAuthorUin()
  }
  GetInst("MiniUIManager"):OpenUI("AdvertiseSetFrom", "miniui/miniworld/NewDeveloperStore", "AdvertiseSetFromAutoGen", param)
  standReportEvent("6002", "PROP_ADAWARD", "WaresAdd", "click", {
    cid = self.model:GetMapid()
  })
end
