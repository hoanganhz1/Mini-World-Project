local WelfareComponentCtrl = Class("WelfareComponentCtrl", ClassList.UIBaseCtrl)

function WelfareComponentCtrl:Create(param)
  return ClassList.WelfareComponentCtrl.new(param)
end

function WelfareComponentCtrl:Init(param)
  self.super:Init(param)
  self.addbuttomItem = {}
end

function WelfareComponentCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.model:Initdata()
  self.view:SetParam(self.model:GetWelfares())
  self:RegEvent()
end

function WelfareComponentCtrl:Refresh()
  self.super:Refresh()
  self.CurrentIndex = -1
end

function WelfareComponentCtrl:Reset()
  self.super:Reset()
end

function WelfareComponentCtrl:Remove()
  self.super:Reset()
  self:RmoveEvent()
end

function WelfareComponentCtrl:FGUIHandleEvent(eventName)
end

function WelfareComponentCtrl:RegEvent()
  self.WelfareitemchangeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "WELFARE_CHANGE", function(context)
    local paramData = context:GetParamData()
    local strdata = paramData.data
    local needResh = false
    local ret, data = pcall(JSON.decode, JSON, strdata)
    if ret then
      if data.changetype == 4 then
        self.model:WelfareAdd(data.comment)
        needResh = true
      elseif data.changetype == 5 then
        if self.CurrentIndex > 0 then
          local Welfare = self.model:GetWelfares()
          if Welfare[self.CurrentIndex] then
            table.remove(Welfare, self.CurrentIndex)
          end
        end
        needResh = true
      elseif data.changetype == 6 then
        local Welfare = self.model:GetWelfareByindex(self.CurrentIndex)
        if Welfare.id then
          Welfare.id = nil
        end
        Welfare.ctype = data.comment.ctype
        Welfare.item_id = data.comment.item_id
        Welfare.item_num = data.comment.item_num
        Welfare.open = data.comment.open
        Welfare.cost_num = data.comment.cost_num
        Welfare.limit_day = data.comment.limit_day
        Welfare.limit_stime = data.comment.limit_stime
        needResh = true
      elseif data.changetype == 8 then
        local Welfare = self.model:GetWelfareByindex(self.CurrentIndex)
        if self.model:GetIsUpLoad() and Welfare.id then
          GetInst("NewDeveloperStoreServer"):SetWelfareInfoOpen(self.model:GetMapid(), 2, Welfare.id, data.comment.open, function(code, msg)
            if code == 0 then
              Welfare.open = data.comment.open
              self.model:DataChange()
              self.view:SetParam(self.model:GetWelfares())
            else
              ShowGameTipsWithoutFilter(msg)
            end
          end)
          return
        end
        Welfare.open = data.comment.open
        needResh = true
      end
    end
    if needResh then
      self.model:DataChange()
      self.view:SetParam(self.model:GetWelfares())
      if data.changetype == 4 or data.changetype == 5 then
        SandboxLua.eventDispatcher:Emit(nil, "DEV_NUMRESH", MNSandbox.SandboxContext():SetData_Number("fromtype", 2))
      end
    end
  end)
end

function WelfareComponentCtrl:RmoveEvent()
  if self.WelfareitemchangeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "WELFARE_CHANGE", self.WelfareitemchangeCall)
  end
end

function WelfareComponentCtrl:N0ClickItem(obj, context)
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
  local Welfare = self.model:GetWelfareByindex(index)
  local param = {
    fullScreen = {Type = "Normal"},
    para = Welfare,
    isUpload = self.model:GetIsUpLoad(),
    Storetype = self.model:GetStoreType(),
    mapid = self.model:GetMapid(),
    authorUin = self.model:GetAuthorUin()
  }
  GetInst("MiniUIManager"):OpenUI("WelfareSetFrom", "miniui/miniworld/NewDeveloperStore", "WelfareSetFromAutoGen", param)
end

function WelfareComponentCtrl:N0ItemRenderer(comp, idx, obj)
  local Welfare = self.model:GetWelfareByindex(idx + 1)
  self.view:ItemRenderer(comp, idx, obj, Welfare)
  self:AddItemEvent(comp, idx, obj)
end

function WelfareComponentCtrl:AddButtonClick(obj, context)
  local param = {
    fullScreen = {Type = "Normal"},
    isUpload = self.model:GetIsUpLoad(),
    Storetype = self.model:GetStoreType(),
    mapid = self.model:GetMapid(),
    authorUin = self.model:GetAuthorUin()
  }
  GetInst("MiniUIManager"):OpenUI("WelfareSetFrom", "miniui/miniworld/NewDeveloperStore", "WelfareSetFromAutoGen", param)
end

function WelfareComponentCtrl:AddItemEvent(comp, idx, obj)
  if self.addbuttomItem[obj] then
    return
  end
  self.addbuttomItem[obj] = obj
  local item = tolua.cast(obj, "miniui.GComponent")
  local cobj = item:getChild("n5")
  GetInst("MiniUIEventDispatcher"):addEventListener(cobj, UIEventType_Click, function(lbj, context)
    self.UpButtonclick = true
    if self.UpLoadButtonClick then
      self:UpLoadButtonClick(lbj, context)
    end
  end)
end

function WelfareComponentCtrl:UpLoadButtonClick(obj, context)
  local item = obj:getParent()
  if item then
    local index = self.view.widgets.n0:getChildIndex(item)
    if index then
      index = self.view.widgets.n0:childIndexToItemIndex(index)
      index = index + 1
    end
    local itemIndex = index or 1
    self.CurrentIndex = itemIndex
    local Welfare = self.model:GetWelfareByindex(itemIndex)
    local sendware = {}
    if Welfare.open == 1 then
      if self.model:GetIsUpLoad() then
        if Welfare.id then
          MessageBox(28, GetS(23152), function(btn)
            if btn == "left" then
              sendware.open = 2
              self:SendUpchange(sendware)
            elseif btn == "right" then
            end
          end)
        else
          sendware.open = 2
          self:SendUpchange(sendware)
        end
      else
        sendware.open = 2
        self:SendUpchange(sendware)
      end
    else
      sendware.open = 1
      self:SendUpchange(sendware)
    end
  end
end

function WelfareComponentCtrl:SendUpchange(welfare)
  local changedate = {}
  changedate.changetype = 8
  changedate.comment = welfare
  local ret, senddata = pcall(JSON.encode, JSON, changedate)
  if ret then
    SandboxLua.eventDispatcher:Emit(nil, "WELFARE_CHANGE", MNSandbox.SandboxContext():SetData_String("data", senddata))
  end
end
