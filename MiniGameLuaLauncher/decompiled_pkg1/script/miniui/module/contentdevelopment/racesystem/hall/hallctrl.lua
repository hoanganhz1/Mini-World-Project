local hallCtrl = Class("hallCtrl", ClassList.UIBaseCtrl)

function hallCtrl:Create(param)
  return ClassList.hallCtrl.new(param)
end

function hallCtrl:Init(param)
  self.super:Init(param)
end

function hallCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:Addlisten()
  self.view.widgets.tip:setVisible(false)
  self:StartBanalTimer()
end

function hallCtrl:Refresh()
  self.super:Refresh()
end

function hallCtrl:Reset()
  self.super:Reset()
end

function hallCtrl:FGUIHandleEvent(eventName)
end

function hallCtrl:Addlisten()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.help, UIEventType_RollOut, function(obj, context)
    if self.HelpLeve then
      self:HelpLeve(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.help, UIEventType_RollOver, function(obj, context)
    if self.HelpEnter then
      self:HelpEnter(obj, context)
    end
  end)
  self.imageCtr = self.view.widgets.banel:getController()
  self.image = self.view.widgets.banel:getChild("n3")
  for i = 1, 3 do
    local name = "banal" .. i
    local button = self.view.widgets.banel:getChild(name)
    if button then
      button:setCustomData(i)
      GetInst("MiniUIEventDispatcher"):addEventListener(button, UIEventType_Click, function(obj, context)
        if self.BanelButtonClick then
          self:BanelButtonClick(obj, context)
        end
      end)
    end
  end
end

function hallCtrl:StartBanalTimer()
  local function funcation()
    local index = self.imageCtr:getSelectedIndex()
    
    index = index + 1
    if 3 == index then
      index = 0
    end
    self:BanelSetSelect(index + 1)
  end
  
  local timeInterval = 3
  self.banalTimer = threadpool:timer(800000, timeInterval, funcation, nil)
end

function hallCtrl:StopBanalTimer()
  if self.banalTimer and self.banalTimer > 0 then
    threadpool:kick(self.banalTimer)
    self.banalTimer = 0
  end
end

function hallCtrl:DeveloperButtonClick(obj, context)
  OpenDeveloperLink(2)
end

function hallCtrl:GetAvatarUrl()
  local headinfo = GetHeadIconIndex()
  local url = ""
  if type(headinfo) == "number" then
    url = "https://image.mini1.cn/roleicon/" .. headinfo .. ".png"
  else
    url = "https://image.mini1.cn/roleicon/1.png"
  end
end

function hallCtrl:AddMaxClick(obj, context)
  self:AddWork()
end

function hallCtrl:BanelClick(obj, context)
  local index = self.imageCtr:getSelectedIndex()
  index = index + 1
  if self.model.personal then
    local banner = self.model.personal.bannerList[index]
    self:DealJump(comend)
  end
end

function hallCtrl:BanelSetSelect(index)
  local old = self.imageCtr:getSelectedIndex()
  old = old + 1
  if old ~= index then
    self:SetBanelButtonSelect(old, false)
    self:SetBanelButtonSelect(index, true)
    self.imageCtr:setSelectedIndex(index - 1)
    if self.model.personal then
      local banner = self.model.personal.bannerList[index]
      if banner then
        GetInst("RaceSystemServer"):DownIcoSet(self.image, banner.cover)
      end
    end
  end
end

function hallCtrl:SetBanelButtonSelect(index, type)
  self:StopBanalTimer()
  local i = obj:getCustomData()
  self:BanelSetSelect(i)
  self:StartBanalTimer()
end

function hallCtrl:BanelButtonClick(obj, context)
end

function hallCtrl:AddClick(obj, context)
  self:AddWork()
end

function hallCtrl:AddWork()
end

function hallCtrl:HelpEnter(obj, context)
  self.view.widgets.tip:setVisible(true)
end

function hallCtrl:HelpLeve(obj, context)
  self.view.widgets.tip:setVisible(false)
end

function hallCtrl:PersonalMaplistClickItem(obj, context)
  local index = self:GetClickIndex(obj, context)
  if 0 < index then
  end
end

function hallCtrl:GetClickIndex(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(item) + 1
  return index
end

function hallCtrl:PersonalMaplistItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local ico = itemObj:getChild("ico")
  local event = itemObj:getChild("event")
  local name = itemObj:getChild("name")
  local label = itemObj:getChildByPath("label.label")
  if self.model.personal.workslist then
    local work = self.model.personal.workslist[idx + 1]
    if work then
      label:setText(work.stateName)
      name:setText(work.title)
      event:setText(work.eventName)
    end
  end
end

function hallCtrl:Message2Click(obj, context)
  self:DealMessageClick(1)
end

function hallCtrl:Message2Click(obj, context)
  self:DealMessageClick(2)
end

function hallCtrl:DealMessageClick(index)
  if self.model.personal.noticeList then
    local note = self.model.personal.noticeList[index]
    if note then
      RaceSystemOPenUrl(note.jumpUrl)
    end
  end
end

function hallCtrl:RecommemdMaplistClickItem(obj, context)
  local index = self:GetClickIndex(obj, context)
  if 0 < index then
    local work = self.model.recommemd.worksList[index]
    if work then
      self:JumpToMapDataill(work.mapId)
    end
  end
end

function hallCtrl:RecommemdMaplistItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local ico = itemObj:getChild("ico")
  local name = itemObj:getChild("name")
  if self.model.recommemd then
    local work = self.model.recommemd.worksList[idx + 1]
    if work then
      name:setText(work.name)
      GetInst("RaceSystemServer"):DownIcoSet(ico, work.cover)
    end
  end
end

function hallCtrl:Comtent1Click(obj, context)
  self:DealComtentClick(1)
end

function hallCtrl:Comtent1Click(obj, context)
  self:DealComtentClick(2)
end

function hallCtrl:DealComtentClick(index)
  if self.model.comend then
    local comend = self.model.comend[index]
    if comend then
      self:DealJump(comend)
    end
  end
end

function hallCtrl:DealJump(info)
  if info then
    if 1 == info.jumpType then
      RaceSystemOPenUrl(info.jumpInfo)
    elseif 2 == info.jumpType then
    end
  end
end

function hallCtrl:WorksN2ClickItem(obj, context)
  local index = self:GetClickIndex(obj, context)
  if 0 < index then
    local work = self.model.works[index]
    if work then
      self:JumpToMapDataill(work.mapId)
    end
  end
end

function hallCtrl:WorksN2ItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local ico = itemObj:getChild("ico")
  local topname = itemObj:getChild("topname")
  local buttomname = itemObj:getChild("buttomname")
  local author = itemObj:getChild("author")
  local title = itemObj:getChild("title")
  local type = itemObj:getController("type")
  if self.model.works then
    local work = self.model.works[idx + 1]
    if 0 == self.view.widgets.type:getSelectedIndex() then
      type:setSelectedIndex(0)
      obj:setHeight(201)
    else
      type:setSelectedIndex(1)
      obj:setHeight(174)
    end
    if work then
      topname:setText(work.name)
      buttomname:setText(work.name)
      author:setText(work.nickname)
      if work.eventName then
        title:setText(work.eventName)
      end
      GetInst("RaceSystemServer"):DownIcoSet(ico, work.cover)
    end
  end
end

function hallCtrl:Event1Click(obj, context)
  self:DealEventClick(1)
end

function hallCtrl:Event2Click(obj, context)
  self:DealEventClick(2)
end

function hallCtrl:JumpToMapDataill(mapid)
  if mapid then
    ShowMiniWorksMapDetailByMapID(mapid)
  end
end

function hallCtrl:DealEventClick(index)
  if self.model.Event then
    local event = self.model.Event[index]
    if event then
    end
  end
end

function hallCtrl:ReqModelData()
  GetInst("RaceSystemServer"):GetHallInfo(self.model:GetIncomingParam().id, self.ReqModelDataCall, self)
end

function hallCtrl:ReqModelDataCall(ret)
  self.model:DealParam(ret)
end

function hallCtrl:ReqUserData()
  GetInst("RaceSystemServer"):GetUserInfo(self.model:GetIncomingParam().id, self.ReqUseDataCall, self)
end

function hallCtrl:ReqUseDataCall(ret)
  self.model:DealParam(ret)
end
