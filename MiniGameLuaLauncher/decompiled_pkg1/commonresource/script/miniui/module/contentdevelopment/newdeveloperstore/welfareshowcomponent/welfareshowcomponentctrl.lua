local WelfareShowComponentCtrl = Class("WelfareShowComponentCtrl", ClassList.UIBaseCtrl)

function WelfareShowComponentCtrl:Create(param)
  return ClassList.WelfareShowComponentCtrl.new(param)
end

function WelfareShowComponentCtrl:Init(param)
  self.super:Init(param)
  self.Buttons = {}
end

function WelfareShowComponentCtrl:Start()
  if self.model:GetIsUpLoad() then
    self.initlikeStateCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "INIT_LIKESTATE", function(context)
      local paramData = context:GetParamData()
      self.model:SetLikeAndDislike(paramData.like, paramData.dislike)
      GetInst("NewDeveloperStoreServer"):HaveComment(self.model:GetMapid(), function(haveComment)
        self.model:SetHaveComment(haveComment)
        self.super:Start()
        self.view:InitView()
        self.model:InitData()
        self.view.widgets.n0:setNumItems(self.model:GetDataNum())
        if self.model:GetDataNum() > 0 and not self.schedulerKey then
          self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.view.widgets.n0, function()
            if self.view:isNeedFlushData() then
              self.model:FlushData(function()
                self.view:FlushedData()
                self.view.widgets.n0:setNumItems(self.model:GetDataNum())
              end)
            else
              self.view.widgets.n0:setNumItems(self.model:GetDataNum())
            end
          end, 1, nil, nil, false)
        end
      end)
    end)
    ReqMapLikeStateByOwid(self.model:GetMapid())
  else
    self.super:Start()
    self.view:InitView()
    self.model:InitData()
  end
end

function WelfareShowComponentCtrl:Refresh()
  self.super:Refresh()
  standReportEvent("6001", "PROP_FREEAWARD", "-", "view", {
    cid = self.model:GetMapid()
  })
  self.define.recordList = nil
  if not self.model:GetIsUpLoad() then
    self.view.widgets.n0:setNumItems(self.model:GetDataNum())
    if self.model:GetDataNum() > 0 and not self.schedulerKey then
      self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.view.widgets.n0, function()
        if self.view:isNeedFlushData() then
          self.model:FlushData(function()
            self.view:FlushedData()
            self.view.widgets.n0:setNumItems(self.model:GetDataNum())
          end)
        else
          self.view.widgets.n0:setNumItems(self.model:GetDataNum())
        end
      end, 1, nil, nil, false)
    end
  end
end

function WelfareShowComponentCtrl:Reset()
  self.super:Reset()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function WelfareShowComponentCtrl:Remove()
  self.super:Reset()
  if self.initlikeStateCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "INIT_LIKESTATE", self.initlikeStateCall)
  end
end

function WelfareShowComponentCtrl:FGUIHandleEvent(eventName)
end

function WelfareShowComponentCtrl:N0ClickItem(obj, context)
  if self.buttonclick then
    self.buttonclick = false
    return
  end
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local viewindex = tablist:getChildIndex(item)
  local index = tablist:childIndexToItemIndex(viewindex)
  index = index + 1
  local data = self.model:GetDataByIndex(index)
  local para = {
    fullScreen = {Type = "Normal"},
    itemid = data.item_id
  }
  GetInst("MiniUIManager"):OpenUI("ItemFrom", "miniui/miniworld/NewDeveloperStore", "ItemFromAutoGen", para)
end

function WelfareShowComponentCtrl:N0ItemRenderer(comp, idx, obj)
  local index = idx + 1
  local data = self.model:GetDataByIndex(index)
  self:ObjAddEvent(comp, index, obj, data)
  self.view:ItemReander(comp, idx, obj, data, self.model:GetDataids(), self.model:GetMapid(), self.model:CheckHaveOpration(), self.model:GetHaveComment())
end

function WelfareShowComponentCtrl:ObjAddEvent(comp, idx, obj, data)
  if not self.Buttons[obj] then
    local item = tolua.cast(obj, "miniui.GComponent")
    self.Buttons[obj] = item
    local button = item:getChild("n9")
    GetInst("MiniUIEventDispatcher"):addEventListener(button, UIEventType_Click, function(lobj, context)
      self.buttonclick = true
      if button:isGrayed() then
        return
      end
      self.view:ReportPoint(data.ctype, self.model:GetMapid(), true)
      if self.model:GetIsUpLoad() then
        button:setGrayed(true)
        local viewindex = self.view.widgets.n0:getChildIndex(item)
        local index = self.view.widgets.n0:childIndexToItemIndex(viewindex)
        local tdata = self.model:GetDataByIndex(index + 1)
        GetInst("NewDeveloperStoreInterface"):WelfareReport("FreeAward", "click", tonumber(tdata.ctype - 1))
        self.model:Rewards(index + 1, function()
          self.view.widgets.n0:setNumItems(self.model:GetDataNum())
          DeveloperStoreBuyItemSuccess(tdata.item_id, true)
          if not tolua.isnull(button) then
            local redpoint = button:getChild("redpoint")
            if not tolua.isnull(redpoint) then
              redpoint:setVisible(false)
            end
          end
          local mapId, authorUin = GetMapIdAndUin()
          GetInst("NewDeveloperStoreInterface"):GetWelfareRedPoint(mapId, authorUin)
        end)
      else
        ShowGameTipsWithoutFilter(GetS(23048), 3)
      end
    end)
  end
end
